/* SPDX-License-Identifier: GPL-3.0-only */
/* Shared guest address window, fd table, and Darwin syscall policy for macOS harnesses (fex_host, ppcg_host). */
#include "guest_sys.h"
#include "gmem.h"
#include "winalloc.h"

#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/event.h>
#include <sys/filio.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/param.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <unistd.h>

extern ssize_t __getdirentries64(int fd, void *buf, size_t nbytes, off_t *basep); /* libSystem, any host arch */

/* The fd table: one lock for every read and write of fds and stdio_dup, held over no host call that can block. open can
 * (a FIFO), and so can close and a dup2 onto an open descriptor: macOS makes them wait for a read in progress on a
 * terminal or FIFO, which another guest thread may have to end through this table. Those two mark the number busy instead,
 * and only a call that holds the same number (close, dup2 onto it, fd_hold) waits for it. */
static pthread_mutex_t g_fd_lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t g_fd_free = PTHREAD_COND_INITIALIZER;
static bool g_fd_busy[256];

static void fd_lock(void) { if (pthread_mutex_lock(&g_fd_lock)) abort(); }
static void fd_unlock(void) { if (pthread_mutex_unlock(&g_fd_lock)) abort(); }
/* both with the lock held */
static void fd_wait_free(uint64_t fd) { while (fd < sizeof g_fd_busy && g_fd_busy[fd]) if (pthread_cond_wait(&g_fd_free, &g_fd_lock)) abort(); }
static void fd_done(uint64_t fd) { g_fd_busy[fd] = false; if (pthread_cond_broadcast(&g_fd_free)) abort(); }

/* The host side of the vchroot rule that libSystem uses too. */
static int *v_err(void) { return &errno; }
static int v_open_raw(const char *p, int f, unsigned int m) { return open(p, f, (mode_t)m); }
static int v_close_raw(int fd) { return close(fd); }
static int v_fcntl_raw(int fd, int cmd, unsigned long arg) { return fcntl(fd, cmd, arg); }
static long v_readlink_raw(const char *p, char *b, unsigned long n) { return readlink(p, b, n); }
static int v_lstat_raw(const char *p, void *st) { return lstat(p, (struct stat *)st); }
#include "libsystem/vchroot_rule.h"
_Static_assert(V_AT_FDCWD == AT_FDCWD && VCHROOT_MAX == MAXPATHLEN, "the rule's constants");

bool guest_sys_in_window(const struct guest_sys *gs, uint64_t g, uint64_t len)
{
	return g < gs->win_size && len <= gs->win_size - g;
}

bool guest_sys_hits_slot(const struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	const bool wraps = addr + len < addr && addr + len > gs->slot; /* through 0 to past the slot's start */
	return gs->slot_len && len && (wraps || (addr < gs->slot + gs->slot_len && (addr >= gs->slot || len > gs->slot - addr)));
}

uint64_t guest_sys_xlate(const struct guest_sys *gs, uint64_t g, uint64_t len)
{
	const uint64_t off = g - gs->alias;
	return gs->alias && off < GMEM_PAGE && len <= GMEM_PAGE - off ? gs->slot + off : g;
}

void *guest_sys_ptr(const struct guest_sys *gs, uint64_t g, uint64_t len)
{
	g = guest_sys_xlate(gs, g, len);
	if (!guest_sys_in_window(gs, g, len)) {
		gs->die_fn("guest address range 0x%llx+0x%llx is outside the guest window", (unsigned long long)g, (unsigned long long)len);
		abort();
	}
	return gs->win + g;
}

bool guest_sys_ok(const struct guest_sys *gs, uint64_t g, uint64_t len, unsigned access)
{
	void *p = guest_sys_ptr(gs, g, len);
	return !gs->use_gmem || len == 0 || gmem_check((uint64_t)p, len, access) == 0;
}

static int host_fd(const struct guest_sys *gs, uint64_t fd, unsigned stdio)
{
	if (fd < 3) return ((stdio >> fd) & 1u) ? (int)fd : -1;
	if (!(fd < sizeof gs->fds && gs->fds[fd])) return -1;
	/* a dup keeps the direction of its stdio descriptor. Mask 0 refuses 0 to 2 but accepts their dups in any
	 * direction: such callers must check guest_sys_shares_stdio() if they read or write */
	if (stdio && gs->stdio_dup[fd] && !((stdio >> (gs->stdio_dup[fd] - 1)) & 1u)) return -1;
	return (int)fd;
}

int guest_sys_host_fd(const struct guest_sys *gs, uint64_t fd, unsigned stdio)
{
	fd_lock();
	const int r = host_fd(gs, fd, stdio);
	fd_unlock();
	return r;
}

/* 0 for a descriptor that is not a stdio one or a dup of one, else that stdio number plus one. */
static uint8_t stdio_of(const struct guest_sys *gs, uint64_t fd)
{
	if (fd < 3) return (uint8_t)(fd + 1);
	return fd < sizeof gs->stdio_dup ? gs->stdio_dup[fd] : 0;
}

static bool shares_stdio(const struct guest_sys *gs, uint64_t fd)
{
	return fd < 3 || (fd < sizeof gs->stdio_dup && gs->stdio_dup[fd]);
}

bool guest_sys_shares_stdio(const struct guest_sys *gs, uint64_t fd)
{
	fd_lock();
	const bool r = shares_stdio(gs, fd);
	fd_unlock();
	return r;
}

/* For a call that checks a number and then uses it. In one hold: the guest owns fd (never 0 to 2), its stdio mark, and
 * the number marked busy, so that no close or dup2 puts another file on it until fd_release. A second holder of the number
 * waits for the first. -1, and nothing marked, if the guest does not own it. Not for a call that can block for long. */
static int fd_hold(const struct guest_sys *gs, uint64_t fd, bool *alias)
{
	fd_lock();
	fd_wait_free(fd);
	const int r = host_fd(gs, fd, 0);
	if (r >= 0) {
		g_fd_busy[r] = true;
		*alias = shares_stdio(gs, fd);
	}
	fd_unlock();
	return r;
}

static void fd_release(int fd)
{
	if (fd < 0) return;
	fd_lock();
	fd_done((uint64_t)fd);
	fd_unlock();
}

