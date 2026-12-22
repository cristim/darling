/* SPDX-License-Identifier: GPL-3.0-only */
#include "encoder.h"

#include <string.h>

/* GUESS (Mac probe P3): only a texel format without an alpha channel forces at_alpha_opaque, as the
 * SDK header says for the image type; block formats without alpha are accepted with any alpha. */
bool ate_config_init(struct ate_config *cfg, at_texel_format_t texel, at_alpha_t texel_alpha,
    at_block_format_t block, at_alpha_t block_alpha, const float *background)
{
	const struct ate_texel_info *t = ate_texel_info(texel);
	if (!t || !ate_block_info(block))
		return false;
	if (texel_alpha >= at_alpha_count || block_alpha >= at_alpha_count)
		return false;
	if (!t->has_alpha && texel_alpha != at_alpha_opaque)
		return false;
	cfg->texel = texel;
	cfg->texel_alpha = texel_alpha;
	cfg->block = block;
	cfg->block_alpha = block_alpha;
	if (background)
		memcpy(cfg->background, background, sizeof cfg->background);
	else
		memset(cfg->background, 0, sizeof cfg->background);
	return true;
}

static uint32_t div_up(uint32_t n, uint32_t d)
{
	return n / d + (n % d != 0);
}

at_size_t ate_block_counts(const struct ate_block_info *block, at_size_t image)
{
	at_size_t n = {div_up(image.x, block->width), div_up(image.y, block->height), image.z};
	return n;
}

void *ate_block_address(const struct ate_block_info *block, at_size_t texel, at_size_t image,
    const at_block_buffer_t *buffer)
{
	if (!buffer || !buffer->blocks)
		return NULL;
	if (texel.x >= image.x || texel.y >= image.y || texel.z >= image.z)
		return NULL;
	at_size_t n = ate_block_counts(block, image);
	size_t row = buffer->rowBytes ? buffer->rowBytes : (size_t)n.x * block->bytes;
	size_t slice = buffer->sliceBytes ? buffer->sliceBytes : row * n.y;
	return (char *)buffer->blocks + texel.z * slice + (texel.y / block->height) * row +
	    (size_t)(texel.x / block->width) * block->bytes;
}
