/* SPDX-License-Identifier: GPL-3.0-only */
/* Shared by the guest_mach_*.c files; no engine includes this. */
#ifndef MACMLDR_GUEST_MACH_PRIV_H
#define MACMLDR_GUEST_MACH_PRIV_H

#include "guest_mach_calls.h"

#include <pthread.h>
#include <stdlib.h>

/* What a name is to the guest. SELF kinds are the engine's own rights: the guest can use them and never drop them. */
enum gmc_kind { GMC_NONE, GMC_PORT, GMC_TASK, GMC_THREAD, GMC_HOST, GMC_BOOTSTRAP, GMC_CLOCK };

struct gmc {
	struct guest_sys *gs;
	enum guest_mach_abi abi;
	mach_port_t host;  /* one send right, taken once */
	void *guard;       /* a page no one can read, for guest_mach */
	pthread_mutex_t mu; /* the name table */
	struct guest_mach_clock clock; /* now is null: the host's */
	struct gmc_name {
		mach_port_name_t name;
		uint8_t kind;
	} *names;
	size_t n, cap;
};

/* One trap's argument words, read in order. */
struct gmc_args {
	const struct gmc *g;
	const uint64_t *a;
	unsigned i;
};
uint64_t gmc_word(struct gmc_args *c); /* a pointer, a port name, an int or a natural_t: one word */
uint64_t gmc_u64(struct gmc_args *c);  /* 64 bits: one word for x86_64, two for a 32-bit guest */

/* The host address of a guest range, pinned until gmem_unpin, or NULL. */
void *gmc_pin(const struct gmc *g, uint64_t gaddr, uint64_t len, unsigned access);
/* Guest memory in the guest's address space; false when a byte of it is not mapped for that access. */
bool gmc_read(const struct gmc *g, uint64_t gaddr, void *dst, uint64_t len);
bool gmc_write(const struct gmc *g, uint64_t gaddr, const void *src, uint64_t len);
void gmc_store(const struct gmc *g, uint8_t *p, uint64_t v, unsigned bytes); /* in the guest's byte order */
uint64_t gmc_load(const struct gmc *g, const uint8_t *p, unsigned bytes);
bool gmc_put(const struct gmc *g, uint64_t gaddr, uint64_t v, unsigned bytes);

enum gmc_kind gmc_kind_of(struct gmc *g, mach_port_name_t name);
bool gmc_has(struct gmc *g, mach_port_name_t name); /* null, dead or a name of the guest's */
void gmc_give(struct gmc *g, mach_port_name_t name, enum gmc_kind kind); /* the guest now has it */
void gmc_prune(struct gmc *g, mach_port_name_t name); /* after a drop: forget a name the host no longer has */

/* The trap families in their own files; c stands before the first argument word. */
kern_return_t gmc_vm_trap(struct gmc *g, unsigned nr, struct gmc_args *c);
kern_return_t gmc_semaphore_trap(struct gmc *g, unsigned nr, struct gmc_args *c);
uint64_t gmc_timer_trap(struct gmc *g, unsigned nr, struct gmc_args *c);
/* The same memory rules for the traps and for the kernel messages that ask for the same. */
kern_return_t gmc_vm_map(struct gmc *g, uint64_t *io, uint64_t len, uint64_t mask, uint64_t flags, unsigned prot);
kern_return_t gmc_vm_deallocate(struct gmc *g, uint64_t addr, uint64_t len);
kern_return_t gmc_vm_protect(struct gmc *g, uint64_t addr, uint64_t len, uint64_t set_max, unsigned prot);

kern_return_t gmc_msg_trap(struct gmc *g, unsigned nr, struct gmc_args *c);
/* A message to a kernel port of the guest's: answered here, the reply written at rmsg. */
kern_return_t gmc_kernel_call(struct gmc *g, enum gmc_kind to, const uint8_t *msg, uint32_t size, uint64_t rmsg, uint32_t rcv_size);

#define gmc_die(g, ...) ((g)->gs->die_fn(__VA_ARGS__), abort())

#endif
