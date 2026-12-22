/* SPDX-License-Identifier: GPL-3.0-only */
/* BC6H and BC6U one-region blocks (modes 3, 7, 11, 15) built by hand from the Khronos Data Format
 * Specification 1.4 section 20.2: the blocks are packed field by field following Tables 136 and 137,
 * and every expected half float is the result of the section's pseudocode (unquantize, Equation 2
 * with the Table 132 weights, final unquantization), derived in the comment above its case and
 * compared exactly. Run under ASan and UBSan. */
#include <stdint.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/decode.h"

#define STRIDE 20 /* uint16_t per row: wider than 4 texels, so a stride mix-up shows */
#define ONE 0x3C00

/* Index of each texel: all 16 values once; texel 0 is the anchor, so its top bit is implicit */
static uint8_t idx[16];

static void put(uint8_t b[16], unsigned pos, unsigned n, unsigned v)
{
	for (unsigned i = 0; i < n; i++)
		b[(pos + i) / 8] |= (uint8_t)(((v >> i) & 1) << ((pos + i) % 8));
}

/* e0 is the full EPB bit value of E0, e1 the stored field of E1 (delta or value) */
static void build(uint8_t b[16], unsigned mode, const unsigned e0[3], const unsigned e1[3])
{
	unsigned pos = 65;
	memset(b, 0, 16);
	put(b, 0, 5, mode);
	for (unsigned c = 0; c < 3; c++) {
		unsigned p = 35 + 10 * c;
		put(b, 5 + 10 * c, 10, e0[c]); /* R0, G0, B0 bits 9..0 at 5, 15, 25 */
		if (mode == 3) {
			put(b, p, 10, e1[c]);
		} else if (mode == 7) { /* R1 8..0, R0 10 */
			put(b, p, 9, e1[c]);
			put(b, p + 9, 1, e0[c] >> 10);
		} else if (mode == 11) { /* R1 7..0, R0 11, R0 10 */
			put(b, p, 8, e1[c]);
			put(b, p + 8, 1, e0[c] >> 11);
			put(b, p + 9, 1, e0[c] >> 10);
		} else { /* mode 15: R1 3..0, R0 15 down to 10 */
			put(b, p, 4, e1[c]);
			for (unsigned j = 0; j < 6; j++)
				put(b, p + 4 + j, 1, e0[c] >> (15 - j));
		}
	}
	for (unsigned i = 0; i < 16; i++) {
		put(b, pos, i ? 4 : 3, idx[i]);
		pos += i ? 4 : 3;
	}
}

static uint16_t img[4 * STRIDE];

/* Decodes b and checks the texel that holds each index k of `mask`: channel c is want[c][k] */
static void check_block(const uint8_t b[16], bool sg, uint16_t mask, const uint16_t want[3][16])
{
	memset(img, 0, sizeof img);
	CHECK_EQ(ate_decode_bc6_block(b, sg, img, STRIDE), ATE_BC6_OK);
	for (int y = 0; y < 4; y++) {
		for (int k = 16; k < STRIDE; k++)
			CHECK_EQ(img[y * STRIDE + k], 0); /* stride padding untouched */
		for (int x = 0; x < 4; x++) {
			unsigned k = idx[x + 4 * y];
			const uint16_t *p = img + y * STRIDE + x * 4;
			CHECK_EQ(p[3], ONE);
			if (mask >> k & 1)
				for (int c = 0; c < 3; c++)
					CHECK_EQ(p[c], want[c][k]);
		}
	}
}

#define SP(a, b, c, d) {[0] = a, [5] = b, [10] = c, [15] = d} /* the 4 checked indices */
#define SPARSE 0x8421 /* indices 0, 5, 10, 15: weights 0, 21, 43, 64 */

