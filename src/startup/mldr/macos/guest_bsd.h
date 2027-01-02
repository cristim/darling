/* SPDX-License-Identifier: GPL-3.0-only */
/* BSD calls an x86_64 guest's dynamic linker and libSystem make at start, beyond the engines' own list. Header only.
 * Numbers, argument order and errnos: XNU bsd/kern/syscalls.master and the sysctl, proc_info and csops headers (facts
 * only). What each call answers is listed in plans/engines-bsd-needs.md. Queries about a process are answered for the
 * guest's own process only, with the guest's paths. Every guest address goes through guest_sys_ok and a gmem pin.
 * Mach traps, machine calls and thread calls are not here. */
#ifndef MACMLDR_GUEST_BSD_H
#define MACMLDR_GUEST_BSD_H

#include <errno.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/sysctl.h>
#include <sys/time.h>
#include <unistd.h>
#include "gmem.h"
#include "guest_sys.h"

/* The macOS Darling says it is (xnu darling/src/libsystem_kernel/emulation/CMakeLists.txt). */
#define GUEST_BSD_OSRELEASE "25.4.0"
#define GUEST_BSD_OSVERSION "25E246"
#define GUEST_BSD_PRODUCT "26.4"
#define GUEST_BSD_PAGE 4096u

struct guest_bsd_sigaction { uint64_t handler; uint32_t mask, flags; };

struct guest_bsd {
	struct guest_sys *gs;    /* null: these calls are off */
	bool is32;               /* 32-bit ILP32 guest (i386 or ppc32) */
	bool be;                 /* big-endian guest (ppc32) */
	char exec_path[1024];    /* as the guest sees it */
	uint64_t usrstack;       /* top of the main stack */
	struct guest_bsd_sigaction sig[32];
	uint32_t sigmask;
};

/* The calls that only differ in being no cancellation point: one thread at a time is all the difference there is. */
static inline uint64_t guest_bsd_alias(uint64_t nr)
{
	static const uint16_t map[][2] = { { 396, 3 }, { 397, 4 }, { 398, 5 }, { 399, 6 }, { 406, 92 }, { 407, 93 },
					   { 411, 120 }, { 412, 121 }, { 414, 153 }, { 415, 154 }, { 464, 463 } };
	for (unsigned i = 0; i < sizeof map / sizeof *map; i++)
		if (map[i][0] == nr)
			return map[i][1];
	return nr;
}

static inline int guest_bsd_copy(const struct guest_sys *gs, uint64_t g, const void *host, size_t n, unsigned access)
{
	if (!n)
		return 0;
	if (!guest_sys_in_window(gs, g, n) || !guest_sys_ok(gs, g, n, access))
		return EFAULT;
	const uint64_t at = (uint64_t)gs->win + guest_sys_xlate(gs, g, n);
	if (gmem_pin(at, n, access) != 0)
		return EFAULT;
	if (access == GMEM_PROT_WRITE)
		memcpy(guest_sys_ptr(gs, g, n), host, n);
	else
		memcpy((void *)(uintptr_t)host, guest_sys_ptr(gs, g, n), n); /* a caller that reads passes a buffer of its own */
	gmem_unpin(at, n);
	return 0;
}
#define GUEST_BSD_IN(g, p, n) guest_bsd_copy(b->gs, (g), (p), (n), GMEM_PROT_READ)
#define GUEST_BSD_OUT(g, p, n) guest_bsd_copy(b->gs, (g), (p), (n), GMEM_PROT_WRITE)

static inline uint32_t gb_sw32(bool be, uint32_t v) { return be ? __builtin_bswap32(v) : v; }
static inline uint64_t gb_sw64(bool be, uint64_t v) { return be ? __builtin_bswap64(v) : v; }

