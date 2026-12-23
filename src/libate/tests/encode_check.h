/* SPDX-License-Identifier: GPL-3.0-only */
/* What the encoder tests of at_encoder_compress_texels share. */
#ifndef DARLING_LIBATE_ENCODE_CHECK_H
#define DARLING_LIBATE_ENCODE_CHECK_H

#include <math.h>
#include <stdint.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/texel.h"
#include "../src/encoder.h"

#define RGBA8 at_texel_format_rgba8_unorm
#define STRAIGHT at_alpha_not_premultiplied
#define OPAQUE at_alpha_opaque

static size_t block_size(at_block_format_t b)
{
	return ate_block_info(b)->bytes;
}

static struct at_encoder make(at_texel_format_t t, at_alpha_t ta, at_block_format_t b, at_alpha_t ba)
{
	struct at_encoder e;
	memset(&e, 0, sizeof e);
	CHECK(ate_config_init(&e.cfg, t, ta, b, ba, NULL));
	return e;
}

/* tight buffers */
static float compress(struct at_encoder *e, const void *tex, uint32_t w, uint32_t h, void *blocks,
    float threshold, at_flags_t flags)
{
	at_texel_region_t src = {(void *)tex, {w, h, 1}, 0, 0};
	at_block_buffer_t dst = {blocks, 0, 0};
	return at_encoder_compress_texels(e, &src, &dst, threshold, flags);
}

static void decompress(at_block_format_t b, at_alpha_t ba, const void *blocks, uint32_t w, uint32_t h,
    at_texel_format_t t, void *tex, at_flags_t flags)
{
	struct at_encoder e = make(t, ba, b, ba);
	at_block_buffer_t src = {(void *)blocks, 0, 0};
	at_texel_region_t dst = {tex, {w, h, 1}, 0, 0};
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &dst, flags), at_error_success);
}

static uint32_t random_bits(uint32_t *state)
{
	*state = *state * 1664525u + 1013904223u;
	return *state >> 16;
}

static void noise(uint8_t *p, size_t n, uint32_t seed)
{
	for (size_t i = 0; i < n; i++)
		p[i] = (uint8_t)random_bits(&seed);
}

#define SIDE 64

enum image { GRADIENT, LUMA, ALPHA, IMAGES };
static const char *const image_name[] = {"gradient", "luma", "alpha"};

static void draw(enum image kind, uint8_t *p)
{
	for (int y = 0; y < SIDE; y++)
		for (int x = 0; x < SIDE; x++, p += 4) {
			p[0] = (uint8_t)(x * 255 / (SIDE - 1)); /* uneven steps: not exact in BC4 */
			p[1] = (uint8_t)(y * 255 / (SIDE - 1));
			p[2] = (uint8_t)(255 - (x + y) * 2);
			p[3] = 255;
			if (kind == LUMA)
				p[0] = p[1] = p[2] = (uint8_t)lround(128 + 100 * sin(x / 9.0) * cos(y / 13.0));
			if (kind == ALPHA)
				p[3] = (uint8_t)((x + y) * 2);
		}
}

static unsigned stored_channels(at_block_format_t b, at_alpha_t ba)
{
	return b == at_block_format_bc4 ? 1 : b == at_block_format_bc5 ? 2 : ba == OPAQUE ? 3 : 4;
}

/* The mean squared error of the decoded blocks against the straight alpha image as the block alpha
 * type sees it (composited over black when opaque), over the w x h texels at (x0, y0). */
static double mse_of(const uint8_t *image, const uint16_t *decoded, uint32_t stride, uint32_t x0,
    uint32_t y0, uint32_t w, uint32_t h, at_block_format_t b, at_alpha_t ba)
{
	unsigned channels = stored_channels(b, ba);
	double sum = 0;
	for (uint32_t y = y0; y < y0 + h; y++)
		for (uint32_t x = x0; x < x0 + w; x++) {
			const uint8_t *in = image + (y * stride + x) * 4;
			for (unsigned c = 0; c < channels; c++) {
				double want = in[c] / 255.0;
				if (ba == OPAQUE)
					want *= in[3] / 255.0;
				double d = decoded[(y * stride + x) * 4 + c] / 65535.0 - want;
				sum += d * d;
			}
		}
	return sum / ((double)w * h * channels);
}

static double psnr(double mse)
{
	return mse > 0 ? -10 * log10(mse) : 200;
}

static double floor_of(const char *path, const char *format, const char *image)
{
	FILE *f = fopen(path, "r");
	char line[256], a[32], b[32];
	double measured, floor_db = 1000; /* no row: fail */

	if (!f)
		return floor_db;
	while (fgets(line, sizeof line, f)) {
		double value;
		if (sscanf(line, "%31s %31s %lf %lf", a, b, &measured, &value) == 4 && !strcmp(a, format) &&
		    !strcmp(b, image))
			floor_db = value;
	}
	fclose(f);
	return floor_db;
}

static double to_srgb(double v)
{
	return v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055;
}

#endif
