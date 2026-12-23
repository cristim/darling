/* SPDX-License-Identifier: GPL-3.0-only */
/* BC1, BC3, BC4, BC5 and BC7 blocks built by hand from the Khronos Data Format Specification 1.4
 * (sections 18, 19 and 20.1); no expected value comes from the decoder under test. */
#include <stdint.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/decode.h"
#include "../src/core/texel.h"

#define RATIO(n, d) ((float)((double)(n) / (double)(d)))
#define U8(v) RATIO(v, 255)
#define STRIDE 20 /* floats per row: wider than 4 texels, so a stride mix-up shows */
#define SENTINEL (-7.0f)

/* one row more than a block, to see writes past it */
static float img[5 * STRIDE];

static void clear(void)
{
	for (int i = 0; i < 5 * STRIDE; i++)
		img[i] = SENTINEL;
}

static void check_padding(void)
{
	for (int i = 0; i < 5 * STRIDE; i++)
		if (i >= 4 * STRIDE || i % STRIDE >= 16)
			CHECK(img[i] == SENTINEL);
}

static void check_texel(int x, int y, float r, float g, float b, float a)
{
	const float *p = img + y * STRIDE + x * 4;
	CHECK(p[0] == r);
	CHECK(p[1] == g);
	CHECK(p[2] == b);
	CHECK(p[3] == a);
}

static void check_u8(int x, int y, int r, int g, int b, int a)
{
	check_texel(x, y, U8(r), U8(g), U8(b), U8(a));
}

#define RUN(fn, blk) do { clear(); fn(blk, img, STRIDE); check_padding(); } while (0)

/* ---- BC1 ---- */

/* Colour 0 = (31, 0, 0) = 0xF800 > colour 1 = (0, 0, 31) = 0x001F. Code bytes per row: 0xE4
 * (0 1 2 3), 0x1B (3 2 1 0), 0x55 (all 1), 0xAA (all 2). */
static void test_bc1_four_colours(void)
{
	const uint8_t b[8] = {0x00, 0xF8, 0x1F, 0x00, 0xE4, 0x1B, 0x55, 0xAA};
	static const int code[4][4] = {{0, 1, 2, 3}, {3, 2, 1, 0}, {1, 1, 1, 1}, {2, 2, 2, 2}};
	/* (31, 0, 0), (0, 0, 31), (62, 0, 31) / 93 and (31, 0, 62) / 93 */
	static const float red[4] = {1.0f, 0.0f, RATIO(62, 93), RATIO(31, 93)};
	static const float blue[4] = {0.0f, 1.0f, RATIO(31, 93), RATIO(62, 93)};
	RUN(ate_decode_bc1_block, b);
	for (int y = 0; y < 4; y++)
		for (int x = 0; x < 4; x++)
			check_texel(x, y, red[code[y][x]], 0.0f, blue[code[y][x]], 1.0f);
}

/* Colour 0 = (0, 0, 31) = 0x001F < colour 1 = (31, 63, 0) = 0xFFE0: three colours, code 2 the
 * mean (31 / 62, 63 / 126, 31 / 62) and code 3 transparent black. */
static void test_bc1_punch_through(void)
{
	const uint8_t b[8] = {0x1F, 0x00, 0xE0, 0xFF, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, b);
	for (int y = 0; y < 4; y++) {
		check_u8(0, y, 0, 0, 255, 255);
		check_u8(1, y, 255, 255, 0, 255);
		check_texel(2, y, RATIO(31, 62), RATIO(63, 126), RATIO(31, 62), 1.0f);
		check_u8(3, y, 0, 0, 0, 0);
	}
	/* equal colours are the three colour mode too */
	const uint8_t e[8] = {0x00, 0xF8, 0x00, 0xF8, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, e);
	for (int x = 0; x < 4; x++)
		check_u8(x, 3, x < 3 ? 255 : 0, 0, 0, x < 3 ? 255 : 0);
}

/* The specification's figure 46: colour 0 = (29, 60, 1) = 0xEF81, colour 1 = (20, 2, 30) =
 * 0xA05E. Code 2 = (2 c0 + c1) / 3 and code 3 = (c0 + 2 c1) / 3, over 93, 189 and 93. Then the
 * same with colour 0 = (30, 50, 3) = 0xF643 and colour 1 = (4, 9, 22) = 0x2136. */
