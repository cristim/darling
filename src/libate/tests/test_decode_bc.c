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

	/* both sides of the 0.04045 threshold, from BC4: (4 * 10 + 3 * 9) / 7 / 255 = 0.03754 is
	 * linear, / 12.92 * 65535 = 190.39; 14 / 255 = 0.05490 is not, and gives 287.79 */
	static const uint8_t low[8] = {10, 9, 4}, high[8] = {14, 14};
	make_plain(&e, at_texel_format_rgba16_unorm, at_block_format_bc4);
	CHECK_EQ(run(&e, low, 0, u, 4, 4, 0, at_flags_srgb_linear_texels), 0);
	CHECK_EQ(u[0], 190);
	CHECK_EQ(run(&e, high, 0, u, 4, 4, 0, at_flags_srgb_linear_texels), 0);
	CHECK_EQ(u[0], 288);
}

/* G15: signed and HDR formats need a float texel format and refuse the sRGB flag (which is checked
 * first); every other combination decodes. A refused call writes nothing. */
static void test_combinations(void)
{
	uint8_t blk[16], tex[4 * 4 * 8];
	bc7_block(blk);	/* legal in every format: as BC6H it is a mode 0 block */
	for (at_block_format_t f = at_block_format_bc1; f <= at_block_format_bc7; f++) {
		bool special = f == at_block_format_bc4s || f == at_block_format_bc5s ||
		    f == at_block_format_bc6 || f == at_block_format_bc6u;
		for (at_texel_format_t t = 1; t < at_texel_format_count; t++)
			for (int srgb = 0; srgb < 2; srgb++) {
				struct at_encoder e;
				make_plain(&e, t, f);
				at_error_t want = !special ? 0 : srgb ? at_error_invalid_flag :
				    ate_texel_info(t)->is_float ? 0 : at_error_operation_unsupported;
				memset(tex, 0xA5, sizeof tex);
				at_error_t got = run(&e, blk, 0, tex, 4, 4, 0,
				    srgb ? at_flags_srgb_linear_texels : 0);
				CHECK_EQ(got, want);
				if (got) {
					bool touched = false;
					for (size_t i = 0; i < sizeof tex; i++)
						touched |= tex[i] != 0xA5;
					CHECK(!touched);
				}
			}
	}
}

/* BC1 red through every luma weight: 54, 18, then the thirds 42 and 30 */
static void test_luma(void)
{
	static const uint8_t blk[8] = {COLOUR_F800_001F};
	static const uint8_t want[4] = {54, 18, 42, 30};
	struct at_encoder e;
	uint8_t tex[16];
	make_plain(&e, at_texel_format_l8_unorm, at_block_format_bc1);
	CHECK_EQ(run(&e, blk, 0, tex, 4, 4, 0, 0), 0);
	for (int i = 0; i < 16; i++)
		CHECK_EQ(tex[i], want[i % 4]);
}

/* The BC2 block above: colours (0, 0, 1), (1, 0, 0), (1/3, 0, 2/3), (2/3, 0, 1/3) with alpha
 * 0, 1/3, 2/3, 1, through the alpha kinds; the background is (0.2, 0.4, 0.6). */
static void test_alpha(void)
{
	static const struct {
		at_alpha_t block, texel;
		uint8_t want[4][4];
	} c[] = {
		{at_alpha_not_premultiplied, at_alpha_opaque,
		 {{51, 102, 153, 255}, {119, 68, 102, 255}, {74, 34, 164, 255}, {170, 0, 85, 255}}},
		{at_alpha_not_premultiplied, at_alpha_premultiplied,
		 {{0, 0, 0, 0}, {85, 0, 0, 85}, {57, 0, 113, 170}, {170, 0, 85, 255}}},
		/* colour above alpha is clamped to it */
		{at_alpha_premultiplied, at_alpha_premultiplied,
		 {{0, 0, 0, 0}, {85, 0, 0, 85}, {85, 0, 170, 170}, {170, 0, 85, 255}}},
		{at_alpha_opaque, at_alpha_not_premultiplied,
		 {{0, 0, 255, 255}, {255, 0, 0, 255}, {85, 0, 170, 255}, {170, 0, 85, 255}}},
	};
	static const float bg[3] = {0.2f, 0.4f, 0.6f};
	for (size_t k = 0; k < sizeof c / sizeof c[0]; k++) {
		struct at_encoder e;
		uint8_t tex[64];
		make(&e, at_texel_format_rgba8_unorm, c[k].texel, at_block_format_bc2, c[k].block, bg);
		CHECK_EQ(run(&e, columns[2].blk, 0, tex, 4, 4, 0, 0), 0);
		for (int i = 0; i < 64; i++)
			CHECK_EQ(tex[i], c[k].want[i / 4 % 4][i % 4]);
	}
}

/* 2 x 2 blocks of one colour each (red, green, blue, white), a 6 x 7 region, padded block and texel
 * rows: the output tells the block of every texel and the padding stays. */