/* Mode 3 (EPB 10, no transform), unsigned. E0 = (0, 1, 1023), E1 = (1023, 512, 0).
 * Unquantize (x == 0 gives 0, x == 1023 gives 0xFFFF, else ((x << 15) + 0x4000) >> 9):
 *   R: 0, 65535. G: 1 gives (32768 + 16384) >> 9 = 96, 512 gives (512 * 32768 + 16384) >> 9 = 32800.
 *   B: 65535, 0.
 * Index k has weight w (Table 132); i = ((64 - w) E0 + w E1 + 32) >> 6, out = (i * 31) >> 6:
 *   R k = 15: i = 65535, out = 2031585 >> 6 = 0x7BFF. R k = 1: w = 4, i = (4 * 65535 + 32) >> 6 = 4096,
 *   out = 126976 >> 6 = 0x7C0. G k = 0: i = 96, out = 2976 >> 6 = 46 = 0x2E. */
static const uint16_t want_u3[3][16] = {
	{0x0000, 0x07C0, 0x1170, 0x1930, 0x20F0, 0x28B0, 0x3260, 0x3A20,
	 0x41DF, 0x499F, 0x534F, 0x5B0F, 0x62CF, 0x6A8F, 0x743F, 0x7BFF},
	{0x002E, 0x040C, 0x08E2, 0x0CC0, 0x109E, 0x147C, 0x1951, 0x1D2F,
	 0x210E, 0x24EC, 0x29C1, 0x2D9F, 0x317D, 0x355B, 0x3A31, 0x3E0F},
	{0x7BFF, 0x743F, 0x6A8F, 0x62CF, 0x5B0F, 0x534F, 0x499F, 0x41DF,
	 0x3A20, 0x3260, 0x28B0, 0x20F0, 0x1930, 0x1170, 0x07C0, 0x0000},
};

/* Mode 3, signed. E0 = (-512, -1, 5), E1 = (511, 0, -300), sign extended from 10 bits.
 * Unquantize (x < 0: negate, 0 gives 0, x >= 511 gives 0x7FFF, else ((x << 15) + 0x4000) >> 9):
 *   R: -512 and 511 give -32767 and 32767. G: -1 gives -96, 0. B: 5 gives 352, -300 gives -19232.
 * Final (i < 0: (((-i) * 31) >> 5) | 0x8000, else (i * 31) >> 5):
 *   R k = 0: i = -32767, out = (32767 * 31 >> 5) | 0x8000 = 0x7BFF | 0x8000 = 0xFBFF.
 *   R k = 8: w = 34, i = (30 * -32767 + 34 * 32767 + 32) >> 6 = (131068 + 32) >> 6 = 2048,
 *   out = 63488 >> 5 = 0x7C0. G k = 0: i = -96, out = (2976 >> 5) | 0x8000 = 0x805D. */
static const uint16_t want_s3[3][16] = {
	{0xFBFF, 0xEC7F, 0xD91F, 0xC99F, 0xBA20, 0xAAA0, 0x9740, 0x87C0,
	 0x07C0, 0x1740, 0x2AA0, 0x3A20, 0x499F, 0x591F, 0x6C7F, 0x7BFF},
	{0x805D, 0x8057, 0x804F, 0x8049, 0x8043, 0x803E, 0x8037, 0x8031,
	 0x802B, 0x8025, 0x801E, 0x8018, 0x8012, 0x800C, 0x8005, 0x0000},
	{0x0155, 0x834C, 0x8916, 0x8DB8, 0x925A, 0x96FC, 0x9CC6, 0xA168,
	 0xA609, 0xAAAB, 0xB075, 0xB517, 0xB9B9, 0xBE5B, 0xC425, 0xC8C7},
};

struct tcase {
	unsigned mode;
	bool sg;
	unsigned e0[3], e1[3];
	uint16_t want[3][16];
};

/* Transformed modes: E1 = (E0 + delta) & ((1 << EPB) - 1), the delta sign extended from its field,
 * and for the signed format the sum is read as two's complement again. Per case: the EPB bit E0, the
 * delta field, the endpoints they give and the unquantized endpoints; the checked outputs are the
 * results of Equation 2 and the final step at indices 0, 5, 10, 15. Index 0 gives finish(E0) and
 * index 15 finish(E1). */
