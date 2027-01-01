/* SPDX-License-Identifier: GPL-3.0-only */
/* Numbers and argument order: XNU bsd/kern/syscalls.master and bsd/sys/ulock.h (facts only; PROVENANCE.md). */
#include "guest_sync.h"

#include <errno.h>
#include <stdlib.h>

#include "gmem.h"

/* the host's own system call stubs, each -1 with errno on failure */
extern int __ulock_wait(uint32_t op, void *addr, uint64_t value, uint32_t timeout_us);
extern int __ulock_wait2(uint32_t op, void *addr, uint64_t value, uint64_t timeout_ns, uint64_t value2);
extern int __ulock_wake(uint32_t op, void *addr, uint64_t wake_value);
extern uint32_t __psynch_mutexwait(void *mutex, uint32_t mgen, uint32_t ugen, uint64_t tid, uint32_t flags);
extern uint32_t __psynch_mutexdrop(void *mutex, uint32_t mgen, uint32_t ugen, uint64_t tid, uint32_t flags);
extern uint32_t __psynch_cvbroad(void *cv, uint64_t lsgen, uint64_t udgen, uint32_t flags, void *mutex, uint64_t mugen, uint64_t tid);
extern uint32_t __psynch_cvsignal(void *cv, uint64_t lsgen, uint32_t ugen, int port, void *mutex, uint64_t mugen, uint64_t tid, uint32_t flags);
extern uint32_t __psynch_cvwait(void *cv, uint64_t lsgen, uint64_t ugen, void *mutex, uint64_t mugen, uint32_t flags, int64_t sec, uint32_t nsec);
extern uint32_t __psynch_cvclrprepost(void *cv, uint32_t gen, uint32_t ugen, uint32_t sgen, uint32_t count, uint32_t seq, uint32_t flags);
extern uint32_t __psynch_rw_rdlock(void *lock, uint32_t lgen, uint32_t ugen, uint32_t rw_wc, int flags);
extern uint32_t __psynch_rw_wrlock(void *lock, uint32_t lgen, uint32_t ugen, uint32_t rw_wc, int flags);
extern uint32_t __psynch_rw_unlock(void *lock, uint32_t lgen, uint32_t ugen, uint32_t rw_wc, int flags);

enum {
	SYS_MUTEXWAIT = 301, SYS_MUTEXDROP = 302, SYS_CVBROAD = 303, SYS_CVSIGNAL = 304, SYS_CVWAIT = 305, SYS_RW_RDLOCK = 306,
	SYS_RW_WRLOCK = 307, SYS_RW_UNLOCK = 308, SYS_CVCLRPREPOST = 312, SYS_ULOCK_WAIT = 515, SYS_ULOCK_WAKE = 516,
	SYS_ULOCK_WAIT2 = 544,
};
/* ulock operations: compare-and-wait, unfair lock, and compare-and-wait on 64 bits; the shared ones are refused */
enum { UL_CAW = 1, UL_UNFAIR = 2, UL_CAW64 = 5 };
#define ULF_WAKE_FLAGS 0x00000700u /* wake all, one thread, allow non-owner */
#define ULF_WAIT_FLAGS 0x00070000u /* workqueue hint, cancel point, adaptive spin */
#define ULF_NO_ERRNO 0x01000000u

unsigned guest_sync_args(uint32_t nr)
{
	switch (nr) {
	case SYS_ULOCK_WAKE: return 3;
	case SYS_ULOCK_WAIT: return 4;
	case SYS_ULOCK_WAIT2: case SYS_MUTEXWAIT: case SYS_MUTEXDROP: case SYS_RW_RDLOCK: case SYS_RW_WRLOCK: case SYS_RW_UNLOCK: return 5;
	case SYS_CVBROAD: case SYS_CVCLRPREPOST: return 7;
	case SYS_CVSIGNAL: case SYS_CVWAIT: return 8;
	default: return 0;
	}
}

/* the host address of a guest word the kernel uses as a key; NULL outside the window */
static void *word(const struct guest_sys *gs, uint64_t g, unsigned n)
{
	const uint64_t at = guest_sys_xlate(gs, g, n);
	return g && guest_sys_in_window(gs, at, n) ? gs->win + at : NULL;
}

