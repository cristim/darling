/* SPDX-License-Identifier: GPL-3.0-only */
/* Mach for a guest of one of the engines: the Mach traps its libsystem_kernel makes, on the engine's own Mach space.
 * A guest's threads are host threads and its port names are the host's names, but it may use only names this module has
 * given to it: every other name does not exist for it (KERN_INVALID_NAME and the like), so the engine's own ports stay
 * out of reach. The task, thread, host and bootstrap ports are the engine's: a guest cannot drop references of theirs.
 * Safe to call from several guest threads at once. An unknown trap, flag or message ends the guest through die_fn. */
#ifndef MACMLDR_GUEST_MACH_CALLS_H
#define MACMLDR_GUEST_MACH_CALLS_H

#include "guest_mach.h"
#include "guest_sys.h"

#define GMC_ARGS 9 /* argument words a caller passes to guest_mach_trap */

struct gmc; /* one guest process */

/* gs must outlive the result and its die_fn must not return. NULL when out of memory. */
struct gmc *guest_mach_new(struct guest_sys *gs, enum guest_mach_abi abi);
void guest_mach_free(struct gmc *g);

/* The guest's mach_absolute_time: its unit is numer/denom nanoseconds and now() reads it. It is what mach_timebase_info
 * tells the guest and what the deadlines of mach_wait_until and mk_timer are in. Without this call it is the host's.
 * To be called before the guest runs; now() must be safe from several threads. */
struct guest_mach_clock {
	uint32_t numer, denom;
	uint64_t (*now)(void *arg);
	void *arg;
};
void guest_mach_set_clock(struct gmc *g, const struct guest_mach_clock *clock);

/* How many argument words trap nr takes (nr is positive: 26 for mach_reply_port, the guest's -26), or -1 for a trap this
 * module does not serve. An engine reads that many from registers and stack. */
int guest_mach_trap_words(const struct gmc *g, unsigned nr);

/* True when name is a port owned by the guest (not engine/self rights or unknown host ports). */
bool guest_mach_owns_port(struct gmc *g, mach_port_name_t name);

/* Forget a GMC_THREAD entry when a guest thread exits so a later reused port name is not misclassified. */
void guest_mach_forget_thread(struct gmc *g, mach_port_name_t name);

/* Record a guest-owned port right received outside guest_mach_msg (e.g. kevent_qos EVFILT_MACHPORT data_out). */
void guest_mach_give_port(struct gmc *g, mach_port_name_t name);

/* The trap: a holds the words as the guest passed them (registers, then stack), the rest zero. The result is what the
 * guest finds in its result register: a kern_return_t, or a port name for the traps that return one. */
uint64_t guest_mach_trap(struct gmc *g, unsigned nr, const uint64_t a[GMC_ARGS]);

#endif