static const struct tcase tcases[] = {
	/* Mode 7 unsigned (EPB 11, delta 9). R: E0 0x7FF + delta 1 wraps to 0; unquantize 2047 gives
	 * 0xFFFF and 0 gives 0. G: 5 + (-3) = 2, unquantize (5 * 32768 + 0x4000) >> 10 = 176 and 80.
	 * B: 0x400 + 255 = 0x4FF = 1279 (bit 10 of E0 is stored after E1), unquantize 32784, 40944.
	 * R index 0: (65535 * 31) >> 6 = 0x7BFF. G index 0: (176 * 31) >> 6 = 85 = 0x55. */
	{7, false, {0x7FF, 5, 0x400}, {1, 0x1FD, 0xFF},
	 {SP(0x7BFF, 0x534F, 0x28B0, 0x0000), SP(0x0055, 0x0046, 0x0036, 0x0026),
	  SP(0x3E07, 0x4318, 0x4867, 0x4D78)}},
	/* Mode 7 signed. R: E0 0x400 is -1024, + (-1) = -1025 wraps to 1023 (EPB 11 two's complement),
	 * unquantize -1024 and 1023 (>= 1023) both to 0x7FFF: -32767, 32767. G: -5 + 3 = -2: -176, -80.
	 * B: 1023 + (-256) = 767: 32767, ((767 * 32768) + 0x4000) >> 10 = 24560.
	 * R index 0: (32767 * 31 >> 5) | 0x8000 = 0xFBFF. G index 0: (176 * 31 >> 5) | 0x8000 = 0x80AA. */
	{7, true, {0x400, 0x7FB, 1023}, {0x1FF, 3, 0x100},
	 {SP(0xFBFF, 0xAAA0, 0x2AA0, 0x7BFF), SP(0x80AA, 0x808B, 0x806B, 0x804D),
	  SP(0x7BFF, 0x71CE, 0x6721, 0x5CF0)}},
	/* Mode 11 unsigned (EPB 12, delta 8). R: 0x801 (bits 11 and 0, stored before bit 10) + 127 =
	 * 2176. G: 0x400 (bit 10 only) + (-128) = 896. B: 0xFFF + 1 wraps to 0. Unquantize
	 * ((x << 15) + 0x4000) >> 11: R 2049 gives 32792, 2176 gives 34824; G 16392, 14344; B 65535, 0.
	 * R index 0: (32792 * 31) >> 6 = 0x3E0B. */
	{11, false, {0x801, 0x400, 0xFFF}, {127, 0x80, 1},
	 {SP(0x3E0B, 0x3F4E, 0x40A0, 0x41E3), SP(0x1F03, 0x1DBE, 0x1C69, 0x1B23),
	  SP(0x7BFF, 0x534F, 0x28B0, 0x0000)}},
	/* Mode 11 signed. R: 0x801 is -2047 (unquantize: >= 2047 gives -32767), -2047 + (-128) = -2175
	 * wraps to 1921 (unquantize ((1921 << 15) + 0x4000) >> 11 = 30744). G: 1024 + 127 = 1151:
	 * 16392, 18424. B: 0xFFF is -1 (unquantize -((32768 + 16384) >> 11) = -24), -1 + 1 = 0.
	 * R index 0: 0xFBFF. B index 0: (24 * 31 >> 5) | 0x8000 = 0x8017. */
	{11, true, {0x801, 0x400, 0xFFF}, {0x80, 127, 1},
	 {SP(0xFBFF, 0xAD22, 0x257A, 0x7457), SP(0x3E07, 0x408D, 0x4332, 0x45B8),
	  SP(0x8017, 0x800F, 0x8007, 0x0000)}},
	/* Mode 15 unsigned (EPB 16, delta 4, no unquantize step). R: E0 0xFC10 has six high bits set
	 * (stored MSB first after E1), + 7 = 0xFC17; G: 0x400 + (-8) = 0x3F8; B: 0xFFFF + 1 wraps to 0.
	 * R index 0: (64528 * 31) >> 6 = 0x7A17. G index 0: (1024 * 31) >> 6 = 0x1F0. */
	{15, false, {0xFC10, 0x400, 0xFFFF}, {7, 8, 1},
	 {SP(0x7A17, 0x7A18, 0x7A1A, 0x7A1B), SP(0x01F0, 0x01EE, 0x01ED, 0x01EC),
	  SP(0x7BFF, 0x534F, 0x28B0, 0x0000)}},
	/* Mode 15 signed. R: 0x8000 is -32768 and is not clamped (EPB 16): index 0 gives i = -32768,
	 * out = ((32768 * 31) >> 5) | 0x8000 = 0x7C00 | 0x8000 = 0xFC00, minus infinity; E1 =
	 * -32768 + (-1) wraps to 32767. G: 1024 + (-8) = 1016. B: 32767 + 1 wraps to -32768.
	 * R index 15: (32767 * 31) >> 5 = 0x7BFF. */
	{15, true, {0x8000, 0x400, 0x7FFF}, {0xF, 8, 1},
	 {SP(0xFC00, 0xAAA0, 0x2A9F, 0x7BFF), SP(0x03E0, 0x03DD, 0x03DB, 0x03D8),
	  SP(0x7BFF, 0x2A9F, 0xAAA0, 0xFC00)}},
};

