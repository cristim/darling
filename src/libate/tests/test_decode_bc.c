/* SPDX-License-Identifier: GPL-3.0-only */
/* at_encoder_decompress_texels for the BCn formats. The blocks are built by hand from the Khronos
 * Data Format Specification 1.4 (sections 18, 19, 20.1 and 20.2) and the expected texels worked out
 * from it; none comes from the decoders under test. Block and texel buffers that a call must not
 * overrun are allocated with exactly the size it may touch. */
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/encoder.h"

static void make(struct at_encoder *e, at_texel_format_t t, at_alpha_t ta, at_block_format_t b,
    at_alpha_t ba, const float *bg)
{
	memset(e, 0, sizeof *e);
	CHECK(ate_config_init(&e->cfg, t, ta, b, ba, bg));
}

/* straight alpha on both sides where the texel format has it */
static void make_plain(struct at_encoder *e, at_texel_format_t t, at_block_format_t b)
{
	at_alpha_t a = ate_texel_info(t)->has_alpha ? at_alpha_not_premultiplied : at_alpha_opaque;
	make(e, t, a, b, a, NULL);
}

static at_error_t run(struct at_encoder *e, const void *blocks, size_t brow, void *tex, uint32_t w,
    uint32_t h, size_t trow, at_flags_t flags)
{
	at_block_buffer_t src = {(void *)blocks, brow, 0};
	at_texel_region_t dst = {tex, {w, h, 1}, trow, 0};
	return at_encoder_decompress_texels(e, &src, &dst, flags);
}

static void put(uint8_t *b, uint32_t pos, uint32_t n, uint32_t v)
{
	for (uint32_t i = 0; i < n; i++)
		b[(pos + i) >> 3] |= (uint8_t)(((v >> i) & 1) << ((pos + i) & 7));
}

/* BC6H mode 3 (spec 20.2: two 10-bit endpoints, no transform), indices of texels 0 to 2 */
static void bc6_block(uint8_t blk[16], const unsigned e0[3], const unsigned e1[3], unsigned i0,
    unsigned i1, unsigned i2)
{
	memset(blk, 0, 16);
	put(blk, 0, 5, 3);
	for (int c = 0; c < 3; c++) {
		put(blk, 5 + 10 * c, 10, e0[c]);
		put(blk, 35 + 10 * c, 10, e1[c]);
	}
	put(blk, 65, 3, i0);
	put(blk, 68, 4, i1);
	put(blk, 72, 4, i2);
}

/* BC7 mode 6 (spec 20.1: RGBA 7777 plus a p-bit per endpoint, both 1 here, 4-bit indices).
 * Endpoints (255, 1, 1, 255) and (1, 255, 1, 1); texels 0, 1, 2 have indices 0, 15, 5. */
static void bc7_block(uint8_t blk[16])
{
	static const uint8_t v[8] = {127, 0, 0, 127, 0, 0, 127, 0};	/* R0 R1 G0 G1 B0 B1 A0 A1 */
	memset(blk, 0, 16);
	put(blk, 0, 7, 0x40);
	for (int i = 0; i < 8; i++)
		put(blk, 7 + 7 * i, 7, v[i]);
	put(blk, 63, 2, 3);
	put(blk, 68, 4, 15);
	put(blk, 72, 4, 5);
}

/* ---- known answers ---- */

/* channel values as k / 65535 (all of these are exact in unorm8 too) and as half floats */
#define F1 65535
#define T1 21845
#define T2 43690
#define P1 13107
#define P2 26214
#define H1 0x3C00
#define HT1 0x3555
#define HT2 0x3955
#define HP1 0x3266
#define HP2 0x3666
#define HN1 0xBC00
#define HN6 0xB8CD	/* -0.6 */
#define HN2 0xB266	/* -0.2 */

/* One block whose texels depend on the column only: texel x of every row has code x. */
struct columns {
	at_block_format_t format;
	uint8_t blk[16];
	unsigned u16[4][4];	/* by column; unused for the signed formats */
	uint16_t half[4][4];
};

/* BC1 colours 0xF800 and 0x001F give red, blue and the two thirds; BC2 and BC3 store them the other
 * way round, where BC1 would have three colours and they still have four. BC2 alpha nibbles are
 * 0, 5, 10, 15. BC3 alpha, BC4 and BC5 have end points 0 and 255 (six value mode): codes 0 to 3 are
 * 0, 1, 1/5, 2/5, and the BC5 green codes 1, 0, 3, 2. The signed end points are -127 and 127: codes
 * 0 to 3 are -1, 1, -0.6, -0.2. */