static int own_fd(struct guest_sys *gs, int hfd, uint64_t *ret)
{
	if (hfd < 0 || (size_t)hfd >= sizeof gs->fds) {
		if (hfd >= 0) close(hfd);
		return EMFILE;
	}
	gs->fds[hfd] = true;
	gs->stdio_dup[hfd] = 0;
	*ret = (uint64_t)hfd;
	return 0;
}

int guest_sys_own_fd(struct guest_sys *gs, int hfd, uint64_t *ret)
{
	fd_lock();
	const int r = own_fd(gs, hfd, ret);
	fd_unlock();
	return r;
}

bool guest_sys_opens_dev_fd(const char *path, int dirfd, int depth)
{
	char pre[PATH_MAX], link[PATH_MAX], tgt[PATH_MAX];
	struct stat devfd, st;
	size_t n = strlen(path);
	/* without /dev/fd nothing can be compared: refuse */
	if (depth >= 8 || n >= PATH_MAX || stat("/dev/fd", &devfd) != 0) return true;
	/* Compare the directory itself: /.vol, /.resolve and deep trees give names that realpath() cannot resolve. */
	if (path[0] != '/' && fstatat(dirfd, ".", &st, 0) == 0 && st.st_dev == devfd.st_dev && st.st_ino == devfd.st_ino) return true;
	for (size_t plen = n; plen > 0;) {
		snprintf(pre, sizeof pre, "%.*s", (int)plen, path);
		if (fstatat(dirfd, pre, &st, 0) == 0 && st.st_dev == devfd.st_dev && st.st_ino == devfd.st_ino) return true;
		while (plen > 0 && path[plen - 1] == '/') plen--;
		while (plen > 0 && path[plen - 1] != '/') plen--;
	}
	while (n > 1 && path[n - 1] == '/') n--;
	snprintf(pre, sizeof pre, "%.*s", (int)n, path);
	const ssize_t l = readlinkat(dirfd, pre, link, sizeof link - 1);
	if (l <= 0) return false;
	link[l] = 0;
	const char *slash = link[0] == '/' ? NULL : strrchr(pre, '/');
	const int dlen = slash ? (int)(slash - pre) + 1 : 0;
	if (snprintf(tgt, sizeof tgt, "%.*s%s", dlen, pre, link) >= (int)sizeof tgt) return true;
	return guest_sys_opens_dev_fd(tgt, dirfd, depth + 1);
}

int guest_sys_chdir(const char *path)
{
	struct stat devfd, st;
	/* /dev/fd itself may be the working directory, where every relative name is refused. Nothing below it may: a
	 * directory descriptor there belongs to the host process. macOS 26 answers ENOTDIR for it today. */
	const bool itself = stat("/dev/fd", &devfd) == 0 && stat(path, &st) == 0 && st.st_dev == devfd.st_dev && st.st_ino == devfd.st_ino;
	if (!itself && guest_sys_opens_dev_fd(path, AT_FDCWD, 0)) return EACCES;
	return chdir(path) != 0 ? errno : 0;
}

int guest_sys_path(const struct guest_sys *gs, uint64_t g, char *out, size_t cap)
{
	if (!g) return EFAULT;
	for (size_t i = 0; i < cap; i++) {
		if (i > UINT64_MAX - g || !guest_sys_in_window(gs, g + i, 1)) return EFAULT;
		const void *p = guest_sys_ptr(gs, g + i, 1);
		if (gs->use_gmem && gmem_pin((uint64_t)p, 1, GMEM_PROT_READ) != 0) return EFAULT;
		out[i] = *(const char *)p;
		if (gs->use_gmem) gmem_unpin((uint64_t)p, 1);
		if (!out[i]) return 0;
	}
	return ENAMETOOLONG;
}

int guest_sys_open(struct guest_sys *gs, const char *path, int flags, int mode, uint64_t *ret)
{
	if (guest_sys_opens_dev_fd(path, AT_FDCWD, 0)) return EACCES;
	int fd = open(path, flags, (mode_t)mode);
	if (fd < 0) return errno;
	return guest_sys_own_fd(gs, fd, ret);
}

/* A second descriptor of the file behind fd, above the guest's table where the descriptor limit allows it; -1 with none
 * free. Closing it drops the process's record locks on that file: see the condition in fcntl_check_locked. */
static int private_copy(int fd)
{
	const int table = (int)sizeof ((struct guest_sys *)0)->fds;
	int copy = fcntl(fd, F_DUPFD_CLOEXEC, table);
	struct rlimit r;
	if (copy >= 0 || getrlimit(RLIMIT_NOFILE, &r) != 0) return copy;
	/* the limit is no higher than the table: the highest free number, so that the lowest stays the next one handed out */
	errno = 0;
	for (int n = r.rlim_cur < (rlim_t)table ? (int)r.rlim_cur - 1 : table - 1; copy < 0 && n >= 3 && errno != EBADF; n--) copy = fcntl(fd, F_DUPFD_CLOEXEC, n);
	return copy;
}

int guest_sys_openat(struct guest_sys *gs, uint64_t dirfd_arg, const char *path, int flags, int mode, uint64_t *ret)
{
	int dirfd = AT_FDCWD, copy = -1;
	if (path[0] != '/' && (int32_t)dirfd_arg != AT_FDCWD) {
		/* A copy, so that the directory tested for /dev/fd is the one opened from. No mark: an open can wait for long (a
		 * FIFO), and a close of the directory must not wait with it. */
		fd_lock();
		/* While the kernel replaces a number in a dup2, a copy of it fails with EBADF: the mark says to wait. */
		while ((dirfd = host_fd(gs, (uint32_t)dirfd_arg, 0)) >= 0 && (copy = private_copy(dirfd)) < 0 && g_fd_busy[dirfd])
			fd_wait_free((uint64_t)dirfd);
		fd_unlock();
		if (dirfd < 0) return EBADF;
		if (copy < 0) return EMFILE;
		dirfd = copy;
	}
	int err = 0;
	if (guest_sys_opens_dev_fd(path, dirfd, 0)) err = EACCES;
	int fd = err ? -1 : openat(dirfd, path, flags, (mode_t)mode);
	if (!err && fd < 0) err = errno;
	if (copy >= 0) close(copy); /* of the directory */
	return err ? err : guest_sys_own_fd(gs, fd, ret);
}

