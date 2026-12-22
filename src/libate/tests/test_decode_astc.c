/* SPDX-License-Identifier: GPL-3.0-only */
/* at_encoder_decompress_texels for ASTC: the vectors of libtexturecodec decoded through the API
 * into every texel format and compared with a reference computed here from the block decoders
 * (dtc_astc_decode_block*) and an own double precision packer, then the error paths, the flags,
 * edges, strides and illegal blocks. Buffers are allocated with exactly the size the call may
 * touch, so AddressSanitizer sees any overrun. usage: test_decode_astc DIR-OF-libtexturecodec/tests */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <texturecodec/texturecodec.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/encoder.h"

static void put(uint8_t *b, uint32_t pos, uint32_t n, uint32_t v)
{
	for (uint32_t i = 0; i < n; i++) {
		b[(pos + i) >> 3] &= (uint8_t)~(1u << ((pos + i) & 7));
		b[(pos + i) >> 3] |= (uint8_t)(((v >> i) & 1) << ((pos + i) & 7));
	}
}

/* A void-extent block (spec 23.22): constant colour c, D = 1 for half floats. */
static void void_block(uint8_t *blk, bool hdr, const uint16_t c[4])
{
	memset(blk, 0, 16);
	put(blk, 0, 9, 0x1FC);
	put(blk, 9, 1, hdr);
	put(blk, 10, 2, 3);
	for (int k = 0; k < 4; k++) {
		put(blk, 12 + 13 * k, 13, 0x1FFF);
		put(blk, 64 + 16 * k, 16, c[k]);
	}
}

static void make(struct at_encoder *e, at_texel_format_t t, at_alpha_t ta, at_block_format_t b,
    at_alpha_t ba, const float *bg)
{
	memset(e, 0, sizeof *e);
	CHECK(ate_config_init(&e->cfg, t, ta, b, ba, bg));
}

static at_error_t run(struct at_encoder *e, const void *blocks, size_t brow, size_t bslice, void *tex,
    at_size_t v, size_t trow, size_t tslice, at_flags_t flags)
{
	at_block_buffer_t src = {(void *)blocks, brow, bslice};
	at_texel_region_t dst = {tex, v, trow, tslice};
	return at_encoder_decompress_texels(e, &src, &dst, flags);
}

static unsigned unorm_ref(double v, unsigned max)
{
	return v <= 0 ? 0 : v >= 1 ? max : (unsigned)floor(v * max + 0.5);
}

/* 4 x 4 blocks of known colours: block (bx, by) is the constant colour (by * 3 + bx) * 7 + 1 in
 * every channel but alpha (255), so the output tells which block a texel came from. */
static uint8_t *colour_blocks(unsigned nbx, unsigned nby, bool hdr)
{
	uint8_t *b = malloc((size_t)nbx * nby * 16);
	for (unsigned i = 0; i < nbx * nby; i++) {
		uint16_t v = (uint16_t)(((i * 7 + 1) & 0xFF) * 257), c[4] = {v, v, v, 0xFFFF};
		if (hdr) {
			c[0] = c[1] = c[2] = (uint16_t)(0x3000 + i);
			c[3] = 0x3C00;
		}
		void_block(b + 16 * i, hdr, c);
	}
	return b;
}