#define COLOUR_F800_001F 0x00, 0xF8, 0x1F, 0x00, 0xE4, 0xE4, 0xE4, 0xE4
#define COLOUR_001F_F800 0x1F, 0x00, 0x00, 0xF8, 0xE4, 0xE4, 0xE4, 0xE4
#define CODES_0123 0x88, 0x86, 0x68, 0x88, 0x86, 0x68
#define CODES_1032 0xC1, 0x14, 0x4C, 0xC1, 0x14, 0x4C
static const struct columns columns[] = {
	{at_block_format_bc1, {COLOUR_F800_001F},
	 {{F1, 0, 0, F1}, {0, 0, F1, F1}, {T2, 0, T1, F1}, {T1, 0, T2, F1}},
	 {{H1, 0, 0, H1}, {0, 0, H1, H1}, {HT2, 0, HT1, H1}, {HT1, 0, HT2, H1}}},
	/* three colour mode: the mean and transparent black (0.5 is 32768 in unorm16) */
	{at_block_format_bc1, {COLOUR_001F_F800},
	 {{0, 0, F1, F1}, {F1, 0, 0, F1}, {32768, 0, 32768, F1}, {0, 0, 0, 0}},
	 {{0, 0, H1, H1}, {H1, 0, 0, H1}, {0x3800, 0, 0x3800, H1}, {0, 0, 0, 0}}},
	{at_block_format_bc2, {0x50, 0xFA, 0x50, 0xFA, 0x50, 0xFA, 0x50, 0xFA, COLOUR_001F_F800},
	 {{0, 0, F1, 0}, {F1, 0, 0, T1}, {T1, 0, T2, T2}, {T2, 0, T1, F1}},
	 {{0, 0, H1, 0}, {H1, 0, 0, HT1}, {HT1, 0, HT2, HT2}, {HT2, 0, HT1, H1}}},
	{at_block_format_bc3, {0x00, 0xFF, CODES_0123, COLOUR_001F_F800},
	 {{0, 0, F1, 0}, {F1, 0, 0, F1}, {T1, 0, T2, P1}, {T2, 0, T1, P2}},
	 {{0, 0, H1, 0}, {H1, 0, 0, H1}, {HT1, 0, HT2, HP1}, {HT2, 0, HT1, HP2}}},
	{at_block_format_bc4, {0x00, 0xFF, CODES_0123},
	 {{0, 0, 0, F1}, {F1, 0, 0, F1}, {P1, 0, 0, F1}, {P2, 0, 0, F1}},
	 {{0, 0, 0, H1}, {H1, 0, 0, H1}, {HP1, 0, 0, H1}, {HP2, 0, 0, H1}}},
	{at_block_format_bc5, {0x00, 0xFF, CODES_0123, 0x00, 0xFF, CODES_1032},
	 {{0, F1, 0, F1}, {F1, 0, 0, F1}, {P1, P2, 0, F1}, {P2, P1, 0, F1}},
	 {{0, H1, 0, H1}, {H1, 0, 0, H1}, {HP1, HP2, 0, H1}, {HP2, HP1, 0, H1}}},
	{at_block_format_bc4s, {0x81, 0x7F, CODES_0123}, {{0}},
	 {{HN1, 0, 0, H1}, {H1, 0, 0, H1}, {HN6, 0, 0, H1}, {HN2, 0, 0, H1}}},
	{at_block_format_bc5s, {0x81, 0x7F, CODES_0123, 0x81, 0x7F, CODES_1032}, {{0}},
	 {{HN1, H1, 0, H1}, {H1, HN1, 0, H1}, {HN6, HN2, 0, H1}, {HN2, HN6, 0, H1}}},
};

/* IEC 61966-2-1 of k / 65535, as a stored value of at most max */
static unsigned lin(unsigned k, unsigned max)
{
	/* 32768 stands for the one value that is not k / 65535: 0.5, the BC1 three colour mean */
	long double s = k == 32768 ? 0.5L : k / 65535.0L;
	long double v = s <= 0.04045L ? s / 12.92L : powl((s + 0.055L) / 1.055L, 2.4L);
	return (unsigned)floorl(v * max + 0.5L);
}

/* the texel of the block that channel i of an 8 x 4 RGBA region shows */
#define AT(i) ((i) / 32 * 4 + (i) / 4 % 4)

/* Decodes two copies of the block side by side (a decoder of the wrong block size reads the second
 * one) into rgba8, rgba16 and half texels; all 32 must match want (u16 NULL: the format needs a
 * float texel format). */
static void check_block(at_block_format_t format, const uint8_t *blk, const unsigned (*u16)[4],
    const uint16_t (*half)[4], at_error_t status)
{
	size_t len = ate_block_info(format)->bytes;
	uint8_t *src = malloc(2 * len);
	struct at_encoder e;
	uint16_t f[128], u[128];
	uint8_t b[128];
	memcpy(src, blk, len);
	memcpy(src + len, blk, len);

	make_plain(&e, at_texel_format_rgba16_float, format);
	CHECK_EQ(run(&e, src, 0, f, 8, 4, 0, 0), status);
	for (int i = 0; i < 128; i++)
		CHECK_EQ(f[i], half[AT(i)][i % 4]);
	if (u16) {
		make_plain(&e, at_texel_format_rgba16_unorm, format);
		CHECK_EQ(run(&e, src, 0, u, 8, 4, 0, 0), status);
		make_plain(&e, at_texel_format_rgba8_unorm, format);
		CHECK_EQ(run(&e, src, 0, b, 8, 4, 0, 0), status);
		for (int i = 0; i < 128; i++) {
			CHECK_EQ(u[i], u16[AT(i)][i % 4]);
			CHECK_EQ(b[i], (u16[AT(i)][i % 4] + 128) / 257);
		}
		/* the flag linearises the colour channels, not alpha */
		CHECK_EQ(run(&e, src, 0, b, 8, 4, 0, at_flags_srgb_linear_texels), status);
		make_plain(&e, at_texel_format_rgba16_unorm, format);
		CHECK_EQ(run(&e, src, 0, u, 8, 4, 0, at_flags_srgb_linear_texels), status);
		for (int i = 0; i < 128; i++) {
			unsigned v = u16[AT(i)][i % 4];
			CHECK_EQ(u[i], i % 4 < 3 ? lin(v, 65535) : v);
			CHECK_EQ(b[i], i % 4 < 3 ? lin(v, 255) : (v + 128) / 257);
		}
	}
	free(src);
}

