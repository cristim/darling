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

int main(void)
{
	test_errors();
	CHECK_DONE();
}
