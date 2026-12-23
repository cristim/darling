// SPDX-License-Identifier: GPL-3.0-only
// BC7 blocks through bc7decomp of bc7enc_rdo (MIT or public domain). Its values are 8 bit, which is
// what the Khronos Data Format Specification 1.4, section 20.1, computes; BC1 to BC5 are in
// decode_bc_extra.c.
#include "AppleTextureEncoder.h"

#include "bc7decomp.h"

#include "decode.h"
extern "C" {
#include "texel.h"
}

// 16 RGBA8 texels in row order to float rows.
static void widen(const void *rgba8, float *out, size_t stride)
{
	const uint8_t *p = static_cast<const uint8_t *>(rgba8);
	for (unsigned y = 0; y < 4; y++)
		ate_texel_unpack(at_texel_format_rgba8_unorm, p + 16 * y, 4, out + y * stride);
}

enum ate_bc7_status ate_decode_bc7_block(const uint8_t blk[16], float *out, size_t stride)
    ATE_NOEXCEPT
{
	bc7decomp::color_rgba px[16];
	// false for the reserved mode only, with all texels zeroed
	bool ok = bc7decomp::unpack_bc7(blk, px);
	widen(px, out, stride);
	return ok ? ATE_BC7_OK : ATE_BC7_RESERVED;
}