/* sysctl's way to hand out a value: the size alone, the whole value, or as much as fits and ENOMEM. */
static inline int guest_bsd_value(struct guest_bsd *b, const void *v, uint64_t len, uint64_t old, uint64_t oldlenp)
{
	uint64_t room = 0, n = len;
	int err;
	if (!oldlenp)
		return old ? EFAULT : 0;
	if (old) {
		if (b->is32) {
			uint32_t r32 = 0;
			if ((err = GUEST_BSD_IN(oldlenp, &r32, 4)))
				return err;
			room = gb_sw32(b->be, r32);
		} else {
			uint64_t r64 = 0;
			if ((err = GUEST_BSD_IN(oldlenp, &r64, 8)))
				return err;
			room = gb_sw64(b->be, r64);
		}
		if (room < n)
			n = room;
	}
	if (b->is32 && n > UINT32_MAX)
		return ENOMEM;
	if (old && (err = GUEST_BSD_OUT(old, v, n)))
		return err;
	if (b->is32) {
		const uint32_t n32 = gb_sw32(b->be, (uint32_t)n);
		err = GUEST_BSD_OUT(oldlenp, &n32, 4);
	} else {
		const uint64_t n64 = gb_sw64(b->be, n);
		err = GUEST_BSD_OUT(oldlenp, &n64, 8);
	}
	if (err)
		return err;
	return old && n < len ? ENOMEM : 0;
}

/* The allow list. mib0 0: by name only. */
enum guest_bsd_kind { GB_STR, GB_U32, GB_U64, GB_HOST32, GB_HOST64, GB_HOST_TV, GB_USRSTACK, GB_USRSTACK32 };
struct guest_bsd_ctl { const char *name; int mib0, mib1; enum guest_bsd_kind kind; const char *str; uint64_t num; };

static inline const struct guest_bsd_ctl *guest_bsd_ctls(unsigned *n)
{
	static const struct guest_bsd_ctl t[] = {
		{ "kern.ostype", 1, 1, GB_STR, "Darwin", 0 },
		{ "kern.osrelease", 1, 2, GB_STR, GUEST_BSD_OSRELEASE, 0 },
		{ "kern.version", 1, 4, GB_STR, "Darwin Kernel Version " GUEST_BSD_OSRELEASE, 0 },
		{ "kern.osversion", 1, 65, GB_STR, GUEST_BSD_OSVERSION, 0 },
		{ "kern.osproductversion", 0, 0, GB_STR, GUEST_BSD_PRODUCT, 0 },
		{ "kern.hostname", 1, 10, GB_STR, "localhost", 0 }, /* not the Mac's name */
		{ "kern.bootargs", 0, 0, GB_STR, "", 0 },
		{ "kern.argmax", 1, 8, GB_U32, 0, 1048576 },
		{ "kern.boottime", 1, 21, GB_HOST_TV, "kern.boottime", 0 },
		{ "kern.secure_kernel", 0, 0, GB_U32, 0, 0 },
		{ "kern.usrstack", 1, 35, GB_USRSTACK32, 0, 0 },
		{ "kern.usrstack64", 1, 59, GB_USRSTACK, 0, 0 },
		{ "hw.machine", 6, 1, GB_STR, "x86_64", 0 },
		{ "hw.cputype", 0, 0, GB_U32, 0, 7 },
		{ "hw.cpusubtype", 0, 0, GB_U32, 0, 3 },
		{ "hw.cpu64bit_capable", 0, 0, GB_U32, 0, 1 },
		{ "hw.pagesize", 6, 7, GB_U64, 0, GUEST_BSD_PAGE },
		{ "hw.vectorunit", 6, 13, GB_U32, 0, 0 },
		{ "hw.optional.avx1_0", 0, 0, GB_U32, 0, 0 },
		{ "hw.optional.sse3", 0, 0, GB_U32, 0, 1 },
		{ "hw.optional.sse2", 0, 0, GB_U32, 0, 1 },
		{ "hw.cachelinesize", 6, 16, GB_U64, 0, 64 },
		{ "hw.ncpu", 6, 3, GB_HOST32, "hw.ncpu", 0 },
		{ "hw.availcpu", 6, 25, GB_HOST32, "hw.activecpu", 0 },
		{ "hw.activecpu", 0, 0, GB_HOST32, "hw.activecpu", 0 },
		{ "hw.logicalcpu", 0, 0, GB_HOST32, "hw.logicalcpu", 0 },
		{ "hw.logicalcpu_max", 0, 0, GB_HOST32, "hw.logicalcpu_max", 0 },
		{ "hw.physicalcpu", 0, 0, GB_HOST32, "hw.physicalcpu", 0 },
		{ "hw.physicalcpu_max", 0, 0, GB_HOST32, "hw.physicalcpu_max", 0 },
		{ "hw.memsize", 6, 24, GB_HOST64, "hw.memsize", 0 },
		{ "hw.ephemeral_storage", 0, 0, GB_U32, 0, 0 },
	};
	*n = sizeof t / sizeof *t;
	return t;
}

