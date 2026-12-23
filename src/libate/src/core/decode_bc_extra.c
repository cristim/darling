/* SPDX-License-Identifier: GPL-3.0-only */
/* BC1 to BC5 blocks, written from the Khronos Data Format Specification 1.4 (sections 18 S3TC and
 * 19 RGTC). Output is float RGBA; signed values stay in [-1, 1]. Every value is the
 * specification's real-valued formula as an exact integer quotient rounded once to float (GUESS
 * G17, G18, G26). */
#include "decode.h"

#include <stdint.h>

/* (w0 * v0 + w1 * v1) / (den * scale) rounded once to float. */
static float mix(int w0, int w1, int den, int v0, int v1, int scale)
{
	return (float)((double)(w0 * v0 + w1 * v1) / (double)(den * scale));
}

static uint64_t load_le(const uint8_t *p, unsigned n)
{
	uint64_t v = 0;
	for (unsigned i = 0; i < n; i++)
		v |= (uint64_t)p[i] << (8 * i);
	return v;
}

/* Weights of colour 0 and colour 1 and the divisor for the 4 colour codes, in the four colour mode
 * and in the three colour mode of BC1, whose code 3 is black. */
static const uint8_t colour_weights[2][4][3] = {
	{{1, 0, 1}, {0, 1, 1}, {2, 1, 3}, {1, 2, 3}},
	{{1, 0, 1}, {0, 1, 1}, {1, 1, 2}, {0, 0, 1}},
};

/* The 8 byte colour block of BC1, BC2 and BC3. BC1 has three colours unless colour0 > colour1 as
 * 16 bit numbers, and its black is transparent (GUESS G27); BC2 and BC3 always have four colours.
 * Alpha is 1.0 apart from that black, so BC2 and BC3 overwrite it. */
static void decode_colour(const uint8_t blk[8], bool bc1, float *out, size_t stride)
{
	uint32_t c0 = (uint32_t)load_le(blk, 2), c1 = (uint32_t)load_le(blk + 2, 2);
	uint32_t bits = (uint32_t)load_le(blk + 4, 4);
	/* RGB565: red in the high 5 bits, green in the next 6, blue in the low 5 */
	int e0[3] = {(int)(c0 >> 11), (int)((c0 >> 5) & 63), (int)(c0 & 31)};
	int e1[3] = {(int)(c1 >> 11), (int)((c1 >> 5) & 63), (int)(c1 & 31)};
	static const int scale[3] = {31, 63, 31};
	bool three = bc1 && c0 <= c1;

	for (unsigned i = 0; i < 16; i++) {
		unsigned code = (bits >> (2 * i)) & 3;
		const uint8_t *w = colour_weights[three][code];
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		for (unsigned c = 0; c < 3; c++)
			p[c] = mix(w[0], w[1], w[2], e0[c], e1[c], scale[c]);
		p[3] = three && code == 3 ? 0.0f : 1.0f;
	}
}

/* The 16 values of one 8 byte ramp block (BC3 alpha, the red of BC4, each channel of BC5): two end
 * points, then 16 three bit codes. red0 > red1 selects the 8 value mode, otherwise the 6 value mode
 * with the lowest and highest value at codes 6 and 7. Signed end points are two's complement bytes,
 * -128 counts as -127 (RED = -1.0) and the mode compares them as stored (GUESS G18). */
static void ramp_values(const uint8_t *blk, bool is_signed, float v[16])
{
	int r0 = is_signed ? (int8_t)blk[0] : blk[0], r1 = is_signed ? (int8_t)blk[1] : blk[1];
	int e0 = r0 < -127 ? -127 : r0, e1 = r1 < -127 ? -127 : r1;
	int scale = is_signed ? 127 : 255;
	uint64_t bits = load_le(blk + 2, 6);

	for (unsigned i = 0; i < 16; i++) {
		int code = (int)((bits >> (3 * i)) & 7);
		if (code == 0)
			v[i] = mix(1, 0, 1, e0, e1, scale);
		else if (code == 1)
			v[i] = mix(0, 1, 1, e0, e1, scale);
		else if (r0 > r1)
			v[i] = mix(8 - code, code - 1, 7, e0, e1, scale);
		else if (code < 6)
			v[i] = mix(6 - code, code - 1, 5, e0, e1, scale);
		else if (code == 6)
			v[i] = is_signed ? -1.0f : 0.0f;
		else
			v[i] = 1.0f;
	}
}

/* BC4 (one ramp block, to red) and BC5 (two, to red and green): (R, G, 0, 1). */
static void decode_rg(const uint8_t *blk, unsigned channels, bool is_signed, float *out,
    size_t stride)
{
	float v[2][16] = {{0}};
	for (unsigned c = 0; c < channels; c++)
		ramp_values(blk + 8 * c, is_signed, v[c]);
	for (unsigned i = 0; i < 16; i++) {
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		p[0] = v[0][i];
		p[1] = v[1][i];
		p[2] = 0.0f;
		p[3] = 1.0f;
	}
}

void ate_decode_bc1_block(const uint8_t blk[8], float *out, size_t stride)
{
	decode_colour(blk, true, out, stride);
}

void ate_decode_bc2_block(const uint8_t blk[16], float *out, size_t stride)
{
	uint64_t alpha = load_le(blk, 8);
	decode_colour(blk + 8, false, out, stride);
	for (unsigned i = 0; i < 16; i++)
		out[(i / 4) * stride + (i % 4) * 4 + 3] = (float)((double)((alpha >> (4 * i)) & 15) / 15.0);
}

void ate_decode_bc3_block(const uint8_t blk[16], float *out, size_t stride)
{
	float alpha[16];
	ramp_values(blk, false, alpha);
	decode_colour(blk + 8, false, out, stride);
	for (unsigned i = 0; i < 16; i++)
		out[(i / 4) * stride + (i % 4) * 4 + 3] = alpha[i];
}

void ate_decode_bc4_block(const uint8_t blk[8], float *out, size_t stride)
{
	decode_rg(blk, 1, false, out, stride);
}

void ate_decode_bc5_block(const uint8_t blk[16], float *out, size_t stride)
{
	decode_rg(blk, 2, false, out, stride);
}

void ate_decode_bc4s_block(const uint8_t blk[8], float *out, size_t stride)
{
	decode_rg(blk, 1, true, out, stride);
}

void ate_decode_bc5s_block(const uint8_t blk[16], float *out, size_t stride)
{
	decode_rg(blk, 2, true, out, stride);
}
