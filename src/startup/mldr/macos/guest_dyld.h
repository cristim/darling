/* SPDX-License-Identifier: GPL-3.0-only */
/* Starts an emulated guest through its own dynamic linker, as the Darwin kernel does: the program is mapped already, the
 * linker is mapped beside it with a slide of its own, and it is entered at its LC_UNIXTHREAD address with the kernel's
 * stack (guest_start.h) and every other register 0. Nothing is bound here. Header only. */
#ifndef MACMLDR_GUEST_DYLD_H
#define MACMLDR_GUEST_DYLD_H

#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include "gmem.h"
#include "guest_start.h"
#include "guest_sys.h"
#include "macho_map.h"

#define GUEST_DYLD_STACK (8ull << 20) /* the kernel's default main stack */

struct guest_dyld_in {
	struct guest_sys *gs; /* window, root and die_fn */
	const struct macho_arch *arch;
	const struct macho_image *prog;
	const char *dyld;      /* the linker's path as the guest names it, inside the root */
	const char *exec_path; /* the program's path as the guest sees it */
	int argc;
	char *const *argv;
	char *const *envp;     /* the host's; see guest_dyld_env */
	uint64_t stack_hi, room; /* top of the main stack; bytes the start block may use */
};

/* What the guest's linker gets of the host's environment: DYLD_ variables are meant for the host's own linker and are
 * left out, GUEST_X=v arrives as X=v (so GUEST_DYLD_PRINT_LIBRARIES=1 reaches the guest). As dyld-port/launch.c. */
static inline const char *guest_dyld_env(const char *v)
{
	if (strncmp(v, "DYLD_", 5) == 0)
		return NULL;
	return strncmp(v, "GUEST_", 6) == 0 ? v + 6 : v;
}

/* Maps the linker and the stack, writes the start block. Returns the linker's entry and gives the stack pointer in *sp.
 * Every failure ends the process through die_fn. */
static inline uint64_t guest_dyld_start(const struct guest_dyld_in *in, struct macho_image *dyld, uint64_t *sp)
{
	struct guest_sys *gs = in->gs;
	char found[1024];
	if (in->prog->filetype != 2 /* MH_EXECUTE */ || !in->prog->header)
		gs->die_fn("a dynamic linker can only start a program");
	const int e = guest_sys_root_lookup(in->dyld, found, sizeof found);
	if (e)
		gs->die_fn("dynamic linker %s is not in the root: %s", in->dyld, strerror(e));
	macho_map_image_as(in->arch, (uint64_t)gs->win, found, dyld);
	if (dyld->filetype != 7 /* MH_DYLINKER */)
		gs->die_fn("%s is not a dynamic linker", in->dyld);
	for (int i = 0; i < dyld->nsegs; i++)
		if (dyld->segs[i].mapped && guest_sys_win_reserve(gs, dyld->segs[i].vmaddr, dyld->segs[i].vmsize) != 0)
			gs->die_fn("dynamic linker: cannot reserve the segment at 0x%llx", (unsigned long long)dyld->segs[i].vmaddr);
	const long r = gmem_map((uint64_t)gs->win + in->stack_hi - GUEST_DYLD_STACK, GUEST_DYLD_STACK,
				GMEM_PROT_READ | GMEM_PROT_WRITE, GMEM_MAP_PRIVATE | GMEM_MAP_ANON, -1, 0);
	if (r < 0)
		gs->die_fn("map stack failed (%ld)", r);
	if (guest_sys_win_reserve_host(gs, in->stack_hi - GUEST_DYLD_STACK, GUEST_DYLD_STACK) != 0)
		gs->die_fn("stack: cannot reserve range");

	const char **env = (const char **)calloc(GUEST_START_MAX_STRINGS, sizeof *env);
	size_t envc = 0;
	if (!env)
		gs->die_fn("out of memory");
	for (char *const *v = in->envp; *v; v++) {
		const char *g = guest_dyld_env(*v);
		if (!g)
			continue;
		if (envc == GUEST_START_MAX_STRINGS)
			gs->die_fn("too many environment variables");
		env[envc++] = g;
	}
	char text[GUEST_START_APPLE][GUEST_START_APPLE_LEN];
	const char *apple[GUEST_START_APPLE];
	uint64_t random[4];
	arc4random_buf(random, sizeof random);
	const unsigned word = in->arch->magic == 0xfeedfacfu ? 8u : 4u;
	const int applec = guest_start_apple(text, apple, in->exec_path, in->stack_hi, GUEST_DYLD_STACK, random, word);
	const struct guest_start s = { gs->win, in->stack_hi, in->room, word, in->arch->big_endian };
	if (!applec || guest_start_build(&s, in->prog->header, (const char *const *)in->argv, (size_t)in->argc, env, envc, apple,
					 (size_t)applec, sp))
		gs->die_fn("arguments and environment exceed %llu bytes", (unsigned long long)in->room);
	free(env);
	return dyld->entry;
}

#endif