static void test_bc1_exact(void)
{
	const uint8_t b[8] = {0x81, 0xEF, 0x5E, 0xA0, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, b);
	check_texel(0, 0, RATIO(29, 31), RATIO(60, 63), RATIO(1, 31), 1.0f);
	check_texel(1, 0, RATIO(20, 31), RATIO(2, 63), RATIO(30, 31), 1.0f);
	check_texel(2, 0, RATIO(78, 93), RATIO(122, 189), RATIO(32, 93), 1.0f);
	check_texel(3, 0, RATIO(69, 93), RATIO(64, 189), RATIO(61, 93), 1.0f);
	const uint8_t c[8] = {0x43, 0xF6, 0x36, 0x21, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, c);
	check_texel(2, 0, RATIO(64, 93), RATIO(109, 189), RATIO(28, 93), 1.0f);
	check_texel(3, 0, RATIO(38, 93), RATIO(68, 189), RATIO(47, 93), 1.0f);
}

/* ---- the choice of mode ---- */

/* RGB565 end points (r, g, b) over (31, 63, 31); the interpolations of the four colour mode are
 * over (93, 189, 93) and the mean of the three colour mode over (62, 126, 62). */
#define END(r, g, b) {RATIO(r, 31), RATIO(g, 63), RATIO(b, 31)}
#define THIRD(r, g, b) {RATIO(r, 93), RATIO(g, 189), RATIO(b, 93)}
#define HALF(r, g, b) {RATIO(r, 62), RATIO(g, 126), RATIO(b, 62)}
#define BLACK {0.0f, 0.0f, 0.0f}

/* Pairs that share a high byte, differ by 1 in both orders, and are equal. BC1 has three colours
 * unless colour0 > colour1 and its code 3 is then transparent; BC3 always has four. Texel x has
 * code x. 0x1234 = (2, 17, 20), 0x1235 = (2, 17, 21), 0x12F0 = (2, 23, 16), 0x1210 = (2, 16, 16),
 * 0x1300 = (2, 24, 0), 0x12FF = (2, 23, 31). */
static void test_mode_choice(void)
{
	static const struct {
		uint16_t c0, c1;
		float bc1[4][3], bc3[4][3];
		float bc1_alpha3; /* BC1 alpha of code 3, 0 in the three colour mode */
	} c[] = {
		{0x1235, 0x1234,
		    {END(2, 17, 21), END(2, 17, 20), THIRD(6, 51, 62), THIRD(6, 51, 61)},
		    {END(2, 17, 21), END(2, 17, 20), THIRD(6, 51, 62), THIRD(6, 51, 61)}, 1.0f},
		{0x1234, 0x1235,
		    {END(2, 17, 20), END(2, 17, 21), HALF(4, 34, 41), BLACK},
		    {END(2, 17, 20), END(2, 17, 21), THIRD(6, 51, 61), THIRD(6, 51, 62)}, 0.0f},
		{0x12F0, 0x1210,
		    {END(2, 23, 16), END(2, 16, 16), THIRD(6, 62, 48), THIRD(6, 55, 48)},
		    {END(2, 23, 16), END(2, 16, 16), THIRD(6, 62, 48), THIRD(6, 55, 48)}, 1.0f},
		{0x1210, 0x12F0,
		    {END(2, 16, 16), END(2, 23, 16), HALF(4, 39, 32), BLACK},
		    {END(2, 16, 16), END(2, 23, 16), THIRD(6, 55, 48), THIRD(6, 62, 48)}, 0.0f},
		{0x1300, 0x12FF,
		    {END(2, 24, 0), END(2, 23, 31), THIRD(6, 71, 31), THIRD(6, 70, 62)},
		    {END(2, 24, 0), END(2, 23, 31), THIRD(6, 71, 31), THIRD(6, 70, 62)}, 1.0f},
		{0x12FF, 0x1300,
		    {END(2, 23, 31), END(2, 24, 0), HALF(4, 47, 31), BLACK},
		    {END(2, 23, 31), END(2, 24, 0), THIRD(6, 70, 62), THIRD(6, 71, 31)}, 0.0f},
		{0x1234, 0x1234,
		    {END(2, 17, 20), END(2, 17, 20), END(2, 17, 20), BLACK},
		    {END(2, 17, 20), END(2, 17, 20), END(2, 17, 20), END(2, 17, 20)}, 0.0f},
	};
	for (size_t n = 0; n < sizeof c / sizeof c[0]; n++) {
		uint8_t b[16] = {0xFF, 0xFF}; /* BC3 alpha 1.0: codes 0 */
		uint8_t *colour = b + 8;
		colour[0] = (uint8_t)c[n].c0;
		colour[1] = (uint8_t)(c[n].c0 >> 8);
		colour[2] = (uint8_t)c[n].c1;
		colour[3] = (uint8_t)(c[n].c1 >> 8);
		memset(colour + 4, 0xE4, 4);
		RUN(ate_decode_bc1_block, colour);
		for (int i = 0; i < 16; i++) {
			const float *k = c[n].bc1[i % 4];
			check_texel(i % 4, i / 4, k[0], k[1], k[2], i % 4 == 3 ? c[n].bc1_alpha3 : 1.0f);
		}
		RUN(ate_decode_bc3_block, b);
		for (int i = 0; i < 16; i++) {
			const float *k = c[n].bc3[i % 4];
			check_texel(i % 4, i / 4, k[0], k[1], k[2], 1.0f);
		}
	}
}

