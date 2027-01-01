/* SPDX-License-Identifier: GPL-3.0-only */
/* The vm traps of a guest, on the engine's window allocator: nothing here can touch the host outside the window. Flag
 * values are the public ones of mach/vm_statistics.h; argument order is XNU's mach_traps.h (facts only). */
#include "guest_mach_priv.h"
#include "gmem.h"

#include <errno.h>
#include <mach/mach_vm.h>
#include <sys/mman.h>

#define PAGE_UP(v) (((v) + GMEM_PAGE - 1) & ~(uint64_t)(GMEM_PAGE - 1))
#define PAGE_DOWN(v) ((v) & ~(uint64_t)(GMEM_PAGE - 1))

/* the flags that change nothing a guest can see here; the top byte is the memory's tag */
static const uint64_t FLAGS_IGNORED = 0xff000000u | VM_FLAGS_PURGABLE | VM_FLAGS_NO_CACHE | VM_FLAGS_RANDOM_ADDR;

static kern_return_t kr_of(int e)
{
	return !e ? KERN_SUCCESS : e == ENOMEM || e == EEXIST ? KERN_NO_SPACE : e == EINVAL ? KERN_INVALID_ADDRESS : KERN_FAILURE;
}

/* mach_vm_allocate and mach_vm_map of fresh memory. *io holds the asked address on entry. */
kern_return_t gmc_vm_map(struct gmc *g, uint64_t *io, uint64_t len, uint64_t mask, uint64_t flags, unsigned prot)
{
	const bool anywhere = flags & VM_FLAGS_ANYWHERE;
	if (flags & ~(uint64_t)(FLAGS_IGNORED | VM_FLAGS_ANYWHERE | VM_FLAGS_OVERWRITE)) return KERN_INVALID_ARGUMENT;
	if ((prot & ~7u) || (mask & (mask + 1))) return KERN_INVALID_ARGUMENT;
	if (len > g->gs->win_size) return KERN_NO_SPACE;
	const uint64_t rlen = PAGE_UP(len);
	uint64_t at = PAGE_DOWN(*io);
	int e;
	if (!anywhere) {
		if ((at & mask) || at < GMEM_PAGE || !guest_sys_in_window(g->gs, at, rlen)) return KERN_INVALID_ADDRESS;
	}
	if (!anywhere && (flags & VM_FLAGS_OVERWRITE)) {
		uint64_t got = 0;
		e = guest_sys_mmap(g->gs, at, rlen, PROT_READ | PROT_WRITE, GS_MAP_PRIVATE | GS_MAP_ANON | GS_MAP_FIXED, -1, 0, &got);
	} else {
		const uint64_t align = mask + 1 > GMEM_PAGE ? mask + 1 : 0;
		e = guest_sys_vm_alloc(g->gs, anywhere, at, rlen, align, &at);
	}
	if (e) return kr_of(e);
	if (prot != (VM_PROT_READ | VM_PROT_WRITE)) {
		/* the guest pages are never host-executable: the emulator only reads them */
		e = guest_sys_mprotect(g->gs, at, rlen, prot & VM_PROT_WRITE ? prot & ~(unsigned)VM_PROT_EXECUTE : prot);
		if (e) {
			guest_sys_vm_free(g->gs, at, rlen);
			return KERN_PROTECTION_FAILURE;
		}
	}
	*io = at;
	return KERN_SUCCESS;
}

kern_return_t gmc_vm_deallocate(struct gmc *g, uint64_t addr, uint64_t len)
{
	if (!len) return KERN_SUCCESS;
	if (addr + len < addr || len > g->gs->win_size) return KERN_INVALID_ARGUMENT;
	const uint64_t lo = PAGE_DOWN(addr), n = PAGE_UP(addr + len) - lo;
	if (!guest_sys_in_window(g->gs, lo, n)) return KERN_INVALID_ADDRESS;
	return kr_of(guest_sys_vm_free(g->gs, lo, n));
}

kern_return_t gmc_vm_protect(struct gmc *g, uint64_t addr, uint64_t len, uint64_t set_max, unsigned prot)
{
	prot &= ~(unsigned)VM_PROT_COPY; /* every private page here is writable on request */
	if (set_max) gmc_die(g, "mach_vm_protect: a maximum protection is not kept");
	if (prot & ~7u) return KERN_INVALID_ARGUMENT;
	if (!len) return KERN_SUCCESS;
	if (addr + len < addr || len > g->gs->win_size) return KERN_INVALID_ADDRESS;
	const uint64_t lo = PAGE_DOWN(addr), n = PAGE_UP(addr + len) - lo;
	const int e = guest_sys_mprotect(g->gs, lo, n, prot);
	return !e ? KERN_SUCCESS : e == ENOMEM ? KERN_INVALID_ADDRESS : KERN_PROTECTION_FAILURE;
}

/* Traps 10, 12, 14 and 15: task first. An address result goes through a 64-bit word in every ABI. */
kern_return_t gmc_vm_trap(struct gmc *g, unsigned nr, struct gmc_args *c)
{
	if ((mach_port_name_t)gmc_word(c) != mach_task_self()) return KERN_INVALID_TASK;
	if (nr == 12) {
		const uint64_t addr = gmc_u64(c), len = gmc_u64(c);
		return gmc_vm_deallocate(g, addr, len);
	}
	if (nr == 14) {
		const uint64_t addr = gmc_u64(c), len = gmc_u64(c), set_max = gmc_word(c);
		return gmc_vm_protect(g, addr, len, set_max, (unsigned)gmc_word(c));
	}
	const uint64_t out = gmc_word(c), len = gmc_u64(c), mask = nr == 15 ? gmc_u64(c) : 0, flags = (uint32_t)gmc_word(c);
	const unsigned prot = nr == 15 ? (unsigned)gmc_word(c) : VM_PROT_READ | VM_PROT_WRITE;
	uint8_t b[8];
	if (!gmc_read(g, out, b, sizeof b)) return KERN_INVALID_ADDRESS;
	uint64_t at = gmc_load(g, b, 8);
	if (!len) { /* as the kernel: nothing to allocate, but a map of nothing is refused */
		if (nr == 15) return KERN_INVALID_ARGUMENT;
		return gmc_put(g, out, 0, 8) ? KERN_SUCCESS : KERN_INVALID_ADDRESS;
	}
	const kern_return_t kr = gmc_vm_map(g, &at, len, mask, flags, prot);
	if (kr) return kr;
	if (gmc_put(g, out, at, 8)) return KERN_SUCCESS;
	gmc_vm_deallocate(g, at, len);
	return KERN_INVALID_ADDRESS;
}
