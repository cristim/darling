/* SPDX-License-Identifier: GPL-3.0-only */
/* BC6H signed and unsigned blocks, written from the Khronos Data Format Specification 1.4 section
 * 20.2 (BC6H, Tables 127, 131, 132, 134, 135, 136, 137): the one-region modes 3, 7, 11, 15 and the
 * two-region modes 0, 1, 2, 6, 10, 14, 18, 22, 26, 30. Output is half-float bit patterns. */
#include "decode.h"

#include <stdint.h>
#include <string.h>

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

/* Table 132, the 3 and 4 bit index rows. */
static const uint8_t bc6_weight3[8] = {0, 9, 18, 27, 37, 46, 55, 64};
static const uint8_t bc6_weight4[16] = {0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64};

/* Table 127 (first 32 two-subset partitions): bit i is the subset of texel i, y-major. */
static const uint16_t bc6_partition[32] = {
	0xCCCC, 0x8888, 0xEEEE, 0xECC8, 0xC880, 0xFEEC, 0xFEC8, 0xEC80,
	0xC800, 0xFFEC, 0xFE80, 0xE800, 0xFFE8, 0xFF00, 0xFFF0, 0xF000,
	0xF710, 0x008E, 0x7100, 0x08CE, 0x008C, 0x7310, 0x3100, 0x8CCE,
	0x088C, 0x3110, 0x6666, 0x366C, 0x17E8, 0x0FF0, 0x718E, 0x399C,
};

/* Table 131: index of the anchor texel of subset 1 for each of those partitions. */
static const uint8_t bc6_anchor1[32] = {
	15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,
	15, 2, 8, 2, 2, 8, 8, 15, 2, 8, 2, 2, 8, 8, 2, 2,
};

/* Table 135, one row per two-region mode: the fields in stored order after the mode bits.
 * {channel (3 is the partition number PB), endpoint, first bit, last bit}: the field's bits are stored
 * starting with `first`, stepping towards `last`. */
struct bc6_seg {
	uint8_t ch, ep, first, last;
};