int guest_sys_close(struct guest_sys *gs, uint64_t fd_arg)
{
	fd_lock();
	fd_wait_free(fd_arg);
	int fd = host_fd(gs, fd_arg, 0);
	if (fd < 0) {
		fd_unlock();
		return EBADF;
	}
	/* gone from the table first: nothing may use a number that is being closed */
	gs->fds[fd] = false;
	gs->stdio_dup[fd] = 0;
	g_fd_busy[fd] = true;
	fd_unlock();
	const int r = close(fd) != 0 ? errno : 0;
	fd_lock();
	fd_done((uint64_t)fd);
	fd_unlock();
	return r;
}

static int dup_locked(struct guest_sys *gs, uint64_t fd_arg, uint64_t *ret)
{
	uint64_t a = (uint32_t)fd_arg;
	int fd = host_fd(gs, a, 7);
	if (fd < 0) return EBADF;
	uint8_t alias = stdio_of(gs, a);
	fd = dup(fd);
	if (fd < 0) return errno;
	int err = own_fd(gs, fd, ret);
	if (!err) gs->stdio_dup[fd] = alias;
	return err;
}

int guest_sys_dup(struct guest_sys *gs, uint64_t fd_arg, uint64_t *ret)
{
	fd_lock();
	const int r = dup_locked(gs, fd_arg, ret);
	fd_unlock();
	return r;
}

int guest_sys_dup2(struct guest_sys *gs, uint64_t old_arg, uint64_t new_arg, uint64_t *ret)
{
	uint64_t from = (uint32_t)old_arg, to = (uint32_t)new_arg;
	int err = 0;
	fd_lock();
again:
	fd_wait_free(to);
	int fd = host_fd(gs, from, 7);
	if (fd < 0 || to < 3 || to >= sizeof gs->fds || (!gs->fds[to] && fcntl((int)to, F_GETFD) != -1)) {
		fd_unlock();
		return EBADF;
	}
	uint8_t alias = stdio_of(gs, from);
	if (from != to && fcntl((int)to, F_GETFD) == -1) { /* nothing to close, so nothing to wait for */
		if (dup2(fd, (int)to) < 0) err = errno;
	} else if (from != to) {
		/* A private copy of the source, so that only the target is held while dup2 waits: a close of the source, or a
		 * dup2 the other way round, goes on. It keeps that file open as long. */
		const int copy = private_copy(fd);
		/* With no number free for a copy the source is marked too, both marks in one step, and a close of it waits.
		 * stdio cannot be closed or replaced by the guest. */
		const bool mark_from = copy < 0 && from >= 3;
		if (mark_from && g_fd_busy[from]) {
			fd_wait_free(from);
			goto again;
		}
		const uint8_t was = gs->stdio_dup[to];
		/* the stricter of the two while it may be either; 4: one of them reads and the other writes, so neither is allowed */
		gs->stdio_dup[to] = !was ? alias : !alias || (was == 1) == (alias == 1) ? was : 4;
		g_fd_busy[to] = true;
		if (mark_from) g_fd_busy[from] = true;
		fd_unlock();
		if (dup2(copy < 0 ? fd : copy, (int)to) < 0) err = errno;
		if (copy >= 0) close(copy);
		fd_lock();
		gs->stdio_dup[to] = was;
		fd_done(to);
		if (mark_from) fd_done(from);
	}
	if (err) {
		fd_unlock();
		return err;
	}
	gs->fds[to] = true;
	gs->stdio_dup[to] = alias;
	*ret = to;
	fd_unlock();
	return 0;
}

static int pipe_locked(struct guest_sys *gs, uint64_t *r0, uint64_t *r1)
{
	int p[2], err;
	if (pipe(p) != 0) return errno;
	if ((err = own_fd(gs, p[0], r0))) { close(p[1]); return err; }
	if ((err = own_fd(gs, p[1], r1))) { gs->fds[p[0]] = false; close(p[0]); return err; }
	return 0;
}

int guest_sys_pipe(struct guest_sys *gs, uint64_t *r0, uint64_t *r1)
{
	fd_lock();
	const int r = pipe_locked(gs, r0, r1);
	fd_unlock();
	return r;
}

int guest_sys_kqueue(struct guest_sys *gs, uint64_t *ret)
{
	int fd = kqueue();
	if (fd < 0) return errno;
	return guest_sys_own_fd(gs, fd, ret);
}

int guest_sys_kill(const struct guest_sys *gs, int32_t pid, int32_t sig, uint64_t posix, const char *pc_name, uint64_t pc)
{
	if (posix != 1) {
		gs->die_fn("unsupported guest kill without POSIX semantics at %s 0x%llx", pc_name, (unsigned long long)pc);
		abort();
	}
	if (sig < 0 || sig >= 32) return EINVAL;
	if (sig != 0 && pid != getpid()) return EPERM;
	return kill(pid, sig) != 0 ? errno : 0;
}

static int fcntl_check_locked(struct guest_sys *gs, uint64_t fd_arg, int cmd, uint64_t arg, const char *pc_name, uint64_t pc, int *out_fd, uint64_t *out_ret)
{
	/* Before F_SETLK or another record lock is allowed here: closing any descriptor of a file drops the process's locks on
	 * it, so the copies private_copy makes must be replaced first. guest_sys_dup2 closes one of its source, and
	 * guest_sys_openat one of its dirfd (a directory takes a read lock too). */
	if (cmd != F_DUPFD && cmd != F_DUPFD_CLOEXEC && cmd != F_GETFD && cmd != F_SETFD && cmd != F_GETFL && cmd != F_SETFL && cmd != F_GETPATH) {
		gs->die_fn("unsupported guest fcntl command %d at %s 0x%llx", cmd, pc_name, (unsigned long long)pc);
		abort();
	}
	uint64_t a = (uint32_t)fd_arg;
	int fd = host_fd(gs, a, cmd == F_SETFD || cmd == F_SETFL ? 0 : 7);
	if (fd < 0 || (cmd == F_SETFL && shares_stdio(gs, a))) return EBADF;
	*out_fd = fd;
	if (cmd == F_GETPATH) return 0;
	int r = fcntl(fd, cmd, (int)arg);
	if (r < 0) return errno;
	if (cmd == F_DUPFD || cmd == F_DUPFD_CLOEXEC) {
		uint8_t alias = stdio_of(gs, a);
		int err = own_fd(gs, r, out_ret);
		if (!err) gs->stdio_dup[r] = alias;
		return err;
	}
	*out_ret = (uint64_t)r;
	return 0;
}