static void test_blocks(void)
{
	uint8_t b[16];
	const unsigned u0[3] = {0, 1, 1023}, u1[3] = {1023, 512, 0};
	const unsigned s0[3] = {0x200, 0x3FF, 5}, s1[3] = {511, 0, 1024 - 300};

	build(b, 3, u0, u1);
	check_block(b, false, 0xFFFF, want_u3);
	build(b, 3, s0, s1);
	check_block(b, true, 0xFFFF, want_s3);
	for (unsigned t = 0; t < sizeof tcases / sizeof tcases[0]; t++) {
		build(b, tcases[t].mode, tcases[t].e0, tcases[t].e1);
		check_block(b, tcases[t].sg, SPARSE, tcases[t].want);
	}
}

/* Reserved modes (19, 23, 27, 31): (0, 0, 0, 1) in every texel, both formats. Modes 0, 1 and
 * x * 4 + 2 are the two-region modes of T7b: reported, nothing written. */
static void test_reserved_and_two_region(void)
{
	static const uint8_t reserved[4] = {19, 23, 27, 31};
	uint8_t b[16];

	for (unsigned s = 0; s < 2; s++) {
		for (unsigned r = 0; r < 4; r++) {
			memset(b, 0xA5, sizeof b);
			b[0] = (uint8_t)(reserved[r] | 0xE0);
			memset(img, 0xFF, sizeof img);
			CHECK_EQ(ate_decode_bc6_block(b, s, img, STRIDE), ATE_BC6_RESERVED);
			for (int y = 0; y < 4; y++)
				for (int x = 0; x < 4; x++) {
					const uint16_t *p = img + y * STRIDE + x * 4;
					CHECK(p[0] == 0 && p[1] == 0 && p[2] == 0 && p[3] == ONE);
				}
		}
		for (unsigned m = 0; m < 32; m++) {
			if ((m & 3) == 3)
				continue;
			memset(b, 0, sizeof b);
			b[0] = (uint8_t)m;
			memset(img, 0xFF, sizeof img);
			CHECK_EQ(ate_decode_bc6_block(b, s, img, STRIDE), ATE_BC6_TWO_REGION);
			CHECK_EQ(img[0], 0xFFFF);
		}
	}
}

int main(void)
{
	for (unsigned i = 0; i < 16; i++)
		idx[i] = (uint8_t)((5 * i + 3) & 15); /* a permutation of 0..15 with idx[0] = 3 */
	test_blocks();
	test_reserved_and_two_region();
	CHECK_DONE();
}