static const struct bc6_seg bc6_seg0[20] = {
	{1, 2, 4, 4}, {2, 2, 4, 4}, {2, 3, 4, 4}, {0, 0, 0, 9}, {1, 0, 0, 9}, {2, 0, 0, 9},
	{0, 1, 0, 4}, {1, 3, 4, 4}, {1, 2, 0, 3}, {1, 1, 0, 4}, {2, 3, 0, 0}, {1, 3, 0, 3},
	{2, 1, 0, 4}, {2, 3, 1, 1}, {2, 2, 0, 3}, {0, 2, 0, 4}, {2, 3, 2, 2}, {0, 3, 0, 4},
	{2, 3, 3, 3}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg1[24] = {
	{1, 2, 5, 5}, {1, 3, 4, 4}, {1, 3, 5, 5}, {0, 0, 0, 6}, {2, 3, 0, 0}, {2, 3, 1, 1},
	{2, 2, 4, 4}, {1, 0, 0, 6}, {2, 2, 5, 5}, {2, 3, 2, 2}, {1, 2, 4, 4}, {2, 0, 0, 6},
	{2, 3, 3, 3}, {2, 3, 5, 5}, {2, 3, 4, 4}, {0, 1, 0, 5}, {1, 2, 0, 3}, {1, 1, 0, 5},
	{1, 3, 0, 3}, {2, 1, 0, 5}, {2, 2, 0, 3}, {0, 2, 0, 5}, {0, 3, 0, 5}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg2[19] = {
	{0, 0, 0, 9}, {1, 0, 0, 9}, {2, 0, 0, 9}, {0, 1, 0, 4}, {0, 0, 10, 10}, {1, 2, 0, 3},
	{1, 1, 0, 3}, {1, 0, 10, 10}, {2, 3, 0, 0}, {1, 3, 0, 3}, {2, 1, 0, 3}, {2, 0, 10, 10},
	{2, 3, 1, 1}, {2, 2, 0, 3}, {0, 2, 0, 4}, {2, 3, 2, 2}, {0, 3, 0, 4}, {2, 3, 3, 3},
	{3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg6[21] = {
	{0, 0, 0, 9}, {1, 0, 0, 9}, {2, 0, 0, 9}, {0, 1, 0, 3}, {0, 0, 10, 10}, {1, 3, 4, 4},
	{1, 2, 0, 3}, {1, 1, 0, 4}, {1, 0, 10, 10}, {1, 3, 0, 3}, {2, 1, 0, 3}, {2, 0, 10, 10},
	{2, 3, 1, 1}, {2, 2, 0, 3}, {0, 2, 0, 3}, {2, 3, 0, 0}, {2, 3, 2, 2}, {0, 3, 0, 3},
	{1, 2, 4, 4}, {2, 3, 3, 3}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg10[21] = {
	{0, 0, 0, 9}, {1, 0, 0, 9}, {2, 0, 0, 9}, {0, 1, 0, 3}, {0, 0, 10, 10}, {2, 2, 4, 4},
	{1, 2, 0, 3}, {1, 1, 0, 3}, {1, 0, 10, 10}, {2, 3, 0, 0}, {1, 3, 0, 3}, {2, 1, 0, 4},
	{2, 0, 10, 10}, {2, 2, 0, 3}, {0, 2, 0, 3}, {2, 3, 1, 1}, {2, 3, 2, 2}, {0, 3, 0, 3},
	{2, 3, 4, 4}, {2, 3, 3, 3}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg14[20] = {
	{0, 0, 0, 8}, {2, 2, 4, 4}, {1, 0, 0, 8}, {1, 2, 4, 4}, {2, 0, 0, 8}, {2, 3, 4, 4},
	{0, 1, 0, 4}, {1, 3, 4, 4}, {1, 2, 0, 3}, {1, 1, 0, 4}, {2, 3, 0, 0}, {1, 3, 0, 3},
	{2, 1, 0, 4}, {2, 3, 1, 1}, {2, 2, 0, 3}, {0, 2, 0, 4}, {2, 3, 2, 2}, {0, 3, 0, 4},
	{2, 3, 3, 3}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg18[20] = {
	{0, 0, 0, 7}, {1, 3, 4, 4}, {2, 2, 4, 4}, {1, 0, 0, 7}, {2, 3, 2, 2}, {1, 2, 4, 4},
	{2, 0, 0, 7}, {2, 3, 3, 3}, {2, 3, 4, 4}, {0, 1, 0, 5}, {1, 2, 0, 3}, {1, 1, 0, 4},
	{2, 3, 0, 0}, {1, 3, 0, 3}, {2, 1, 0, 4}, {2, 3, 1, 1}, {2, 2, 0, 3}, {0, 2, 0, 5},
	{0, 3, 0, 5}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg22[22] = {
	{0, 0, 0, 7}, {2, 3, 0, 0}, {2, 2, 4, 4}, {1, 0, 0, 7}, {1, 2, 5, 5}, {1, 2, 4, 4},
	{2, 0, 0, 7}, {1, 3, 5, 5}, {2, 3, 4, 4}, {0, 1, 0, 4}, {1, 3, 4, 4}, {1, 2, 0, 3},
	{1, 1, 0, 5}, {1, 3, 0, 3}, {2, 1, 0, 4}, {2, 3, 1, 1}, {2, 2, 0, 3}, {0, 2, 0, 4},
	{2, 3, 2, 2}, {0, 3, 0, 4}, {2, 3, 3, 3}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg26[22] = {
	{0, 0, 0, 7}, {2, 3, 1, 1}, {2, 2, 4, 4}, {1, 0, 0, 7}, {2, 2, 5, 5}, {1, 2, 4, 4},
	{2, 0, 0, 7}, {2, 3, 5, 5}, {2, 3, 4, 4}, {0, 1, 0, 4}, {1, 3, 4, 4}, {1, 2, 0, 3},
	{1, 1, 0, 4}, {2, 3, 0, 0}, {1, 3, 0, 3}, {2, 1, 0, 5}, {2, 2, 0, 3}, {0, 2, 0, 4},
	{2, 3, 2, 2}, {0, 3, 0, 4}, {2, 3, 3, 3}, {3, 0, 0, 4},
};

static const struct bc6_seg bc6_seg30[24] = {
	{0, 0, 0, 5}, {1, 3, 4, 4}, {2, 3, 0, 0}, {2, 3, 1, 1}, {2, 2, 4, 4}, {1, 0, 0, 5},
	{1, 2, 5, 5}, {2, 2, 5, 5}, {2, 3, 2, 2}, {1, 2, 4, 4}, {2, 0, 0, 5}, {1, 3, 5, 5},
	{2, 3, 3, 3}, {2, 3, 5, 5}, {2, 3, 4, 4}, {0, 1, 0, 5}, {1, 2, 0, 3}, {1, 1, 0, 5},
	{1, 3, 0, 3}, {2, 1, 0, 5}, {2, 2, 0, 3}, {0, 2, 0, 5}, {0, 3, 0, 5}, {3, 0, 0, 4},
};

struct bc6_two_mode {
	uint8_t id, mbits, epb, delta[3];
	bool transformed;
	uint8_t nseg;
	const struct bc6_seg *seg;
};

/* Table 134: mode id, mode bit count, EPB, delta bits per channel, transformed endpoints. */
static const struct bc6_two_mode bc6_two_region[10] = {
	{0, 2, 10, {5, 5, 5}, true, 20, bc6_seg0},
	{1, 2, 7, {6, 6, 6}, true, 24, bc6_seg1},
	{2, 5, 11, {5, 4, 4}, true, 19, bc6_seg2},
	{6, 5, 11, {4, 5, 4}, true, 21, bc6_seg6},
	{10, 5, 11, {4, 4, 5}, true, 21, bc6_seg10},
	{14, 5, 9, {5, 5, 5}, true, 20, bc6_seg14},
	{18, 5, 8, {6, 5, 5}, true, 20, bc6_seg18},
	{22, 5, 8, {5, 6, 5}, true, 22, bc6_seg22},
	{26, 5, 8, {5, 5, 6}, true, 22, bc6_seg26},
	{30, 5, 6, {0, 0, 0}, false, 24, bc6_seg30},
};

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

/* Table 135 lays the fields of a two-region mode out in `seg` order after the mode bits. v[c][k] is
 * channel c of endpoint k as stored; the five partition bits go to *part. */
static void read_two_region(const uint8_t *blk, const struct bc6_two_mode *m, unsigned v[3][4],
    unsigned *part)
{
	unsigned pos = m->mbits;

	memset(v, 0, 12 * sizeof(unsigned));
	*part = 0;
	for (unsigned k = 0; k < m->nseg; k++) {
		const struct bc6_seg *g = &m->seg[k];
		unsigned n = (g->first > g->last ? g->first - g->last : g->last - g->first) + 1u;

		for (unsigned j = 0; j < n; j++, pos++) {
			unsigned bit = get_bits(blk, pos, 1);
			if (g->ch == 3)
				*part |= bit << j;
			else
				v[g->ch][g->ep] |= bit << (g->first > g->last ? g->first - j : g->first + j);
		}
	}
}

/* The two regions: endpoints E0, E1 for region 0 and E2, E3 for region 1. A transformed mode stores
 * E1 to E3 as two's complement offsets from E0, wrapped at EPB bits like the one-region deltas. */
static void decode_two_region(const uint8_t *blk, const struct bc6_two_mode *m, bool is_signed,
    uint16_t *out, size_t stride)
{
	unsigned v[3][4], part, mask = (1u << m->epb) - 1;
	int e[3][4];

	read_two_region(blk, m, v, &part);
	for (unsigned c = 0; c < 3; c++) {
		int base = is_signed ? sign_extend(v[c][0], m->epb) : (int)v[c][0];

		for (unsigned k = 0; k < 4; k++) {
			int x = base;
			if (k) {
				unsigned s = m->transformed
				    ? ((unsigned)(base + sign_extend(v[c][k], m->delta[c])) & mask)
				    : v[c][k];
				x = is_signed ? sign_extend(s, m->epb) : (int)s;
			}
			e[c][k] = is_signed ? unquantize_signed(x, m->epb) : unquantize_unsigned(x, m->epb);
		}
	}

	/* The anchor texels (0 and the one of Table 131) lose their top index bit: 2 bits, the rest 3 */
	unsigned pos = 82, subsets = bc6_partition[part], anchor = bc6_anchor1[part];
	for (unsigned i = 0; i < 16; i++) {
		unsigned r = (subsets >> i) & 1, n = (i == 0 || i == anchor) ? 2 : 3;
		unsigned w = bc6_weight3[get_bits(blk, pos, n)];
		pos += n;
		put_texel(out + (i / 4) * stride + (i % 4) * 4,
		    interpolate(e[0][2 * r], e[0][2 * r + 1], w, is_signed),
		    interpolate(e[1][2 * r], e[1][2 * r + 1], w, is_signed),
		    interpolate(e[2][2 * r], e[2][2 * r + 1], w, is_signed));
	}
}

enum ate_bc6_status ate_decode_bc6_block(const uint8_t blk[16], bool is_signed, uint16_t *out,
    size_t stride)
{
	const struct bc6_mode *m = NULL;

	/* Low two bits 0 and 1 are modes 0 and 1; otherwise the low five bits are the mode */
	if ((blk[0] & 3) != 3) {
		unsigned id = (blk[0] & 3) < 2 ? (blk[0] & 3u) : (blk[0] & 31u);

		for (unsigned k = 0; k < 10; k++)
			if (bc6_two_region[k].id == id)
				decode_two_region(blk, &bc6_two_region[k], is_signed, out, stride);
		return ATE_BC6_OK;
	}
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