int guest_sys_fcntl_check(struct guest_sys *gs, uint64_t fd_arg, int cmd, uint64_t arg, const char *pc_name, uint64_t pc, int *out_fd, uint64_t *out_ret)
{
	fd_lock();
	const int r = fcntl_check_locked(gs, fd_arg, cmd, arg, pc_name, pc, out_fd, out_ret);
	fd_unlock();
	return r;
}

/* FIONBIO changes the open file, which stdio shares with whoever started the guest */
static bool stdio_refused(uint32_t cmd, bool alias)
{
	return cmd == GS_FIONBIO && alias;
}

/* The stdio numbers an ioctl may name, for the check and for a call that looks the number up again. FIOCLEX and FIONCLEX
 * change what F_SETFD changes, which stdio refuses. */
static unsigned ioctl_stdio(uint32_t cmd) { return cmd == GS_FIOCLEX || cmd == GS_FIONCLEX ? 0 : 7; }

int guest_sys_ioctl_check(const struct guest_sys *gs, uint64_t fd_arg, uint32_t cmd, const char *pc_name, uint64_t pc, int *out_fd)
{
	uint64_t a = (uint32_t)fd_arg;
	int fd = guest_sys_host_fd(gs, a, ioctl_stdio(cmd));
	if (fd < 0 || stdio_refused(cmd, guest_sys_shares_stdio(gs, a))) return EBADF;
	if (cmd != GS_FIONREAD && cmd != GS_FIONBIO && cmd != GS_FIOCLEX && cmd != GS_FIONCLEX &&
	    cmd != GS_TIOCGWINSZ && cmd != GS_TIOCGETA_32 && cmd != GS_TIOCGETA_64) {
		gs->die_fn("unsupported guest ioctl 0x%x at %s 0x%llx", cmd, pc_name, (unsigned long long)pc);
		abort();
	}
	*out_fd = fd;
	return 0;
}

int guest_sys_fionbio(const struct guest_sys *gs, uint64_t fd_arg, int on)
{
	bool alias = false;
	const int fd = fd_hold(gs, (uint32_t)fd_arg, &alias);
	if (fd < 0) return EBADF;
	const int err = stdio_refused(GS_FIONBIO, alias) ? EBADF : ioctl(fd, GS_FIONBIO, &on) != 0 ? errno : 0;
	fd_release(fd);
	return err;
}

int guest_sys_fiodtype(const struct guest_sys *gs, uint64_t fd_arg, int *out_type)
{
	const uint32_t a = (uint32_t)fd_arg;
	if (a < 3) return ioctl((int)a, FIODTYPE, out_type) != 0 ? errno : 0; /* stdio is never closed or replaced */
	bool alias = false;
	const int fd = fd_hold(gs, a, &alias);
	if (fd < 0) return EBADF;
	const int err = ioctl(fd, FIODTYPE, out_type) != 0 ? errno : 0;
	fd_release(fd);
	return err;
}

int guest_sys_fioclex(const struct guest_sys *gs, uint64_t fd_arg, uint32_t cmd)
{
	/* it cannot block, so the fd lock is kept over the call: no mark, and a number in a close is no longer listed */
	fd_lock();
	const int fd = host_fd(gs, (uint32_t)fd_arg, ioctl_stdio(cmd));
	const int err = fd < 0 ? EBADF : ioctl(fd, cmd, NULL) != 0 ? errno : 0;
	fd_unlock();
	return err;
}

int guest_sys_ftruncate(const struct guest_sys *gs, uint64_t fd_arg, off_t len)
{
	bool alias = false;
	const int fd = fd_hold(gs, (uint32_t)fd_arg, &alias);
	if (fd < 0) return EBADF;
	const int err = alias ? EBADF : ftruncate(fd, len) != 0 ? errno : 0;
	fd_release(fd);
	return err;
}

int guest_sys_futimes(const struct guest_sys *gs, uint64_t fd_arg, const struct timeval *tv)
{
	bool alias = false;
	const int fd = fd_hold(gs, (uint32_t)fd_arg, &alias);
	if (fd < 0) return EBADF;
	const int err = alias ? EBADF : futimes(fd, tv) != 0 ? errno : 0;
	fd_release(fd);
	return err;
}

ssize_t guest_sys_getdirentries(const struct guest_sys *gs, uint64_t fd_arg, void *buf, size_t len, int64_t *pos)
{
	bool alias = false;
	const int fd = fd_hold(gs, (uint32_t)fd_arg, &alias);
	off_t base = 0;
	ssize_t n = -1;
	int err = EBADF;
	if (fd >= 0 && !alias) {
		n = __getdirentries64(fd, buf, len, &base);
		err = errno;
		if (n >= 0) *pos = base;
	}
	fd_release(fd);
	if (n < 0) errno = err;
	return n;
}

void guest_sys_invalidate(const struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	if (gs->invalidate && len) gs->invalidate(addr, len);
}

static bool gmem_range_free(const struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	return gmem_span_state((uint64_t)gs->win + addr, len) == 0;
}

static bool gmem_range_mapped(const struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	return gmem_span_state((uint64_t)gs->win + addr, len) == 1;
}

