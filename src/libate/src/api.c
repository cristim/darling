/* SPDX-License-Identifier: GPL-3.0-only */
/* The C accessors of an encoder. Callers pass a valid encoder, as with the SDK functions. */
#include <stdio.h>

#include "AppleTextureEncoder.h"
#include "core/decode.h"
#include "core/encode.h"
#include "encoder.h"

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
 * argument is ignored, and a long (error-code width) 0 is returned so the result register is fully
 * defined whichever return type is right. */
long at_encoder_set_capabilities_mask(uint64_t first)
{
	(void)first;
	return 0;
}

static at_error_t fail(at_flags_t flags, const char *call, at_error_t code, const char *why)
{
	if (flags & at_flags_print_debug_info)
		fprintf(stderr, "libate: %s: %s\n", call, why);
	return code;
}

/* A w x h x d region of `unit`-byte elements with the caller's strides (0 is tight) must hold its
 * rows and fit in size_t. */
static bool layout_ok(uint32_t w, uint32_t h, uint32_t d, size_t unit, size_t row_bytes, size_t slice_bytes)
{
	size_t row, slice, total;
	if (__builtin_mul_overflow((size_t)w, unit, &row))
		return false;
	if (row_bytes) {
		if (row_bytes < row)
			return false;
		row = row_bytes;
	}
	if (__builtin_mul_overflow(row, (size_t)h, &slice))
		return false;
	if (slice_bytes && d > 1) {
		if (slice_bytes < slice)
			return false;
		slice = slice_bytes;
	}
	return !__builtin_mul_overflow(slice, (size_t)d, &total);
}

/* The flags both directions accept. */
#define COMMON_FLAGS (at_flags_skip_parameter_checking | at_flags_print_debug_info | \
	at_flags_disable_multithreading | at_flags_skip_error_calculation | \
	at_flags_flip_texel_region_vertically | at_flags_srgb_linear_texels)

/* The checks of compress and decompress, which differ in the direction of the two buffers and in
 * the flags they accept.
 * GUESS (Mac probe P4, P5, P9): the error codes of the checks below. Only the codes of the header
 * text are certain; which check gives which is not stated. */
static at_error_t check(const struct ate_config *cfg, const at_texel_region_t *texels,
    const at_block_buffer_t *blocks, at_flags_t flags, at_flags_t allowed, const char *call)
{
	const struct ate_block_info *b = ate_block_info(cfg->block);
	const struct ate_texel_info *t = ate_texel_info(cfg->texel);

	if (!(flags & at_flags_skip_parameter_checking)) {
		if (!blocks || !blocks->blocks || !texels || !texels->texels || !texels->validSize.x ||
		    !texels->validSize.y || !texels->validSize.z)
			return fail(flags, call, at_error_invalid_parameter, "missing buffer or empty region");
		at_size_t v = texels->validSize, n = ate_block_counts(b, v);
		if (!layout_ok(v.x, v.y, v.z, t->bytes_per_texel, texels->rowBytes, texels->sliceBytes) ||
		    !layout_ok(n.x, n.y, n.z, b->bytes, blocks->rowBytes, blocks->sliceBytes))
			return fail(flags, call, at_error_invalid_parameter, "strides too small or sizes too big");
	}
	/* the other direction's flags and unknown flags */
	if (flags & ~allowed)
		return fail(flags, call, at_error_invalid_flag, "flag not supported");
	if ((flags & at_flags_srgb_linear_texels) && (b->is_hdr || b->is_signed))
		return fail(flags, call, at_error_invalid_flag, "srgb_linear_texels with an HDR or signed format");
	return at_error_success;
}

at_error_t at_encoder_decompress_texels(const at_encoder_t encoder, const at_block_buffer_t *src,
    const at_texel_region_t *dest, at_flags_t flags)
{
	const struct ate_config *cfg = &encoder->cfg;
	const struct ate_block_info *b = ate_block_info(cfg->block);

	at_error_t e = check(cfg, dest, src, flags, COMMON_FLAGS, "decompress");
	if (e != at_error_success)
		return e;
	if ((b->is_hdr || b->is_signed) && !ate_texel_info(cfg->texel)->is_float)
		return fail(flags, "decompress", at_error_operation_unsupported,
		    "HDR or signed format needs a float texel format");
	return ate_decode_blocks(cfg, src, dest, flags & at_flags_flip_texel_region_vertically,
	    flags & at_flags_srgb_linear_texels);
}

float at_encoder_compress_texels(const at_encoder_t encoder, const at_texel_region_t *src,
    const at_block_buffer_t *dest, float errorThreshold, at_flags_t flags)
{
	const struct ate_config *cfg = &encoder->cfg;
	const struct ate_block_info *b = ate_block_info(cfg->block);

	at_error_t e = check(cfg, src, dest, flags, COMMON_FLAGS | at_flags_weight_channels_equally,
	    "compress");
	if (e != at_error_success)
		return (float)e;
	if (!b->encodable || b->is_astc)
		return (float)fail(flags, "compress", at_error_operation_unsupported,
		    "no encoder for this block format");
	return ate_encode_blocks(cfg, src, dest, errorThreshold, flags);
}
