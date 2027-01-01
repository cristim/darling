/* SPDX-License-Identifier: GPL-3.0-only */
/* The kernel's side of the pthread calls (bsdthread_register, bsdthread_create, thread state at entry) for an emulated
 * guest, as XNU's pthread kext answers them. No engine types. Every guest address is checked; the calls return 0 or an errno. */
#ifndef MACMLDR_GUEST_BSDTHREAD_H
#define MACMLDR_GUEST_BSDTHREAD_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "guest_sys.h"

struct guest_abi {
	bool is32; /* 32-bit guest: pointers, and so TSD slots, are 4 bytes */
	bool be;   /* big-endian guest */
};

struct guest_bsdthread {
	int registered;
	uint64_t thread_start, wqthread;
	uint32_t pthsize, tsd_offset, self_offset; /* self_offset: of the thread port slot, from the TSD base */
};

/* What a new thread starts with. arg is pthread, port, func, funcarg, stack, flags: the order of the guest's registers;
 * the port is filled in by the new thread. tsd_base 0: none to set. */
struct guest_thread_entry {
	uint64_t pc, sp, tsd_base;
	uint64_t arg[6];
};

enum { GUEST_PTHREAD_ARG_PORT = 1, GUEST_PTHREAD_ARGS = 6 };

/* What register answers: fine priorities, bsdthread_ctl, SET_SELF, the two QoS classes; no workqueue feature. Darling's
 * libpthread ends the process without the first five. */
#define GUEST_PTHREAD_FEATURES 0x4000001eu
#define GUEST_PTHREAD_START_CUSTOM 0x01000000u
#define GUEST_PTHREAD_START_TSD_BASE_SET 0x10000000u
#define GUEST_PTHREAD_START_SUSPENDED 0x20000000u

/* Copies between the host and a guest range, permissions checked and the host pages held. 0 or EFAULT. */
int guest_read(const struct guest_sys *gs, uint64_t g, void *host, size_t n);
int guest_write(const struct guest_sys *gs, uint64_t g, const void *host, size_t n);

/* a: threadstart, wqthread, pthsize, init data, its size, dispatchqueue offset. *ret gets the feature bits. A second
 * call is EINVAL. */
int guest_bsdthread_register(struct guest_bsdthread *p, const struct guest_sys *gs, const struct guest_abi *abi, const uint64_t a[6], uint64_t *ret);
/* EINVAL before register and without PTHREAD_START_CUSTOM. A suspended start is not supported: ENOTSUP. */
int guest_bsdthread_entry(const struct guest_bsdthread *p, uint64_t func, uint64_t funcarg, uint64_t stack, uint64_t pthread, uint32_t flags, struct guest_thread_entry *e);
/* The new thread's port name into its TSD slot, where libpthread expects it; nothing without the offsets. */
int guest_bsdthread_store_port(const struct guest_bsdthread *p, const struct guest_sys *gs, const struct guest_abi *abi, uint64_t pthread, uint32_t port);

#endif
