/* SPDX-License-Identifier: GPL-3.0-only */
/* The region walk of at_encoder_compress_texels, the mirror of decode.c, and the error it returns,
 * measured with the decoders of decode.c. */
#include "encode.h"

#include <math.h>
#include <string.h>

#include "texel.h"

/* the largest block encoded: ASTC 8x8 */
#define TEXELS 64

/* IEC 61966-2-1, the inverse of what decoding applies */
static float linear_to_srgb(float c)
{
	double v = c;
	return (float)(v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055);
}

static unsigned rgb565(const uint8_t *p)
{
	return (p[0] * 31u + 127) / 255 << 11 | (p[1] * 63u + 127) / 255 << 5 | (p[2] * 31u + 127) / 255;
}

/* rgbcx has no transparent texels, so a BC1 block that needs them is made here: the three colour
 * form (colour0 <= colour1) with code 3 for the texels of the mask (Khronos Data Format
 * Specification 1.4, sections 18.1 and 18.2). The end points are the two most distant of the other
 * texels. */
static void encode_bc1_cutout(const uint8_t px[64], unsigned transparent, uint8_t blk[8])
{
	int far = -1;
	unsigned c0 = 0, c1 = 0;

	for (int i = 0; i < 16; i++)
		for (int j = i; j < 16; j++) {
			if (transparent >> i & 1 || transparent >> j & 1)
				continue;
			int d = 0;
			for (int c = 0; c < 3; c++)
				d += (px[i * 4 + c] - px[j * 4 + c]) * (px[i * 4 + c] - px[j * 4 + c]);
			if (d > far) {
				far = d;
				c0 = rgb565(px + i * 4);
				c1 = rgb565(px + j * 4);
			}
		}
	if (c0 > c1) {
		unsigned t = c0;
		c0 = c1;
		c1 = t;
	}
	/* codes 0 to 3 in the first row, so that the decoder gives the colours to choose from */
	const uint8_t probe[8] = {(uint8_t)c0, (uint8_t)(c0 >> 8), (uint8_t)c1, (uint8_t)(c1 >> 8), 0xE4};
	float colour[4 * 4 * 4];
	ate_decode_bc1_block(probe, colour, 16);

	uint32_t codes = 0;
	for (int i = 0; i < 16; i++) {
		uint32_t code = 3;
		if (!(transparent >> i & 1)) {
			float best = INFINITY;
			for (uint32_t k = 0; k < 3; k++) {
				float d = 0;
				for (int c = 0; c < 3; c++) {
					float e = px[i * 4 + c] / 255.0f - colour[k * 4 + c];
					d += e * e;
				}
				if (d < best) {
					best = d;
					code = k;
				}
			}
		}
		codes |= code << 2 * i;
	}
	memcpy(blk, probe, 4);
	for (int i = 0; i < 4; i++)
		blk[4 + i] = (uint8_t)(codes >> 8 * i);
}

/* The sum of squared differences between the block's decoded texels and ref, over the w x h valid
 * texels and the first `channels` channels. */
static double block_error(const struct ate_config *cfg, const uint8_t *blk, bool srgb,
    const float *ref, uint32_t w, uint32_t h, unsigned channels)
{
	const struct ate_block_info *b = ate_block_info(cfg->block);
	size_t stride = (size_t)b->width * 4;
	float out[TEXELS * 4];
	double sum = 0;

	if (b->is_astc)
		ate_decode_astc_block(blk, b, srgb, true, out, stride);
	else
		ate_decode_bc_block(blk, cfg->block, srgb, out, stride);
	for (uint32_t y = 0; y < h; y++)
		for (uint32_t x = 0; x < w; x++)
			for (unsigned c = 0; c < channels; c++) {
				double e = (double)out[y * stride + x * 4 + c] - ref[y * stride + x * 4 + c];
				sum += e * e;
			}
	return sum;
}

/* One whole block of texels with the vendored encoder of the format. */
static bool encode_vendor(const struct ate_config *cfg, const uint8_t *rgba, bool srgb, bool best,
    bool equal_weights, uint8_t *blk)
{
	const struct ate_block_info *b = ate_block_info(cfg->block);

	if (b->is_astc)
		return ate_encode_astc_block(b->width, rgba, srgb, best, equal_weights, blk);
	ate_encode_bc_vendor(cfg->block, rgba, best, equal_weights, blk);
	return true;
}

