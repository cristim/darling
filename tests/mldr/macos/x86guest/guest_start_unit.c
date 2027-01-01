// SPDX-License-Identifier: GPL-3.0-only
// guest_start.h alone, in the layouts no x86_64 guest row reaches: 4-byte big-endian words (ppc), the limits.
#include <stdlib.h>
#include "guest_start.h"

static int fails;
#define CHECK(x) do { if (!(x)) { printf("FAIL: unit line %d: %s\n", __LINE__, #x); fails++; } } while (0)

#define HI 0x10000u
static uint8_t win[HI + 16];
static uint32_t be(uint64_t at) { return (uint32_t)win[at] << 24 | win[at + 1] << 16 | win[at + 2] << 8 | win[at + 3]; }

int main(void)
{
	const char *argv[] = { "p", "one" }, *envp[] = { "K=v" }, *apple[] = { "executable_path=p" };
	struct guest_start s = { win, HI, 4096, 4, 1 };
	uint64_t sp = 0;
	CHECK(guest_start_build(&s, 0x1000, argv, 2, envp, 1, apple, 1, &sp) == 0);
	CHECK(((sp + 4) & 15) == 0 && sp < HI);
	CHECK(be(sp) == 0x1000 && be(sp + 4) == 2);
	CHECK(!strcmp((char *)win + be(sp + 8), "p") && !strcmp((char *)win + be(sp + 12), "one") && be(sp + 16) == 0);
	CHECK(!strcmp((char *)win + be(sp + 20), "K=v") && be(sp + 24) == 0);
	CHECK(!strcmp((char *)win + be(sp + 28), "executable_path=p") && be(sp + 32) == 0);
	CHECK(be(sp + 8) >= sp + 36 && be(sp + 28) + sizeof "executable_path=p" <= HI);

	/* every room from 0 on: either refused with nothing below the room written, or inside it */
	for (uint64_t room = 0; room <= 256; room++) {
		memset(win, 0xaa, sizeof win);
		s.room = room;
		const int r = guest_start_build(&s, 0x1000, argv, 2, envp, 1, apple, 1, &sp);
		int below = 0;
		for (uint64_t a = 0; a < HI - room; a++)
			below += win[a] != 0xaa;
		CHECK(!below);
		CHECK(r != 0 || sp >= HI - room);
		CHECK(room > 60 || r == -1);
		CHECK(room < 128 || r == 0);
	}
	s.room = 4096;
	static const char *many[GUEST_START_MAX_STRINGS + 1];
	for (int i = 0; i <= GUEST_START_MAX_STRINGS; i++)
		many[i] = "";
	s.room = HI;
	CHECK(guest_start_build(&s, 0, many, GUEST_START_MAX_STRINGS + 1, envp, 0, apple, 0, &sp) == -1);
	CHECK(guest_start_build(&s, 0, many, GUEST_START_MAX_STRINGS, envp, 1, apple, 0, &sp) == -1);
	CHECK(guest_start_build(&s, 0, many, GUEST_START_MAX_STRINGS, envp, 0, apple, 0, &sp) == 0);

	static char text[GUEST_START_APPLE][GUEST_START_APPLE_LEN];
	const char *out[GUEST_START_APPLE];
	static char path[GUEST_START_APPLE_LEN];
	const uint64_t r4[4] = { ~0ull, ~0ull, 0, 0 };
	memset(path, 'x', GUEST_START_APPLE_LEN - 17);
	CHECK(guest_start_apple(text, out, path, HI, 0x1000, r4, 4) == GUEST_START_APPLE);
	CHECK(!strcmp(out[1], "stack_guard=0xffffff00") && !strcmp(out[3], "ptr_munge=0x1"));
	path[GUEST_START_APPLE_LEN - 17] = 'x';
	CHECK(guest_start_apple(text, out, path, HI, 0x1000, r4, 4) == 0);
	if (!fails)
		puts("ok: guest_start unit");
	return fails != 0;
}