/* ---- BC3, BC4, BC5 ---- */

/* An 8 byte alpha or red block: end points, then 16 three bit codes, texel 0 lowest. */
static void build_ramp(uint8_t *b, int e0, int e1, const int code[16])
{
	uint64_t bits = 0;
	for (int i = 0; i < 16; i++)
		bits |= (uint64_t)code[i] << (3 * i);
	b[0] = (uint8_t)e0;
	b[1] = (uint8_t)e1;
	for (int i = 0; i < 6; i++)
		b[2 + i] = (uint8_t)(bits >> (8 * i));
}

static const int up[16] = {0, 1, 2, 3, 4, 5, 6, 7, 0, 1, 2, 3, 4, 5, 6, 7};
static const int down[16] = {7, 6, 5, 4, 3, 2, 1, 0, 7, 6, 5, 4, 3, 2, 1, 0};

/* (200, 10) eight values: code k >= 2 is ((8 - k) 200 + (k - 1) 10) / 7 */
static const int eight[8] = {1400, 70, 1210, 1020, 830, 640, 450, 260}; /* over 7 * 255 */
/* (10, 201) six values: code k is ((6 - k) 10 + (k - 1) 201) / 5, then 0 and 1 */
static const int six[8] = {50, 1005, 241, 432, 623, 814, 0, 1275};      /* over 5 * 255 */

static float eight_value(int code) { return RATIO(eight[code], 7 * 255); }
static float six_value(int code) { return RATIO(six[code], 5 * 255); }

/* colour0 and colour1 in both orders and equal: BC3 always has four colours (18.4) */
static void test_bc3(void)
{
	static const struct {
		uint8_t colour[4];
		int rgb[4][3];
	} c[3] = {
		{{0x00, 0xF8, 0x1F, 0x00}, {{255, 0, 0}, {0, 0, 255}, {170, 0, 85}, {85, 0, 170}}},
		{{0x1F, 0x00, 0x00, 0xF8}, {{0, 0, 255}, {255, 0, 0}, {85, 0, 170}, {170, 0, 85}}},
		{{0xE0, 0x07, 0xE0, 0x07}, {{0, 255, 0}, {0, 255, 0}, {0, 255, 0}, {0, 255, 0}}},
	};
	for (int n = 0; n < 3; n++)
		for (int six_mode = 0; six_mode < 2; six_mode++) {
			uint8_t b[16];
			build_ramp(b, six_mode ? 10 : 200, six_mode ? 201 : 10, up);
			memcpy(b + 8, c[n].colour, 4);
			memset(b + 12, 0xE4, 4);
			RUN(ate_decode_bc3_block, b);
			for (int i = 0; i < 16; i++) {
				const int *k = c[n].rgb[i % 4];
				check_texel(i % 4, i / 4, U8(k[0]), U8(k[1]), U8(k[2]),
				    six_mode ? six_value(up[i]) : eight_value(up[i]));
			}
		}
}

