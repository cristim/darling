/* SPDX-License-Identifier: GPL-3.0-only */
#include "formats.h"

#include <stddef.h>

/* Pixel format values are the MTLPixelFormat enumerators of Metal/MTLPixelFormat.h. That header
 * needs Foundation, so the host tests read the enumerators out of it by name instead. */
enum {
	MTL_INVALID = 0,
	MTL_R8_UNORM = 10,
	MTL_R16_UNORM = 20,
	MTL_R16_FLOAT = 25,
	MTL_RGBA8_UNORM = 70,
	MTL_BGRA8_UNORM = 80,
	MTL_RGBA16_UNORM = 110,
	MTL_RGBA16_FLOAT = 115,
};

struct texel_row {
	struct ate_texel_info info;
	uint32_t mtl;
};

/* GUESS (Mac probe P1): the two-channel luma+alpha formats have no MTLPixelFormat, so they map to
 * Invalid. */
static const struct texel_row texel_rows[at_texel_format_count] = {
	[at_texel_format_l8_unorm] = {{1, 1, false, false}, MTL_R8_UNORM},
	[at_texel_format_l16_unorm] = {{1, 2, false, false}, MTL_R16_UNORM},
	[at_texel_format_la8_unorm] = {{2, 2, false, true}, MTL_INVALID},
	[at_texel_format_la16_unorm] = {{2, 4, false, true}, MTL_INVALID},
	[at_texel_format_rgba8_unorm] = {{4, 4, false, true}, MTL_RGBA8_UNORM},
	[at_texel_format_bgra8_unorm] = {{4, 4, false, true}, MTL_BGRA8_UNORM},
	[at_texel_format_rgba16_unorm] = {{4, 8, false, true}, MTL_RGBA16_UNORM},
	[at_texel_format_l16_float] = {{1, 2, true, false}, MTL_R16_FLOAT},
	[at_texel_format_la16_float] = {{2, 4, true, true}, MTL_INVALID},
	[at_texel_format_rgba16_float] = {{4, 8, true, true}, MTL_RGBA16_FLOAT},
};

struct block_row {
	struct ate_block_info info;
	uint32_t mtl;      /* linear / default variant */
	uint32_t mtl_srgb; /* variant at_flags_srgb_linear_texels picks, or the same value */
};

#define ASTC(w, h, hdr, enc, lin, srgb) \
	{{w, h, 16, true, hdr, false, enc}, lin, srgb}
#define BC(by, hdr, sgn, enc, lin, srgb) \
	{{4, 4, by, false, hdr, sgn, enc}, lin, srgb}

/* ASTC rows: the LDR pixel format with its sRGB sibling, and the HDR one. 8x5 and 8x6 follow a
 * gap in the MTLPixelFormat numbering (6x6 + 2). */