/* The part of guest_sys_mmap after the descriptor is chosen: hfd is the number it holds, or -1 for anonymous memory. */
static int map_fd(struct guest_sys *gs, uint64_t addr, uint64_t rlen, uint64_t unit, bool shared, uint64_t prot, uint64_t flags, int hfd, bool alias, int64_t off, uint64_t *ret)
{
	if (!(flags & GS_MAP_ANON) && (off < 0 || (off & (int64_t)(unit - 1)))) return EINVAL;
	if (hfd >= 0) {
		struct stat st;
		int fl = fcntl(hfd, F_GETFL);
		if (fl < 0 || fstat(hfd, &st) != 0) return EBADF;
		if (!S_ISREG(st.st_mode)) return ENODEV;
		/* a dup of stdin or stdout can be a file the guest may use in one direction only: a shared map reads and, after
		 * mprotect, writes it whatever prot says */
		if (shared && alias) return EACCES;
		if ((fl & O_ACCMODE) == O_WRONLY || (shared && (prot & 2) && (fl & O_ACCMODE) != O_RDWR)) return EACCES;
	}
	uint64_t at = 0;
	unsigned gprot = (unsigned)(prot & 3) | (prot & 4 ? GMEM_PROT_READ : 0);
	unsigned gflags = (shared ? GMEM_MAP_SHARED : GMEM_MAP_PRIVATE) | (flags & GS_MAP_ANON ? GMEM_MAP_ANON : 0);
	long r;
	if (flags & GS_MAP_FIXED) {
		if (addr & (unit - 1)) return EINVAL;
		if (!guest_sys_in_window(gs, addr, rlen) || guest_sys_hits_slot(gs, addr, rlen)) return ENOMEM;
		at = addr;
		if (!gs->allow_shared_fixed) {
			/* allow_owned_fixed: replace only pages wholly owned by WIN_OWNER_GUEST and mapped in gmem.
			 * A failed map leaves ownership as WIN_OWNER_GUEST, never free. */
			win_lock();
			if (!win_owned(at, rlen, WIN_OWNER_GUEST) || !gmem_range_mapped(gs, at, rlen)) {
				win_unlock();
				return ENOMEM;
			}
			long ur = gmem_unmap((uint64_t)gs->win + at, rlen);
			r = ur == 0 ? gmem_map((uint64_t)gs->win + at, rlen, gprot, gflags, -1, 0) : ur;
			win_unlock();
			guest_sys_invalidate(gs, at, rlen);
		} else {
			/* One hold of win_lock over reserve, unmap, map and rollback: a munmap or another fixed map of the range between
			 * the steps would otherwise free or remap what this call is still building. */
			win_lock();
			int wr = win_reserve(at, rlen, WIN_OWNER_GUEST);
			long ur = wr ? 0 : gmem_unmap((uint64_t)gs->win + at, rlen); /* it can fail after it unmapped, so the hook runs either way */
			r = wr ? 0 : gmem_map((uint64_t)gs->win + at, rlen, gprot, gflags, hfd, (long)off);
			/* Free only a range known to be unmapped: after a refused or failed unmap it may still be mapped, and a
			 * leaked range is safe where a reused one is not. */
			if (!wr && r < 0 && ur == 0) win_free(at, rlen, WIN_OWNER_ANY);
			win_unlock();
			if (wr) return ENOMEM;
			guest_sys_invalidate(gs, at, rlen); /* also when the new map failed: the old pages may be gone */
		}
	} else {
		win_lock();
		int ar = 0;
		for (int tries = 0; ; tries++) {
			ar = addr && tries < 64
				? win_alloc_hint(addr, rlen, unit, WIN_OWNER_GUEST, &at)
				: win_alloc(rlen, unit, WIN_OWNER_GUEST, &at);
			if (ar != 0) break;
			if (gmem_range_free(gs, at, rlen) && !guest_sys_hits_slot(gs, at, rlen)) break;
			fprintf(stderr, "guest_sys: winalloc/gmem disagreement at 0x%llx+0x%llx\n",
				(unsigned long long)at, (unsigned long long)rlen);
#ifdef GUEST_SYS_ABORT_ON_DISAGREE
			win_unlock();
			_exit(70);
#endif
			for (uint64_t p = at; p < at + rlen; p += GMEM_PAGE) {
				if (gmem_query((uint64_t)gs->win + p) != GMEM_ENOMEM || guest_sys_hits_slot(gs, p, GMEM_PAGE)) {
					if (win_reserve(p, GMEM_PAGE, WIN_OWNER_HOST) != 0) { ar = WIN_ENOMEM; break; }
				} else {
					win_free(p, GMEM_PAGE, WIN_OWNER_GUEST);
				}
			}
			if (ar != 0 || tries >= 64) { ar = WIN_ENOMEM; break; }
		}
		if (ar != 0) {
			win_unlock();
			return ENOMEM;
		}
		r = gmem_map((uint64_t)gs->win + at, rlen, gprot, gflags, hfd, (long)off);
		if (r < 0) win_free(at, rlen, WIN_OWNER_ANY);
		win_unlock();
		if (r >= 0) guest_sys_invalidate(gs, at, rlen); /* the decoder may have cached this range as not executable */
	}
	if (r < 0) return r == GMEM_EWXUNION ? EACCES : (int)(-r);
	*ret = at;
	return 0;
}

int guest_sys_mmap(struct guest_sys *gs, uint64_t addr, uint64_t len, uint64_t prot, uint64_t flags, int32_t fd, int64_t off, uint64_t *ret)
{
	const uint64_t kinds = GS_MAP_SHARED | GS_MAP_PRIVATE;
	if (!gs->use_gmem || len == 0 || (prot & ~7ull) || (flags & ~(kinds | GS_MAP_FIXED | GS_MAP_ANON | GS_MAP_UNIX03)) || __builtin_popcountll(flags & kinds) != 1)
		return EINVAL;
	if (!gs->allow_shared_fixed) {
		if (flags & GS_MAP_SHARED) return EINVAL;
		if ((flags & GS_MAP_FIXED) && (!gs->allow_owned_fixed || !(flags & GS_MAP_PRIVATE) || !(flags & GS_MAP_ANON)))
			return EINVAL;
	}
	if (len > gs->win_size) return ENOMEM;
	bool shared = (flags & GS_MAP_SHARED) != 0;
	uint64_t unit = shared ? GMEM_HOST_PAGE : GMEM_PAGE;
	uint64_t rlen = (len + unit - 1) & ~(unit - 1);
	if (rlen < len) return ENOMEM;
	if ((prot & 2) && (prot & 4)) return EACCES;
	/* held, so that the file checked is the file mapped */
	int hfd = -1;
	bool alias = false;
	if (!(flags & GS_MAP_ANON) && (hfd = fd_hold(gs, (uint64_t)(uint32_t)fd, &alias)) < 0) return EBADF;
	const int err = map_fd(gs, addr, rlen, unit, shared, prot, flags, hfd, alias, off, ret);
	fd_release(hfd);
	return err;
}

