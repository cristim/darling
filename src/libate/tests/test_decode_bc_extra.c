/* SPDX-License-Identifier: GPL-3.0-only */
/* BC2, BC4 signed and BC5 signed blocks built by hand from the Khronos Data Format Specification
 * (18.3, 19.2, 19.4). Each expected value is the spec formula written as an integer ratio in the
 * comment above it and compared exactly with that ratio rounded once to float. Run under ASan and
 * UBSan. */
#include <stdint.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/decode.h"

#define RATIO(n, d) ((float)((double)(n) / (double)(d)))
#define STRIDE 20 /* floats per row: wider than 4 texels, so a stride mix-up shows */

static float img[4 * STRIDE];

static float at(int x, int y, int c)
{
	return img[y * STRIDE + x * 4 + c];
}

/* The floats of a row past its 4 texels (stride padding) must stay untouched in every row. */
static void check_padding(const float *buf)
{
	for (int y = 0; y < 4; y++)
		for (int k = 16; k < STRIDE; k++)
			CHECK(buf[y * STRIDE + k] == 0.0f);
}

static void run_bc2(const uint8_t b[16])
{
	memset(img, 0, sizeof img);
	ate_decode_bc2_block(b, img, STRIDE);
	check_padding(img);
}

/* Colour 0 = RGB565 (31, 0, 0), colour 1 = (0, 63, 0); colour 0 > colour 1. Codes per row
 * 0 1 2 3 (byte 0xE4). Alpha nibble of texel i = i, low nibble first: bytes 10 32 54 76 98 BA DC FE. */
static void test_bc2_ramp(void)
{
	const uint8_t b[16] = {0x10, 0x32, 0x54, 0x76, 0x98, 0xBA, 0xDC, 0xFE,
	    0x00, 0xF8, 0xE0, 0x07, 0xE4, 0xE4, 0xE4, 0xE4};
	run_bc2(b);
	for (int y = 0; y < 4; y++) {
		/* code 0: colour 0 = (31/31, 0, 0); code 1: colour 1 = (0, 63/63, 0)
		 * code 2: (2 c0 + c1) / 3 = (2*31/(3*31), 63/(3*63), 0) = (2/3, 1/3, 0)
		 * code 3: (c0 + 2 c1) / 3 = (1/3, 2/3, 0) */
		static const float r[4] = {1.0f, 0.0f, RATIO(2, 3), RATIO(1, 3)};
		static const float g[4] = {0.0f, 1.0f, RATIO(1, 3), RATIO(2, 3)};
		for (int x = 0; x < 4; x++) {
			CHECK(at(x, y, 0) == r[x]);
			CHECK(at(x, y, 1) == g[x]);
			CHECK(at(x, y, 2) == 0.0f);
			CHECK(at(x, y, 3) == RATIO(4 * y + x, 15)); /* alpha nibble / 15 */
		}
	}
}

/* Colour 0 = (0, 0, 31) is below colour 1 = (31, 0, 0) as a number (0x001F < 0xF800): BC1 would
 * use three colours and black at code 3, BC2 still has four colours. Codes per row 3 2 1 0 (0x1B). */
static void test_bc2_four_colours(void)
{
	const uint8_t b[16] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF,
	    0x1F, 0x00, 0x00, 0xF8, 0x1B, 0x1B, 0x1B, 0x1B};
	run_bc2(b);
	/* code 3: (c0 + 2 c1) / 3 = (2/3, 0, 1/3); code 2: (2 c0 + c1) / 3 = (1/3, 0, 2/3);
	 * code 1: c1 = (1, 0, 0); code 0: c0 = (0, 0, 1) */
	static const float r[4] = {RATIO(2, 3), RATIO(1, 3), 1.0f, 0.0f};
	static const float bl[4] = {RATIO(1, 3), RATIO(2, 3), 0.0f, 1.0f};
	for (int x = 0; x < 4; x++) {
		CHECK(at(x, 2, 0) == r[x]);
		CHECK(at(x, 2, 1) == 0.0f);
		CHECK(at(x, 2, 2) == bl[x]);
		CHECK(at(x, 2, 3) == 1.0f); /* nibble 15 */
	}
}

