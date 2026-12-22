/* SPDX-License-Identifier: GPL-3.0-only */
/* BC6H and BC6U two-region blocks (modes 0, 1, 2, 6, 10, 14, 18, 22, 26, 30). The vectors are
 * generated from the tables of the Khronos Data Format Specification 1.4 section 20.2 by a script
 * that is independent of the decoder's output. A block is packed field by field from the
 * Table 135 layout strings below (parsed here, independently of the decoder's tables). Each expected
 * half float is the result of the section's pseudocode (offset from E0 and wrap at EPB bits,
 * unquantize, Equation 2 with the 3 bit weights of Table 132, final unquantization), derived in the
 * comment above its case and compared exactly. Table 127 (partitions) and Table 131 (anchors) are
 * spot-checked below, and 100000 random blocks are decoded (under ASan and UBSan only in a manual
 * sanitizer build: the CMake target sets no such flags). */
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

static const struct tcase tcases[] = {

	/* Mode 0 unsigned, partition 5 (anchor 15). Stored: E0 = (331, 1023, 0); the other three are deltas from E0 of widths (5, 5, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [331, 329, 335, 343], G [1023, 0, 1, 9], B [0, 1011, 1019, 1010].
	 * Unquantized (EPB 10): R [21216, 21088, 21472, 21984], G [65535, 0, 96, 608], B [0, 64736, 65248, 64672]. */
	{0, false, 5, 15,
	 {{331, 30, 4, 12}, {1023, 1, 2, 10}, {0, 19, 27, 18}},
	 {0, 3, 0, 1, 6, 6, 1, 3, 1, 6, 0, 1, 3, 0, 6, 0},
	 {
	  {0x2824, 0x280A, 0x28A0, 0x28C3, 0x27EF, 0x2975, 0x28C3, 0x2909, 0x281B, 0x2975, 0x28A0, 0x28C3, 0x2909, 0x28A0, 0x2975, 0x28A0},
	  {0x7BFF, 0x47AF, 0x002E, 0x0051, 0x1170, 0x0103, 0x0051, 0x0097, 0x6A8F, 0x0103, 0x002E, 0x0051, 0x0097, 0x002E, 0x0103, 0x002E},
	  {0x0000, 0x33AC, 0x7B74, 0x7B4D, 0x6943, 0x7A84, 0x7B4D, 0x7AFE, 0x1139, 0x7A84, 0x7B74, 0x7B4D, 0x7AFE, 0x7B74, 0x7A84, 0x7B74},
	 }},
	/* Mode 0 signed, partition 12 (anchor 15). Stored: E0 = (999, 512, 511); the other three are deltas from E0 of widths (5, 5, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [-25, -18, -24, -40], G [-512, 500, 505, 509], B [511, -512, -510, -511].
	 * Unquantized (EPB 10): R [-1632, -1184, -1568, -2592], G [-32767, 32032, 32352, 32608], B [32767, -32767, -32672, -32767]. */
	{0, true, 12, 15,
	 {{999, 7, 1, 17}, {512, 20, 25, 29}, {511, 1, 3, 2}},
	 {0, 2, 1, 3, 5, 1, 1, 0, 3, 7, 6, 5, 7, 7, 5, 0},
	 {
	  {0x862D, 0x85B2, 0x85EF, 0x8791, 0x84F5, 0x867A, 0x867A, 0x85EF, 0x8791, 0x89CF, 0x8943, 0x88B8, 0x89CF, 0x89CF, 0x88B8, 0x85EF},
	  {0xFBFF, 0xB707, 0xD983, 0x7AD5, 0x343F, 0x7A8F, 0x7A8F, 0x7A6D, 0x7AD5, 0x7B65, 0x7B42, 0x7B1F, 0x7B65, 0x7B65, 0x7B1F, 0x7A6D},
	  {0x7BFF, 0x3640, 0x591F, 0xFBC9, 0xB640, 0xFBAF, 0xFBAF, 0xFBA3, 0xFBC9, 0xFBFF, 0xFBF2, 0xFBE4, 0xFBFF, 0xFBFF, 0xFBE4, 0xFBA3},
	 }},
	/* Mode 1 unsigned, partition 17 (anchor 2). Stored: E0 = (31, 127, 0); the other three are deltas from E0 of widths (6, 6, 6)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [31, 17, 42, 11], G [127, 14, 4, 3], B [0, 97, 127, 120].
	 * Unquantized (EPB 7): R [16128, 8960, 21760, 5888], G [65535, 7424, 2304, 1792], B [0, 49920, 65535, 61696]. */
	{1, false, 17, 2,
	 {{31, 50, 11, 44}, {127, 15, 5, 4}, {0, 33, 63, 56}},
	 {1, 7, 0, 1, 1, 6, 2, 5, 2, 7, 6, 0, 1, 5, 5, 5},
	 {
	  {0x1C9B, 0x0B24, 0x292C, 0x24F2, 0x1C9B, 0x12DC, 0x1AB3, 0x1396, 0x1AB3, 0x10F4, 0x12DC, 0x1E84, 0x1C9B, 0x14C4, 0x14C4, 0x14C4},
	  {0x6C89, 0x0364, 0x045C, 0x0439, 0x6C89, 0x1D82, 0x5D12, 0x03A9, 0x5D12, 0x0E0C, 0x1D82, 0x7BFF, 0x6C89, 0x2CF8, 0x2CF8, 0x2CF8},
	  {0x0D48, 0x74BC, 0x7BFF, 0x7AF9, 0x0D48, 0x512B, 0x1A90, 0x76C7, 0x1A90, 0x5E74, 0x512B, 0x0000, 0x0D48, 0x43E3, 0x43E3, 0x43E3},
	 }},
	/* Mode 1 signed, partition 24 (anchor 2). Stored: E0 = (76, 64, 63); the other three are deltas from E0 of widths (6, 6, 6)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [-52, -21, 49, 63], G [-64, 36, 53, 37], B [63, -48, -35, -53].
	 * Unquantized (EPB 7): R [-26880, -11008, 25344, 32767], G [-32767, 18688, 27392, 19200], B [32767, -24832, -18176, -27392]. */
	{1, true, 24, 2,
	 {{76, 31, 37, 51}, {64, 36, 53, 37}, {63, 17, 30, 12}},
	 {1, 0, 0, 7, 4, 6, 5, 0, 7, 5, 2, 1, 7, 0, 3, 4},
	 {
	  {0xDD45, 0xE5B8, 0x5FE8, 0x7BFF, 0xC2FE, 0xB21A, 0xBA8C, 0x5FE8, 0xA9A8, 0xBA8C, 0xD4D3, 0x63DB, 0xA9A8, 0xE5B8, 0xCC61, 0xC2FE},
	  {0xE09D, 0xFBFF, 0x67A8, 0x48A8, 0x8B6D, 0x2B56, 0x0FF4, 0x67A8, 0x46B8, 0x0FF4, 0xC53B, 0x634C, 0x46B8, 0xFBFF, 0xA9D9, 0x8B6D},
	  {0x5D58, 0x7BFF, 0xC4C8, 0xE7A8, 0x8203, 0xBF51, 0xA0AA, 0xC4C8, 0xDDF8, 0xA0AA, 0x3EB1, 0xC9AF, 0xDDF8, 0x7BFF, 0x200A, 0x8203},
	 }},
	/* Mode 2 unsigned, partition 26 (anchor 2). Stored: E0 = (264, 2047, 0); the other three are deltas from E0 of widths (5, 4, 4)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [264, 255, 271, 276], G [2047, 5, 4, 6], B [0, 2042, 2047, 2046].
	 * Unquantized (EPB 11): R [8464, 8176, 8688, 8848], G [65535, 176, 144, 208], B [0, 65360, 65535, 65488]. */
	{2, false, 26, 2,
	 {{264, 23, 7, 12}, {2047, 6, 5, 7}, {0, 10, 15, 14}},
	 {0, 2, 2, 4, 6, 5, 6, 3, 2, 1, 2, 2, 3, 3, 0, 7},
	 {
	  {0x1003, 0x1086, 0x1086, 0x0FB3, 0x0F8C, 0x10A7, 0x10B3, 0x0FC9, 0x0FDC, 0x107B, 0x1086, 0x0FDC, 0x0FC9, 0x1091, 0x1070, 0x0F78},
	  {0x7BFF, 0x004E, 0x004E, 0x3480, 0x11B9, 0x005C, 0x0060, 0x47D3, 0x5937, 0x004A, 0x004E, 0x5937, 0x47D3, 0x0052, 0x0045, 0x0055},
	  {0x0000, 0x7BF9, 0x7BF9, 0x477E, 0x6A46, 0x7BEF, 0x7BEC, 0x342C, 0x22C8, 0x7BFC, 0x7BF9, 0x22C8, 0x342C, 0x7BF5, 0x7BFF, 0x7BAA},
	 }},
	/* Mode 2 signed, partition 1 (anchor 15). Stored: E0 = (1702, 1024, 1023); the other three are deltas from E0 of widths (5, 4, 4)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [-346, -360, -341, -338], G [-1024, 1016, 1018, 1022], B [1023, -1020, -1024, -1024].
	 * Unquantized (EPB 11): R [-11088, -11536, -10928, -10832], G [-32767, 32528, 32592, 32720], B [32767, -32656, -32767, -32767]. */
	{2, true, 1, 15,
	 {{1702, 18, 5, 8}, {1024, 8, 10, 14}, {1023, 5, 1, 1}},
	 {1, 2, 0, 7, 6, 6, 6, 6, 1, 7, 6, 0, 3, 1, 3, 3},
	 {
	  {0xAA32, 0xAA6F, 0xA9F5, 0xA8FD, 0xAB6A, 0xAB6A, 0xAB6A, 0xA90A, 0xAA32, 0xABA7, 0xAB6A, 0xA95A, 0xAAAC, 0xAA32, 0xAAAC, 0xA932},
	  {0xD93F, 0xB680, 0xFBFF, 0x7BD1, 0x5858, 0x5858, 0x5858, 0x7BC0, 0xD93F, 0x7B17, 0x5858, 0x7B55, 0x93C1, 0xD93F, 0x93C1, 0x7B89},
	  {0x592E, 0x365E, 0x7BFF, 0xFBFF, 0xD8C3, 0xD8C3, 0xD8C3, 0xFBFF, 0x592E, 0xFB93, 0xD8C3, 0xFBFF, 0x138D, 0x592E, 0x138D, 0xFBFF},
	 }},
	/* Mode 6 unsigned, partition 31 (anchor 2). Stored: E0 = (332, 2047, 0); the other three are deltas from E0 of widths (4, 5, 4)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [332, 333, 337, 325], G [2047, 2, 2047, 1], B [0, 2040, 2041, 2047].
	 * Unquantized (EPB 11): R [10640, 10672, 10800, 10416], G [65535, 80, 65535, 48], B [0, 65296, 65328, 65535]. */
	{6, false, 31, 2,
	 {{332, 1, 5, 9}, {2047, 3, 0, 2}, {0, 8, 9, 15}},
	 {1, 0, 1, 3, 6, 2, 4, 5, 5, 7, 1, 1, 7, 7, 7, 7},
	 {
	  {0x1424, 0x1421, 0x1455, 0x1420, 0x13CF, 0x1426, 0x142A, 0x13E9, 0x13E9, 0x1431, 0x1424, 0x1455, 0x13B5, 0x13B5, 0x1431, 0x1431},
	  {0x6A94, 0x7BFF, 0x6A92, 0x47B9, 0x1183, 0x592A, 0x3466, 0x22F0, 0x22F0, 0x0026, 0x6A94, 0x6A92, 0x0017, 0x0017, 0x0026, 0x0026},
	  {0x115F, 0x0000, 0x7BA9, 0x7BC5, 0x7BF1, 0x22BF, 0x476C, 0x7BE3, 0x7BE3, 0x7B8B, 0x115F, 0x7BA9, 0x7BFF, 0x7BFF, 0x7B8B, 0x7B8B},
	 }},
	/* Mode 6 signed, partition 6 (anchor 15). Stored: E0 = (638, 1024, 1023); the other three are deltas from E0 of widths (4, 5, 4)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [638, 639, 640, 639], G [-1024, 1018, 1015, 1016], B [1023, -1020, -1022, -1023].
	 * Unquantized (EPB 11): R [20432, 20464, 20496, 20464], G [-32767, 32592, 32496, 32528], B [32767, -32656, -32720, -32767]. */
	{6, true, 6, 15,
	 {{638, 1, 2, 1}, {1024, 26, 23, 24}, {1023, 5, 3, 2}},
	 {0, 3, 5, 2, 0, 4, 1, 4, 5, 2, 5, 3, 5, 3, 3, 3},
	 {
	  {0x4D51, 0x4D5F, 0x4D67, 0x4D86, 0x4D51, 0x4D63, 0x4D8B, 0x4D7E, 0x4D67, 0x4D86, 0x4D79, 0x4D82, 0x4D79, 0x4D82, 0x4D82, 0x4D82},
	  {0xFBFF, 0x93A7, 0x35C5, 0x7B01, 0xFBFF, 0x12FE, 0x7AFD, 0x7B0A, 0x35C5, 0x7B01, 0x7B0E, 0x7B06, 0x7B0E, 0x7B06, 0x7B06, 0x7B06},
	  {0x7BFF, 0x138D, 0xB5F2, 0xFBDE, 0x7BFF, 0x9322, 0xFBD8, 0xFBEB, 0xB5F2, 0xFBDE, 0xFBF2, 0xFBE4, 0xFBF2, 0xFBE4, 0xFBE4, 0xFBE4},
	 }},
	/* Mode 10 unsigned, partition 2 (anchor 15). Stored: E0 = (1675, 2047, 0); the other three are deltas from E0 of widths (4, 4, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [1675, 1681, 1670, 1671], G [2047, 2, 2047, 6], B [0, 2039, 2032, 2047].
	 * Unquantized (EPB 11): R [53616, 53808, 53456, 53488], G [65535, 80, 65535, 208], B [0, 65264, 65040, 65535]. */
	{10, false, 2, 15,
	 {{1675, 6, 11, 12}, {2047, 3, 0, 7}, {0, 23, 16, 31}},
	 {0, 4, 7, 4, 3, 5, 7, 5, 5, 1, 3, 1, 3, 7, 3, 1},
	 {
	  {0x6572, 0x652D, 0x6534, 0x652D, 0x6599, 0x652F, 0x6534, 0x652F, 0x65B5, 0x6527, 0x652B, 0x6527, 0x6599, 0x6534, 0x652B, 0x6527},
	  {0x7BFF, 0x348A, 0x0064, 0x348A, 0x47BF, 0x2328, 0x0064, 0x2328, 0x22FB, 0x6A9D, 0x47DA, 0x6A9D, 0x47BF, 0x0064, 0x47DA, 0x6A9D},
	  {0x0000, 0x7B9A, 0x7BFF, 0x7B9A, 0x3418, 0x7BBC, 0x7BFF, 0x7BBC, 0x58C1, 0x7B31, 0x7B74, 0x7B31, 0x3418, 0x7BFF, 0x7B74, 0x7B31},
	 }},
	/* Mode 10 signed, partition 9 (anchor 15). Stored: E0 = (418, 1024, 1023); the other three are deltas from E0 of widths (4, 4, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [418, 425, 411, 417], G [-1024, 1017, 1021, 1016], B [1023, -1012, -1021, -1014].
	 * Unquantized (EPB 11): R [13392, 13616, 13168, 13360], G [-32767, 32560, 32688, 32528], B [32767, -32400, -32688, -32464]. */
	{10, true, 9, 15,
	 {{418, 7, 9, 15}, {1024, 9, 13, 8}, {1023, 13, 4, 11}},
	 {1, 1, 6, 3, 7, 2, 6, 5, 1, 6, 7, 6, 1, 2, 2, 2},
	 {
	  {0x32CC, 0x32CC, 0x3274, 0x3222, 0x3386, 0x3208, 0x3274, 0x325A, 0x31EE, 0x3274, 0x328E, 0x3274, 0x31EE, 0x3208, 0x3208, 0x3208},
	  {0xD93B, 0xD93B, 0x7B2D, 0x7B71, 0x7B36, 0x7B86, 0x7B2D, 0x7B43, 0x7B9D, 0x7B2D, 0x7B17, 0x7B2D, 0x7B9D, 0x7B86, 0x7B86, 0x7B86},
	  {0x5951, 0x5951, 0xFAF7, 0xFB56, 0xFA9B, 0xFB75, 0xFAF7, 0xFB16, 0xFB93, 0xFAF7, 0xFAD9, 0xFAF7, 0xFB93, 0xFB75, 0xFB75, 0xFB75},
	 }},
	/* Mode 14 unsigned, partition 12 (anchor 15). Stored: E0 = (14, 511, 0); the other three are deltas from E0 of widths (5, 5, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [14, 18, 0, 10], G [511, 8, 3, 3], B [0, 506, 499, 511].
	 * Unquantized (EPB 9): R [1856, 2368, 0, 1344], G [65535, 1088, 448, 448], B [0, 64832, 63936, 65535]. */
	{14, false, 12, 15,
	 {{14, 4, 18, 28}, {511, 9, 4, 4}, {0, 26, 19, 31}},
	 {3, 5, 2, 2, 0, 0, 1, 2, 6, 3, 3, 0, 4, 3, 4, 3},
	 {
	  {0x03EB, 0x0435, 0x03C8, 0x00B7, 0x0383, 0x0000, 0x005B, 0x00B7, 0x022F, 0x0112, 0x0112, 0x0000, 0x0178, 0x0112, 0x0178, 0x0112},
	  {0x488D, 0x245A, 0x59B3, 0x00D9, 0x7BFF, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9, 0x00D9},
	  {0x33C0, 0x582A, 0x2280, 0x79D2, 0x0000, 0x78F9, 0x7965, 0x79D2, 0x7B92, 0x7A3F, 0x7A3F, 0x78F9, 0x7AB8, 0x7A3F, 0x7AB8, 0x7A3F},
	 }},
	/* Mode 14 signed, partition 19 (anchor 2). Stored: E0 = (391, 256, 255); the other three are deltas from E0 of widths (5, 5, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [-121, -135, -111, -113], G [-256, 253, 250, 244], B [255, -244, -250, -246].
	 * Unquantized (EPB 9): R [-15552, -17344, -14272, -14528], G [-32767, 32448, 32064, 31296], B [32767, -31296, -32064, -31552]. */
	{14, true, 19, 2,
	 {{391, 18, 10, 8}, {256, 29, 26, 20}, {255, 13, 7, 11}},
	 {3, 6, 2, 2, 0, 7, 2, 0, 2, 2, 2, 7, 1, 0, 5, 7},
	 {
	  {0xBDB6, 0xB6D7, 0xB647, 0xB647, 0xBADA, 0xC1A2, 0xB647, 0xB602, 0xBCC2, 0xBCC2, 0xBCC2, 0xB6FA, 0xBBCE, 0xBADA, 0xBFB9, 0xC1A2},
	  {0x93E1, 0x76D6, 0x7884, 0x7884, 0xFBFF, 0x7ACA, 0x7884, 0x7956, 0xB696, 0xB696, 0xB696, 0x766E, 0xD94A, 0xFBFF, 0x3561, 0x7ACA},
	  {0x15B8, 0xF7AB, 0xF8CA, 0xF8CA, 0x7BFF, 0xF66E, 0xF8CA, 0xF956, 0x37D0, 0x37D0, 0x37D0, 0xF766, 0x59E7, 0x7BFF, 0xB23F, 0xF66E},
	 }},
	/* Mode 18 unsigned, partition 1 (anchor 15). Stored: E0 = (200, 255, 0); the other three are deltas from E0 of widths (6, 5, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [200, 185, 206, 192], G [255, 0, 6, 5], B [0, 241, 248, 243].
	 * Unquantized (EPB 8): R [51328, 47488, 52864, 49280], G [65535, 0, 1664, 1408], B [0, 61824, 63616, 62336]. */
	{18, false, 1, 15,
	 {{200, 49, 6, 56}, {255, 1, 7, 6}, {0, 17, 24, 19}},
	 {3, 0, 1, 7, 5, 3, 4, 7, 7, 3, 4, 3, 7, 2, 6, 1},
	 {
	  {0x5E0D, 0x611E, 0x6018, 0x5D3E, 0x5BE5, 0x5E0D, 0x5CEA, 0x5D3E, 0x59DA, 0x5E0D, 0x5CEA, 0x6129, 0x59DA, 0x5F12, 0x5ADF, 0x6311},
	  {0x47AF, 0x7BFF, 0x6A8F, 0x02AA, 0x22E0, 0x47AF, 0x3450, 0x02AA, 0x0000, 0x47AF, 0x3450, 0x02F1, 0x0000, 0x591F, 0x1170, 0x0314},
	  {0x3159, 0x0000, 0x1073, 0x75F2, 0x5413, 0x3159, 0x43A0, 0x75F2, 0x74FA, 0x3159, 0x43A0, 0x7758, 0x74FA, 0x20E6, 0x6486, 0x7806},
	 }},
	/* Mode 18 signed, partition 8 (anchor 15). Stored: E0 = (100, 128, 127); the other three are deltas from E0 of widths (6, 5, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [100, -128, 120, 104], G [-128, 119, 125, 114], B [127, -124, -120, -120].
	 * Unquantized (EPB 8): R [25728, -32767, 30848, 26752], G [-32767, 30592, 32128, 29312], B [32767, -31872, -30848, -30848]. */
	{18, true, 8, 15,
	 {{100, 28, 20, 4}, {128, 23, 29, 18}, {127, 5, 9, 9}},
	 {1, 2, 5, 2, 4, 2, 7, 3, 1, 6, 7, 2, 3, 2, 6, 2},
	 {
	  {0x423B, 0x231A, 0xBDBD, 0x231A, 0x9E9C, 0x231A, 0xFBFF, 0x03F9, 0x423B, 0xDCDE, 0xFBFF, 0x7060, 0x03F9, 0x231A, 0x676A, 0x7060},
	  {0xDA47, 0xB88F, 0x3054, 0xB88F, 0x0E9D, 0xB88F, 0x73C4, 0x96D8, 0xDA47, 0x520C, 0x73C4, 0x7694, 0x96D8, 0xB88F, 0x706B, 0x7694},
	  {0x5999, 0x3733, 0xB3D0, 0x3733, 0x916A, 0x3733, 0xF89C, 0x14CD, 0x5999, 0xD636, 0xF89C, 0xF4BC, 0x14CD, 0x3733, 0xF4BC, 0xF4BC},
	 }},
	/* Mode 22 unsigned, partition 22 (anchor 8). Stored: E0 = (86, 255, 0); the other three are deltas from E0 of widths (5, 6, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [86, 99, 92, 97], G [255, 4, 13, 22], B [0, 250, 241, 254].
	 * Unquantized (EPB 8): R [22144, 25472, 23680, 24960], G [65535, 1152, 3456, 5760], B [0, 64128, 61824, 65152]. */
	{22, false, 22, 8,
	 {{86, 13, 6, 11}, {255, 5, 14, 23}, {0, 26, 17, 30}},
	 {3, 0, 6, 5, 4, 1, 1, 3, 1, 1, 4, 4, 0, 2, 4, 2},
	 {
	  {0x2C8E, 0x29E6, 0x2F4F, 0x2E6C, 0x2D89, 0x2AC8, 0x2AC8, 0x2C8E, 0x2D25, 0x2AC8, 0x2D89, 0x2D89, 0x2CCE, 0x2D7C, 0x2D89, 0x2BAB},
	  {0x489A, 0x7BFF, 0x134F, 0x2471, 0x3592, 0x6ADD, 0x6ADD, 0x489A, 0x0726, 0x6ADD, 0x3592, 0x3592, 0x068A, 0x07C3, 0x3592, 0x59BC},
	  {0x3330, 0x0000, 0x6845, 0x5735, 0x4625, 0x1110, 0x1110, 0x3330, 0x75DC, 0x1110, 0x4625, 0x4625, 0x74FA, 0x76BF, 0x4625, 0x2220},
	 }},
	/* Mode 22 signed, partition 29 (anchor 8). Stored: E0 = (209, 128, 127); the other three are deltas from E0 of widths (5, 6, 5)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [-47, -34, -52, -50], G [-128, 116, 124, 112], B [127, -125, -128, -116].
	 * Unquantized (EPB 8): R [-12160, -8832, -13440, -12928], G [-32767, 29824, 31872, 28800], B [32767, -32128, -32767, -29824]. */
	{22, true, 29, 8,
	 {{209, 13, 27, 29}, {128, 52, 60, 48}, {127, 4, 1, 13}},
	 {3, 5, 1, 4, 0, 2, 6, 1, 0, 0, 1, 4, 1, 3, 1, 4},
	 {
	  {0xA8B3, 0xA4F6, 0xAC3E, 0xA6BC, 0xB2DC, 0xB250, 0xB131, 0xB296, 0xB2DC, 0xB2DC, 0xB296, 0xB1BD, 0xAC3E, 0xA8B3, 0xAC3E, 0xA6BC},
	  {0x9812, 0x2E3E, 0xDAB0, 0x0CEF, 0x789C, 0x7557, 0x6E9E, 0x76F9, 0x789C, 0x789C, 0x76F9, 0x71E3, 0xDAB0, 0x9812, 0xDAB0, 0x0CEF},
	  {0x1464, 0xB482, 0x5976, 0x91F9, 0xFBFF, 0xF8DC, 0xF26D, 0xFA6D, 0xFBFF, 0xFBFF, 0xFA6D, 0xF58F, 0x5976, 0x1464, 0x5976, 0x91F9},
	 }},
	/* Mode 26 unsigned, partition 31 (anchor 2). Stored: E0 = (220, 255, 0); the other three are deltas from E0 of widths (5, 5, 6)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [220, 223, 234, 220], G [255, 14, 0, 12], B [0, 250, 241, 231].
	 * Unquantized (EPB 8): R [56448, 57216, 60032, 56448], G [65535, 3712, 0, 3200], B [0, 64128, 61824, 59264]. */
	{26, false, 31, 2,
	 {{220, 3, 14, 0}, {255, 15, 1, 13}, {0, 58, 49, 39}},
	 {2, 0, 3, 1, 2, 4, 0, 2, 3, 4, 4, 3, 4, 7, 2, 4},
	 {
	  {0x6B36, 0x6ACE, 0x6EB9, 0x70A1, 0x6FAD, 0x6BA5, 0x6ACE, 0x6FAD, 0x6EB9, 0x6BA5, 0x6BA5, 0x6EB9, 0x6DAA, 0x6ACE, 0x6B36, 0x6BA5},
	  {0x5B19, 0x7BFF, 0x028D, 0x00D9, 0x01B3, 0x385F, 0x7BFF, 0x01B3, 0x028D, 0x385F, 0x385F, 0x028D, 0x0380, 0x060E, 0x5B19, 0x385F},
	  {0x2220, 0x0000, 0x72EE, 0x744B, 0x739D, 0x4625, 0x0000, 0x739D, 0x72EE, 0x4625, 0x4625, 0x72EE, 0x722D, 0x7022, 0x2220, 0x4625},
	 }},
	/* Mode 26 signed, partition 6 (anchor 15). Stored: E0 = (88, 128, 127); the other three are deltas from E0 of widths (5, 5, 6)
	 * Endpoints after the offset and wrap, per channel E0..E3: R [88, 81, 88, 87], G [-128, 113, 112, 112], B [127, 127, -126, -99].
	 * Unquantized (EPB 8): R [22656, 20864, 22656, 22400], G [-32767, 29056, 28800, 28800], B [32767, 32767, -32384, -25472]. */
	{26, true, 6, 15,
	 {{88, 25, 0, 31}, {128, 17, 16, 16}, {127, 0, 3, 30}},
	 {3, 7, 3, 7, 1, 6, 7, 6, 4, 3, 3, 5, 3, 2, 6, 1},
	 {
	  {0x52DF, 0x4EF4, 0x52DF, 0x54C4, 0x54C7, 0x4FE8, 0x54C4, 0x54E6, 0x51D0, 0x5553, 0x5553, 0x5509, 0x5553, 0x5576, 0x54E6, 0x5599},
	  {0x994C, 0x6DF4, 0x994C, 0x6CFC, 0xDB18, 0x4D0D, 0x6CFC, 0x6CFC, 0x0B41, 0x6CFC, 0x6CFC, 0x6CFC, 0x6CFC, 0x6CFC, 0x6CFC, 0x6CFC},
	  {0x7BFF, 0x7BFF, 0x7BFF, 0xE064, 0x7BFF, 0x7BFF, 0xE064, 0xE411, 0x7BFF, 0xEF83, 0xEF83, 0xE7BF, 0xEF83, 0xF330, 0xE411, 0xF6DE},
	 }},
	/* Mode 30 unsigned, partition 16 (anchor 15). Stored: E0 = (62, 63, 0); the other three are raw 6 bit values
	 * Endpoints after the offset and wrap, per channel E0..E3: R [62, 3, 53, 8], G [63, 63, 40, 47], B [0, 0, 27, 10].
	 * Unquantized (EPB 6): R [64000, 3584, 54784, 8704], G [65535, 65535, 41472, 48640], B [0, 0, 28160, 10752]. */
	{30, false, 16, 15,
	 {{62, 3, 53, 8}, {63, 63, 40, 47}, {0, 0, 27, 10}},
	 {0, 1, 6, 4, 3, 4, 0, 7, 2, 2, 4, 7, 0, 4, 5, 1},
	 {
	  {0x7918, 0x6904, 0x16DB, 0x3701, 0x42DF, 0x3701, 0x7918, 0x06C8, 0x4F22, 0x4F22, 0x3540, 0x06C8, 0x67A8, 0x3540, 0x28FD, 0x5B65},
	  {0x7BFF, 0x7BFF, 0x7BFF, 0x7BFF, 0x5430, 0x7BFF, 0x7BFF, 0x7BFF, 0x5248, 0x5248, 0x564F, 0x7BFF, 0x4E78, 0x564F, 0x5837, 0x5060},
	  {0x0000, 0x0000, 0x0000, 0x0000, 0x2762, 0x0000, 0x0000, 0x0000, 0x2C04, 0x2C04, 0x223D, 0x0000, 0x3548, 0x223D, 0x1D9B, 0x30A6},
	 }},
	/* Mode 30 signed, partition 23 (anchor 15). Stored: E0 = (62, 63, 0); the other three are raw 6 bit values
	 * Endpoints after the offset and wrap, per channel E0..E3: R [-2, -1, -29, 20], G [-1, -1, -3, -8], B [0, 0, 22, 11].
	 * Unquantized (EPB 6): R [-2560, -1536, -30208, 20992], G [-1536, -1536, -3584, -8704], B [0, 0, 23040, 11776]. */
	{30, true, 23, 15,
	 {{62, 63, 35, 20}, {63, 63, 61, 56}, {0, 0, 22, 11}},
	 {0, 5, 6, 1, 7, 4, 3, 3, 0, 1, 4, 1, 2, 6, 0, 2},
	 {
	  {0x89B0, 0x18F2, 0x3431, 0xD711, 0x85D0, 0x8772, 0xA093, 0xA093, 0x89B0, 0x8924, 0x824D, 0xD711, 0x8899, 0x865B, 0x89B0, 0xBBD2},
	  {0x85D0, 0x9B7D, 0x9E36, 0x9049, 0x85D0, 0x85D0, 0x95BC, 0x95BC, 0x85D0, 0x85D0, 0x98C3, 0x9049, 0x85D0, 0x85D0, 0x85D0, 0x9303},
	  {0x0000, 0x388D, 0x328E, 0x5131, 0x0000, 0x0000, 0x4534, 0x4534, 0x0000, 0x0000, 0x3E8B, 0x5131, 0x0000, 0x0000, 0x0000, 0x4B33},
	 }},
};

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

static void test_blocks(void)
{
	uint8_t b[17];

	for (unsigned t = 0; t < sizeof tcases / sizeof tcases[0]; t++) {
		pack(b, &tcases[t]);
		decode(b, tcases[t].sg);
		for (int y = 0; y < 4; y++)
			for (int x = 0; x < 4; x++) {
				const uint16_t *p = img + y * STRIDE + x * 4;
				for (int c = 0; c < 3; c++)
					CHECK_EQ(p[c], tcases[t].want[c][x + 4 * y]);
				CHECK_EQ(p[3], ONE);
			}
	}
}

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
	test_blocks();
	test_partitions();
	test_all_ones();
	test_fuzz();
	CHECK_DONE();
}