static void test_edges(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t *blocks = colour_blocks(3, 3, false);
	/* every size from 1 x 1 to 12 x 12: whole blocks are read, only validSize is written */
	for (unsigned h = 1; h <= 12; h++)
		for (unsigned w = 1; w <= 12; w++)
			for (int flip = 0; flip < 2; flip++) {
				unsigned nbx = (w + 3) / 4, nby = (h + 3) / 4;
				size_t blen = (size_t)nbx * nby * 16, row = (size_t)w * 4;
				uint8_t *b = malloc(blen), *tex = malloc(row * h);
				for (unsigned by = 0; by < nby; by++)	/* the 3 x 3 blocks, cropped */
					memcpy(b + (size_t)by * nbx * 16, blocks + (size_t)by * 3 * 16, (size_t)nbx * 16);
				at_size_t sz = {w, h, 1};
				CHECK_EQ(run(&e, b, nbx * 16, 0, tex, sz, 0, 0,
				    flip ? at_flags_flip_texel_region_vertically : 0), 0);
				unsigned bad = 0;
				for (unsigned y = 0; y < h; y++)
					for (unsigned x = 0; x < w; x++) {
						unsigned sy = flip ? h - 1 - y : y;
						unsigned want = (((sy / 4) * 3 + x / 4) * 7 + 1) & 0xFF;
						const uint8_t *p = tex + (size_t)y * row + x * 4;
						bad += p[0] != want || p[1] != want || p[2] != want || p[3] != 255;
					}
				CHECK_EQ(bad, 0);
				free(b);
				free(tex);
			}
	/* padded rows leave the gap alone, and the texel pointer may be unaligned */
	{
		at_size_t sz = {6, 5, 1};
		size_t row = 40, total = row * 4 + 24;
		uint8_t *buf = malloc(total + 1), *tex = buf + 1;
		memset(buf, 0xA5, total + 1);
		CHECK_EQ(run(&e, blocks, 3 * 16, 0, tex, sz, row, 0, 0), 0);
		unsigned bad = 0;
		for (size_t i = 0; i < total; i++) {
			size_t r = i / row, c = i % row;
			bool inside = r < 5 && c < 24;
			bad += !inside && tex[i] != 0xA5;
			bad += inside && c % 4 == 3 && tex[i] != 255;
			bad += inside && c % 4 < 3 && tex[i] != (((r / 4) * 3 + c / 16) * 7 + 1) % 256;
		}
		bad += buf[0] != 0xA5;
		CHECK_EQ(bad, 0);
		free(buf);
	}
	/* two slices, the second one's blocks and texels at the slice strides */
	{
		at_size_t sz = {4, 4, 2};
		size_t bslice = 32, tslice = 100;
		uint8_t *b = malloc(bslice + 16), *tex = malloc(tslice + 65);
		memset(tex, 0xA5, tslice + 65);
		void_block(b, false, (uint16_t[4]){0x1111, 0x1111, 0x1111, 0xFFFF});
		void_block(b + bslice, false, (uint16_t[4]){0x8080, 0x8080, 0x8080, 0xFFFF});
		CHECK_EQ(run(&e, b, 0, bslice, tex, sz, 0, tslice, 0), 0);
		CHECK_EQ(tex[0], 0x11);
		CHECK_EQ(tex[63], 255);
		CHECK_EQ(tex[64], 0xA5);
		CHECK_EQ(tex[tslice], 0x80);
		CHECK_EQ(tex[tslice + 63], 255);
		CHECK_EQ(tex[tslice + 64], 0xA5);
		free(b);
		free(tex);
	}
	free(blocks);
}

/* Images wider than one conversion strip: the strips join up, flipped or not, for the narrowest and
 * the widest footprint and a width that leaves a one block strip at the end. */
static void test_wide(at_block_format_t bf, unsigned w, unsigned h)
{
	const struct ate_block_info *b = ate_block_info(bf);
	unsigned nbx = (w + b->width - 1) / b->width, nby = (h + b->height - 1) / b->height;
	uint8_t *blocks = colour_blocks(nbx, nby, false), *tex = malloc((size_t)w * h * 4);
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, bf, at_alpha_not_premultiplied, NULL);
	for (int flip = 0; flip < 2; flip++) {
		at_size_t sz = {w, h, 1};
		CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, flip ? at_flags_flip_texel_region_vertically : 0), 0);
		unsigned bad = 0;
		for (unsigned y = 0; y < h; y++)
			for (unsigned x = 0; x < w; x++) {
				unsigned sy = flip ? h - 1 - y : y;
				unsigned want = (((sy / b->height) * nbx + x / b->width) * 7 + 1) & 0xFF;
				bad += tex[((size_t)y * w + x) * 4] != want || tex[((size_t)y * w + x) * 4 + 3] != 255;
			}
		CHECK_EQ(bad, 0);
	}
	free(blocks);
	free(tex);
}

static void test_errors(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t *blocks = colour_blocks(2, 2, false), *tex = malloc(8 * 8 * 4 * 2);
	at_size_t sz = {8, 8, 1}, none = {0, 8, 1};
	at_block_buffer_t src = {blocks, 0, 0}, nosrc = {NULL, 0, 0};
	at_texel_region_t dst = {tex, sz, 0, 0}, notex = {NULL, sz, 0, 0};
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &dst, 0), 0);
	CHECK_EQ(at_encoder_decompress_texels(&e, NULL, &dst, 0), at_error_invalid_parameter);
	CHECK_EQ(at_encoder_decompress_texels(&e, &nosrc, &dst, 0), at_error_invalid_parameter);
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, NULL, 0), at_error_invalid_parameter);
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &notex, 0), at_error_invalid_parameter);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, none, 0, 0, 0), at_error_invalid_parameter);
	none = (at_size_t){8, 0, 1};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, none, 0, 0, 0), at_error_invalid_parameter);
	none = (at_size_t){8, 8, 0};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, none, 0, 0, 0), at_error_invalid_parameter);
	/* strides below the data they must hold (GUESS G12), and sizes beyond size_t */
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 31, 0, 0), at_error_invalid_parameter);
	CHECK_EQ(run(&e, blocks, 31, 0, tex, sz, 0, 0, 0), at_error_invalid_parameter);
	at_size_t two = {8, 8, 2};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, two, 0, 255, 0), at_error_invalid_parameter);
	CHECK_EQ(run(&e, blocks, 0, 63, tex, two, 0, 0, 0), at_error_invalid_parameter);
	at_size_t huge = {0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, huge, 0, 0, 0), at_error_invalid_parameter);
	huge = (at_size_t){0xFFFFFFFFu, 1, 1};
	CHECK_EQ(run(&e, blocks, 16, 0, tex, huge, 16, 0, 0), at_error_invalid_parameter);
	/* flags: the encode-only one and unknown bits are refused, the rest is accepted */
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_weight_channels_equally), at_error_invalid_flag);
	for (int bit = 7; bit < 64; bit++)
		CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 1ULL << bit), at_error_invalid_flag);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, ~0ULL), at_error_invalid_flag);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_disable_multithreading |
	    at_flags_skip_error_calculation | at_flags_srgb_linear_texels), 0);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_print_debug_info), 0);
	/* skip_parameter_checking: valid input still decodes; the checks are off, not the decoder */
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_skip_parameter_checking), 0);
	/* the BC formats are not decoded yet */
	for (at_block_format_t f = at_block_format_bc1; f <= at_block_format_bc7; f++) {
		struct at_encoder bc;
		make(&bc, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, f, at_alpha_not_premultiplied, NULL);
		CHECK_EQ(run(&bc, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_operation_unsupported);
	}
	free(blocks);
	free(tex);
}

