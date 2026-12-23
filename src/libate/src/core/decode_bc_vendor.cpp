// SPDX-License-Identifier: GPL-3.0-only
// BC1, BC3, BC4, BC5 and BC7 blocks through bc7enc_rdo (rgbcx and bc7decomp, MIT or public
// domain). The library parses the blocks and decodes BC1 colour and BC7; the values of BC4, BC5 and
// BC3 alpha are computed here from the Khronos Data Format Specification 1.4, sections 18.4 and 19,
// because rgbcx truncates them to 8 bits (GUESS G26).
#include "AppleTextureEncoder.h"

#include <pthread.h>
#include <string.h>

#include "bc7decomp.h"
#include "rgbcx.h"

#include "decode.h"
extern "C" {
#include "texel.h"
}

static pthread_once_t rgbcx_once = PTHREAD_ONCE_INIT;

static void init_rgbcx()
{
	rgbcx::init();
}

// 16 RGBA8 texels in row order to float rows.
static void widen(const void *rgba8, float *out, size_t stride)
{
	const uint8_t *p = static_cast<const uint8_t *>(rgba8);
	for (unsigned y = 0; y < 4; y++)
		ate_texel_unpack(at_texel_format_rgba8_unorm, p + 16 * y, 4, out + y * stride);
}

// The 16 values of an 8-byte unsigned RGTC block, each the exact quotient rounded once to float.
static void bc4_values(const uint8_t *blk, float v[16])
{
	const rgbcx::bc4_block *b = reinterpret_cast<const rgbcx::bc4_block *>(blk);
	int r0 = static_cast<int>(b->get_low_alpha()), r1 = static_cast<int>(b->get_high_alpha());
	int den = b->is_alpha6_block() ? 5 : 7;
	float palette[8];
	palette[0] = static_cast<float>(r0 / 255.0);
	palette[1] = static_cast<float>(r1 / 255.0);
	for (int code = 2; code < 8; code++)
		palette[code] = static_cast<float>(((den + 1 - code) * r0 + (code - 1) * r1)
		    / (den * 255.0));
	if (b->is_alpha6_block()) {
		palette[6] = 0.0f;
		palette[7] = 1.0f;
	}
	uint64_t bits = b->get_selector_bits();
	for (unsigned i = 0; i < 16; i++)
		v[i] = palette[b->get_selector(i % 4, i / 4, bits)];
}

void ate_decode_bc1_block(const uint8_t blk[8], float *out, size_t stride) ATE_NOEXCEPT
{
	pthread_once(&rgbcx_once, init_rgbcx);
	rgbcx::color32 px[16];
	rgbcx::unpack_bc1(blk, px);
	widen(px, out, stride);
}

void ate_decode_bc3_block(const uint8_t blk[16], float *out, size_t stride) ATE_NOEXCEPT
{
	// The colour half of BC3 always has four colours, but unpack_bc1 (and so unpack_bc3) picks
	// three colours and black when colour0 <= colour1. Present it the same block in the other
	// order: swapping the colours flips the low bit of every code. Equal colours use code 0 only.
	uint8_t colour[8];
	memcpy(colour, blk + 8, sizeof colour);
	unsigned c0 = colour[0] | colour[1] << 8, c1 = colour[2] | colour[3] << 8;
	if (c0 < c1) {
		memcpy(colour, blk + 10, 2);
		memcpy(colour + 2, blk + 8, 2);
		for (int i = 4; i < 8; i++)
			colour[i] ^= 0x55;
	} else if (c0 == c1) {
		memset(colour + 4, 0, 4);
	}
	ate_decode_bc1_block(colour, out, stride);

	float alpha[16];
	bc4_values(blk, alpha);
	for (unsigned i = 0; i < 16; i++)
		out[(i / 4) * stride + (i % 4) * 4 + 3] = alpha[i];
}

void ate_decode_bc4_block(const uint8_t blk[8], float *out, size_t stride) ATE_NOEXCEPT
{
	float r[16];
	bc4_values(blk, r);
	for (unsigned i = 0; i < 16; i++) {
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		p[0] = r[i];
		p[1] = 0.0f;
		p[2] = 0.0f;
		p[3] = 1.0f;
	}
}

void ate_decode_bc5_block(const uint8_t blk[16], float *out, size_t stride) ATE_NOEXCEPT
{
	float r[16], g[16];
	bc4_values(blk, r);
	bc4_values(blk + 8, g);
	for (unsigned i = 0; i < 16; i++) {
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		p[0] = r[i];
		p[1] = g[i];
		p[2] = 0.0f;
		p[3] = 1.0f;
	}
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
