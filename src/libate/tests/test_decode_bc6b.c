/* SPDX-License-Identifier: GPL-3.0-only */
/* BC6H and BC6U two-region blocks (modes 0, 1, 2, 6, 10, 14, 18, 22, 26, 30), built by hand from the
 * Khronos Data Format Specification 1.4 section 20.2. A block is packed field by field from the
 * Table 135 layout strings below (parsed here, independently of the decoder's tables). Each expected
 * half float is the result of the section's pseudocode (offset from E0 and wrap at EPB bits,
 * unquantize, Equation 2 with the 3 bit weights of Table 132, final unquantization), derived in the
 * comment above its case and compared exactly. Table 127 (partitions) and Table 131 (anchors) are
 * spot-checked below, and 100000 random blocks run under ASan and UBSan. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/decode.h"

#define STRIDE 20 /* uint16_t per row: wider than 4 texels, so a stride mix-up shows */
#define ONE 0x3C00
#define PAD 0xDEAD

struct tcase {
	uint8_t mode;
	bool sg;
	uint8_t part, anchor; /* partition number and its Table 131 anchor of the second subset */
	uint16_t v[3][4];     /* stored values: E0 in full, E1..E3 as the field is stored */
	uint8_t idx[16];      /* the anchor texels' indices have their top bit clear */
	uint16_t want[3][16]; /* texel i channel c */
};

/* Table 135 */

static const char *const layout[10] = {
	/* mode 0 */
	"M1..0, G24, B24, B34, R09..0, G09..0, B09..0, R14..0, G34, G23..0, G14..0, "
	"B30, G33..0, B14..0, B31, B23..0, R24..0, B32, R34..0, B33, PB4..0",
	/* mode 1 */
	"M1..0, G25, G34, G35, R06..0, B30, B31, B24, G06..0, B25, B32, G24, B06..0, "
	"B33, B35, B34, R15..0, G23..0, G15..0, G33..0, B15..0, B23..0, R25..0, "
	"R35..0, PB4..0",
	/* mode 2 */
	"M4..0, R09..0, G09..0, B09..0, R14..0, R010, G23..0, G13..0, G010, B30, "
	"G33..0, B13..0, B010, B31, B23..0, R24..0, B32, R34..0, B33, PB4..0",
	/* mode 6 */
	"M4..0, R09..0, G09..0, B09..0, R13..0, R010, G34, G23..0, G14..0, G010, "
	"G33..0, B13..0, B010, B31, B23..0, R23..0, B30, B32, R33..0, G24, B33, "
	"PB4..0",
	/* mode 10 */
	"M4..0, R09..0, G09..0, B09..0, R13..0, R010, B24, G23..0, G13..0, G010, B30, "
	"G33..0, B14..0, B010, B23..0, R23..0, B31, B32, R33..0, B34, B33, PB4..0",
	/* mode 14 */
	"M4..0, R08..0, B24, G08..0, G24, B08..0, B34, R14..0, G34, G23..0, G14..0, "
	"B30, G33..0, B14..0, B31, B23..0, R24..0, B32, R34..0, B33, PB4..0",
	/* mode 18 */
	"M4..0, R07..0, G34, B24, G07..0, B32, G24, B07..0, B33, B34, R15..0, G23..0, "
	"G14..0, B30, G33..0, B14..0, B31, B23..0, R25..0, R35..0, PB4..0",
	/* mode 22 */
	"M4..0, R07..0, B30, B24, G07..0, G25, G24, B07..0, G35, B34, R14..0, G34, "
	"G23..0, G15..0, G33..0, B14..0, B31, B23..0, R24..0, B32, R34..0, B33, "
	"PB4..0",
	/* mode 26 */
	"M4..0, R07..0, B31, B24, G07..0, B25, G24, B07..0, B35, B34, R14..0, G34, "
	"G23..0, G14..0, B30, G33..0, B15..0, B23..0, R24..0, B32, R34..0, B33, "
	"PB4..0",
	/* mode 30 */
	"M4..0, R05..0, G34, B30, B31, B24, G05..0, G25, B25, B32, G24, B05..0, G35, "
	"B33, B35, B34, R15..0, G23..0, G15..0, G33..0, B15..0, B23..0, R25..0, "
	"R35..0, PB4..0",
};

