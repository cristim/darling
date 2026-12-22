/* SPDX-License-Identifier: GPL-3.0-only */
/* Decoding of compressed blocks to the texels of a region. */
#ifndef DARLING_LIBATE_DECODE_H
#define DARLING_LIBATE_DECODE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "AppleTextureEncoder.h"
#include "encoder.h"

/* Decodes the ASTC blocks of src into the region dest (validSize texels, whole blocks read, the part
 * beyond validSize dropped). The caller has validated the buffers and the combination of block
 * format, texel format and flags. Returns at_error_success, at_error_hdr_block_format_required when
 * an LDR format met HDR blocks, or at_error_invalid_source_data when a block was illegal; the
 * texels of such blocks hold the error colour and everything else is still written. */
at_error_t ate_decode_astc(const struct ate_config *cfg, const at_block_buffer_t *src,
    const at_texel_region_t *dest, bool flip, bool srgb);

/* One 4x4 block of BC2 (16 bytes), BC4 signed (8 bytes) or BC5 signed (16 bytes) as float RGBA, rows
 * `stride` floats apart. BC4s gives (R, 0, 0, 1) and BC5s (R, G, 0, 1) with R and G in [-1, 1]; these
 * blocks have no illegal encoding, so there is no status. Wired into decompress in T7c. */
void ate_decode_bc2_block(const uint8_t blk[16], float *out, size_t stride);
void ate_decode_bc4s_block(const uint8_t blk[8], float *out, size_t stride);
void ate_decode_bc5s_block(const uint8_t blk[16], float *out, size_t stride);

enum ate_bc6_status {
	ATE_BC6_OK,
	ATE_BC6_RESERVED,   /* mode 19, 23, 27 or 31: the texels hold (0, 0, 0, 1) */
	ATE_BC6_TWO_REGION, /* modes 0, 1 and x*4+2: not decoded yet (T7b), out untouched */
};

/* One 4x4 block of BC6H (16 bytes) as half-float RGBA bit patterns, rows `stride` uint16_t apart;
 * alpha is 1.0. is_signed selects BC6H (signed) over BC6U (unsigned). Wired into decompress in T7c. */
enum ate_bc6_status ate_decode_bc6_block(const uint8_t blk[16], bool is_signed, uint16_t *out,
    size_t stride);

#endif
