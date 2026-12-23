/* SPDX-License-Identifier: GPL-3.0-only */
/* Conversion between the texel formats of libate and dense float RGBA, and between alpha types. */
#ifndef DARLING_LIBATE_TEXEL_H
#define DARLING_LIBATE_TEXEL_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "AppleTextureEncoder.h"
#include "encoder.h"

/* IEEE 754 binary16 <-> binary32, round to nearest even, denormals, infinities and NaN kept. */
float ate_half_to_float(uint16_t h);
uint16_t ate_float_to_half(float f);

/* n texels of format f (an unaligned buffer is fine) <-> n float RGBA quadruples. Unpacking luma
 * gives (l, l, l, a) and a format without alpha gives a = 1; bgra is reordered to rgba. Packing
 * clamps unorm output to [0, 1] and maps NaN to 0, writes half floats without clamping, and
 * derives luma from RGB (GUESS P8, see GUESS.tsv). */
void ate_texel_unpack(at_texel_format_t f, const void *src, size_t n, float *rgba);
void ate_texel_pack(at_texel_format_t f, const float *rgba, size_t n, void *dst);

/* In-place alpha conversion of n RGBA quadruples from alpha type `from` to `to` (the table in the
 * SDK header). bg_rgb is composited under the image when `to` is opaque; clamp_ldr limits
 * premultiplied colour to alpha. */
void ate_alpha_convert(float *rgba, size_t n, at_alpha_t from, at_alpha_t to, const float bg_rgb[3],
    bool clamp_ldr);

/* Reads a texel region (flipped vertically when flip) into out, which holds padded.x * padded.y *
 * padded.z RGBA quadruples in block alpha cfg->block_alpha. padded must cover validSize; the
 * extra columns and rows replicate the last valid one. clamp_ldr also limits the input to [0, 1]
 * (NaN becomes 0) before the alpha conversion. False for an empty region. */
bool ate_texels_load(const struct ate_config *cfg, const at_texel_region_t *region, bool flip,
    at_size_t padded, bool clamp_ldr, float *out);

/* The inverse: rgba holds decoded texels in block alpha (padded.x wide, padded.y high) and is
 * changed in place; the validSize part is written to the region in texel alpha. */
bool ate_texels_store(const struct ate_config *cfg, const at_texel_region_t *region, bool flip,
    at_size_t padded, bool clamp_ldr, float *rgba);

#endif