static inline int guest_bsd_ctl_answer(struct guest_bsd *b, const struct guest_bsd_ctl *c, const uint64_t *a, bool by_name)
{
	uint64_t v = c->num;
	size_t n = 8;
	if (a[4] || a[5])
		return EPERM; /* nothing can be set */
	if (b->be) {
		if (!strcmp(c->name, "hw.cputype")) v = 18;
		else if (!strcmp(c->name, "hw.cpusubtype")) v = 9; /* CPU_SUBTYPE_POWERPC_750 */
		else if (!strcmp(c->name, "hw.cpu64bit_capable")) v = 0;
		else if (!strcmp(c->name, "hw.optional.sse2")) v = 0;
		else if (!strcmp(c->name, "hw.optional.sse3")) v = 0;
		else if (c->mib0 == 6 && c->mib1 == 16) v = 32;
	}
	switch (c->kind) {
	case GB_STR: {
		const char *s = (c->mib0 == 6 && c->mib1 == 1) ? (b->be ? "Power Macintosh" : b->is32 ? "i386" : c->str) : c->str;
		return guest_bsd_value(b, s, strlen(s) + 1, a[2], a[3]);
	}
	case GB_USRSTACK:
		v = b->usrstack;
		break;
	case GB_USRSTACK32:
		v = (uint32_t)b->usrstack;
		n = 4;
		break;
	case GB_HOST32:
	case GB_HOST64: {
		const size_t want = c->kind == GB_HOST32 ? 4 : 8;
		v = 0;
		n = want;
		if (sysctlbyname(c->str, &v, &n, NULL, 0) != 0)
			return errno;
		if (n != want)
			return EIO;
		break;
	}
	case GB_HOST_TV: {
		struct timeval tv = { 0 };
		size_t tvsz = sizeof tv;
		if (sysctlbyname(c->str, &tv, &tvsz, NULL, 0) != 0)
			return errno;
		if (tvsz != sizeof tv)
			return EIO;
		if (b->is32) {
			const uint32_t out32[2] = { gb_sw32(b->be, (uint32_t)tv.tv_sec), gb_sw32(b->be, (uint32_t)tv.tv_usec) };
			return guest_bsd_value(b, out32, sizeof out32, a[2], a[3]);
		}
		const struct { uint64_t sec; uint32_t usec, pad; } out64 = {
			gb_sw64(b->be, (uint64_t)tv.tv_sec), gb_sw32(b->be, (uint32_t)tv.tv_usec), 0
		};
		return guest_bsd_value(b, &out64, sizeof out64, a[2], a[3]);
	}
	default:
		break;
	}
	if (c->kind == GB_U32 || c->kind == GB_HOST32 || c->kind == GB_USRSTACK32)
		n = 4;
	else if (b->is32 && !by_name && c->mib0 == 6 && (c->mib1 == 7 || c->mib1 == 16))
		n = 4;
	if (n == 4) {
		const uint32_t v32 = gb_sw32(b->be, (uint32_t)v);
		return guest_bsd_value(b, &v32, 4, a[2], a[3]);
	}
	const uint64_t v64 = gb_sw64(b->be, v);
	return guest_bsd_value(b, &v64, 8, a[2], a[3]);
}

#define GUEST_BSD_MIB_OWN 100 /* first number of a name that has no fixed one: then the row in the table */

