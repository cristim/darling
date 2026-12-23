/* SPDX-License-Identifier: GPL-3.0-only */
/* Encoding of the texels of a region to BC1, BC4, BC5 and BC7 blocks. */
#ifndef DARLING_LIBATE_ENCODE_H
#define DARLING_LIBATE_ENCODE_H

#include <stdbool.h>
#include <stdint.h>

#include "AppleTextureEncoder.h"
#include "decode.h"
#include "encoder.h"

#ifdef __cplusplus
extern "C" {
#endif

/* Encodes the validSize texels of src into whole blocks of dest, several slices one after another.
 * The caller has validated the buffers, the block format (bc1, bc4, bc5 or bc7) and the flags, of
 * which flip_texel_region_vertically, srgb_linear_texels, weight_channels_equally and
 * skip_error_calculation act here. Returns the mean squared error (0 when skipped). */
float ate_encode_blocks(const struct ate_config *cfg, const at_texel_region_t *src,
    const at_block_buffer_t *dest, float error_threshold, at_flags_t flags);

/* One block from 16 RGBA8 texels in row order with the vendored encoders; best selects the slow
 * level. BC4 stores R and BC5 R and G. BC1 ignores alpha and never yields a transparent texel.
 * Safe to call from any thread. */
void ate_encode_bc_vendor(at_block_format_t format, const uint8_t rgba[64], bool best,
    bool equal_weights, uint8_t *block) ATE_NOEXCEPT;

#ifdef __cplusplus
}
#endif

#endif
