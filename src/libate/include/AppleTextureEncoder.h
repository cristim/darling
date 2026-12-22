/* SPDX-License-Identifier: GPL-3.0-only */
/* Darling's own declaration of the public interface of /usr/lib/libate.dylib (texture
 * encoder). Values and signatures follow the SDK header usr/include/AppleTextureEncoder.h;
 * the text is our own. */
#ifndef DARLING_LIBATE_APPLETEXTUREENCODER_H
#define DARLING_LIBATE_APPLETEXTUREENCODER_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#if __has_include(<os/object.h>)
#include <os/object.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

typedef uint32_t at_alpha_t;
enum { at_alpha_not_premultiplied = 0, at_alpha_opaque = 1, at_alpha_premultiplied = 2, at_alpha_count };

typedef unsigned long at_texel_format_t;
enum {
	at_texel_format_invalid = 0,
	at_texel_format_l8_unorm,
	at_texel_format_l16_unorm,
	at_texel_format_la8_unorm,
	at_texel_format_la16_unorm,
	at_texel_format_rgba8_unorm,
	at_texel_format_bgra8_unorm,
	at_texel_format_rgba16_unorm,
	at_texel_format_l16_float,
	at_texel_format_la16_float,
	at_texel_format_rgba16_float,
	at_texel_format_count
};

typedef unsigned long at_block_format_t;
enum {
	at_block_format_invalid = 0,
	at_block_format_astc_4x4_ldr,
	at_block_format_astc_5x4_ldr,
	at_block_format_astc_5x5_ldr,
	at_block_format_astc_6x5_ldr,
	at_block_format_astc_6x6_ldr,
	at_block_format_astc_8x5_ldr,
	at_block_format_astc_8x6_ldr,
	at_block_format_astc_8x8_ldr,
	at_block_format_astc_10x5_ldr,
	at_block_format_astc_10x6_ldr,
	at_block_format_astc_10x8_ldr,
	at_block_format_astc_10x10_ldr,
	at_block_format_astc_12x10_ldr,
	at_block_format_astc_12x12_ldr,
	at_block_format_astc_4x4_hdr = 17,
	at_block_format_astc_5x4_hdr,
	at_block_format_astc_5x5_hdr,
	at_block_format_astc_6x5_hdr,
	at_block_format_astc_6x6_hdr,
	at_block_format_astc_8x5_hdr,
	at_block_format_astc_8x6_hdr,
	at_block_format_astc_8x8_hdr,
	at_block_format_astc_10x5_hdr,
	at_block_format_astc_10x6_hdr,
	at_block_format_astc_10x8_hdr,
	at_block_format_astc_10x10_hdr,
	at_block_format_astc_12x10_hdr,
	at_block_format_astc_12x12_hdr,
	at_block_format_bc1 = 33,
	at_block_format_bc2,
	at_block_format_bc3,
	at_block_format_bc4,
	at_block_format_bc4s,
	at_block_format_bc5,
	at_block_format_bc5s,
	at_block_format_bc6,
	at_block_format_bc6u,
	at_block_format_bc7,
	at_block_format_count
};

typedef uint64_t at_flags_t;
enum {
	at_flags_default = 0,
	at_flags_skip_parameter_checking = 1U << 0,
	at_flags_print_debug_info = 1U << 1,
	at_flags_disable_multithreading = 1U << 2,
	at_flags_skip_error_calculation = 1U << 3,
	at_flags_flip_texel_region_vertically = 1U << 4,
	at_flags_srgb_linear_texels = 1U << 5,
	at_flags_weight_channels_equally = 1U << 6
};

typedef long at_error_t;
enum {
	at_error_success = 0,
	at_error_invalid_parameter = -1,
	at_error_operation_unsupported = -2,
	at_error_invalid_source_data = -3,
	at_error_invalid_flag = -4,
	at_error_hdr_block_format_required = -5
};

typedef struct at_size_t {
	uint32_t x, y, z;
} at_size_t;

typedef struct at_texel_region_t {
	void *texels;
	at_size_t validSize;
	size_t rowBytes;
	size_t sliceBytes;
} at_texel_region_t;

typedef struct at_block_buffer_t {
	void *blocks;
	size_t rowBytes;
	size_t sliceBytes;
} at_block_buffer_t;

typedef union at_block_features_t {
	uint64_t bits;
	struct {
		uint64_t numColorChannels : 5;
		uint64_t log2BlockBytes : 5;
		uint64_t blockWidth : 12;
		uint64_t blockHeight : 12;
		uint64_t isHDR : 1;
		uint64_t hasAlpha : 1;
		uint64_t _reserved : 28;
	};
} at_block_features_t;

#if defined(OS_OBJECT_USE_OBJC) && OS_OBJECT_USE_OBJC
OS_OBJECT_DECL(at_encoder);
#else
typedef struct at_encoder *at_encoder_t;
#endif

uint32_t at_texel_format_to_MTLPixelFormat(at_texel_format_t format);
uint32_t at_block_format_to_MTLPixelFormat(at_block_format_t format);
uint32_t at_block_format_convert_to_MTLPixelFormat(at_block_format_t format, at_flags_t flags);

at_block_features_t at_block_get_features(at_block_format_t blockType, at_block_buffer_t *src,
    at_size_t validSize, size_t size, size_t *outSize, at_flags_t flags);

at_encoder_t at_encoder_create(at_texel_format_t texelType, at_alpha_t texelAlphaType,
    at_block_format_t blockType, at_alpha_t blockAlphaType, const float *backgroundColor);
float at_encoder_compress_texels(const at_encoder_t encoder, const at_texel_region_t *src,
    const at_block_buffer_t *dest, float errorThreshold, at_flags_t flags);
at_error_t at_encoder_decompress_texels(const at_encoder_t encoder, const at_block_buffer_t *src,
    const at_texel_region_t *dest, at_flags_t flags);

at_size_t at_encoder_get_block_counts(at_encoder_t encoder, at_size_t imageSize);
at_size_t at_encoder_get_block_dimensions(const at_encoder_t encoder);
size_t at_encoder_get_block_size(const at_encoder_t encoder);
at_texel_format_t at_encoder_get_texel_format(const at_encoder_t encoder);
at_block_format_t at_encoder_get_block_format(const at_encoder_t encoder);
at_alpha_t at_encoder_get_texel_alpha(const at_encoder_t encoder);
at_alpha_t at_encoder_get_block_alpha(const at_encoder_t encoder);
bool at_encoder_is_compression_monolithic(const at_encoder_t encoder, at_flags_t flags);
bool at_encoder_is_decompression_monolithic(const at_encoder_t encoder, at_flags_t flags);
void *at_encoder_get_block_address(const at_encoder_t encoder, at_size_t texelPosition,
    at_size_t imageSize, const at_block_buffer_t *blockInfo);
uint32_t at_encoder_get_version(void);

#ifdef __cplusplus
}
#endif

#endif