int guest_sys_win_init(struct guest_sys *gs, uint64_t lo, uint64_t hi)
{
	(void)gs;
	win_lock();
	int r = win_init(lo, hi);
	win_unlock();
	return r == 0 ? 0 : EINVAL;
}

int guest_sys_win_init_window(struct guest_sys *gs, uint64_t arena_lo, uint64_t arena_hi)
{
	win_lock();
	int r = win_init_window(gs->win_size, arena_lo, arena_hi);
	win_unlock();
	return r == 0 ? 0 : EINVAL;
}

int guest_sys_win_allow(struct guest_sys *gs, uint64_t lo, uint64_t hi)
{
	if (lo >= hi || hi > gs->win_size || ((lo | hi) & (GMEM_PAGE - 1))) return EINVAL;
	win_lock();
	int r = win_free(lo, hi - lo, WIN_OWNER_HOST);
	win_unlock();
	return r == 0 ? 0 : r == WIN_ETABLE || r == WIN_ENOMEM ? ENOMEM : EINVAL;
}

int guest_sys_win_reserve_host(struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	(void)gs;
	win_lock();
	int r = win_reserve(addr, len, WIN_OWNER_HOST);
	win_unlock();
	return r == 0 ? 0 : r == WIN_ETABLE || r == WIN_ENOMEM ? ENOMEM : EINVAL;
}

int guest_sys_win_reserve(struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	return guest_sys_win_reserve_host(gs, addr, len);
}

/* A range stays owned until gmem_unmap succeeded and the hook ran, and any gmem_unmap error leaves it owned: after
 * GMEM_EIO the pages may not be what the table says, and a leaked range is safe where a reused one is not. The unmap
 * and the retag to GS_OWNER_DYING are one hold of win_lock, so no other thread can map the range in between; a fixed
 * map that takes it while the hook runs (the hook is outside the lock) makes it its own, and the final win_free then
 * only releases what is still dying. A full table cannot take the retag: the range then stays owned by its old owner
 * and munmap still returns 0. Overlapping munmaps share the one tag, so the first to finish may free the other's part
 * before that one's hook ran: harmless while every map calls the hook too. */
int guest_sys_munmap(struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	if ((addr & (GMEM_PAGE - 1)) || len == 0 || len > gs->win_size) return EINVAL;
	uint64_t rlen = (len + GMEM_PAGE - 1) & ~(uint64_t)(GMEM_PAGE - 1);
	if (!guest_sys_in_window(gs, addr, rlen) || guest_sys_hits_slot(gs, addr, rlen)) return EINVAL;
	win_lock();
	bool has_unmapped_host = false;
	uint64_t scan = addr, end = addr + rlen, rlo, rhi;
	uint32_t rowner;
	while (win_next_range(scan, end, &rlo, &rhi, &rowner)) {
		if (rowner == WIN_OWNER_HOST && gmem_span_state((uint64_t)gs->win + rlo, rhi - rlo) != 1) {
			has_unmapped_host = true;
			break;
		}
		scan = rhi;
	}
	if (!has_unmapped_host) {
		long r = gmem_unmap((uint64_t)gs->win + addr, rlen);
		bool dying = r == 0 && win_reserve(addr, rlen, GS_OWNER_DYING) == 0; /* a guest munmap beats a bridge tag */
		win_unlock();
		guest_sys_invalidate(gs, addr, rlen); /* whatever r is: gmem can fail after it unmapped */
		if (r < 0) return (int)-r;
		if (dying) {
			win_lock();
			win_free(addr, rlen, GS_OWNER_DYING);
			win_unlock();
		}
		return 0;
	}
	/* Range touches unmapped WIN_OWNER_HOST pages: walk overlapping intervals so unmapped host guards/untracked
	 * space are skipped in O(ranges) and stay WIN_OWNER_HOST. */
	long err = 0;
	bool any_dying = false;
	scan = addr;
	while (scan < end) {
		uint64_t next_lo = end, next_hi = end;
		bool have = win_next_range(scan, end, &next_lo, &next_hi, &rowner) != 0;
		if (have && next_lo > scan) {
			if (gmem_span_state((uint64_t)gs->win + scan, next_lo - scan) != 0) {
				long r = gmem_unmap((uint64_t)gs->win + scan, next_lo - scan);
				if (r < 0 && !err) err = r;
			}
			scan = next_lo;
		}
		if (!have) {
			if (gmem_span_state((uint64_t)gs->win + scan, end - scan) != 0) {
				long r = gmem_unmap((uint64_t)gs->win + scan, end - scan);
				if (r < 0 && !err) err = r;
			}
			break;
		}
		if (rowner == WIN_OWNER_HOST) {
			long st = gmem_span_state((uint64_t)gs->win + next_lo, next_hi - next_lo);
			if (st == 1) {
				long r = gmem_unmap((uint64_t)gs->win + next_lo, next_hi - next_lo);
				if (r == 0 && win_reserve(next_lo, next_hi - next_lo, GS_OWNER_DYING) == 0) any_dying = true;
				else if (r < 0 && !err) err = r;
			} else if (st == 2) {
				for (uint64_t p = next_lo; p < next_hi; ) {
					if (gmem_query((uint64_t)gs->win + p) == GMEM_ENOMEM) { p += GMEM_PAGE; continue; }
					uint64_t s = p;
					while (p < next_hi && gmem_query((uint64_t)gs->win + p) != GMEM_ENOMEM) p += GMEM_PAGE;
					long r = gmem_unmap((uint64_t)gs->win + s, p - s);
					if (r == 0 && win_reserve(s, p - s, GS_OWNER_DYING) == 0) any_dying = true;
					else if (r < 0 && !err) err = r;
				}
			}
		} else {
			long r = gmem_unmap((uint64_t)gs->win + next_lo, next_hi - next_lo);
			if (r == 0 && win_reserve(next_lo, next_hi - next_lo, GS_OWNER_DYING) == 0) any_dying = true;
			else if (r < 0 && !err) err = r;
		}
		scan = next_hi;
	}
	win_unlock();
	guest_sys_invalidate(gs, addr, rlen);
	if (any_dying) {
		win_lock();
		win_free(addr, rlen, GS_OWNER_DYING);
		win_unlock();
	}
	return err < 0 ? (int)-err : 0;
}

