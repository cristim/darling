/* SPDX-License-Identifier: GPL-3.0-only */
/* The region walk of at_encoder_decompress_texels, shared by the ASTC and BCn formats, and the
 * BCn block functions behind it. */
#include "decode.h"

#include <math.h>

#include "texel.h"

/* A strip of a block row is decoded and converted at most this many texels wide, so the buffer is
 * small and has no size to overflow whatever the image size. */
#define STRIP_TEXELS 252
#define MAX_BLOCK 12

/* IEC 61966-2-1. BCn colours are not 8-bit values, so there is no table (GUESS G29). */
static float srgb_to_linear(float c)
{
	double v = c;
	return (float)(v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4));
}

static enum ate_block_result decode_bc_block(const uint8_t *blk, at_block_format_t format, bool srgb,
    float *out, size_t stride)
{
	enum ate_block_result r = ATE_BLOCK_OK;

	switch (format) {
	case at_block_format_bc1: ate_decode_bc1_block(blk, out, stride); break;
	case at_block_format_bc2: ate_decode_bc2_block(blk, out, stride); break;
	case at_block_format_bc3: ate_decode_bc3_block(blk, out, stride); break;
	case at_block_format_bc4: ate_decode_bc4_block(blk, out, stride); break;
	case at_block_format_bc4s: ate_decode_bc4s_block(blk, out, stride); break;
	case at_block_format_bc5: ate_decode_bc5_block(blk, out, stride); break;
	case at_block_format_bc5s: ate_decode_bc5s_block(blk, out, stride); break;
	case at_block_format_bc6:
	case at_block_format_bc6u: {
		uint16_t half[4 * 4 * 4];
		if (ate_decode_bc6_block(blk, format == at_block_format_bc6, half, 16) != ATE_BC6_OK)
			r = ATE_BLOCK_BAD;
		for (unsigned i = 0; i < 4 * 4 * 4; i++)
			out[i / 16 * stride + i % 16] = ate_half_to_float(half[i]);
		break;
	}
	default: /* BC7, the only other format without ASTC */
		if (ate_decode_bc7_block(blk, out, stride) != ATE_BC7_OK)
			r = ATE_BLOCK_BAD;
	}
	if (srgb)
		for (unsigned y = 0; y < 4; y++)
			for (unsigned x = 0; x < 4; x++)
				for (unsigned c = 0; c < 3; c++)
					out[y * stride + x * 4 + c] = srgb_to_linear(out[y * stride + x * 4 + c]);
	return r;
}

at_error_t ate_decode_blocks(const struct ate_config *cfg, const at_block_buffer_t *src,
    const at_texel_region_t *dest, bool flip, bool srgb)
{
	const struct ate_block_info *b = ate_block_info(cfg->block);
	const struct ate_texel_info *t = ate_texel_info(cfg->texel);
	at_size_t v = dest->validSize, n = ate_block_counts(b, v);
	size_t srow = src->rowBytes ? src->rowBytes : (size_t)n.x * b->bytes;
	size_t sslice = src->sliceBytes ? src->sliceBytes : srow * n.y;
	size_t trow = dest->rowBytes ? dest->rowBytes : (size_t)v.x * t->bytes_per_texel;
	size_t tslice = dest->sliceBytes ? dest->sliceBytes : trow * v.y;
	bool wide = t->bytes_per_texel / t->channels > 1;
	bool hdr_seen = false, bad_seen = false;
	uint32_t per_strip = STRIP_TEXELS / b->width;
	float strip[MAX_BLOCK * STRIP_TEXELS * 4];

	for (uint32_t z = 0; z < n.z; z++)
		for (uint32_t by = 0; by < n.y; by++)
			for (uint32_t bx = 0; bx < n.x; bx += per_strip) {
				uint32_t nb = n.x - bx < per_strip ? n.x - bx : per_strip;
				uint32_t x0 = bx * b->width, y0 = by * b->height;
				uint32_t w = nb * b->width, rows = v.y - y0 < b->height ? v.y - y0 : b->height;
				const uint8_t *blk = (const uint8_t *)src->blocks + z * sslice + by * srow +
				    (size_t)bx * b->bytes;
				for (uint32_t k = 0; k < nb; k++) {
					const uint8_t *one = blk + (size_t)k * b->bytes;
					float *out = strip + (size_t)k * b->width * 4;
					enum ate_block_result r = b->is_astc ?
					    ate_decode_astc_block(one, b, srgb, wide, out, (size_t)w * 4) :
					    decode_bc_block(one, cfg->block, srgb, out, (size_t)w * 4);
					hdr_seen |= r == ATE_BLOCK_HDR;
					bad_seen |= r == ATE_BLOCK_BAD;
				}
				/* the strip is a region of its own: the rows of this block row, flipped
				 * as a whole so that they land where the flipped image puts them */
				at_texel_region_t sub = {
					(uint8_t *)dest->texels + z * tslice + (flip ? v.y - y0 - rows : y0) * trow +
					    (size_t)x0 * t->bytes_per_texel,
					{v.x - x0 < w ? v.x - x0 : w, rows, 1}, trow, 0};
				at_size_t padded = {w, b->height, 1};
				ate_texels_store(cfg, &sub, flip, padded, !b->is_hdr, strip);
			}
	return hdr_seen ? at_error_hdr_block_format_required : bad_seen ? at_error_invalid_source_data : at_error_success;
}