static void test_bc4(void)
{
	uint8_t b[8];
	build_ramp(b, 200, 10, up);
	RUN(ate_decode_bc4_block, b);
	for (int i = 0; i < 16; i++)
		check_texel(i % 4, i / 4, eight_value(up[i]), 0.0f, 0.0f, 1.0f);
	build_ramp(b, 10, 201, down);
	RUN(ate_decode_bc4_block, b);
	for (int i = 0; i < 16; i++)
		check_texel(i % 4, i / 4, six_value(down[i]), 0.0f, 0.0f, 1.0f);
	/* red0 == red1 is the six value mode: codes 6 and 7 are 0 and 1 */
	build_ramp(b, 100, 100, up);
	RUN(ate_decode_bc4_block, b);
	for (int i = 0; i < 16; i++)
		check_texel(i % 4, i / 4, up[i] < 6 ? U8(100) : up[i] == 6 ? 0.0f : 1.0f, 0.0f, 0.0f,
		    1.0f);
}

static void test_bc5(void)
{
	uint8_t b[16];
	build_ramp(b, 200, 10, up);
	build_ramp(b + 8, 10, 201, down);
	RUN(ate_decode_bc5_block, b);
	for (int i = 0; i < 16; i++)
		check_texel(i % 4, i / 4, eight_value(up[i]), six_value(down[i]), 0.0f, 1.0f);
}

/* The float values through texel.c. 1210 / (7 * 255) is 172.86 of 255, 44424.29 of 65535 (not
 * 173 * 257 = 44461) and 0.67787, half 0x396C. */
static void test_texel_formats(void)
{
	uint8_t b[8], u8[4];
	uint16_t u16[4], half[4];
	int code[16] = {2};
	build_ramp(b, 200, 10, code);
	RUN(ate_decode_bc4_block, b);
	ate_texel_pack(at_texel_format_rgba8_unorm, img, 1, u8);
	ate_texel_pack(at_texel_format_rgba16_unorm, img, 1, u16);
	ate_texel_pack(at_texel_format_rgba16_float, img, 1, half);
	CHECK_EQ(u8[0], 173);
	CHECK_EQ(u16[0], 44424);
	CHECK_EQ(half[0], 0x396C);
	CHECK_EQ(u16[3], 65535);
	CHECK_EQ(half[3], 0x3C00);

	/* BC1 is not cut to 8 bits either: 29 / 31 is 238.55 of 255 and 61306.94 of 65535, 60 / 63
	 * is 242.86 of 255 and 62414.29 of 65535 */
	const uint8_t c[8] = {0x81, 0xEF, 0x5E, 0xA0, 0, 0, 0, 0};
	RUN(ate_decode_bc1_block, c);
	ate_texel_pack(at_texel_format_rgba8_unorm, img, 1, u8);
	ate_texel_pack(at_texel_format_rgba16_unorm, img, 1, u16);
	CHECK_EQ(u8[0], 239);
	CHECK_EQ(u8[1], 243);
	CHECK_EQ(u16[0], 61307);
	CHECK_EQ(u16[1], 62414);
}

/* ---- BC7 ---- */

/* Specification tables 127 to 131: two bits (three subsets) or one bit (two) per texel, texel 0
 * lowest; then the anchor indices. Table 132: the weights. */
