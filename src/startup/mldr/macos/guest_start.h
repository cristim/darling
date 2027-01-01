/* SPDX-License-Identifier: GPL-3.0-only */
/* The stack a Darwin kernel hands to a dynamic linker, for an emulated guest. Header only, so every harness build has it.
 * From low addresses, sp pointing at the first word:
 *   [mh of the program][argc][argv.., 0][envp.., 0][apple.., 0] ... strings
 * sp + one word (argc) is 16-byte aligned. Apple string names and formats: XNU bsd/kern/kern_exec.c (facts only). */
#ifndef MACMLDR_GUEST_START_H
#define MACMLDR_GUEST_START_H

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define GUEST_START_MAX_STRINGS 4096 /* arguments, environment and apple strings together */
#define GUEST_START_APPLE 5          /* strings guest_start_apple writes */
#define GUEST_START_APPLE_LEN 1200

struct guest_start {
	uint8_t *win;      /* host address of guest address 0 */
	uint64_t stack_hi; /* guest address just above the stack */
	uint64_t room;     /* bytes below stack_hi the whole block may use */
	unsigned word;     /* 4 or 8 */
	int big_endian;    /* byte order of the words (ppc) */
};

/* Fills text[GUEST_START_APPLE] and apple[] with what the kernel passes: where the program is, the canary, the malloc
 * entropy, the pointer cookie and the main stack. `random` is four words from the host's generator. Returns the count,
 * or 0 if the path does not fit. th_port is left out on purpose: no host port name goes to the guest here, libpthread then
 * asks with mach_thread_self. */
static inline int guest_start_apple(char text[GUEST_START_APPLE][GUEST_START_APPLE_LEN], const char **apple, const char *exec_path,
				    uint64_t stack_hi, uint64_t stack_size, const uint64_t random[4], unsigned word)
{
	const uint64_t mask = word == 4 ? 0xffffffffull : ~0ull;
	const size_t len = strlen(exec_path);
	if (len > GUEST_START_APPLE_LEN - sizeof "executable_path=")
		return 0;
	memcpy(text[0], "executable_path=", 16);
	memcpy(text[0] + 16, exec_path, len + 1);
	/* the canary's first byte is 0, so that a string cannot run over it and keep it */
	snprintf(text[1], GUEST_START_APPLE_LEN, "stack_guard=0x%llx", (unsigned long long)(random[0] & mask & ~0xffull));
	snprintf(text[2], GUEST_START_APPLE_LEN, "malloc_entropy=0x%llx,0x%llx", (unsigned long long)(random[1] & mask),
		 (unsigned long long)(random[2] & mask));
	/* libpthread refuses a cookie of 0 */
	snprintf(text[3], GUEST_START_APPLE_LEN, "ptr_munge=0x%llx", (unsigned long long)((random[3] & mask) | 1));
	/* top, size, and the base and size of the allocation, which here is the stack itself */
	snprintf(text[4], GUEST_START_APPLE_LEN, "main_stack=0x%llx,0x%llx,0x%llx,0x%llx", (unsigned long long)stack_hi,
		 (unsigned long long)stack_size, (unsigned long long)(stack_hi - stack_size), (unsigned long long)stack_size);
	for (int i = 0; i < GUEST_START_APPLE; i++)
		apple[i] = text[i];
	return GUEST_START_APPLE;
}

static inline void guest_start_word(const struct guest_start *s, uint64_t at, uint64_t v)
{
	for (unsigned i = 0; i < s->word; i++)
		s->win[at + i] = (uint8_t)(v >> 8 * (s->big_endian ? s->word - 1 - i : i));
}

/* Writes the block and gives the guest's stack pointer in *sp. argv, envp and apple are counted vectors of host strings.
 * The range [stack_hi - room, stack_hi) must be writable. Returns 0, or -1 when it does not fit. */
static inline int guest_start_build(const struct guest_start *s, uint64_t mh, const char *const *argv, size_t argc,
				    const char *const *envp, size_t envc, const char *const *apple, size_t applec, uint64_t *sp)
{
	const char *const *const vec[3] = { argv, envp, apple };
	const size_t n[3] = { argc, envc, applec };
	uint64_t at[GUEST_START_MAX_STRINGS], top = s->stack_hi;
	size_t k = 0;
	if (argc > GUEST_START_MAX_STRINGS || envc > GUEST_START_MAX_STRINGS - argc || applec > GUEST_START_MAX_STRINGS - argc - envc)
		return -1;
	for (int v = 0; v < 3; v++)
		for (size_t i = 0; i < n[v]; i++) {
			const size_t len = strlen(vec[v][i]) + 1;
			if (len > s->room - (s->stack_hi - top))
				return -1;
			top -= len;
			memcpy(s->win + top, vec[v][i], len);
			at[k++] = top;
		}
	const uint64_t words = 2 + argc + 1 + envc + 1 + applec + 1; /* mh and argc first */
	const uint64_t need = (words * s->word + 31) & ~15ull;
	if (need + 16 > s->room - (s->stack_hi - top))
		return -1;
	/* argc at a multiple of 16, mh one word below */
	const uint64_t base = ((top - need) & ~15ull) + 16 - s->word;
	uint64_t p = base;
	guest_start_word(s, p, mh);
	guest_start_word(s, p += s->word, argc);
	k = 0;
	for (int v = 0; v < 3; v++) {
		for (size_t i = 0; i < n[v]; i++)
			guest_start_word(s, p += s->word, at[k++]);
		guest_start_word(s, p += s->word, 0);
	}
	*sp = base;
	return 0;
}

#endif