/* Mode ids in layout order; ids 0 and 1 have two mode bits, the others five. */
static const uint8_t layout_id[10] = {0, 1, 2, 6, 10, 14, 18, 22, 26, 30};

static void put(uint8_t b[16], unsigned pos, unsigned bit)
{
	b[pos / 8] |= (uint8_t)(bit << (pos % 8));
}

static unsigned num(const char **s)
{
	unsigned v = 0;
	while (**s >= '0' && **s <= '9')
		v = v * 10 + (unsigned)(*(*s)++ - '0');
	return v;
}

/* Walks the layout string of the mode: a field "X9..0" stores value bits starting with the second
 * number, stepping towards the first; M and PB are the mode and the partition number. */
static void pack(uint8_t b[17], const struct tcase *t)
{
	const char *s = NULL;
	unsigned pos = 0;

	memset(b, 0, 16);
	b[16] = 0xFF; /* a decoder that reads past the block sees ones */
	for (unsigned k = 0; k < 10; k++)
		if (layout_id[k] == t->mode)
			s = layout[k];
	CHECK(s != NULL);
	while (s && *s) {
		unsigned val, ep = 0, hi, lo;
		char ch = *s++;

		if (ch == 'P')
			s++; /* PB */
		if (ch == 'R' || ch == 'G' || ch == 'B')
			ep = (unsigned)(*s++ - '0');
		hi = num(&s);
		lo = hi;
		if (s[0] == '.') {
			s += 2;
			lo = num(&s);
		}
		val = ch == 'M' ? t->mode : ch == 'P' ? t->part : t->v[ch == 'R' ? 0 : ch == 'G' ? 1 : 2][ep];
		for (unsigned j = 0; j <= (hi > lo ? hi - lo : lo - hi); j++)
			put(b, pos++, (val >> (lo < hi ? lo + j : lo - j)) & 1);
		while (*s == ',' || *s == ' ')
			s++;
	}
	CHECK_EQ(pos, 82);
	for (unsigned i = 0; i < 16; i++) {
		unsigned n = (i == 0 || i == t->anchor) ? 2 : 3;
		for (unsigned j = 0; j < n; j++)
			put(b, pos++, (t->idx[i] >> j) & 1);
	}
	CHECK_EQ(pos, 128);
}

static uint16_t img[4 * STRIDE];

static void decode(const uint8_t b[17], bool sg)
{
	for (unsigned i = 0; i < 4 * STRIDE; i++)
		img[i] = PAD;
	CHECK_EQ(ate_decode_bc6_block(b, sg, img, STRIDE), ATE_BC6_OK);
	for (int y = 0; y < 4; y++)
		for (int k = 16; k < STRIDE; k++)
			CHECK_EQ(img[y * STRIDE + k], PAD); /* stride padding untouched */
}

/* Table 127, partitions 0 to 31 (rows of 4 texels; 1 is the second subset) */
static const char *const pic[32] = {
	"0011 0011 0011 0011" /* 0 */,
	"0001 0001 0001 0001" /* 1 */,
	"0111 0111 0111 0111" /* 2 */,
	"0001 0011 0011 0111" /* 3 */,
	"0000 0001 0001 0011" /* 4 */,
	"0011 0111 0111 1111" /* 5 */,
	"0001 0011 0111 1111" /* 6 */,
	"0000 0001 0011 0111" /* 7 */,
	"0000 0000 0001 0011" /* 8 */,
	"0011 0111 1111 1111" /* 9 */,
	"0000 0001 0111 1111" /* 10 */,
	"0000 0000 0001 0111" /* 11 */,
	"0001 0111 1111 1111" /* 12 */,
	"0000 0000 1111 1111" /* 13 */,
	"0000 1111 1111 1111" /* 14 */,
	"0000 0000 0000 1111" /* 15 */,
	"0000 1000 1110 1111" /* 16 */,
	"0111 0001 0000 0000" /* 17 */,
	"0000 0000 1000 1110" /* 18 */,
	"0111 0011 0001 0000" /* 19 */,
	"0011 0001 0000 0000" /* 20 */,
	"0000 1000 1100 1110" /* 21 */,
	"0000 0000 1000 1100" /* 22 */,
	"0111 0011 0011 0001" /* 23 */,
	"0011 0001 0001 0000" /* 24 */,
	"0000 1000 1000 1100" /* 25 */,
	"0110 0110 0110 0110" /* 26 */,
	"0011 0110 0110 1100" /* 27 */,
	"0001 0111 1110 1000" /* 28 */,
	"0000 1111 1111 0000" /* 29 */,
	"0111 0001 1000 1110" /* 30 */,
	"0011 1001 1001 1100" /* 31 */,
};