static const uint16_t part2[64] = {
	0xCCCC, 0x8888, 0xEEEE, 0xECC8, 0xC880, 0xFEEC, 0xFEC8, 0xEC80,
	0xC800, 0xFFEC, 0xFE80, 0xE800, 0xFFE8, 0xFF00, 0xFFF0, 0xF000,
	0xF710, 0x008E, 0x7100, 0x08CE, 0x008C, 0x7310, 0x3100, 0x8CCE,
	0x088C, 0x3110, 0x6666, 0x366C, 0x17E8, 0x0FF0, 0x718E, 0x399C,
	0xAAAA, 0xF0F0, 0x5A5A, 0x33CC, 0x3C3C, 0x55AA, 0x9696, 0xA55A,
	0x73CE, 0x13C8, 0x324C, 0x3BDC, 0x6996, 0xC33C, 0x9966, 0x0660,
	0x0272, 0x04E4, 0x4E40, 0x2720, 0xC936, 0x936C, 0x39C6, 0x639C,
	0x9336, 0x9CC6, 0x817E, 0xE718, 0xCCF0, 0x0FCC, 0x7744, 0xEE22,
};
static const uint32_t part3[64] = {
	0xAA685050, 0x6A5A5040, 0x5A5A4200, 0x5450A0A8, 0xA5A50000, 0xA0A05050,
	0x5555A0A0, 0x5A5A5050, 0xAA550000, 0xAA555500, 0xAAAA5500, 0x90909090,
	0x94949494, 0xA4A4A4A4, 0xA9A59450, 0x2A0A4250, 0xA5945040, 0x0A425054,
	0xA5A5A500, 0x55A0A0A0, 0xA8A85454, 0x6A6A4040, 0xA4A45000, 0x1A1A0500,
	0x0050A4A4, 0xAAA59090, 0x14696914, 0x69691400, 0xA08585A0, 0xAA821414,
	0x50A4A450, 0x6A5A0200, 0xA9A58000, 0x5090A0A8, 0xA8A09050, 0x24242424,
	0x00AA5500, 0x24924924, 0x24499224, 0x50A50A50, 0x500AA550, 0xAAAA4444,
	0x66660000, 0xA5A0A5A0, 0x50A050A0, 0x69286928, 0x44AAAA44, 0x66666600,
	0xAA444444, 0x54A854A8, 0x95809580, 0x96969600, 0xA85454A8, 0x80959580,
	0xAA141414, 0x96960000, 0xAAAA1414, 0xA05050A0, 0xA0A5A5A0, 0x96000000,
	0x40804080, 0xA9A8A9A8, 0xAAAAAA44, 0x2A4A5254,
};
static const uint8_t anchor2[64] = {
	15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,
	15,  2,  8,  2,  2,  8,  8, 15,  2,  8,  2,  2,  8,  8,  2,  2,
	15, 15,  6,  8,  2,  8, 15, 15,  2,  8,  2,  2,  2, 15, 15,  6,
	 6,  2,  6,  8, 15, 15,  2,  2, 15, 15, 15, 15, 15,  2,  2, 15,
};
static const uint8_t anchor3_second[64] = {
	 3,  3, 15, 15,  8,  3, 15, 15,  8,  8,  6,  6,  6,  5,  3,  3,
	 3,  3,  8, 15,  3,  3,  6, 10,  5,  8,  8,  6,  8,  5, 15, 15,
	 8, 15,  3,  5,  6, 10,  8, 15, 15,  3, 15,  5, 15, 15, 15, 15,
	 3, 15,  5,  5,  5,  8,  5, 10,  5, 10,  8, 13, 15, 12,  3,  3,
};
static const uint8_t anchor3_third[64] = {
	15,  8,  8,  3, 15, 15,  3,  8, 15, 15, 15, 15, 15, 15, 15,  8,
	15,  8, 15,  3, 15,  8, 15,  8,  3, 15,  6, 10, 15, 15, 10,  8,
	15,  3, 15, 10, 10,  8,  9, 10,  6, 15,  8, 15,  3,  6,  6,  8,
	15,  3, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,  3, 15, 15,  8,
};
static const int weights[5][16] = {
	{0}, {0},
	{0, 21, 43, 64},
	{0, 9, 18, 27, 37, 46, 55, 64},
	{0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64},
};

static void put(uint8_t *blk, int at, int n, unsigned v)
{
	for (int i = 0; i < n; i++)
		if ((v >> i) & 1)
			blk[(at + i) / 8] |= (uint8_t)(1 << ((at + i) % 8));
}

/* Writes 16 indices of `bits` bits from offset `at`; the anchors lose their top bit (which the
 * caller keeps clear). Returns the offset after the last one. */
static int put_indices(uint8_t *blk, int at, int bits, const int idx[16], int a1, int a2)
{
	for (int i = 0; i < 16; i++) {
		int n = bits - (i == 0 || i == a1 || i == a2);
		put(blk, at, n, (unsigned)idx[i]);
		at += n;
	}
	return at;
}

