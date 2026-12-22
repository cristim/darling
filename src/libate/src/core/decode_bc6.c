/* SPDX-License-Identifier: GPL-3.0-only */
/* BC6H signed and unsigned blocks, written from the Khronos Data Format Specification 1.4 section
 * 20.2 (BC6H, Tables 132, 134, 136, 137). This file holds the one-region modes 3, 7, 11 and 15;
 * the two-region modes are added by T7b. Output is half-float bit patterns. */
#include "decode.h"

#include <stdint.h>

/* Table 134 for the one-region modes: EPB (endpoint bits), the width of the stored E1 field (the
 * delta bits when the endpoints are transformed, EPB otherwise). Tables 136 and 137 give every
 * one-region mode the same layout: M in bits 0..4, then the low 10 bits of R0, G0, B0 (bits 5, 15,
 * 25), then for each channel a 10 bit group at bit 35 + 10 * c that holds the E1 field followed by
 * the EPB - 10 high bits of E0, most significant bit first; the indices start at bit 65. */
struct bc6_mode {
	uint8_t id, epb, w1;
	bool transformed;
};

static const struct bc6_mode bc6_one_region[4] = {
	{3, 10, 10, false},
	{7, 11, 9, true},
	{11, 12, 8, true},
	{15, 16, 4, true},
};

/* Table 132, the 4 bit index row. */
static const uint8_t bc6_weight4[16] = {0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64};

static unsigned get_bits(const uint8_t *blk, unsigned pos, unsigned n)
{
	unsigned v = 0;
	for (unsigned i = 0; i < n; i++)
		v |= (unsigned)((blk[(pos + i) >> 3] >> ((pos + i) & 7)) & 1) << i;
	return v;
}

/* v holds `bits` bits; returns it as a two's complement number. */
static int sign_extend(unsigned v, unsigned bits)
{
	int m = 1 << (bits - 1);
	return (int)v - ((v & (unsigned)m) ? 2 * m : 0);
}

/* The endpoints E0 and E1 of channel c before unquantization. */
static void read_channel(const uint8_t *blk, const struct bc6_mode *m, unsigned c, bool is_signed,
    int e[2])
{
	unsigned base = 35 + 10 * c, mask = (1u << m->epb) - 1;
	unsigned e0 = get_bits(blk, 5 + 10 * c, 10), e1 = get_bits(blk, base, m->w1);

	for (unsigned j = 0; j < (unsigned)m->epb - 10; j++)
		e0 |= get_bits(blk, base + m->w1 + j, 1) << (m->epb - 1 - j);
	e[0] = is_signed ? sign_extend(e0, m->epb) : (int)e0;
	if (m->transformed) {
		/* E1 is a two's complement offset from E0, wrapped at EPB bits */
		unsigned sum = (unsigned)(e[0] + sign_extend(e1, m->w1)) & mask;
		e[1] = is_signed ? sign_extend(sum, m->epb) : (int)sum;
	} else {
		e[1] = is_signed ? sign_extend(e1, m->epb) : (int)e1;
	}
}

static int unquantize_unsigned(int x, unsigned epb)
{
	if (epb >= 15)
		return x;
	if (x == 0)
		return 0;
	if (x == (1 << epb) - 1)
		return 0xFFFF;
	return ((x << 15) + 0x4000) >> (epb - 1);
}

static int unquantize_signed(int x, unsigned epb)
{
	bool neg = x < 0;
	int unq;

	if (epb >= 16)
		return x;
	if (neg)
		x = -x;
	if (x == 0)
		unq = 0;
	else if (x >= (1 << (epb - 1)) - 1)
		unq = 0x7FFF;
	else
		unq = ((x << 15) + 0x4000) >> (epb - 1);
	return neg ? -unq : unq;
}

/* Equation 2 (an arithmetic shift, so a negative value rounds down: GUESS G19) and the final
 * unquantization of section 20.2 to the bit pattern of a half float. */
static uint16_t interpolate(int e0, int e1, unsigned weight, bool is_signed)
{
	int i = ((64 - (int)weight) * e0 + (int)weight * e1 + 32) >> 6;

	if (!is_signed)
		return (uint16_t)((i * 31) >> 6);
	return i < 0 ? (uint16_t)((((-i) * 31) >> 5) | 0x8000) : (uint16_t)((i * 31) >> 5);
}

static void put_texel(uint16_t *p, uint16_t r, uint16_t g, uint16_t b)
{
	p[0] = r;
	p[1] = g;
	p[2] = b;
	p[3] = 0x3C00; /* 1.0 */
}

enum ate_bc6_status ate_decode_bc6_block(const uint8_t blk[16], bool is_signed, uint16_t *out,
    size_t stride)
{
	const struct bc6_mode *m = NULL;

	/* Low two bits 0 and 1 are modes 0 and 1; otherwise the low five bits are the mode */
	if ((blk[0] & 3) != 3)
		return ATE_BC6_TWO_REGION;
	for (unsigned k = 0; k < 4; k++)
		if (bc6_one_region[k].id == (blk[0] & 31))
			m = &bc6_one_region[k];
	if (!m) {
		/* modes 19, 23, 27 and 31 are reserved: (0, 0, 0, 1) */
		for (unsigned i = 0; i < 16; i++)
			put_texel(out + (i / 4) * stride + (i % 4) * 4, 0, 0, 0);
		return ATE_BC6_RESERVED;
	}

	int e[3][2];
	for (unsigned c = 0; c < 3; c++) {
		read_channel(blk, m, c, is_signed, e[c]);
		for (unsigned k = 0; k < 2; k++)
			e[c][k] = is_signed ? unquantize_signed(e[c][k], m->epb)
					    : unquantize_unsigned(e[c][k], m->epb);
	}

	/* Index 0 is the anchor: its top bit is implicit, so it has 3 bits and the rest have 4 */
	unsigned pos = 65;
	for (unsigned i = 0; i < 16; i++) {
		unsigned n = i == 0 ? 3 : 4, w = bc6_weight4[get_bits(blk, pos, n)];
		pos += n;
		put_texel(out + (i / 4) * stride + (i % 4) * 4, interpolate(e[0][0], e[0][1], w, is_signed),
		    interpolate(e[1][0], e[1][1], w, is_signed), interpolate(e[2][0], e[2][1], w, is_signed));
	}
	return ATE_BC6_OK;
}