/* Colour 0 = (16, 32, 8) = 0x8408, colour 1 = (4, 10, 20) = 0x2154. Scales are 31, 63, 31:
 * code 2: R (2*16+4)/(3*31) = 36/93, G (2*32+10)/(3*63) = 74/189, B (2*8+20)/(3*31) = 36/93
 * code 3: R (16+2*4)/93 = 24/93, G (32+2*10)/189 = 52/189, B (8+2*20)/93 = 48/93
 * code 0: 16/31, 32/63, 8/31; code 1: 4/31, 10/63, 20/31. Alpha nibble 7: 7/15. */
static void test_bc2_scales(void)
{
	const uint8_t b[16] = {0x77, 0x77, 0x77, 0x77, 0x77, 0x77, 0x77, 0x77,
	    0x08, 0x84, 0x54, 0x21, 0xE4, 0xE4, 0xE4, 0xE4};
	static const float r[4] = {RATIO(16, 31), RATIO(4, 31), RATIO(36, 93), RATIO(24, 93)};
	static const float g[4] = {RATIO(32, 63), RATIO(10, 63), RATIO(74, 189), RATIO(52, 189)};
	static const float bl[4] = {RATIO(8, 31), RATIO(20, 31), RATIO(36, 93), RATIO(48, 93)};
	run_bc2(b);
	for (int x = 0; x < 4; x++) {
		CHECK(at(x, 3, 0) == r[x]);
		CHECK(at(x, 3, 1) == g[x]);
		CHECK(at(x, 3, 2) == bl[x]);
		CHECK(at(x, 3, 3) == RATIO(7, 15));
	}
}

static float out4[4 * STRIDE];
static float out5[4 * STRIDE];

static float v4(int i, int c)
{
	return out4[(i / 4) * STRIDE + (i % 4) * 4 + c];
}

/* Texel i has code i & 7: 000 001 .. 111 twice = 88 C6 FA 88 C6 FA (bit 3i, low byte first). */
static const uint8_t codes_0_7[6] = {0x88, 0xC6, 0xFA, 0x88, 0xC6, 0xFA};

static void bc4s(uint8_t r0, uint8_t r1, const uint8_t bits[6], uint8_t blk[8])
{
	blk[0] = r0;
	blk[1] = r1;
	memcpy(blk + 2, bits, 6);
}

static void run_bc4s(const uint8_t blk[8])
{
	memset(out4, 0, sizeof out4);
	ate_decode_bc4s_block(blk, out4, STRIDE);
	check_padding(out4);
}

/* red0 = 100 > red1 = -50: eight values, RED = red / 127 and (w0*100 - w1*50) / (7*127):
 * code 2 (6,1): 550/889; 3 (5,2): 400/889; 4 (4,3): 250/889; 5 (3,4): 100/889;
 * 6 (2,5): -50/889; 7 (1,6): -200/889; code 0: 100/127; code 1: -50/127. */
static void test_bc4s_eight(void)
{
	uint8_t blk[8];
	static const float e[8] = {RATIO(100, 127), RATIO(-50, 127), RATIO(550, 889), RATIO(400, 889),
	    RATIO(250, 889), RATIO(100, 889), RATIO(-50, 889), RATIO(-200, 889)};
	bc4s(100, (uint8_t)-50, codes_0_7, blk);
	run_bc4s(blk);
	for (int i = 0; i < 16; i++) {
		CHECK(v4(i, 0) == e[i & 7]);
		CHECK(v4(i, 1) == 0.0f && v4(i, 2) == 0.0f && v4(i, 3) == 1.0f);
	}
}

/* red0 = -100 <= red1 = 50: six values with weights over 5, codes 6 and 7 are -1.0 and 1.0:
 * code 2 (4,1): (-400+50)/635 = -350/635; 3 (3,2): -200/635; 4 (2,3): -50/635; 5 (1,4): 100/635. */
static void test_bc4s_six(void)
{
	uint8_t blk[8];
	static const float e[8] = {RATIO(-100, 127), RATIO(50, 127), RATIO(-350, 635),
	    RATIO(-200, 635), RATIO(-50, 635), RATIO(100, 635), -1.0f, 1.0f};
	bc4s((uint8_t)-100, 50, codes_0_7, blk);
	run_bc4s(blk);
	for (int i = 0; i < 16; i++)
		CHECK(v4(i, 0) == e[i & 7]);
}

