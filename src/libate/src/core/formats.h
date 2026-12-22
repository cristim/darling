/* SPDX-License-Identifier: GPL-3.0-only */
/* Static properties of the texel and block formats of libate. */
#ifndef DARLING_LIBATE_FORMATS_H
#define DARLING_LIBATE_FORMATS_H

#include <stdbool.h>
#include <stdint.h>

#include "AppleTextureEncoder.h"

struct ate_texel_info {
	uint8_t channels;        /* 1 luma, 2 luma+alpha, 4 colour+alpha */
	uint8_t bytes_per_texel;
	bool is_float;
	bool has_alpha;
};

struct ate_block_info {
	uint8_t width, height;
	uint8_t bytes;           /* size of one block */
	bool is_astc;
	bool is_hdr;             /* ASTC HDR enums and BC6H */
	bool is_signed;          /* BC4s, BC5s, BC6H */
	bool encodable;          /* the formats at_encoder_compress_texels produces */
};

/* NULL for the invalid format and for every value that names no format. */
const struct ate_texel_info *ate_texel_info(at_texel_format_t format);
const struct ate_block_info *ate_block_info(at_block_format_t format);

#endif