/* Look up a sysctl name from guest memory: rejects empty, overlong, and embedded NULs (allows one trailing NUL). */
static inline int guest_bsd_lookup_name(struct guest_bsd *b, uint64_t name_g, uint64_t nlen, unsigned *out_idx)
{
	char name[96];
	unsigned n;
	int err;
	if (!nlen)
		return EINVAL;
	if (nlen >= sizeof name)
		return ENAMETOOLONG;
	if ((err = GUEST_BSD_IN(name_g, name, nlen)))
		return err;
	size_t cmp_len = (size_t)nlen;
	if (name[cmp_len - 1] == 0)
		cmp_len--;
	if (!cmp_len || memchr(name, 0, cmp_len))
		return EINVAL;
	name[cmp_len] = 0;
	const struct guest_bsd_ctl *t = guest_bsd_ctls(&n);
	for (unsigned i = 0; i < n; i++)
		if (!strcmp(name, t[i].name)) {
			*out_idx = i;
			return 0;
		}
	/* asked to see whether the process is translated; a Mac that is not says it has no such name */
	if (!strcmp(name, "sysctl.proc_translated"))
		return ENOENT;
	/* not reported on a guest without OS variant metadata */
	if (!strcmp(name, "kern.osvariant_status"))
		return ENOENT;
	b->gs->die_fn("unsupported guest sysctl name %s", name);
	return ENOSYS;
}

/* The MIB {0, 3}, name to numbers: the C library's sysctlbyname. The name is in the "new value". */
static inline int guest_bsd_name2oid(struct guest_bsd *b, const uint64_t *a)
{
	unsigned n, idx = 0;
	int err = guest_bsd_lookup_name(b, a[4], a[5], &idx);
	if (err)
		return err;
	const struct guest_bsd_ctl *t = guest_bsd_ctls(&n);
	const int32_t raw0 = t[idx].mib0 ? t[idx].mib0 : GUEST_BSD_MIB_OWN;
	const int32_t raw1 = t[idx].mib0 ? t[idx].mib1 : (int32_t)idx;
	const uint32_t oid[2] = { gb_sw32(b->be, (uint32_t)raw0), gb_sw32(b->be, (uint32_t)raw1) };
	return guest_bsd_value(b, oid, sizeof oid, a[2], a[3]);
}

/* sysctl(int *name, u_int namelen, old, oldlenp, new, newlen) */
static inline int guest_bsd_sysctl(struct guest_bsd *b, const uint64_t *a)
{
	int32_t mib[8] = { 0 };
	unsigned n, len = (unsigned)a[1];
	int err;
	if (len < 2 || len > 8)
		return EINVAL;
	if ((err = GUEST_BSD_IN(a[0], mib, len * 4)))
		return err;
	if (b->be)
		for (unsigned i = 0; i < len; i++)
			mib[i] = (int32_t)gb_sw32(true, (uint32_t)mib[i]);
	if (len == 2 && mib[0] == 0 && mib[1] == 3)
		return guest_bsd_name2oid(b, a);
	const struct guest_bsd_ctl *t = guest_bsd_ctls(&n);
	for (unsigned i = 0; i < n; i++)
		if (len == 2 && ((t[i].mib0 && t[i].mib0 == mib[0] && t[i].mib1 == mib[1]) ||
				 (!t[i].mib0 && mib[0] == GUEST_BSD_MIB_OWN && mib[1] >= 0 && (unsigned)mib[1] == i)))
			return guest_bsd_ctl_answer(b, &t[i], a, false);
	b->gs->die_fn("unsupported guest sysctl %d.%d.%d.%d (%u numbers)", mib[0], mib[1], mib[2], mib[3], len);
	return ENOSYS;
}

/* sysctlbyname(name, namelen, old, oldlenp, new, newlen) */
static inline int guest_bsd_sysctlbyname(struct guest_bsd *b, const uint64_t *a)
{
	unsigned n, idx = 0;
	int err = guest_bsd_lookup_name(b, a[0], a[1], &idx);
	if (err)
		return err;
	const struct guest_bsd_ctl *t = guest_bsd_ctls(&n);
	return guest_bsd_ctl_answer(b, &t[idx], a, true);
}

