/* SPDX-License-Identifier: GPL-3.0-only */
/* BC2, BC4 signed and BC5 signed blocks, written from the Khronos Data Format Specification
 * (sections 18.3 S3TC BC2 and 19.2, 19.4 RGTC signed). Output is float RGBA; signed values stay in
 * [-1, 1]. Every value is the specification's real-valued formula as an exact integer quotient
 * rounded once to float (GUESS G17, G18). */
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

/* Weights of colour 0 and colour 1 and the divisor for the 4 colour codes. BC2 always uses the
 * four colour mode of BC1 (code 3 is never black), whatever the order of the two colours. */
static const uint8_t bc2_weights[4][3] = {{1, 0, 1}, {0, 1, 1}, {2, 1, 3}, {1, 2, 3}};

void ate_decode_bc2_block(const uint8_t blk[16], float *out, size_t stride)
{
	uint64_t alpha = load_le(blk, 8);
	uint32_t bits = (uint32_t)load_le(blk + 12, 4);
	uint32_t c0 = (uint32_t)load_le(blk + 8, 2), c1 = (uint32_t)load_le(blk + 10, 2);
	/* RGB565: red in the high 5 bits, green in the next 6, blue in the low 5 */
	int e0[3] = {(int)(c0 >> 11), (int)((c0 >> 5) & 63), (int)(c0 & 31)};
	int e1[3] = {(int)(c1 >> 11), (int)((c1 >> 5) & 63), (int)(c1 & 31)};
	static const int scale[3] = {31, 63, 31};

	for (unsigned i = 0; i < 16; i++) {
		const uint8_t *w = bc2_weights[(bits >> (2 * i)) & 3];
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		for (unsigned c = 0; c < 3; c++)
			p[c] = mix(w[0], w[1], w[2], e0[c], e1[c], scale[c]);
		p[3] = (float)((double)((alpha >> (4 * i)) & 15) / 15.0);
	}
}

/* The 16 values of one 8-byte RGTC signed block, (the red of BC4, each channel of BC5): the end
 * points are two's complement bytes and -128 counts as -127 (RED = -1.0). red0 > red1 (compared as
 * stored, GUESS G18) selects the 8 value mode, otherwise the 6 value mode with -1.0 and 1.0 at
 * codes 6 and 7. */
static void bc4s_values(const uint8_t *blk, float v[16])
{
	int r0 = (int8_t)blk[0], r1 = (int8_t)blk[1];
	int e0 = r0 < -127 ? -127 : r0, e1 = r1 < -127 ? -127 : r1;
	uint64_t bits = load_le(blk + 2, 6);

	for (unsigned i = 0; i < 16; i++) {
		int code = (int)((bits >> (3 * i)) & 7);
		if (code == 0)
			v[i] = mix(1, 0, 1, e0, e1, 127);
		else if (code == 1)
			v[i] = mix(0, 1, 1, e0, e1, 127);
		else if (r0 > r1)
			v[i] = mix(8 - code, code - 1, 7, e0, e1, 127);
		else if (code < 6)
			v[i] = mix(6 - code, code - 1, 5, e0, e1, 127);
		else
			v[i] = code == 6 ? -1.0f : 1.0f;
	}
}

void ate_decode_bc4s_block(const uint8_t blk[8], float *out, size_t stride)
{
	float v[16];
	bc4s_values(blk, v);
	for (unsigned i = 0; i < 16; i++) {
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		p[0] = v[i];
		p[1] = 0.0f;
		p[2] = 0.0f;
		p[3] = 1.0f;
	}
}

void ate_decode_bc5s_block(const uint8_t blk[16], float *out, size_t stride)
{
	float r[16], g[16];
	bc4s_values(blk, r);
	bc4s_values(blk + 8, g);
	for (unsigned i = 0; i < 16; i++) {
		float *p = out + (i / 4) * stride + (i % 4) * 4;
		p[0] = r[i];
		p[1] = g[i];
		p[2] = 0.0f;
		p[3] = 1.0f;
	}
}