static const struct block_row block_rows[at_block_format_count] = {
	[at_block_format_astc_4x4_ldr] = ASTC(4, 4, false, true, 204, 186),
	[at_block_format_astc_5x4_ldr] = ASTC(5, 4, false, false, 205, 187),
	[at_block_format_astc_5x5_ldr] = ASTC(5, 5, false, false, 206, 188),
	[at_block_format_astc_6x5_ldr] = ASTC(6, 5, false, false, 207, 189),
	[at_block_format_astc_6x6_ldr] = ASTC(6, 6, false, false, 208, 190),
	[at_block_format_astc_8x5_ldr] = ASTC(8, 5, false, false, 210, 192),
	[at_block_format_astc_8x6_ldr] = ASTC(8, 6, false, false, 211, 193),
	[at_block_format_astc_8x8_ldr] = ASTC(8, 8, false, true, 212, 194),
	[at_block_format_astc_10x5_ldr] = ASTC(10, 5, false, false, 213, 195),
	[at_block_format_astc_10x6_ldr] = ASTC(10, 6, false, false, 214, 196),
	[at_block_format_astc_10x8_ldr] = ASTC(10, 8, false, false, 215, 197),
	[at_block_format_astc_10x10_ldr] = ASTC(10, 10, false, false, 216, 198),
	[at_block_format_astc_12x10_ldr] = ASTC(12, 10, false, false, 217, 199),
	[at_block_format_astc_12x12_ldr] = ASTC(12, 12, false, false, 218, 200),
	[at_block_format_astc_4x4_hdr] = ASTC(4, 4, true, false, 222, 222),
	[at_block_format_astc_5x4_hdr] = ASTC(5, 4, true, false, 223, 223),
	[at_block_format_astc_5x5_hdr] = ASTC(5, 5, true, false, 224, 224),
	[at_block_format_astc_6x5_hdr] = ASTC(6, 5, true, false, 225, 225),
	[at_block_format_astc_6x6_hdr] = ASTC(6, 6, true, false, 226, 226),
	[at_block_format_astc_8x5_hdr] = ASTC(8, 5, true, false, 228, 228),
	[at_block_format_astc_8x6_hdr] = ASTC(8, 6, true, false, 229, 229),
	[at_block_format_astc_8x8_hdr] = ASTC(8, 8, true, false, 230, 230),
	[at_block_format_astc_10x5_hdr] = ASTC(10, 5, true, false, 231, 231),
	[at_block_format_astc_10x6_hdr] = ASTC(10, 6, true, false, 232, 232),
	[at_block_format_astc_10x8_hdr] = ASTC(10, 8, true, false, 233, 233),
	[at_block_format_astc_10x10_hdr] = ASTC(10, 10, true, false, 234, 234),
	[at_block_format_astc_12x10_hdr] = ASTC(12, 10, true, false, 235, 235),
	[at_block_format_astc_12x12_hdr] = ASTC(12, 12, true, false, 236, 236),
	[at_block_format_bc1] = BC(8, false, false, true, 130, 131),
	[at_block_format_bc2] = BC(16, false, false, false, 132, 133),
	[at_block_format_bc3] = BC(16, false, false, false, 134, 135),
	[at_block_format_bc4] = BC(8, false, false, true, 140, 140),
	[at_block_format_bc4s] = BC(8, false, true, false, 141, 141),
	[at_block_format_bc5] = BC(16, false, false, true, 142, 142),
	[at_block_format_bc5s] = BC(16, false, true, false, 143, 143),
	[at_block_format_bc6] = BC(16, true, true, false, 150, 150),
	[at_block_format_bc6u] = BC(16, true, false, false, 151, 151),
	[at_block_format_bc7] = BC(16, false, false, true, 152, 153),
};

static const struct block_row *block_row(at_block_format_t format)
{
	if (format >= at_block_format_count)
		return NULL;
	/* the enum has holes (0, 15, 16, 31, 32): an unset row has no block size */
	return block_rows[format].info.bytes ? &block_rows[format] : NULL;
}

const struct ate_texel_info *ate_texel_info(at_texel_format_t format)
{
	if (format == at_texel_format_invalid || format >= at_texel_format_count)
		return NULL;
	return &texel_rows[format].info;
}

const struct ate_block_info *ate_block_info(at_block_format_t format)
{
	const struct block_row *row = block_row(format);
	return row ? &row->info : NULL;
}

uint32_t at_texel_format_to_MTLPixelFormat(at_texel_format_t format)
{
	if (format >= at_texel_format_count)
		return MTL_INVALID;
	return texel_rows[format].mtl;
}

/* GUESS (Mac probe P2): whether the flag selects the sRGB sibling follows the header text that it
 * has the effect of the sRGB variants of the LDR ASTC pixel formats, and is applied to the BC
 * formats that have an sRGB sibling too. HDR and signed formats return their plain value with the
 * flag, although the SDK decompress documentation says they cannot be paired with
 * srgb_linear_texels: Apple may return Invalid for them. */
uint32_t at_block_format_convert_to_MTLPixelFormat(at_block_format_t format, at_flags_t flags)
{
	const struct block_row *row = block_row(format);
	if (!row)
		return MTL_INVALID;
	return (flags & at_flags_srgb_linear_texels) ? row->mtl_srgb : row->mtl;
}

uint32_t at_block_format_to_MTLPixelFormat(at_block_format_t format)
{
	return at_block_format_convert_to_MTLPixelFormat(format, at_flags_default);
}