static int ulock(const struct guest_sys *gs, uint32_t nr, const uint64_t *a, uint64_t *ret)
{
	const uint32_t op = (uint32_t)a[0], kind = op & 0xff, wake = nr == SYS_ULOCK_WAKE;
	const uint32_t flags = op & ~0xffu, known = ULF_NO_ERRNO | (wake ? ULF_WAKE_FLAGS : ULF_WAIT_FLAGS);
	if ((kind != UL_CAW && kind != UL_UNFAIR && kind != UL_CAW64) || (flags & ~known)) {
		gs->die_fn("unsupported guest ulock operation 0x%x (call %u)", op, nr);
		abort();
	}
	const unsigned size = kind == UL_CAW64 ? 8 : 4;
	void *p = word(gs, a[1], size);
	int r, e;
	if (!p) {
		e = EFAULT;
		r = -e;
	} else if (wake) {
		r = __ulock_wake(op, p, a[2]);
		e = r < 0 ? ((op & ULF_NO_ERRNO) ? -r : errno) : 0;
	} else {
		/* the kernel reads the word: its host page stays readable until the wait ends */
		if (gs->use_gmem && gmem_pin((uint64_t)p, size, GMEM_PROT_READ) != 0) {
			e = EFAULT;
			r = -e;
		} else {
			r = nr == SYS_ULOCK_WAIT ? __ulock_wait(op, p, a[2], (uint32_t)a[3]) : __ulock_wait2(op, p, a[2], a[3], a[4]);
			e = r < 0 ? ((op & ULF_NO_ERRNO) ? -r : errno) : 0;
			if (gs->use_gmem) gmem_unpin((uint64_t)p, size);
		}
	}
	if (e && !(op & ULF_NO_ERRNO)) return e;
	/* with ULF_NO_ERRNO the error is the result, negative, and no error */
	*ret = (uint64_t)(int64_t)r;
	return 0;
}

int guest_sync_call(const struct guest_sys *gs, uint32_t nr, const uint64_t a[GUEST_SYNC_ARGS], uint64_t *ret)
{
	if (nr == SYS_ULOCK_WAIT || nr == SYS_ULOCK_WAKE || nr == SYS_ULOCK_WAIT2) return ulock(gs, nr, a, ret);
	/* psynch: the word's address is only a key, and the sequence numbers are arguments */
	void *p = word(gs, a[0], 4), *m = NULL;
	if (!p) return EFAULT;
	const int with_mutex = nr == SYS_CVBROAD || nr == SYS_CVSIGNAL ? 4 : nr == SYS_CVWAIT ? 3 : 0;
	if (with_mutex && a[with_mutex] && !(m = word(gs, a[with_mutex], 4))) return EFAULT;
	const uint32_t w1 = (uint32_t)a[1], w2 = (uint32_t)a[2], w3 = (uint32_t)a[3], w4 = (uint32_t)a[4];
	uint32_t r;
	errno = 0;
	switch (nr) {
	case SYS_MUTEXWAIT: r = __psynch_mutexwait(p, w1, w2, a[3], w4); break;
	case SYS_MUTEXDROP: r = __psynch_mutexdrop(p, w1, w2, a[3], w4); break;
	case SYS_CVBROAD: r = __psynch_cvbroad(p, a[1], a[2], w3, m, a[5], a[6]); break;
	case SYS_CVSIGNAL: r = __psynch_cvsignal(p, a[1], w2, (int)w3, m, a[5], a[6], (uint32_t)a[7]); break;
	case SYS_CVWAIT: r = __psynch_cvwait(p, a[1], a[2], m, a[4], (uint32_t)a[5], (int64_t)a[6], (uint32_t)a[7]); break;
	case SYS_CVCLRPREPOST: r = __psynch_cvclrprepost(p, w1, w2, w3, w4, (uint32_t)a[5], (uint32_t)a[6]); break;
	case SYS_RW_RDLOCK: r = __psynch_rw_rdlock(p, w1, w2, w3, (int)w4); break;
	case SYS_RW_WRLOCK: r = __psynch_rw_wrlock(p, w1, w2, w3, (int)w4); break;
	case SYS_RW_UNLOCK: r = __psynch_rw_unlock(p, w1, w2, w3, (int)w4); break;
	default: return ENOSYS;
	}
	if (r == UINT32_MAX && errno) return errno;
	*ret = r;
	return 0;
}
