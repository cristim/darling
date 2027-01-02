/* SPDX-License-Identifier: GPL-3.0-only */
/* XNU's behaviour (libpthread kern_support.c, facts only; PROVENANCE.md). */
#include "guest_bsdthread.h"

#include <errno.h>
#include <string.h>

#include "gmem.h"

static int guest_copy(const struct guest_sys *gs, uint64_t g, void *host, size_t n, unsigned access)
{
	const uint64_t at = guest_sys_xlate(gs, g, n);
	if (!n) return 0;
	if (!guest_sys_in_window(gs, at, n)) return EFAULT;
	void *p = gs->win + at;
	if (gs->use_gmem && gmem_pin((uint64_t)p, n, access) != 0) return EFAULT;
	if (access == GMEM_PROT_WRITE) memcpy(p, host, n);
	else memcpy(host, p, n);
	if (gs->use_gmem) gmem_unpin((uint64_t)p, n);
	return 0;
}

int guest_read(const struct guest_sys *gs, uint64_t g, void *host, size_t n) { return guest_copy(gs, g, host, n, GMEM_PROT_READ); }
int guest_write(const struct guest_sys *gs, uint64_t g, const void *host, size_t n) { return guest_copy(gs, g, (void *)host, n, GMEM_PROT_WRITE); }

static uint32_t word32(const struct guest_abi *abi, const uint8_t *p)
{
	uint32_t v;
	memcpy(&v, p, 4);
	return abi->be ? __builtin_bswap32(v) : v;
}

int guest_bsdthread_register(struct guest_bsdthread *p, const struct guest_sys *gs, const struct guest_abi *abi, const uint64_t a[6], uint64_t *ret)
{
	/* struct _pthread_registration_data: u64 version, dispatch queue offset, main qos, then u32 tsd offset at 24,
	 * return to kernel offset, thread self offset at 32. The same in every guest layout. Nothing is copied back: the
	 * guest zeroed what the kernel would write (main qos, stack hint, mutex policy), and version already holds the size. */
	uint8_t d[36] = {0};
	const uint64_t data = a[3], size = a[4];
	const uint32_t slot = abi->is32 ? 4 : 8, pthsize = (uint32_t)a[2];
	uint32_t tsd = 0, self = 0;
	if (a[2] > (1u << 20)) return EINVAL;
	if (data) {
		uint64_t version;
		if (size < sizeof version) return EINVAL;
		if (guest_read(gs, data, d, size < sizeof d ? (size_t)size : sizeof d)) return EFAULT;
		memcpy(&version, d, sizeof version);
		if (abi->be) version = __builtin_bswap64(version);
		if (version != size) return EINVAL;
		tsd = word32(abi, d + 24);
		self = word32(abi, d + 32);
	}
	if (p->registered) return EINVAL;
	if (pthsize < slot || tsd > pthsize - slot) tsd = 0;
	if (!tsd || self > pthsize - tsd - slot) self = 0;
	p->thread_start = a[0];
	p->wqthread = a[1];
	p->pthsize = pthsize;
	p->tsd_offset = tsd;
	p->self_offset = self;
	p->registered = 1;
	*ret = GUEST_PTHREAD_FEATURES;
	return 0;
}

int guest_bsdthread_entry(const struct guest_bsdthread *p, uint64_t func, uint64_t funcarg, uint64_t stack, uint64_t pthread, uint32_t flags, struct guest_thread_entry *e)
{
	if (!p->registered || !(flags & GUEST_PTHREAD_START_CUSTOM)) return EINVAL;
	if (flags & GUEST_PTHREAD_START_SUSPENDED) return ENOTSUP;
	memset(e, 0, sizeof *e);
	e->pc = p->thread_start;
	e->sp = stack;
	if (p->tsd_offset) {
		e->tsd_base = pthread + p->tsd_offset;
		flags |= GUEST_PTHREAD_START_TSD_BASE_SET;
	}
	e->arg[0] = pthread;
	e->arg[2] = func;
	e->arg[3] = funcarg;
	e->arg[4] = stack;
	e->arg[5] = flags;
	return 0;
}

int guest_bsdthread_store_port(const struct guest_bsdthread *p, const struct guest_sys *gs, const struct guest_abi *abi, uint64_t pthread, uint32_t port)
{
	if (!p->tsd_offset || !p->self_offset) return 0;
	const uint64_t at = pthread + p->tsd_offset + p->self_offset;
	if (abi->is32) {
		const uint32_t v = abi->be ? __builtin_bswap32(port) : port;
		return guest_write(gs, at, &v, sizeof v);
	}
	const uint64_t v = abi->be ? __builtin_bswap64(port) : port;
	return guest_write(gs, at, &v, sizeof v);
}

uint32_t guest_bsdthread_wq_flags(uint32_t prio, bool cooperative)
{
	uint32_t flags = GUEST_WQ_FLAG_THREAD_NEWSPI | GUEST_WQ_FLAG_THREAD_TSD_BASE_SET;
	if (cooperative) flags |= GUEST_WQ_FLAG_THREAD_COOPERATIVE;
	if (prio & 0x02000000u) return flags | GUEST_WQ_FLAG_THREAD_EVENT_MANAGER;
	if (prio & 0x80000000u) flags |= GUEST_WQ_FLAG_THREAD_OVERCOMMIT;
	if (prio & 0x20000000u) {
		flags |= GUEST_WQ_FLAG_THREAD_PRIO_SCHED | (prio & GUEST_WQ_FLAG_THREAD_PRIO_MASK);
	} else {
		const uint32_t qbits = (prio & 0x00003f00u) >> 8;
		/* Fall back to THREAD_QOS_LEGACY (4) when callers omit a QoS class bit. */
		flags |= GUEST_WQ_FLAG_THREAD_PRIO_QOS | (qbits ? (uint32_t)__builtin_ctz(qbits) + 1u : 4u);
	}
	return flags;
}

int guest_bsdthread_wq_entry(const struct guest_bsdthread *p, uint64_t stack_lo, uint64_t pthread, uint32_t wqflags, int32_t nkevents, struct guest_thread_entry *e)
{
	if (!p->registered || !p->wqthread || !p->pthsize || !p->tsd_offset) return EINVAL;
	if (!pthread || (pthread & 15) || stack_lo >= pthread || pthread > UINT64_MAX - p->tsd_offset) return EINVAL;
	memset(e, 0, sizeof *e);
	e->pc = p->wqthread;
	e->sp = pthread;
	e->tsd_base = pthread + p->tsd_offset;
	e->arg[0] = pthread;
	e->arg[2] = stack_lo;
	e->arg[3] = 0;
	e->arg[4] = wqflags;
	e->arg[5] = (uint64_t)(int64_t)nkevents;
	return 0;
}
