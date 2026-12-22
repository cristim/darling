/* SPDX-License-Identifier: GPL-3.0-only */
/* Configuration of an encoder object and the geometry helpers behind its accessors. */
#ifndef DARLING_LIBATE_ENCODER_CORE_H
#define DARLING_LIBATE_ENCODER_CORE_H

#include <stdbool.h>

#include "AppleTextureEncoder.h"
#include "formats.h"

struct ate_config {
	at_texel_format_t texel;
	at_alpha_t texel_alpha;
	at_block_format_t block;
	at_alpha_t block_alpha;
	float background[4];
};

/* False when the combination cannot make an encoder. A NULL background is transparent black;
 * otherwise it has one float for a luma texel format and three for the others (colour channels,
 * as the SDK header says), and the rest of cfg->background is zero. */
bool ate_config_init(struct ate_config *cfg, at_texel_format_t texel, at_alpha_t texel_alpha,
    at_block_format_t block, at_alpha_t block_alpha, const float *background);

/* Blocks needed for an image: the texel counts rounded up to whole blocks (depth is 1). */
at_size_t ate_block_counts(const struct ate_block_info *block, at_size_t image);

/* GUESS (Mac probe P6): address of the block holding a texel; NULL when the texel is outside the
 * image or the buffer is NULL. A zero rowBytes or sliceBytes means tightly packed blocks. */
void *ate_block_address(const struct ate_block_info *block, at_size_t texel, at_size_t image,
    const at_block_buffer_t *buffer);

#endif