/* Table 131, the anchor of the second subset of partitions 0 to 31 */
static const uint8_t anchor1[32] = {
	15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,
	15, 2, 8, 2, 2, 8, 8, 15, 2, 8, 2, 2, 8, 8, 2, 2,
};

/* Mode 30 (EPB 6, nothing transformed), all 32 partitions: E0 = 0, E1 = 63 in the first subset and
 * E2 = 63, E3 = 0 in the second, so its ramp runs backwards. 63 is the all ones value and unquantizes
 * to 0xFFFF; weights are 64 for index 7 and 27 for index 3 (Table 132). Non-anchor texels have index 7:
 * (65535 * 31) >> 6 = 0x7BFF in the first subset, 0 in the second. The anchors (texel 0 and the
 * Table 131 one) have 2 bit indices and hold 3: first subset i = (27 * 65535 + 32) >> 6 = 27648,
 * out = (27648 * 31) >> 6 = 0x3450; second subset i = (37 * 65535 + 32) >> 6 = 37887, out =
 * (37887 * 31) >> 6 = 0x47AF. A wrong subset or anchor changes texels and shifts later indices. */
static void test_partitions(void)
{
	struct tcase t = {.mode = 30, .v = {{0, 63, 63, 0}, {0, 63, 63, 0}, {0, 63, 63, 0}}};
	uint8_t b[17];

	for (unsigned p = 0; p < 32; p++) {
		t.part = (uint8_t)p;
		t.anchor = anchor1[p];
		for (unsigned i = 0; i < 16; i++)
			t.idx[i] = (i == 0 || i == t.anchor) ? 3 : 7;
		pack(b, &t);
		decode(b, false);
		for (unsigned i = 0; i < 16; i++) {
			bool two = pic[p][i + i / 4] == '1', anchor = i == 0 || i == t.anchor;
			unsigned want = anchor ? (two ? 0x47AF : 0x3450) : (two ? 0 : 0x7BFF);
			for (unsigned c = 0; c < 3; c++)
				CHECK_EQ(img[(i / 4) * STRIDE + (i % 4) * 4 + c], want);
		}
	}
}

/* Every stored bit set, per mode and format, in partition 1 (second subset is column 3, anchor 15):
 * a bit read from or written to the wrong place loses its 1 and shows. All three channels carry the
 * same value. E0 is all ones (EPB bits, so -1 signed) and E1 to E3 are E0 + (-1) wrapped, equal to
 * each other; texel 1 (index 7, weight 64) is E1 unquantized and finished, texel 0 (anchor, index 3,
 * weight 27) is between E0 and E1, texels 3 and 15 are in the second subset where E2 = E3. */
