/* SPDX-License-Identifier: GPL-3.0-only */
/* The semaphore and timer traps of a guest: host calls on names the guest holds. A wait that a signal ends returns
 * KERN_ABORTED to the guest, whose libsystem_kernel decides whether to wait again. */
#include "guest_mach_priv.h"

#include <mach/mach_time.h>
#include <mach/semaphore.h>

extern kern_return_t semaphore_signal_trap(mach_port_name_t);
extern kern_return_t semaphore_signal_all_trap(mach_port_name_t);
extern kern_return_t semaphore_signal_thread_trap(mach_port_name_t, mach_port_name_t);
extern kern_return_t semaphore_wait_trap(mach_port_name_t);
extern kern_return_t semaphore_wait_signal_trap(mach_port_name_t, mach_port_name_t);
extern kern_return_t semaphore_timedwait_trap(mach_port_name_t, unsigned int, clock_res_t);
extern kern_return_t semaphore_timedwait_signal_trap(mach_port_name_t, mach_port_name_t, unsigned int, clock_res_t);
extern kern_return_t mach_wait_until(uint64_t);
/* exported by libsystem_kernel, declared in XNU's mach/mk_timer.h, which the SDK has not */
extern mach_port_name_t mk_timer_create(void);
extern kern_return_t mk_timer_destroy(mach_port_name_t);
extern kern_return_t mk_timer_arm(mach_port_name_t, uint64_t);
extern kern_return_t mk_timer_cancel(mach_port_name_t, uint64_t *);

/* Traps 33 to 39: one name, or two, then the timeout of the timed ones. */
kern_return_t gmc_semaphore_trap(struct gmc *g, unsigned nr, struct gmc_args *c)
{
	const mach_port_name_t a = (mach_port_name_t)gmc_word(c);
	const bool two = nr == 35 || nr == 37 || nr == 39;
	const mach_port_name_t b = two ? (mach_port_name_t)gmc_word(c) : MACH_PORT_NULL;
	if (!gmc_has(g, a) || !gmc_has(g, b)) return KERN_INVALID_NAME;
	if (nr == 33) return semaphore_signal_trap(a);
	if (nr == 34) return semaphore_signal_all_trap(a);
	if (nr == 35) return semaphore_signal_thread_trap(a, b);
	if (nr == 36) return semaphore_wait_trap(a);
	if (nr == 37) return semaphore_wait_signal_trap(a, b);
	const unsigned sec = (unsigned)gmc_word(c);
	const clock_res_t nsec = (clock_res_t)gmc_word(c);
	return nr == 38 ? semaphore_timedwait_trap(a, sec, nsec) : semaphore_timedwait_signal_trap(a, b, sec, nsec);
}

/* t * mul / div, held at the top of the range */
static uint64_t scaled(uint64_t t, uint64_t mul, uint64_t div)
{
	const unsigned __int128 v = (unsigned __int128)t * mul / div;
	return v > UINT64_MAX ? UINT64_MAX : (uint64_t)v;
}

/* A deadline of the guest's clock as one of the host's, by its distance from the present; and back. */
static uint64_t deadline(const struct gmc *g, uint64_t t, bool to_host)
{
	if (!g->clock.now) return t;
	mach_timebase_info_data_t tb;
	mach_timebase_info(&tb);
	const uint64_t mul = (uint64_t)g->clock.numer * tb.denom, div = (uint64_t)g->clock.denom * tb.numer;
	const uint64_t from = to_host ? g->clock.now(g->clock.arg) : mach_absolute_time();
	const uint64_t at = to_host ? mach_absolute_time() : g->clock.now(g->clock.arg);
	const uint64_t off = scaled(t > from ? t - from : from - t, to_host ? mul : div, to_host ? div : mul);
	if (t > from) return off > UINT64_MAX - at ? UINT64_MAX : at + off;
	return off > at ? 0 : at - off;
}

/* Traps 90 to 94: mach_wait_until and the mk_timer calls, in the units of the guest's mach_absolute_time. */
uint64_t gmc_timer_trap(struct gmc *g, unsigned nr, struct gmc_args *c)
{
	if (nr == 90) return (uint32_t)mach_wait_until(deadline(g, gmc_u64(c), true));
	if (nr == 91) {
		const mach_port_t p = mk_timer_create();
		gmc_give(g, p, GMC_PORT);
		return p;
	}
	const mach_port_name_t name = (mach_port_name_t)gmc_word(c);
	if (!gmc_has(g, name)) return KERN_INVALID_NAME;
	if (nr == 92) {
		const kern_return_t kr = mk_timer_destroy(name);
		gmc_prune(g, name);
		return (uint32_t)kr;
	}
	if (nr == 93) return (uint32_t)mk_timer_arm(name, deadline(g, gmc_u64(c), true));
	const uint64_t out = gmc_word(c);
	uint64_t was = 0;
	const kern_return_t kr = mk_timer_cancel(name, &was);
	if (!kr && was) was = deadline(g, was, false);
	if (!kr && out && !gmc_put(g, out, was, 8)) return KERN_INVALID_ADDRESS;
	return (uint32_t)kr;
}
