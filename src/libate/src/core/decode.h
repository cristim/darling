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

/* the widest and highest block of any format: ASTC 12x12 */
#define ATE_MAX_BLOCK_DIM 12

/* Decodes the ASTC or BCn blocks of src into the region dest (validSize texels, whole blocks read,
 * the part beyond validSize dropped). The caller has validated the buffers and the combination of
 * block format, texel format and flags. Returns at_error_success,
 * at_error_hdr_block_format_required when an LDR format met HDR blocks, or
 * at_error_invalid_source_data when a block was illegal (an ASTC error, or a reserved BC6H or BC7
 * mode); the texels of such blocks hold what the block decoder writes for them and everything else
 * is still written. */
at_error_t ate_decode_blocks(const struct ate_config *cfg, const at_block_buffer_t *src,
    const at_texel_region_t *dest, bool flip, bool srgb);

enum ate_block_result { ATE_BLOCK_OK, ATE_BLOCK_BAD, ATE_BLOCK_HDR };

/* One ASTC block as float RGBA, rows `stride` floats apart. wide selects the 16-bit LDR decoder. */
enum ate_block_result ate_decode_astc_block(const uint8_t *blk, const struct ate_block_info *b,
    bool srgb, bool wide, float *out, size_t stride);

/* One block of any BCn format as float RGBA, rows `stride` floats apart, with the transfer function
 * of srgb_linear_texels applied to R, G and B when srgb. */
enum ate_block_result ate_decode_bc_block(const uint8_t *blk, at_block_format_t format, bool srgb,
    float *out, size_t stride);

/* One 4x4 block of BC1 (8 bytes), BC2 (16), BC3 (16), BC4 (8) or BC5 (16) as float RGBA, rows
 * `stride` floats apart, so that ate_texel_pack gives the 8-bit, 16-bit and half float texel
 * formats. No transfer function is applied; values keep the specification's full precision (GUESS
 * G17, G26). BC1 is BC1 with alpha (code 3 of a three colour block is (0, 0, 0, 0)); BC4 and BC4s
 * give (R, 0, 0, 1) and BC5 and BC5s (R, G, 0, 1), with R and G of the signed formats in [-1, 1].
 * These blocks have no illegal encoding, so there is no status. */
void ate_decode_bc1_block(const uint8_t blk[8], float *out, size_t stride);
void ate_decode_bc2_block(const uint8_t blk[16], float *out, size_t stride);
void ate_decode_bc3_block(const uint8_t blk[16], float *out, size_t stride);
void ate_decode_bc4_block(const uint8_t blk[8], float *out, size_t stride);
void ate_decode_bc5_block(const uint8_t blk[16], float *out, size_t stride);
void ate_decode_bc4s_block(const uint8_t blk[8], float *out, size_t stride);
void ate_decode_bc5s_block(const uint8_t blk[16], float *out, size_t stride);

enum ate_bc6_status {
	ATE_BC6_OK,
	ATE_BC6_RESERVED,   /* mode 19, 23, 27 or 31: the texels hold (0, 0, 0, 1) */
};

/* One 4x4 block of BC6H (16 bytes) as half-float RGBA bit patterns, rows `stride` uint16_t apart;
 * alpha is 1.0. is_signed selects BC6H (signed) over BC6U (unsigned). */
enum ate_bc6_status ate_decode_bc6_block(const uint8_t blk[16], bool is_signed, uint16_t *out,
    size_t stride);

enum ate_bc7_status {
	ATE_BC7_OK,
	ATE_BC7_RESERVED,   /* mode byte 0: the texels hold (0, 0, 0, 0) (GUESS G28) */
};

/* One 4x4 block of BC7 (16 bytes) as float RGBA with unorm8 values (v / 255), laid out as above.
 * Safe to call from any thread. */
enum ate_bc7_status ate_decode_bc7_block(const uint8_t blk[16], float *out, size_t stride)
    ATE_NOEXCEPT;

#ifdef __cplusplus
}
#endif

#endif