static void test_column_blocks(void)
{
	for (size_t k = 0; k < sizeof columns / sizeof columns[0]; k++) {
		const struct columns *c = &columns[k];
		unsigned u16[16][4];
		uint16_t half[16][4];
		for (int i = 0; i < 16; i++) {
			memcpy(u16[i], c->u16[i % 4], sizeof u16[i]);
			memcpy(half[i], c->half[i % 4], sizeof half[i]);
		}
		check_block(c->format, c->blk, ate_block_info(c->format)->is_signed ? NULL :
		    (const unsigned (*)[4])u16, (const uint16_t (*)[4])half, 0);
	}
}

/* BC6H: texels 0, 1, 2 have indices 0, 15, 1 (weights 0, 64, 4) and the rest index 0. Unsigned end
 * points (0, 1023, 0) and (1023, 0, 0): unquantized 0 and 65535, finished by 31 / 64. Signed end
 * points (-512, 0, 511) and (511, -512, 0): unquantized -32767, 0, 32767, finished by 31 / 32. */
static void test_bc6(void)
{
	static const unsigned ue0[3] = {0, 1023, 0}, ue1[3] = {1023, 0, 0};
	static const unsigned se0[3] = {0x200, 0, 0x1FF}, se1[3] = {0x1FF, 0x200, 0};
	static const uint16_t u[3][4] = {{0, 0x7BFF, 0, H1}, {0x7BFF, 0, 0, H1}, {0x07C0, 0x743F, 0, H1}};
	static const uint16_t s[3][4] = {{0xFBFF, 0, 0x7BFF, H1}, {0x7BFF, 0xFBFF, 0, H1},
	    {0xEC7F, 0x87C0, 0x743F, H1}};
	for (int sg = 0; sg < 2; sg++) {
		uint8_t blk[16];
		uint16_t half[16][4];
		bc6_block(blk, sg ? se0 : ue0, sg ? se1 : ue1, 0, 15, 1);
		for (int i = 0; i < 16; i++)
			memcpy(half[i], (sg ? s : u)[i < 3 ? i : 0], sizeof half[i]);
		check_block(sg ? at_block_format_bc6 : at_block_format_bc6u, blk, NULL,
		    (const uint16_t (*)[4])half, 0);
	}
}

/* index 5 (weight 21) gives (172, 84, 1, 172) */
static void test_bc7(void)
{
	static const unsigned u[3][4] = {{F1, 257, 257, F1}, {257, F1, 257, 257},
	    {172 * 257, 84 * 257, 257, 172 * 257}};
	static const uint16_t h[3][4] = {{H1, 0x1C04, 0x1C04, H1}, {0x1C04, H1, 0x1C04, 0x1C04},
	    {0x3965, 0x3545, 0x1C04, 0x3965}};
	uint8_t blk[16];
	unsigned u16[16][4];
	uint16_t half[16][4];
	bc7_block(blk);
	for (int i = 0; i < 16; i++) {
		memcpy(u16[i], u[i < 3 ? i : 0], sizeof u16[i]);
		memcpy(half[i], h[i < 3 ? i : 0], sizeof half[i]);
	}
	check_block(at_block_format_bc7, blk, (const unsigned (*)[4])u16, (const uint16_t (*)[4])half, 0);
}

/* The EOTF applies to the interpolated value, not to one cut to 8 bits: red 2 / 93 (code 2 between
 * red 1 / 31 and 0) is in the linear segment, 2 / 93 / 12.92 * 65535 = 109.09. Cut to 5 / 255 first
 * it would give 99. */
static void test_srgb_precision(void)
{
	static const uint8_t blk[8] = {0x00, 0x08, 0x00, 0x00, 0xAA, 0xAA, 0xAA, 0xAA};
	struct at_encoder e;
	uint16_t u[64];
	make_plain(&e, at_texel_format_rgba16_unorm, at_block_format_bc1);
	CHECK_EQ(run(&e, blk, 0, u, 4, 4, 0, at_flags_srgb_linear_texels), 0);
	CHECK_EQ(u[0], 109);
}

int main(void)
{
	test_column_blocks();
	test_bc6();
	test_bc7();
	test_srgb_precision();
	CHECK_DONE();
}
