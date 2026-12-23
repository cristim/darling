/* SPDX-License-Identifier: GPL-3.0-only */
/* Decoding of compressed blocks to the texels of a region. */
#ifndef DARLING_LIBATE_DECODE_H
#define DARLING_LIBATE_DECODE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "AppleTextureEncoder.h"
#include "encoder.h"

#ifdef __cplusplus
#define ATE_NOEXCEPT noexcept
extern "C" {
#else
#define ATE_NOEXCEPT
#endif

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
};

/* One 4x4 block of BC6H (16 bytes) as half-float RGBA bit patterns, rows `stride` uint16_t apart;
 * alpha is 1.0. is_signed selects BC6H (signed) over BC6U (unsigned). Wired into decompress in T7c. */
enum ate_bc6_status ate_decode_bc6_block(const uint8_t blk[16], bool is_signed, uint16_t *out,
    size_t stride);

/* One 4x4 block of BC1 (8 bytes), BC3 (16), BC4 unsigned (8), BC5 unsigned (16) or BC7 (16) as
 * float RGBA, rows `stride` floats apart, so that ate_texel_pack gives the 8-bit, 16-bit and half
 * float texel formats. No transfer function is applied. BC1 is BC1 with alpha (code 3 of a three
 * colour block is (0, 0, 0, 0)); BC4 gives (R, 0, 0, 1) and BC5 (R, G, 0, 1). BC1 colour and BC7
 * values are unorm8 (v / 255); BC4, BC5 and BC3 alpha keep the specification's full precision
 * (GUESS G26). Only BC7 has an illegal encoding. Safe to call from any thread. Wired into
 * decompress in T7c. */
void ate_decode_bc1_block(const uint8_t blk[8], float *out, size_t stride) ATE_NOEXCEPT;
void ate_decode_bc3_block(const uint8_t blk[16], float *out, size_t stride) ATE_NOEXCEPT;
void ate_decode_bc4_block(const uint8_t blk[8], float *out, size_t stride) ATE_NOEXCEPT;
void ate_decode_bc5_block(const uint8_t blk[16], float *out, size_t stride) ATE_NOEXCEPT;

enum ate_bc7_status {
	ATE_BC7_OK,
	ATE_BC7_RESERVED,   /* mode byte 0: the texels hold (0, 0, 0, 0) (GUESS G28) */
};

enum ate_bc7_status ate_decode_bc7_block(const uint8_t blk[16], float *out, size_t stride)
    ATE_NOEXCEPT;

#ifdef __cplusplus
}
#endif

#endif
