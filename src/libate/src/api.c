/* SPDX-License-Identifier: GPL-3.0-only */
/* The C accessors of an encoder. Callers pass a valid encoder, as with the SDK functions. */
#include "AppleTextureEncoder.h"
#include "encoder.h"

#include <stdatomic.h>

at_size_t at_encoder_get_block_counts(at_encoder_t encoder, at_size_t imageSize)
{
	return ate_block_counts(ate_block_info(encoder->cfg.block), imageSize);
}

at_size_t at_encoder_get_block_dimensions(const at_encoder_t encoder)
{
	const struct ate_block_info *b = ate_block_info(encoder->cfg.block);
	at_size_t d = {b->width, b->height, 1};
	return d;
}

size_t at_encoder_get_block_size(const at_encoder_t encoder)
{
	return ate_block_info(encoder->cfg.block)->bytes;
}

at_texel_format_t at_encoder_get_texel_format(const at_encoder_t encoder)
{
	return encoder->cfg.texel;
}

at_block_format_t at_encoder_get_block_format(const at_encoder_t encoder)
{
	return encoder->cfg.block;
}

at_alpha_t at_encoder_get_texel_alpha(const at_encoder_t encoder)
{
	return encoder->cfg.texel_alpha;
}

at_alpha_t at_encoder_get_block_alpha(const at_encoder_t encoder)
{
	return encoder->cfg.block_alpha;
}

/* GUESS (Mac probe P12): ASTC and BCn blocks are independent, so neither direction is monolithic. */
bool at_encoder_is_compression_monolithic(const at_encoder_t encoder, at_flags_t flags)
{
	(void)encoder;
	(void)flags;
	return false;
}

bool at_encoder_is_decompression_monolithic(const at_encoder_t encoder, at_flags_t flags)
{
	(void)encoder;
	(void)flags;
	return false;
}

void *at_encoder_get_block_address(const at_encoder_t encoder, at_size_t texelPosition,
    at_size_t imageSize, const at_block_buffer_t *blockInfo)
{
	return ate_block_address(ate_block_info(encoder->cfg.block), texelPosition, imageSize, blockInfo);
}

uint32_t at_encoder_get_version(void)
{
	return 0x00030009;
}

/* GUESS (Mac probe P7): not in the SDK header, so the signature is f(encoder, mask) or f(mask). The
 * first register argument is stored as an integer and never dereferenced, and 0 is returned,
 * whichever reading is right. */
static _Atomic uint64_t capabilities_mask;

int at_encoder_set_capabilities_mask(uint64_t first)
{
	atomic_store(&capabilities_mask, first);
	return 0;
}

uint64_t ate_get_capabilities_mask(void)
{
	return atomic_load(&capabilities_mask);
}