static void test_region(at_block_format_t bf, at_texel_format_t tf)
{
	static const bool colour[4][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}, {1, 1, 1}};
	static const uint16_t c565[4] = {0xF800, 0x07E0, 0x001F, 0xFFFF};
	size_t len = ate_block_info(bf)->bytes, brow = 2 * len + 8, blen = brow + 2 * len;
	size_t width = ate_texel_info(tf)->bytes_per_texel / 4, row = 6 * 4 * width, pad = row + 8;
	size_t tlen = 6 * pad + row;
	uint8_t *blocks = malloc(blen), *tex = malloc(tlen);
	struct at_encoder e;
	memset(blocks, 0xFF, blen);
	for (int i = 0; i < 4; i++) {
		uint8_t *b = blocks + (i / 2) * brow + (i % 2) * len;
		if (bf == at_block_format_bc1) {
			memset(b, 0, len);
			b[0] = b[2] = (uint8_t)c565[i];
			b[1] = b[3] = (uint8_t)(c565[i] >> 8);
		} else {
			unsigned v[3];
			for (int c = 0; c < 3; c++)
				v[c] = colour[i][c] ? 1023 : 0;
			bc6_block(b, v, v, 0, 0, 0);
		}
	}
	make_plain(&e, tf, bf);
	for (int flip = 0; flip < 2; flip++) {
		memset(tex, 0xA5, tlen);
		CHECK_EQ(run(&e, blocks, brow, tex, 6, 7, pad,
		    flip ? at_flags_flip_texel_region_vertically : 0), 0);
		unsigned bad = 0;
		for (size_t i = 0; i < tlen; i++) {
			size_t y = i / pad, x = i % pad;
			if (x >= row) {
				bad += tex[i] != 0xA5;
				continue;
			}
			size_t sy = flip ? 6 - y : y, c = x / width % 4;
			bool on = c == 3 || colour[sy / 4 * 2 + x / (16 * width)][c];
			unsigned got, want;
			if (width == 1) {
				got = tex[i];
				want = on ? 255 : 0;
			} else {
				uint16_t h;
				memcpy(&h, tex + (i & ~(size_t)1), 2);
				got = h;
				want = !on ? 0 : c == 3 ? H1 : 0x7BFF;
			}
			bad += got != want;
		}
		CHECK_EQ(bad, 0);
	}
	free(blocks);
	free(tex);
}

/* Tight strides (all 0) with 8-byte blocks and 8-byte texels: two slices of 65 x 2 BC1 blocks, wider
 * than one strip of the decoder. Block k has red (k mod 32) / 31 and blue (k / 32) / 31. */
static void test_tight(void)
{
	enum { W = 260, H = 8, D = 2, BLOCKS = 65 * 2 * D };
	uint8_t *blocks = calloc(BLOCKS, 8);
	uint16_t *tex = malloc(W * H * D * 8);
	struct at_encoder e;
	for (unsigned k = 0; k < BLOCKS; k++) {
		unsigned c = (k % 32) << 11 | k / 32;
		blocks[8 * k] = blocks[8 * k + 2] = (uint8_t)c;
		blocks[8 * k + 1] = blocks[8 * k + 3] = (uint8_t)(c >> 8);
	}
	make_plain(&e, at_texel_format_rgba16_unorm, at_block_format_bc1);
	at_block_buffer_t src = {blocks, 0, 0};
	at_texel_region_t dst = {tex, {W, H, D}, 0, 0};
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &dst, 0), 0);
	unsigned bad = 0;
	for (unsigned i = 0; i < W * H * D; i++) {
		unsigned x = i % W, y = i / W % H, z = i / (W * H), k = (z * 2 + y / 4) * 65 + x / 4;
		unsigned want[4] = {(k % 32 * 65535 * 2 + 31) / 62, 0, (k / 32 * 65535 * 2 + 31) / 62, 65535};
		for (int c = 0; c < 4; c++)
			bad += tex[4 * i + c] != want[c];
	}
	CHECK_EQ(bad, 0);
	free(blocks);
	free(tex);
}

/* G20, G28: a reserved block gives -3 once the whole region is written, before or after a good one;
 * its texels are (0, 0, 0, 1) in BC6H and (0, 0, 0, 0) in BC7. */
static void test_reserved(void)
{
	static const uint8_t modes[] = {0x13, 0x17, 0x1B, 0x1F, 0x00};
	static const unsigned white[3] = {1023, 1023, 1023};
	for (size_t m = 0; m < sizeof modes; m++) {
		bool seven = modes[m] == 0;
		for (int sg = 0; sg < (seven ? 1 : 2); sg++)
			for (int at = 0; at < 2; at++) {
				uint8_t blocks[32];
				uint16_t tex[8 * 4 * 4];
				struct at_encoder e;
				uint8_t *bad = blocks + 16 * at, *good = blocks + 16 * !at;
				memset(bad, 0xFF, 16);
				bad[0] = seven ? 0 : (uint8_t)(0xE0 | modes[m]);
				if (seven)
					bc7_block(good);
				else
					bc6_block(good, white, white, 0, 0, 0);
				make_plain(&e, at_texel_format_rgba16_float, seven ? at_block_format_bc7 :
				    sg ? at_block_format_bc6 : at_block_format_bc6u);
				memset(tex, 0xA5, sizeof tex);
				CHECK_EQ(run(&e, blocks, 0, tex, 8, 4, 0, 0), at_error_invalid_source_data);
				for (int y = 0; y < 4; y++) {
					const uint16_t *b = tex + 32 * y + 16 * at, *g = tex + 32 * y + 16 * !at;
					for (int i = 0; i < 16; i++)
						CHECK_EQ(b[i], !seven && i % 4 == 3 ? H1 : 0);
					/* texel 3 of the good block: index 0 */
					CHECK_EQ(g[12], seven ? H1 : sg ? 0x8000 | 0x005D : 0x7BFF);
				}
			}
	}
}

int main(void)
{
	test_column_blocks();
	test_bc6();
	test_bc7();
	test_srgb_precision();
	test_combinations();
	test_luma();
	test_alpha();
	test_region(at_block_format_bc1, at_texel_format_rgba8_unorm);
	test_region(at_block_format_bc6u, at_texel_format_rgba16_float);
	test_tight();
	test_reserved();
	CHECK_DONE();
}