/* Equation 2 */
static int mix(int e0, int e1, int bits, int i)
{
	return ((64 - weights[bits][i]) * e0 + weights[bits][i] * e1 + 32) >> 6;
}

/* One of the partitioned modes: field offsets and widths from table 124, end points as stored
 * (raw, then the P bit) and as the 8 bit values they expand to, worked out by hand. */
struct partitioned {
	int mode, ns, pb, cb, ab, ib;
	int color_at, alpha_at, p_at, index_at;
	int np;         /* P bits: 0, ns (shared) or 2 ns (per end point) */
	int p[6];
	int raw[6][4];
	int out[6][4];  /* end point e of subset s is 2 s + e */
};

static const struct partitioned modes[] = {
	/* 4 bits and a P bit make 5, (v << 3) | (v >> 2) */
	{0, 3, 4, 4, 0, 3, 5, 0, 77, 83, 6, {1, 0, 0, 1, 1, 0},
	    {{15, 0, 1}, {0, 15, 2}, {3, 5, 15}, {9, 1, 0}, {7, 8, 12}, {12, 13, 4}},
	    {{255, 8, 24, 255}, {0, 247, 33, 255}, {49, 82, 247, 255}, {156, 24, 8, 255},
		{123, 140, 206, 255}, {198, 214, 66, 255}}},
	/* 6 bits and a shared P bit make 7, (v << 1) | (v >> 6) */
	{1, 2, 6, 6, 0, 3, 8, 0, 80, 82, 2, {1, 0},
	    {{63, 0, 21}, {0, 63, 42}, {10, 20, 30}, {50, 40, 5}},
	    {{255, 2, 86, 255}, {2, 255, 171, 255}, {40, 80, 120, 255}, {201, 161, 20, 255}}},
	/* 5 bits, (v << 3) | (v >> 2) */
	{2, 3, 6, 5, 0, 2, 9, 0, 0, 99, 0, {0},
	    {{31, 0, 1}, {0, 31, 2}, {3, 5, 30}, {9, 17, 0}, {12, 22, 27}, {16, 8, 4}},
	    {{255, 0, 8, 255}, {0, 255, 16, 255}, {24, 41, 247, 255}, {74, 140, 0, 255},
		{99, 181, 222, 255}, {132, 66, 33, 255}}},
	/* 7 bits and a P bit make 8 */
	{3, 2, 6, 7, 0, 2, 10, 0, 94, 98, 4, {1, 0, 0, 1},
	    {{127, 0, 10}, {0, 127, 60}, {33, 66, 99}, {100, 50, 1}},
	    {{255, 1, 21, 255}, {0, 254, 120, 255}, {66, 132, 198, 255}, {201, 101, 3, 255}}},
	/* 5 bits and a P bit make 6, (v << 2) | (v >> 4) */
	{7, 2, 6, 5, 5, 2, 14, 74, 94, 98, 4, {1, 0, 0, 1},
	    {{31, 0, 10, 5}, {0, 31, 20, 25}, {7, 14, 21, 28}, {30, 25, 3, 16}},
	    {{255, 4, 85, 44}, {0, 251, 162, 203}, {56, 113, 170, 227}, {247, 207, 28, 134}}},
};

/* Each block has two index patterns, the second the complement of the first: with the first alone
 * some wrong anchor table entries decode to the same texels. */