int guest_sys_mprotect(struct guest_sys *gs, uint64_t addr, uint64_t len, uint64_t prot)
{
	if (!gs->use_gmem) /* a flat image: the host's pages are the guest's */
		return mprotect(guest_sys_ptr(gs, addr, len), len, (int)prot) != 0 ? errno : 0;
	if ((prot & ~7ull) || ((prot & 2) && (prot & 4))) return EINVAL;
	const uint64_t plen = (len + GMEM_PAGE - 1) & ~(uint64_t)(GMEM_PAGE - 1); /* Darwin rounds up */
	if ((addr & (GMEM_PAGE - 1)) || plen < len) return EINVAL;
	if (!plen) return 0;
	if (!guest_sys_in_window(gs, addr, plen) || guest_sys_hits_slot(gs, addr, plen)) return ENOMEM;
	win_lock(); /* so that the hole inside another thread's MAP_FIXED is never seen */
	long r = gmem_protect((uint64_t)gs->win + addr, plen, (unsigned)(prot & 3) | (prot & 4 ? GMEM_PROT_READ : 0));
	win_unlock();
	if (r >= 0 || r == GMEM_EIO) guest_sys_invalidate(gs, addr, plen); /* any change, also a half-done one: FEX runs non-executable pages too */
	return r < 0 ? (int)-r : 0;
}

int guest_sys_vm_alloc(struct guest_sys *gs, bool anywhere, uint64_t req, uint64_t len, uint64_t align, uint64_t *at)
{
	uint64_t rlen = (len + GMEM_PAGE - 1) & ~(uint64_t)(GMEM_PAGE - 1);
	const unsigned prot = GMEM_PROT_READ | GMEM_PROT_WRITE, fl = GMEM_MAP_PRIVATE | GMEM_MAP_ANON;
	long r;
	if (anywhere) {
		if (!align) align = GMEM_PAGE;
		if ((align & (align - 1)) || align < GMEM_PAGE) return EINVAL;
	}
	if (len == 0 || rlen < len) return ENOMEM;
	if (anywhere) {
		win_lock();
		if (win_alloc(rlen, align, WIN_OWNER_GUEST, &req) != 0) {
			win_unlock();
			return ENOMEM;
		}
		r = gmem_map((uint64_t)gs->win + req, rlen, prot, fl, -1, 0);
		if (r < 0) win_free(req, rlen, WIN_OWNER_ANY);
		win_unlock();
	} else {
		if ((req & (GMEM_PAGE - 1)) || !guest_sys_in_window(gs, req, rlen) || guest_sys_hits_slot(gs, req, rlen)) return EINVAL;
		win_lock(); /* map and reserve are one step: a thread allocating in between would be handed the new mapping's range */
		/* a reservation adds at most two ranges: checked before the map, because a map that cannot be recorded would
		 * have to be undone, and an undo that fails leaves pages mapped but unowned */
		if (win_nranges() + 2 > win_capacity()) {
			win_unlock();
			return ENOMEM;
		}
		r = gmem_map((uint64_t)gs->win + req, rlen, prot, fl, -1, 0);
		if (r >= 0 && win_reserve(req, rlen, WIN_OWNER_GUEST) != 0) r = GMEM_ENOMEM; /* cannot happen after the check */
		win_unlock();
	}
	if (r < 0) return r == GMEM_EEXIST ? EEXIST : r == GMEM_ENOMEM ? ENOMEM : EIO;
	guest_sys_invalidate(gs, req, rlen); /* the decoder may have cached this range as not executable */
	*at = req;
	return 0;
}

int guest_sys_vm_free(struct guest_sys *gs, uint64_t addr, uint64_t len)
{
	return guest_sys_munmap(gs, addr, len);
}

/* F_GETPATH's spelling of an existing path: 0 or an errno. */
static int canonical(const char *path, char out[VCHROOT_MAX])
{
	char real[PATH_MAX];
	if (!realpath(path, real)) return errno;
	const int fd = open(real, O_RDONLY | O_NONBLOCK);
	if (fd < 0) return errno;
	const int err = fcntl(fd, F_GETPATH, out) != 0 ? errno : 0;
	close(fd);
	return err;
}

static char g_typed[VCHROOT_MAX]; /* the root as the starter wrote it, which may differ from F_GETPATH's spelling */

int guest_sys_set_root(const char *dir)
{
	char canon[VCHROOT_MAX];
	struct stat st;
	const int err = canonical(dir, canon);
	if (err) return err;
	if (stat(canon, &st) != 0) return errno;
	if (!S_ISDIR(st.st_mode)) return ENOTDIR;
	if (set_root(canon) != 0) return EINVAL;
	size_t n = strlen(dir);
	while (n > 1 && dir[n - 1] == '/') n--;
	if (dir[0] == '/' && n > 1 && n < sizeof g_typed) memcpy(g_typed, dir, n), g_typed[n] = '\0';
	return 0;
}

/* Cuts every `root` out of s; "/" stays where nothing follows. ROOT2 and ROOT.old are other names, so they are left. */
static void cut_root(char *s, const char *root)
{
	const size_t n = strlen(root);
	if (n < 2) return;
	for (char *p = s; (p = strstr(p, root));) {
		char *end = p + n;
		if (*end && !strchr("/:;,\"'", *end)) { p = end; continue; }
		if (*end != '/') *p++ = '/';
		memmove(p, end, strlen(end) + 1);
	}
}

void guest_sys_hide_root(const struct guest_sys *gs, char *s)
{
	if (!gs->vchroot) return;
	cut_root(s, g_root);
	/* /tmp and /var are links to /private. A root that is /private/tmp itself has the short form /tmp, which is a guest path too: it stays */
	const char *const other[] = { g_typed, v_starts(g_root, "/private/") ? g_root + 8 : "" };
	for (int i = 0; i < 2; i++)
		if (other[i][0] && strchr(other[i] + 1, '/')) cut_root(s, other[i]);
}

