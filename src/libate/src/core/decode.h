/* SPDX-License-Identifier: GPL-3.0-only */
/* Decoding of compressed blocks to the texels of a region. */
#ifndef DARLING_LIBATE_DECODE_H
#define DARLING_LIBATE_DECODE_H

#include <stdbool.h>

#include "AppleTextureEncoder.h"
#include "encoder.h"

/* Decodes the ASTC blocks of src into the region dest (validSize texels, whole blocks read, the part
 * beyond validSize dropped). The caller has validated the buffers and the combination of block
 * format, texel format and flags. Returns at_error_success, at_error_hdr_block_format_required when
 * an LDR format met HDR blocks, or at_error_invalid_source_data when a block was illegal; the
 * texels of such blocks hold the error colour and everything else is still written. */
at_error_t ate_decode_astc(const struct ate_config *cfg, const at_block_buffer_t *src,
    const at_texel_region_t *dest, bool flip, bool srgb);

#endif
