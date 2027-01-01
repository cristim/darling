/* SPDX-License-Identifier: GPL-3.0-only */
/* The blocking calls Darling's libpthread and libplatform make for an emulated guest: __ulock_wait, __ulock_wait2,
 * __ulock_wake and the psynch calls. Each is made by the host kernel on the host address of the guest's word, so the
 * calling thread blocks where a native one would. No engine types. */
#ifndef MACMLDR_GUEST_SYNC_H
#define MACMLDR_GUEST_SYNC_H

#include <stdbool.h>
#include <stdint.h>

#include "guest_sys.h"

enum { GUEST_SYNC_ARGS = 8 }; /* psynch_cvwait and cvsignal take eight */

/* How many arguments BSD call nr takes, if it is one of these calls; 0 otherwise. */
unsigned guest_sync_args(uint32_t nr);

/* nr with a[0..guest_sync_args(nr)). Returns 0 and *ret, or the errno value the guest sees (psynch_cvwait adds bits above
 * the low byte, which pass through). An operation or flag this does not know ends the guest (gs->die_fn). */
int guest_sync_call(const struct guest_sys *gs, uint32_t nr, const uint64_t a[GUEST_SYNC_ARGS], uint64_t *ret);

#endif