/* proc_info(callnum, pid, flavor, arg, buffer, size): the path of the guest's own program */
static inline int guest_bsd_proc_info(struct guest_bsd *b, const uint64_t *a, uint64_t *ret)
{
	const int32_t call = (int32_t)a[0], pid = (int32_t)a[1], size = (int32_t)a[5];
	const uint32_t flavor = (uint32_t)a[2];
	if (call != 2 /* PIDINFO */ || flavor != 11 /* PROC_PIDPATHINFO */) {
		b->gs->die_fn("unsupported guest proc_info call %d flavor %u", call, flavor);
		return ENOSYS;
	}
	if (pid != getpid())
		return ESRCH; /* a guest sees only itself */
	const size_t len = strlen(b->exec_path) + 1;
	if (size < 0 || (size_t)size < len)
		return ENOMEM;
	*ret = 0;
	return GUEST_BSD_OUT(a[4], b->exec_path, len);
}

/* csops(pid, ops, buffer, size): an unsigned program with no restrictions */
static inline int guest_bsd_csops(struct guest_bsd *b, const uint64_t *a)
{
	const int32_t pid = (int32_t)a[0];
	const uint32_t flags = 0;
	if (pid != 0 && pid != getpid())
		return ESRCH;
	if ((uint32_t)a[1] != 0 /* CS_OPS_STATUS */ || a[3] < 4)
		return EINVAL;
	return GUEST_BSD_OUT(a[2], &flags, 4);
}

/* Handlers are remembered and read back; no signal is delivered to them. */
static inline int guest_bsd_sigact(struct guest_bsd *b, const uint64_t *a)
{
	const uint32_t sig = (uint32_t)a[0];
	struct guest_bsd_sigaction old, next;
	int err;
	if (sig < 1 || sig > 31 || (a[1] && (sig == 9 || sig == 17)))
		return EINVAL;
	old = b->sig[sig];
	if (a[1]) { /* struct __sigaction: handler, trampoline, mask, flags */
		if (b->is32) {
			struct { uint32_t handler, tramp, mask, flags; } in;
			if ((err = GUEST_BSD_IN(a[1], &in, sizeof in)))
				return err;
			next.handler = in.handler, next.mask = in.mask, next.flags = in.flags;
		} else {
			struct { uint64_t handler, tramp; uint32_t mask, flags; } in;
			if ((err = GUEST_BSD_IN(a[1], &in, sizeof in)))
				return err;
			next.handler = in.handler, next.mask = in.mask, next.flags = in.flags;
		}
		b->sig[sig] = next;
	}
	if (!a[2])
		return 0;
	if (b->is32) {
		struct { uint32_t handler, mask, flags; } old32 = { (uint32_t)old.handler, old.mask, old.flags };
		return GUEST_BSD_OUT(a[2], &old32, sizeof old32);
	}
	return GUEST_BSD_OUT(a[2], &old, sizeof old);
}

static inline int guest_bsd_mask(struct guest_bsd *b, const uint64_t *a)
{
	const uint32_t old = b->sigmask;
	uint32_t set = 0;
	int err;
	if (a[1]) {
		if ((err = GUEST_BSD_IN(a[1], &set, 4)))
			return err;
		switch ((int)a[0]) {
		case 1: b->sigmask |= set; break;  /* SIG_BLOCK */
		case 2: b->sigmask &= ~set; break; /* SIG_UNBLOCK */
		case 3: b->sigmask = set; break;   /* SIG_SETMASK */
		default: return EINVAL;
		}
		b->sigmask &= ~((1u << 8) | (1u << 16)); /* SIGKILL and SIGSTOP cannot be blocked */
	}
	return a[2] ? GUEST_BSD_OUT(a[2], &old, 4) : 0;
}