int guest_sys_image(const char *path, char *out, size_t cap)
{
	char canon[VCHROOT_MAX], guest[VCHROOT_MAX];
	const int err = canonical(path, canon);
	if (err) return err;
	if (v_unexpand(canon, guest, sizeof guest) != 0) return EACCES;
	return (size_t)snprintf(out, cap, "%s", canon) >= cap ? ENAMETOOLONG : 0;
}

int guest_sys_root_lookup(const char *guest, char *out, size_t cap)
{
	struct stat st;
	if (!g_active || guest[0] != '/') return ENOENT;
	const int err = resolve_path(guest, 1, 0, AT_FDCWD, out, cap);
	if (err) return err;
	if (stat(out, &st) != 0) return errno;
	return S_ISREG(st.st_mode) ? 0 : ENOENT;
}

const char *guest_sys_show(const struct guest_sys *gs, const char *host, char *buf, size_t cap)
{
	return gs->vchroot && v_unexpand(host, buf, cap) == 0 ? buf : host;
}

int guest_sys_enter_root(void)
{
	char here[VCHROOT_MAX], guest[VCHROOT_MAX];
	if (canonical(".", here) == 0 && v_unexpand(here, guest, sizeof guest) == 0) return 0;
	return chdir(g_root) != 0 ? errno : 0;
}

/* The guest's path `raw` as the host path to use. Without vchroot it is `raw` itself. */
static int map_path(const struct guest_sys *gs, const char *raw, int dirfd, unsigned how, char *out, size_t cap)
{
	if (!gs->vchroot || !raw[0]) return (size_t)snprintf(out, cap, "%s", raw) >= cap ? ENAMETOOLONG : 0;
	/* refused both as the guest names it and as it comes out */
	if (guest_sys_opens_dev_fd(raw, dirfd, 0)) return EACCES;
	const int err = resolve_path(raw, (how & GS_PATH_FOLLOW) != 0, (how & GS_PATH_DEV) != 0, dirfd, out, cap);
	if (err) return err;
	if (guest_sys_opens_dev_fd(out, AT_FDCWD, 0)) return EACCES;
	return (how & GS_PATH_NOTROOT) && strcmp(out, g_root) == 0 ? EBUSY : 0;
}

int guest_sys_vpath(const struct guest_sys *gs, uint64_t g, unsigned how, char *out, size_t cap)
{
	char raw[VCHROOT_MAX];
	const int err = guest_sys_path(gs, g, raw, sizeof raw);
	return err ? err : map_path(gs, raw, AT_FDCWD, how, out, cap);
}

int guest_sys_vopen(struct guest_sys *gs, uint64_t dirfd_arg, uint64_t g, int flags, int mode, uint64_t *ret)
{
	char raw[VCHROOT_MAX], path[VCHROOT_MAX];
	int err, dirfd = AT_FDCWD;
	if ((err = guest_sys_path(gs, g, raw, sizeof raw))) return err;
	/* without vchroot guest_sys_openat() looks at the folder handle itself */
	const int32_t at = (int32_t)dirfd_arg;
	if (gs->vchroot && raw[0] != '/' && at != AT_FDCWD && (dirfd = guest_sys_host_fd(gs, (uint32_t)at, 0)) < 0) return EBADF;
	const bool follow = !(flags & (O_NOFOLLOW | O_SYMLINK)) && (flags & (O_CREAT | O_EXCL)) != (O_CREAT | O_EXCL);
	if ((err = map_path(gs, raw, dirfd, (follow ? GS_PATH_FOLLOW : 0) | GS_PATH_DEV, path, sizeof path))) return err;
	/* the mapped path has no links left: refuse one that appears after the look at it. With O_SYMLINK a last link still opens as itself */
	if (gs->vchroot) flags = (flags & ~O_NOFOLLOW) | O_NOFOLLOW_ANY;
	return guest_sys_openat(gs, dirfd_arg, path, flags, mode, ret);
}

int guest_sys_vstatat(const struct guest_sys *gs, uint64_t dirfd_arg, uint64_t g, int flag, struct stat *st)
{
	char raw[VCHROOT_MAX], path[VCHROOT_MAX];
	int err, dirfd = AT_FDCWD, copy = -1;
	/* Narrow allowlist: reject AT_REALDEV/AT_FDONLY/etc. fail-closed until a caller needs them. */
	if (flag & ~AT_SYMLINK_NOFOLLOW) return EINVAL;
	if ((err = guest_sys_path(gs, g, raw, sizeof raw))) return err;
	if (raw[0] != '/' && (int32_t)dirfd_arg != AT_FDCWD) {
		fd_lock();
		while ((dirfd = host_fd(gs, (uint32_t)dirfd_arg, 0)) >= 0 && (copy = private_copy(dirfd)) < 0 && g_fd_busy[dirfd])
			fd_wait_free((uint64_t)dirfd);
		fd_unlock();
		if (dirfd < 0) return EBADF;
		if (copy < 0) return EMFILE;
		dirfd = copy;
	}
	const bool follow = (flag & AT_SYMLINK_NOFOLLOW) == 0;
	if ((err = map_path(gs, raw, dirfd, (follow ? GS_PATH_FOLLOW : 0) | GS_PATH_DEV, path, sizeof path))) {
		if (copy >= 0) close(copy);
		return err;
	}
	if (!gs->vchroot && guest_sys_opens_dev_fd(path, dirfd, 0)) {
		if (copy >= 0) close(copy);
		return EACCES;
	}
	/* After map_path() under vchroot, symlinks are resolved inside g_root; refuse any racing symlink (incl. intermediate or trailing-slash). */
	const int use_fd = (gs->vchroot && path[0] == '/') ? AT_FDCWD : dirfd;
	const int use_flag = (gs->vchroot && path[0] == '/') ? AT_SYMLINK_NOFOLLOW_ANY : flag;
	err = fstatat(use_fd, path, st, use_flag) != 0 ? errno : 0;
	if (copy >= 0) close(copy);
	return err;
}

int guest_sys_vgetpath(const struct guest_sys *gs, int fd, char out[1024])
{
	char host[VCHROOT_MAX];
	if (fcntl(fd, F_GETPATH, host) != 0) return errno;
	if (!gs->vchroot || is_safe_dev(host)) {
		memcpy(out, host, strlen(host) + 1);
		return 0;
	}
	return v_unexpand(host, out, VCHROOT_MAX) != 0 ? EACCES : 0;
}