/* GUESS G30 to G36, see GUESS.tsv. */
float ate_encode_blocks(const struct ate_config *cfg, const at_texel_region_t *src,
    const at_block_buffer_t *dest, float error_threshold, at_flags_t flags)
{
	const struct ate_block_info *b = ate_block_info(cfg->block);
	const struct ate_texel_info *t = ate_texel_info(cfg->texel);
	at_size_t v = src->validSize, n = ate_block_counts(b, v);
	size_t trow = src->rowBytes ? src->rowBytes : (size_t)v.x * t->bytes_per_texel;
	size_t tslice = src->sliceBytes ? src->sliceBytes : trow * v.y;
	size_t brow = dest->rowBytes ? dest->rowBytes : (size_t)n.x * b->bytes;
	size_t bslice = dest->sliceBytes ? dest->sliceBytes : brow * n.y;
	bool flip = flags & at_flags_flip_texel_region_vertically;
	bool srgb = flags & at_flags_srgb_linear_texels;
	bool equal = flags & at_flags_weight_channels_equally;
	bool measure = !(flags & at_flags_skip_error_calculation);
	bool has_alpha = cfg->block_alpha != at_alpha_opaque;
	/* the channels the format stores */
	unsigned channels = cfg->block == at_block_format_bc4 ? 1 : cfg->block == at_block_format_bc5 ? 2 :
	    has_alpha ? 4 : 3;
	uint32_t bw = b->width, bh = b->height;
	double total = 0;

	for (uint32_t z = 0; z < n.z; z++)
		for (uint32_t by = 0; by < n.y; by++)
			for (uint32_t bx = 0; bx < n.x; bx++) {
				uint32_t x0 = bx * bw, y0 = by * bh;
				uint32_t w = v.x - x0 < bw ? v.x - x0 : bw, h = v.y - y0 < bh ? v.y - y0 : bh;
				/* the block is a region of its own, flipped as a whole like in decode.c */
				at_texel_region_t sub = {
					(uint8_t *)src->texels + z * tslice + (flip ? v.y - y0 - h : y0) * trow +
					    (size_t)x0 * t->bytes_per_texel,
					{w, h, 1}, trow, 0};
				at_size_t whole = {bw, bh, 1};
				float ref[TEXELS * 4], stored[TEXELS * 4];
				uint8_t px[TEXELS * 4];
				unsigned transparent = 0;

				ate_texels_load(cfg, &sub, flip, whole, true, ref);
				for (uint32_t i = 0; i < bw * bh * 4; i++) {
					ref[i] = !(ref[i] > 0) ? 0 : ref[i] > 1 ? 1 : ref[i];
					stored[i] = srgb && i % 4 < 3 ? linear_to_srgb(ref[i]) : ref[i];
				}
				ate_texel_pack(at_texel_format_rgba8_unorm, stored, bw * bh, px);
				if (cfg->block == at_block_format_bc1 && has_alpha)
					for (int i = 0; i < 16; i++)
						transparent |= (unsigned)(ref[i * 4 + 3] < 0.5f) << i;

				uint8_t *blk = (uint8_t *)dest->blocks + z * bslice + by * brow + (size_t)bx * b->bytes;
				bool cheap = !transparent && error_threshold > 0;
				if (transparent)
					encode_bc1_cutout(px, transparent, blk);
				else if (!encode_vendor(cfg, px, srgb, !cheap, equal, blk))
					return (float)at_error_operation_unsupported;
				if (!cheap && !measure)
					continue;
				double sum = block_error(cfg, blk, srgb, ref, w, h, channels);
				if (cheap && !(sum / (w * h * channels) <= error_threshold)) {
					/* the best level may minimise another measure (BC7 and ASTC: perceptual) */
					uint8_t slow[16];
					if (!encode_vendor(cfg, px, srgb, true, equal, slow))
						return (float)at_error_operation_unsupported;
					double slow_sum = block_error(cfg, slow, srgb, ref, w, h, channels);
					if (slow_sum <= sum) {
						memcpy(blk, slow, b->bytes);
						sum = slow_sum;
					}
				}
				total += sum;
			}
	/* an empty region gets here when the parameter checks are skipped */
	double samples = (double)v.x * v.y * v.z * channels;
	return measure && samples > 0 ? (float)(total / samples) : 0.0f;
}