static const struct {
	uint8_t mode;
	bool sg;
	uint16_t t1, t0, t3, t15;
} ones[20] = {
	{0, false, 0x7BD1, 0x7BEC, 0x7BD1, 0x7BD1},
	{0, true, 0x809B, 0x8077, 0x809B, 0x809B},
	{1, false, 0x7A8C, 0x7B62, 0x7A8C, 0x7A8C},
	{1, true, 0x84D8, 0x83B9, 0x84D8, 0x84D8},
	{2, false, 0x7BE8, 0x7BF5, 0x7BE8, 0x7BE8},
	{2, true, 0x804D, 0x803B, 0x804D, 0x804D},
	{6, false, 0x7BE8, 0x7BF5, 0x7BE8, 0x7BE8},
	{6, true, 0x804D, 0x803B, 0x804D, 0x804D},
	{10, false, 0x7BE8, 0x7BF5, 0x7BE8, 0x7BE8},
	{10, true, 0x804D, 0x803B, 0x804D, 0x804D},
	{14, false, 0x7BA3, 0x7BD8, 0x7BA3, 0x7BA3},
	{14, true, 0x8136, 0x80EE, 0x8136, 0x8136},
	{18, false, 0x7B46, 0x7BB1, 0x7B46, 0x7B46},
	{18, true, 0x826C, 0x81DC, 0x826C, 0x826C},
	{22, false, 0x7B46, 0x7BB1, 0x7B46, 0x7B46},
	{22, true, 0x826C, 0x81DC, 0x826C, 0x826C},
	{26, false, 0x7B46, 0x7BB1, 0x7B46, 0x7B46},
	{26, true, 0x826C, 0x81DC, 0x826C, 0x826C},
	{30, false, 0x7BFF, 0x7BFF, 0x7BFF, 0x7BFF},
	{30, true, 0x85D0, 0x85D0, 0x85D0, 0x85D0},
};

static void test_all_ones(void)
{
	struct tcase t = {.part = 1, .anchor = 15};
	uint8_t b[17];

	for (unsigned i = 0; i < 16; i++)
		t.idx[i] = (i == 0 || i == 15) ? 3 : 7;
	for (unsigned k = 0; k < 20; k++) {
		t.mode = ones[k].mode;
		memset(t.v, 0xFF, sizeof t.v);
		pack(b, &t);
		decode(b, ones[k].sg);
		for (unsigned c = 0; c < 3; c++) {
			CHECK_EQ(img[c + 4], ones[k].t1);
			CHECK_EQ(img[c], ones[k].t0);
			CHECK_EQ(img[c + 12], ones[k].t3);
			CHECK_EQ(img[3 * STRIDE + 12 + c], ones[k].t15);
		}
	}
}

/* Random blocks, 100000 of them with the mode field cycling through all 32 values: the status follows
 * the mode bits (reserved only for 19, 23, 27, 31), nothing outside the 4 x 4 texels is written (the
 * buffer is exactly sized, for ASan, and the padding keeps its marker), alpha is 1.0, and a
 * two-region texel is a finite half of the right sign. */
static void test_fuzz(void)
{
	const size_t words = 3 * STRIDE + 16;
	uint16_t *o = malloc(words * sizeof *o);
	uint64_t x = 0x9E3779B97F4A7C15ull;
	unsigned seen[32] = {0};
	uint8_t b[17];

	CHECK(o != NULL);
	if (!o)
		return;
	for (unsigned n = 0; n < 100000; n++) {
		for (unsigned i = 0; i < 16; i++) {
			x ^= x << 13;
			x ^= x >> 7;
			x ^= x << 17;
			b[i] = (uint8_t)(x >> 24);
		}
		b[0] = (uint8_t)((b[0] & 0xE0) | (n % 32));
		seen[b[0] & 31]++;
		for (unsigned s = 0; s < 2; s++) {
			for (size_t i = 0; i < words; i++)
				o[i] = PAD;
			bool reserved = (b[0] & 3) == 3 && (b[0] & 31) != 3 && (b[0] & 31) != 7 &&
					(b[0] & 31) != 11 && (b[0] & 31) != 15;
			CHECK_EQ(ate_decode_bc6_block(b, s, o, STRIDE), reserved ? ATE_BC6_RESERVED : ATE_BC6_OK);
			for (unsigned y = 0; y < 4; y++)
				for (unsigned k = 0; k < STRIDE && y * STRIDE + k < words; k++) {
					uint16_t v = o[y * STRIDE + k];
					if (k >= 16) {
						CHECK_EQ(v, PAD);
					} else if (k % 4 == 3) {
						CHECK_EQ(v, ONE);
					} else if ((b[0] & 3) != 3) {
						CHECK((v & 0x7FFF) <= 0x7BFF);
						CHECK(s || !(v & 0x8000));
					}
				}
		}
	}
	for (unsigned m = 0; m < 32; m++)
		CHECK(seen[m] >= 3125);
	free(o);
}

int main(void)
{
	test_partitions();
	test_all_ones();
	test_fuzz();
	CHECK_DONE();
}