/* Ends the guest with the reason it gives. text: a guest string, may be 0. */
static inline void guest_bsd_abort(struct guest_bsd *b, uint32_t space, uint64_t code, uint64_t text)
{
	char why[512] = "";
	for (unsigned i = 0; text && i + 1 < sizeof why; i++)
		if (GUEST_BSD_IN(text + i, why + i, 1) || !why[i]) {
			why[i] = 0;
			break;
		}
	b->gs->die_fn("guest aborted: namespace %u code %llu: %s", space, (unsigned long long)code, why);
}

/* fcntl commands of a dynamic linker about code signatures and read-ahead, which a guest's files do not need: 1 with
 * *err set. 97 F_ADDFILESIGS_RETURN: "not supported", after which dyld takes the whole file as covered. */
static inline int guest_bsd_fcntl(int cmd, int *err)
{
	switch (cmd) {
	case 97: *err = ENOTSUP; return 1;
	case 44: case 48: case 98: case 101: *err = 0; return 1; /* RDADVISE, NOCACHE, CHECK_LV, SPECULATIVE_READ */
	default: return 0;
	}
}

/* false: not one of these calls. nr is the number without its class, a the six argument registers. */
static inline bool guest_bsd_call(struct guest_bsd *b, uint64_t nr, const uint64_t *a, uint64_t *ret, int *err)
{
	if (!b->gs)
		return false;
	*err = 0;
	switch (nr) {
	case 15: case 124: /* chmod, fchmod */
	case 236: case 237: /* setxattr, fsetxattr: dyld's closure cache, which the guest goes without */
	case 97: /* socket: dyld's way to the system log */
		*err = EPERM;
		break;
	case 98: case 133: /* connect, sendto: there is no socket */
		*err = EBADF;
		break;
	case 234: /* getxattr */
		*err = 93; /* ENOATTR */
		break;
	case 220: case 228: case 461: case 476: /* the getattrlist family: callers fall back to stat */
	case 427: /* fsgetpath */
	case 177: /* kdebug_typefilter */
		*err = ENOTSUP;
		break;
	case 179: case 180: /* kdebug_trace64, kdebug_trace: tracing is off */
		break;
	case 294: /* shared_region_check_np: no shared cache is mapped */
		*err = EINVAL;
		break;
	case 381: /* mac_syscall: sandbox and other policies */
	case 483: /* csrctl: no SIP policy on a guest */
		*err = ENOSYS;
		break;
	case 333: /* pthread_canceled: nothing is pending */
		*err = EINVAL;
		break;
	case 286: /* gettid (pthread_getugid_np): no per-thread identity override */
		*err = ESRCH;
		break;
	case 75: /* madvise: advice only; no host page is shared with another guest range */
		if ((a[0] & (GUEST_BSD_PAGE - 1)) || a[2] > 11)
			*err = EINVAL;
		else if (a[1] && !guest_sys_in_window(b->gs, a[0], a[1]))
			*err = ENOMEM;
		break;
	case 46:
		*err = guest_bsd_sigact(b, a);
		break;
	case 48: case 329: /* sigprocmask, pthread_sigmask */
		*err = guest_bsd_mask(b, a);
		break;
	case 169:
		*err = guest_bsd_csops(b, a);
		break;
	case 202:
		*err = guest_bsd_sysctl(b, a);
		break;
	case 274:
		*err = guest_bsd_sysctlbyname(b, a);
		break;
	case 336:
		*err = guest_bsd_proc_info(b, a, ret);
		break;
	case 520: /* terminate_with_payload(pid, namespace, code, payload, size, text, flags) */
		if ((int32_t)a[0] != getpid())
			*err = EPERM;
		else
			guest_bsd_abort(b, (uint32_t)a[1], a[2], a[5]);
		break;
	case 521: /* abort_with_payload(namespace, code, payload, size, text, flags) */
		guest_bsd_abort(b, (uint32_t)a[0], a[1], a[4]);
		break;
	default:
		return false;
	}
	return true;
}

#undef GUEST_BSD_IN
#undef GUEST_BSD_OUT
#endif