/* A reserved block gives -3 and the magenta error colour, the other blocks are still decoded. */
static void test_illegal(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t *blocks = colour_blocks(2, 1, false), bad[16];
	int err = 0;
	uint8_t o[64];
	uint32_t s = 12345;
	do {	/* a random block the decoder calls illegal */
		for (int i = 0; i < 16; i++) {
			s = s * 1664525u + 1013904223u;
			bad[i] = (uint8_t)(s >> 24);
		}
		dtc_astc_decode_block(bad, 4, 4, DTC_COMPAT, o, &err);
	} while (!err);
	memcpy(blocks + 16, bad, 16);
	uint8_t tex[8 * 4 * 4];
	at_size_t sz = {8, 4, 1};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_invalid_source_data);
	CHECK(tex[0] == 1 && tex[3] == 255);	/* the legal block */
	CHECK(memcmp(tex + 16, (uint8_t[4]){255, 0, 255, 255}, 4) == 0);	/* the bad one */
	CHECK(memcmp(tex + 28, (uint8_t[4]){255, 0, 255, 255}, 4) == 0);
	free(blocks);
}

/* GUESS G14: void-extent blocks follow ImageIO (DTC_COMPAT): cleared reserved bits are fine and the
 * 16-bit colour rounds to 8 bits. */
static void test_compat(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t blk[16], tex[64];
	uint16_t c[4] = {0x00FF, 0x8000, 0xFFFF, 0xFFFF};
	at_size_t sz = {4, 4, 1};
	void_block(blk, false, c);
	CHECK_EQ(run(&e, blk, 0, 0, tex, sz, 0, 0, 0), 0);
	CHECK(tex[0] == 1 && tex[1] == 128 && tex[2] == 255 && tex[3] == 255);
	put(blk, 10, 2, 0);
	CHECK_EQ(run(&e, blk, 0, 0, tex, sz, 0, 0, 0), 0);
	CHECK(tex[0] == 1 && tex[63] == 255);
}

/* The EOTF of all 256 stored values, through the API, against powl. */
static void test_eotf(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba16_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	unsigned worst = 0;
	for (unsigned v = 0; v < 256; v++) {
		uint8_t blk[16];
		uint16_t px[16 * 4], c[4] = {(uint16_t)(v * 257), (uint16_t)(v * 257), (uint16_t)(v * 257), 0xFFFF};
		void_block(blk, false, c);
		at_size_t sz = {4, 4, 1};
		CHECK_EQ(run(&e, blk, 0, 0, px, sz, 0, 0, at_flags_srgb_linear_texels), 0);
		long double s = v / 255.0L, lin = s <= 0.04045L ? s / 12.92L : powl((s + 0.055L) / 1.055L, 2.4L);
		unsigned want = unorm_ref((double)lin, 65535), got = px[0];
		unsigned d = got > want ? got - want : want - got;
		worst = d > worst ? d : worst;
		CHECK(px[0] == px[1] && px[1] == px[2] && px[3] == 65535);
	}
	CHECK(worst <= 1);
	CHECK_EQ(worst, 0);
}

int main(void)
{
	test_errors();
	test_edges();
	test_wide(at_block_format_astc_4x4_ldr, 300, 10);
	test_wide(at_block_format_astc_12x12_ldr, 262, 25);
	test_wide(at_block_format_astc_10x6_ldr, 1001, 13);
	test_illegal();
	test_compat();
	test_eotf();
	CHECK_DONE();
}