/* red0 == red1 = 64 takes the six value mode (not red0 > red1): code 2 (4*64+64)/635 = 320/635,
 * code 6 -1.0, code 7 1.0. */
static void test_bc4s_equal(void)
{
	uint8_t blk[8];
	bc4s(64, 64, codes_0_7, blk);
	run_bc4s(blk);
	CHECK(v4(2, 0) == RATIO(320, 635));
	CHECK(v4(6, 0) == -1.0f);
	CHECK(v4(7, 0) == 1.0f);
}

/* -128 counts as -127 (RED = -1.0, not -128/127). red0 = -128 < red1 = 127: six value mode;
 * code 0 -1.0, code 1 1.0, code 2 (4*-127+127)/635 = -381/635, 3 (3*-127+2*127)/635 = -127/635,
 * 4 (2*-127+3*127)/635 = 127/635, 5 (-127+4*127)/635 = 381/635. */
static void test_bc4s_clamp(void)
{
	uint8_t blk[8];
	static const float e[8] = {-1.0f, 1.0f, RATIO(-381, 635), RATIO(-127, 635), RATIO(127, 635),
	    RATIO(381, 635), -1.0f, 1.0f};
	bc4s(0x80, 127, codes_0_7, blk);
	run_bc4s(blk);
	for (int i = 0; i < 16; i++)
		CHECK(v4(i, 0) == e[i & 7]);
	/* red0 = 127 > red1 = -128: eight values with red1 = -127: code 1 -1.0, 2 (6*127-127)/889 =
	 * 635/889, 7 (127-6*127)/889 = -635/889 */
	bc4s(127, 0x80, codes_0_7, blk);
	run_bc4s(blk);
	CHECK(v4(0, 0) == 1.0f);
	CHECK(v4(1, 0) == -1.0f);
	CHECK(v4(2, 0) == RATIO(635, 889));
	CHECK(v4(7, 0) == RATIO(-635, 889));
	/* red0 = -127 and red1 = -128 is undefined in the spec (GUESS G18): compared as stored,
	 * red0 > red1 gives eight values, all -1.0, so code 7 is -1.0 and not the six value mode's 1.0 */
	bc4s(0x81, 0x80, codes_0_7, blk);
	run_bc4s(blk);
	CHECK(v4(7, 0) == -1.0f);
	CHECK(v4(2, 0) == -1.0f);
}

/* BC5s: red from bytes 0..7 (eight value mode of test_bc4s_eight), green from bytes 8..15 (six
 * value mode of test_bc4s_six); blue 0 and alpha 1. Stride padding is checked too. */
static void test_bc5s(void)
{
	uint8_t blk[16];
	static const float er[8] = {RATIO(100, 127), RATIO(-50, 127), RATIO(550, 889), RATIO(400, 889),
	    RATIO(250, 889), RATIO(100, 889), RATIO(-50, 889), RATIO(-200, 889)};
	static const float eg[8] = {RATIO(-100, 127), RATIO(50, 127), RATIO(-350, 635),
	    RATIO(-200, 635), RATIO(-50, 635), RATIO(100, 635), -1.0f, 1.0f};
	bc4s(100, (uint8_t)-50, codes_0_7, blk);
	bc4s((uint8_t)-100, 50, codes_0_7, blk + 8);
	memset(out5, 0, sizeof out5);
	ate_decode_bc5s_block(blk, out5, STRIDE);
	check_padding(out5);
	for (int i = 0; i < 16; i++) {
		const float *p = out5 + (i / 4) * STRIDE + (i % 4) * 4;
		CHECK(p[0] == er[i & 7]);
		CHECK(p[1] == eg[i & 7]);
		CHECK(p[2] == 0.0f);
		CHECK(p[3] == 1.0f);
	}
}

int main(void)
{
	test_bc2_ramp();
	test_bc2_four_colours();
	test_bc2_scales();
	test_bc4s_eight();
	test_bc4s_six();
	test_bc4s_equal();
	test_bc4s_clamp();
	test_bc5s();
	CHECK_DONE();
}