static void test_bc7_partitioned(void)
{
	for (size_t m = 0; m < sizeof modes / sizeof modes[0]; m++) {
		const struct partitioned *d = &modes[m];
		for (int n = 0; n < 2 << d->pb; n++) {
			int part = n / 2, top = (1 << d->ib) - 1;
			uint8_t b[16] = {0};
			int a1 = 0, a2 = 0, idx[16];
			if (d->ns == 2) {
				a1 = anchor2[part];
			} else {
				a1 = anchor3_second[part];
				a2 = anchor3_third[part];
			}
			for (int i = 0; i < 16; i++) {
				idx[i] = (i * 3 + 1 + part) % (1 << d->ib);
				if (n % 2)
					idx[i] = top - idx[i];
				if (i == 0 || (d->ns > 1 && i == a1) || (d->ns > 2 && i == a2))
					idx[i] %= 1 << (d->ib - 1);
			}
			put(b, d->mode, 1, 1);
			put(b, d->mode + 1, d->pb, (unsigned)part);
			for (int e = 0; e < 2 * d->ns; e++) {
				for (int c = 0; c < 3; c++)
					put(b, d->color_at + (c * 2 * d->ns + e) * d->cb, d->cb,
					    (unsigned)d->raw[e][c]);
				put(b, d->alpha_at + e * d->ab, d->ab, (unsigned)d->raw[e][3]);
			}
			for (int i = 0; i < d->np; i++)
				put(b, d->p_at + i, 1, (unsigned)d->p[i]);
			CHECK_EQ(put_indices(b, d->index_at, d->ib, idx, a1, d->ns > 2 ? a2 : 0), 128);
			clear();
			CHECK_EQ(ate_decode_bc7_block(b, img, STRIDE), ATE_BC7_OK);
			check_padding();
			for (int i = 0; i < 16; i++) {
				int s = d->ns == 2 ? (part2[part] >> i) & 1 : (int)((part3[part] >> (2 * i)) & 3);
				const int *e0 = d->out[2 * s], *e1 = d->out[2 * s + 1];
				check_u8(i % 4, i / 4, mix(e0[0], e1[0], d->ib, idx[i]),
				    mix(e0[1], e1[1], d->ib, idx[i]), mix(e0[2], e1[2], d->ib, idx[i]),
				    d->ab ? mix(e0[3], e1[3], d->ib, idx[i]) : 255);
			}
		}
	}
}

/* Modes 4 and 5: one subset, a second index set for alpha, rotation (table 133) and, in mode 4,
 * the index selection bit that swaps which set the colour uses. */
static void test_bc7_two_index_sets(void)
{
	static const struct {
		int mode, cb, ab, ib2, color_at, alpha_at, index_at, index2_at;
		int raw[2][4], out[2][4];
	} d[2] = {
		/* colour (v << 3) | (v >> 2), alpha (v << 2) | (v >> 4). The red end points differ by 16
		 * or 32 in both modes, so that some interpolations end in exactly one half. */
		{4, 5, 6, 3, 8, 38, 50, 81, {{0, 0, 9, 5}, {2, 30, 17, 50}},
		    {{0, 0, 74, 20}, {16, 247, 140, 203}}},
		/* colour (v << 1) | (v >> 6), alpha stored whole */
		{5, 7, 8, 2, 8, 50, 66, 97, {{0, 127, 65, 17}, {16, 100, 20, 230}},
		    {{0, 255, 131, 17}, {32, 201, 40, 230}}},
	};
	for (int m = 0; m < 2; m++)
		for (int rot = 0; rot < 4; rot++)
			for (int isb = 0; isb < (d[m].mode == 4 ? 2 : 1); isb++) {
				uint8_t b[16] = {0};
				int first[16], second[16];
				for (int i = 0; i < 16; i++) {
					first[i] = (i * 3 + 1) % 4;
					second[i] = (i * 5 + 2) % (1 << d[m].ib2);
				}
				first[0] %= 2;
				second[0] %= 1 << (d[m].ib2 - 1);
				put(b, d[m].mode, 1, 1);
				put(b, d[m].mode + 1, 2, (unsigned)rot);
				if (d[m].mode == 4)
					put(b, 7, 1, (unsigned)isb);
				for (int e = 0; e < 2; e++) {
					for (int c = 0; c < 3; c++)
						put(b, d[m].color_at + (c * 2 + e) * d[m].cb, d[m].cb,
						    (unsigned)d[m].raw[e][c]);
					put(b, d[m].alpha_at + e * d[m].ab, d[m].ab, (unsigned)d[m].raw[e][3]);
				}
				CHECK_EQ(put_indices(b, d[m].index_at, 2, first, 0, 0), d[m].index2_at);
				CHECK_EQ(put_indices(b, d[m].index2_at, d[m].ib2, second, 0, 0), 128);
				clear();
				CHECK_EQ(ate_decode_bc7_block(b, img, STRIDE), ATE_BC7_OK);
				check_padding();
				for (int i = 0; i < 16; i++) {
					int v[4];
					for (int c = 0; c < 4; c++) {
						bool from_second = (c == 3) != (isb != 0);
						v[c] = mix(d[m].out[0][c], d[m].out[1][c], from_second ? d[m].ib2 : 2,
						    from_second ? second[i] : first[i]);
					}
					if (rot) {
						int t = v[3];
						v[3] = v[rot - 1];
						v[rot - 1] = t;
					}
					check_u8(i % 4, i / 4, v[0], v[1], v[2], v[3]);
				}
			}
}

