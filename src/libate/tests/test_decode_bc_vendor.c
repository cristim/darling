/* SPDX-License-Identifier: GPL-3.0-only */
/* BC1, BC3, BC4 and BC5 blocks built by hand from the Khronos Data Format Specification 1.4
 * (sections 18 and 19); no expected value comes from the decoder under test. CTest links
 * with --wrap so that the one-time set-up of rgbcx can be counted. */
#include <pthread.h>
#include <stdint.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/decode.h"
#include "../src/core/texel.h"

#define RATIO(n, d) ((float)((double)(n) / (double)(d)))
#define U8(v) RATIO(v, 255)
#define STRIDE 20 /* floats per row: wider than 4 texels, so a stride mix-up shows */
#define SENTINEL (-7.0f)

/* rgbcx::init(rgbcx::bc1_approx_mode), intercepted by the linker */
#define RGBCX_INIT _ZN5rgbcx4initENS_15bc1_approx_modeE
#define CAT2(a, b) a##b
#define CAT(a, b) CAT2(a, b)
void CAT(__real_, RGBCX_INIT)(int mode);
void CAT(__wrap_, RGBCX_INIT)(int mode);
static int init_calls;

void CAT(__wrap_, RGBCX_INIT)(int mode)
{
	__atomic_add_fetch(&init_calls, 1, __ATOMIC_SEQ_CST);
	CAT(__real_, RGBCX_INIT)(mode);
}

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

/* ---- first use ---- */

#define THREADS 8

/* BC1 block: colour0 red (0xF800), colour1 blue (0x001F), codes 0 1 2 3 in every row */
static const uint8_t first_blk[8] = {0x00, 0xF8, 0x1F, 0x00, 0xE4, 0xE4, 0xE4, 0xE4};
static pthread_barrier_t barrier;

static void *first_use(void *arg)
{
	float *out = arg;
	pthread_barrier_wait(&barrier);
	ate_decode_bc1_block(first_blk, out, 16);
	return NULL;
}

static void test_first_use(void)
{
	static float out[THREADS][64];
	pthread_t t[THREADS];
	CHECK_EQ(init_calls, 0);
	CHECK(pthread_barrier_init(&barrier, NULL, THREADS) == 0);
	for (int i = 0; i < THREADS; i++)
		CHECK(pthread_create(&t[i], NULL, first_use, out[i]) == 0);
	for (int i = 0; i < THREADS; i++)
		CHECK(pthread_join(t[i], NULL) == 0);
	pthread_barrier_destroy(&barrier);
	CHECK_EQ(init_calls, 1);
	/* code 2 = (2 c0 + c1) / 3 = (170, 0, 85); code 3 = (85, 0, 170) */
	static const int r[4] = {255, 0, 170, 85};
	for (int i = 0; i < THREADS; i++)
		for (int k = 0; k < 16; k++) {
			CHECK(out[i][4 * k] == U8(r[k % 4]));
			CHECK(out[i][4 * k + 2] == U8(255 - r[k % 4]));
		}
}

/* ---- BC1 ---- */

/* Colour 0 = (31, 0, 0) = 0xF800 > colour 1 = (0, 0, 31) = 0x001F. Code bytes per row: 0xE4
 * (0 1 2 3), 0x1B (3 2 1 0), 0x55 (all 1), 0xAA (all 2). */
static void test_bc1_four_colours(void)
{
	const uint8_t b[8] = {0x00, 0xF8, 0x1F, 0x00, 0xE4, 0x1B, 0x55, 0xAA};
	static const int code[4][4] = {{0, 1, 2, 3}, {3, 2, 1, 0}, {1, 1, 1, 1}, {2, 2, 2, 2}};
	static const int red[4] = {255, 0, 170, 85};
	RUN(ate_decode_bc1_block, b);
	for (int y = 0; y < 4; y++)
		for (int x = 0; x < 4; x++)
			check_u8(x, y, red[code[y][x]], 0, 255 - red[code[y][x]], 255);
}

/* Colour 0 = (0, 0, 31) = 0x001F < colour 1 = (31, 63, 0) = 0xFFE0: three colours, code 2 the
 * mean (127.5, rounded down, GUESS G26) and code 3 transparent black. */
static void test_bc1_punch_through(void)
{
	const uint8_t b[8] = {0x1F, 0x00, 0xE0, 0xFF, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, b);
	for (int y = 0; y < 4; y++) {
		check_u8(0, y, 0, 0, 255, 255);
		check_u8(1, y, 255, 255, 0, 255);
		check_u8(2, y, 127, 127, 127, 255);
		check_u8(3, y, 0, 0, 0, 0);
	}
	/* equal colours are the three colour mode too */
	const uint8_t e[8] = {0x00, 0xF8, 0x00, 0xF8, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, e);
	for (int x = 0; x < 4; x++)
		check_u8(x, 3, x < 3 ? 255 : 0, 0, 0, x < 3 ? 255 : 0);
}

/* The specification's figure 46: colour 0 = (29, 60, 1) = 0xEF81, colour 1 = (20, 2, 30) =
 * 0xA05E. Bit replication gives (239, 243, 8) and (165, 8, 247). Code 2 = (2 c0 + c1) / 3 =
 * (214.33, 164.67, 87.67), code 3 = (189.67, 86.33, 167.33), each rounded down (GUESS G26).
 * Colour 0 = (30, 50, 3) = 0xF643 and colour 1 = (4, 9, 22) = 0x2136 give (247, 203, 24) and
 * (33, 36, 181); code 2 = (175.67, 147.33, 76.33), code 3 = (104.33, 91.67, 128.67). */
static void test_bc1_rounding(void)
{
	const uint8_t b[8] = {0x81, 0xEF, 0x5E, 0xA0, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, b);
	check_u8(0, 0, 239, 243, 8, 255);
	check_u8(1, 0, 165, 8, 247, 255);
	check_u8(2, 0, 214, 164, 87, 255);
	check_u8(3, 0, 189, 86, 167, 255);
	const uint8_t c[8] = {0x43, 0xF6, 0x36, 0x21, 0xE4, 0xE4, 0xE4, 0xE4};
	RUN(ate_decode_bc1_block, c);
	check_u8(2, 0, 175, 147, 76, 255);
	check_u8(3, 0, 104, 91, 128, 255);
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

	/* a unorm8 value widens to v * 257 */
	const uint8_t c[8] = {0x81, 0xEF, 0x5E, 0xA0, 0, 0, 0, 0};
	RUN(ate_decode_bc1_block, c);
	ate_texel_pack(at_texel_format_rgba8_unorm, img, 1, u8);
	ate_texel_pack(at_texel_format_rgba16_unorm, img, 1, u16);
	CHECK_EQ(u8[0], 239);
	CHECK_EQ(u8[1], 243);
	CHECK_EQ(u16[0], 239 * 257);
	CHECK_EQ(u16[1], 243 * 257);
}

int main(void)
{
	test_first_use(); /* must run first */
	test_bc1_four_colours();
	test_bc1_punch_through();
	test_bc1_rounding();
	test_bc3();
	test_bc4();
	test_bc5();
	test_texel_formats();
	CHECK_EQ(init_calls, 1);
	CHECK_DONE();
}