/* Mode 6: one subset, 7 bits and a P bit per end point, 4 bit indices, texel i has index i. */
static void check_bc7_mode6(const int raw[2][4], const int p[2], const int e[2][4])
{
	uint8_t b[16] = {0};
	int idx[16];
	for (int i = 0; i < 16; i++)
		idx[i] = i;
	put(b, 6, 1, 1);
	for (int c = 0; c < 4; c++)
		for (int k = 0; k < 2; k++)
			put(b, 7 + (c * 2 + k) * 7, 7, (unsigned)raw[k][c]);
	put(b, 63, 1, (unsigned)p[0]);
	put(b, 64, 1, (unsigned)p[1]);
	CHECK_EQ(put_indices(b, 65, 4, idx, 0, 0), 128);
	clear();
	CHECK_EQ(ate_decode_bc7_block(b, img, STRIDE), ATE_BC7_OK);
	check_padding();
	for (int i = 0; i < 16; i++)
		check_u8(i % 4, i / 4, mix(e[0][0], e[1][0], 4, i), mix(e[0][1], e[1][1], 4, i),
		    mix(e[0][2], e[1][2], 4, i), mix(e[0][3], e[1][3], 4, i));
}

/* End points (127, 0, 64, 10) with P = 1 give (255, 1, 129, 21); (0, 127, 1, 100) with P = 0 give
 * (0, 254, 2, 200). */
static void test_bc7_mode6(void)
{
	static const int raw[2][4] = {{127, 0, 64, 10}, {0, 127, 1, 100}};
	static const int p[2] = {1, 0};
	static const int e[2][4] = {{255, 1, 129, 21}, {0, 254, 2, 200}};
	check_bc7_mode6(raw, p, e);
	/* by hand: weight 4 gives (60 * 255 + 32) >> 6 = 239 and (60 + 4 * 254 + 32) >> 6 = 17 */
	check_u8(0, 0, 255, 1, 129, 21);
	check_u8(1, 0, 239, 17, 121, 32);
	check_u8(3, 3, 0, 254, 2, 200);
}

/* The end points of every channel differ by 32, so every odd weight interpolates to exactly one half
 * and the rounding constant 32 of equation 2 shows. Index 3 has weight 13: for red,
 * (51 * 1 + 13 * 33 + 32) >> 6 = 8, where a constant of 31 would give 7. */
static void test_bc7_mode6_rounding(void)
{
	static const int raw[2][4] = {{0, 16, 64, 10}, {16, 0, 80, 26}};
	static const int p[2] = {1, 1};
	static const int e[2][4] = {{1, 33, 129, 21}, {33, 1, 161, 53}};
	check_bc7_mode6(raw, p, e);
	check_u8(3, 0, 8, 27, 136, 28);
}

/* A mode byte of 0 is reserved: the specification asks for zero in every channel but allows 1.0
 * in alpha; zero is chosen (GUESS G28). */
static void test_bc7_reserved(void)
{
	uint8_t b[16];
	memset(b, 0xFF, sizeof b);
	b[0] = 0;
	clear();
	CHECK_EQ(ate_decode_bc7_block(b, img, STRIDE), ATE_BC7_RESERVED);
	check_padding();
	for (int i = 0; i < 16; i++)
		check_u8(i % 4, i / 4, 0, 0, 0, 0);
}

int main(void)
{
	test_bc1_four_colours();
	test_bc1_punch_through();
	test_bc1_exact();
	test_mode_choice();
	test_bc3();
	test_bc4();
	test_bc5();
	test_texel_formats();
	test_bc7_partitioned();
	test_bc7_two_index_sets();
	test_bc7_mode6();
	test_bc7_mode6_rounding();
	test_bc7_reserved();
	CHECK_DONE();
}
