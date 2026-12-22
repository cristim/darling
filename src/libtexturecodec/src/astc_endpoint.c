/* SPDX-License-Identifier: GPL-3.0-only */
#include "astc_internal.h"

static int clamp8(int v)
{
	return v < 0 ? 0 : (v > 255 ? 255 : v);
}

/* bit_transfer_signed(a, b) of spec 23.14.1. */
static void bit_transfer(int *a, int *b)
{
	*b >>= 1;
	*b |= *a & 0x80;
	*a >>= 1;
	*a &= 0x3F;
	if (*a & 0x20)
		*a -= 0x40;
}

static void set_rgba(int e[4], int r, int g, int b, int a)
{
	e[0] = r;
	e[1] = g;
	e[2] = b;
	e[3] = a;
}

/* blue_contract() on the arithmetic shift of a possibly negative sum. */
static void set_contracted(int e[4], int r, int g, int b, int a)
{
	set_rgba(e, (r + b) >> 1, (g + b) >> 1, b, a);
}

static void clamp_pair(int e[2][4])
{
	int i;

	for (i = 0; i < 4; i++) {
		e[0][i] = clamp8(e[0][i]);
		e[1][i] = clamp8(e[1][i]);
	}
}

static void luminance(int e[2][4], int cem, int *v)
{
	int l0, l1;

	if (cem == 0) {
		l0 = v[0];
		l1 = v[1];
	} else {
		l0 = (v[0] >> 2) | (v[1] & 0xC0);
		l1 = clamp8(l0 + (v[1] & 0x3F));
	}
	set_rgba(e[0], l0, l0, l0, 255);
	set_rgba(e[1], l1, l1, l1, 255);
}

static void luminance_alpha(int e[2][4], int cem, int *v)
{
	if (cem == 4) {
		set_rgba(e[0], v[0], v[0], v[0], v[2]);
		set_rgba(e[1], v[1], v[1], v[1], v[3]);
		return;
	}
	bit_transfer(&v[1], &v[0]);
	bit_transfer(&v[3], &v[2]);
	set_rgba(e[0], v[0], v[0], v[0], v[2]);
	set_rgba(e[1], v[0] + v[1], v[0] + v[1], v[0] + v[1], v[2] + v[3]);
	clamp_pair(e);
}

/* Modes 6 and 10: base plus scale; mode 10 carries two alpha values. */
static void base_scale(int e[2][4], int cem, int *v)
{
	int a0 = cem == 10 ? v[4] : 255, a1 = cem == 10 ? v[5] : 255;

	set_rgba(e[0], v[0] * v[3] >> 8, v[1] * v[3] >> 8, v[2] * v[3] >> 8,
		 a0);
	set_rgba(e[1], v[0], v[1], v[2], a1);
}

/* Modes 8 and 12: direct, with blue contraction when the sum drops. */
static void direct(int e[2][4], int cem, int *v)
{
	int has_a = cem == 12;
	int a0 = has_a ? v[6] : 255, a1 = has_a ? v[7] : 255;

	if (v[1] + v[3] + v[5] >= v[0] + v[2] + v[4]) {
		set_rgba(e[0], v[0], v[2], v[4], a0);
		set_rgba(e[1], v[1], v[3], v[5], a1);
	} else {
		set_contracted(e[0], v[1], v[3], v[5], a1);
		set_contracted(e[1], v[0], v[2], v[4], a0);
	}
}

/* Modes 9 and 13: base plus signed offset. */
static void base_offset(int e[2][4], int cem, int *v)
{
	int has_a = cem == 13, a0 = 255, a1 = 255;

	bit_transfer(&v[1], &v[0]);
	bit_transfer(&v[3], &v[2]);
	bit_transfer(&v[5], &v[4]);
	if (has_a) {
		bit_transfer(&v[7], &v[6]);
		a0 = v[6];
		a1 = v[6] + v[7];
	}
	if (v[1] + v[3] + v[5] >= 0) {
		set_rgba(e[0], v[0], v[2], v[4], a0);
		set_rgba(e[1], v[0] + v[1], v[2] + v[3], v[4] + v[5], a1);
	} else {
		set_contracted(e[0], v[0] + v[1], v[2] + v[3], v[4] + v[5], a1);
		set_contracted(e[1], v[0], v[2], v[4], a0);
	}
	clamp_pair(e);
}

/* HDR endpoint modes (spec 23.14.2): 12-bit pseudo-logarithmic values, clamped to 0..0xFFF. */
static int clamp12(int v)
{
	return v < 0 ? 0 : (v > 0xFFF ? 0xFFF : v);
}

static void swap_int(int *a, int *b)
{
	int t = *a;

	*a = *b;
	*b = t;
}

/* The spec leaves signextend() undefined (GUESS.tsv G21): the low n bits of v
 * as a two's complement number, the bits above are ignored. */
static int sign_extend(int v, int n)
{
	int s = 1 << (n - 1);

	return ((v & ((1 << n) - 1)) ^ s) - s;
}

static void set_hdr_pair(int e[2][4], const int c0[3], const int c1[3])
{
	int i;

	for (i = 0; i < 3; i++) {
		e[0][i] = clamp12(c0[i]);
		e[1][i] = clamp12(c1[i]);
	}
	e[0][3] = e[1][3] = 0x780;	/* 1.0 */
}

/* Mode 2: luminance, large range. */
static void hdr_luminance_large(int e[2][4], const int *v)
{
	int y0 = v[0] << 4, y1 = v[1] << 4;

	if (v[1] < v[0]) {
		y0 = (v[1] << 4) + 8;
		y1 = (v[0] << 4) - 8;
	}
	set_rgba(e[0], y0, y0, y0, 0x780);
	set_rgba(e[1], y1, y1, y1, 0x780);
}

/* Mode 3: luminance, small range (base and offset share the second value). */
static void hdr_luminance_small(int e[2][4], const int *v)
{
	int y0, d, y1;

	if (v[0] & 0x80) {
		y0 = ((v[1] & 0xE0) << 4) | ((v[0] & 0x7F) << 2);
		d = (v[1] & 0x1F) << 2;
	} else {
		y0 = ((v[1] & 0xF0) << 4) | ((v[0] & 0x7F) << 1);
		d = (v[1] & 0x0F) << 1;
	}
	y1 = y0 + d;
	if (y1 > 0xFFF)
		y1 = 0xFFF;
	set_rgba(e[0], y0, y0, y0, 0x780);
	set_rgba(e[1], y1, y1, y1, 0x780);
}

/* Mode 7: base RGB plus scale, with the bit allocation chosen by the mode bits. */
static void hdr_rgb_scale(int e[2][4], const int *v)
{
	static const int shamts[6] = { 1, 1, 2, 3, 4, 5 };
	int modeval = ((v[0] & 0xC0) >> 6) | ((v[1] & 0x80) >> 5) |
		      ((v[2] & 0x80) >> 4);
	int majcomp, mode, ohm, shamt;
	int red = v[0] & 0x3F, green = v[1] & 0x1F, blue = v[2] & 0x1F;
	int scale = v[3] & 0x1F;
	int x0 = (v[1] >> 6) & 1, x1 = (v[1] >> 5) & 1, x2 = (v[2] >> 6) & 1;
	int x3 = (v[2] >> 5) & 1, x4 = (v[3] >> 7) & 1, x5 = (v[3] >> 6) & 1;
	int x6 = (v[3] >> 5) & 1;
	int hi[3], lo[3];

	if ((modeval & 0xC) != 0xC) {
		majcomp = modeval >> 2;
		mode = modeval & 3;
	} else if (modeval != 0xF) {
		majcomp = modeval & 3;
		mode = 4;
	} else {
		majcomp = 0;
		mode = 5;
	}
	ohm = 1 << mode;
	if (ohm & 0x30) green |= x0 << 6;
	if (ohm & 0x3A) green |= x1 << 5;
	if (ohm & 0x30) blue |= x2 << 6;
	if (ohm & 0x3A) blue |= x3 << 5;
	if (ohm & 0x3D) scale |= x6 << 5;
	if (ohm & 0x2D) scale |= x5 << 6;
	if (ohm & 0x04) scale |= x4 << 7;
	if (ohm & 0x3B) red |= x4 << 6;
	if (ohm & 0x04) red |= x3 << 6;
	if (ohm & 0x10) red |= x5 << 7;
	if (ohm & 0x0F) red |= x2 << 7;
	if (ohm & 0x05) red |= x1 << 8;
	if (ohm & 0x0A) red |= x0 << 8;
	if (ohm & 0x05) red |= x0 << 9;
	if (ohm & 0x02) red |= x6 << 9;
	if (ohm & 0x01) red |= x3 << 10;
	if (ohm & 0x02) red |= x5 << 10;
	shamt = shamts[mode];
	red <<= shamt;
	green <<= shamt;
	blue <<= shamt;
	scale <<= shamt;
	if (mode != 5) {
		green = red - green;
		blue = red - blue;
	}
	if (majcomp == 1)
		swap_int(&red, &green);
	if (majcomp == 2)
		swap_int(&red, &blue);
	hi[0] = red; hi[1] = green; hi[2] = blue;
	lo[0] = red - scale; lo[1] = green - scale; lo[2] = blue - scale;
	set_hdr_pair(e, lo, hi);
}

/* Modes 11, 14 and 15 share the RGB part: a major component and offsets. */
static void hdr_rgb(int e[2][4], const int *v)
{
	static const int dbitstab[8] = { 7, 6, 7, 6, 5, 6, 5, 6 };
	int majcomp = ((v[4] & 0x80) >> 7) | ((v[5] & 0x80) >> 6);
	int mode, va, vb0, vb1, vc, vd0, vd1, ohm, mul;
	int x0 = (v[2] >> 6) & 1, x1 = (v[3] >> 6) & 1, x2 = (v[4] >> 6) & 1;
	int x3 = (v[5] >> 6) & 1, x4 = (v[4] >> 5) & 1, x5 = (v[5] >> 5) & 1;
	int hi[3], lo[3];

	if (majcomp == 3) {
		set_rgba(e[0], v[0] << 4, v[2] << 4, (v[4] & 0x7F) << 5, 0x780);
		set_rgba(e[1], v[1] << 4, v[3] << 4, (v[5] & 0x7F) << 5, 0x780);
		return;
	}
	mode = ((v[1] & 0x80) >> 7) | ((v[2] & 0x80) >> 6) | ((v[3] & 0x80) >> 5);
	va = v[0] | ((v[1] & 0x40) << 2);
	vb0 = v[2] & 0x3F;
	vb1 = v[3] & 0x3F;
	vc = v[1] & 0x3F;
	vd0 = sign_extend(v[4] & 0x7F, dbitstab[mode]);
	vd1 = sign_extend(v[5] & 0x7F, dbitstab[mode]);
	ohm = 1 << mode;
	if (ohm & 0xA4) va |= x0 << 9;
	if (ohm & 0x08) va |= x2 << 9;
	if (ohm & 0x50) va |= x4 << 9;
	if (ohm & 0x50) va |= x5 << 10;
	if (ohm & 0xA0) va |= x1 << 10;
	if (ohm & 0xC0) va |= x2 << 11;
	if (ohm & 0x04) vc |= x1 << 6;
	if (ohm & 0xE8) vc |= x3 << 6;
	if (ohm & 0x20) vc |= x2 << 7;
	if (ohm & 0x5B) vb0 |= x0 << 6;
	if (ohm & 0x5B) vb1 |= x1 << 6;
	if (ohm & 0x12) vb0 |= x2 << 7;
	if (ohm & 0x12) vb1 |= x3 << 7;
	/* The spec's pseudo-code writes (modeval >> 1) ^ 3 here, but modeval is
	 * the mode 7 name; Table 179's bit counts of a need 12 - bits(a). G21. */
	mul = 1 << ((mode >> 1) ^ 3);
	va *= mul;
	vb0 *= mul;
	vb1 *= mul;
	vc *= mul;
	vd0 *= mul;
	vd1 *= mul;
	hi[0] = va; hi[1] = va - vb0; hi[2] = va - vb1;
	lo[0] = va - vc; lo[1] = va - vb0 - vc - vd0; lo[2] = va - vb1 - vc - vd1;
	set_hdr_pair(e, lo, hi);
	if (majcomp == 1) {
		swap_int(&e[0][0], &e[0][1]);
		swap_int(&e[1][0], &e[1][1]);
	} else if (majcomp == 2) {
		swap_int(&e[0][0], &e[0][2]);
		swap_int(&e[1][0], &e[1][2]);
	}
}

/* Mode 15: the alpha values are 12-bit HDR values with a mode field. */
static void hdr_alpha(int e[2][4], int v6, int v7)
{
	int mode = ((v6 >> 7) & 1) | ((v7 >> 6) & 2);

	v6 &= 0x7F;
	v7 &= 0x7F;
	if (mode == 3) {
		e[0][3] = v6 << 5;
		e[1][3] = v7 << 5;
		return;
	}
	v6 |= (v7 << (mode + 1)) & 0x780;
	v7 &= 0x3F >> mode;
	v7 ^= 0x20 >> mode;
	v7 -= 0x20 >> mode;
	v6 *= 1 << (4 - mode);
	v7 *= 1 << (4 - mode);
	v7 += v6;
	e[0][3] = v6;
	e[1][3] = clamp12(v7);
}

/* The last step of spec 23.18.2: the 16-bit interpolated value C of an HDR
 * component read as a 5-bit exponent and an 11-bit mantissa, rebuilt into the
 * bits of an IEEE half float. Inf and NaN become the largest finite half,
 * 0x7BFF. */
uint32_t astc_hdr_to_half(uint32_t c)
{
	uint32_t e = (c & 0xF800) >> 11, m = c & 0x7FF, mt, cf;

	if (m < 512)
		mt = 3 * m;
	else if (m >= 1536)
		mt = 5 * m - 2048;
	else
		mt = 4 * m - 512;
	cf = (e << 10) + (mt >> 3);
	return cf >= 0x7C00 ? 0x7BFFu : cf;
}

/* Returns 1 for the HDR modes, which LDR operation mode cannot decode. */
static int decode_mode(int cem, int *v, int e[2][4])
{
	switch (cem) {
	case 0: case 1: luminance(e, cem, v); break;
	case 4: case 5: luminance_alpha(e, cem, v); break;
	case 6: case 10: base_scale(e, cem, v); break;
	case 8: case 12: direct(e, cem, v); break;
	case 9: case 13: base_offset(e, cem, v); break;
	case 2: hdr_luminance_large(e, v); return 1;
	case 3: hdr_luminance_small(e, v); return 1;
	case 7: hdr_rgb_scale(e, v); return 1;
	case 11: hdr_rgb(e, v); return 1;
	case 14:
		hdr_rgb(e, v);
		e[0][3] = v[6];
		e[1][3] = v[7];
		return 1;
	default:
		hdr_rgb(e, v);
		hdr_alpha(e, v[6], v[7]);
		return 1;
	}
	return 0;
}

uint32_t astc_decode_endpoints(const uint8_t blk[16], const astc_block *b,
			       int ep[4][2][4])
{
	uint8_t raw[18];
	int v[8];
	uint32_t i, k, n, pos = 0, hdr = 0;

	astc_ise_decode(blk, b->cstart, b->ncvals, &b->crange, raw);
	for (i = 0; i < b->nparts; i++) {
		n = ((uint32_t)(b->cem[i] >> 2) + 1) * 2;
		for (k = 0; k < n; k++)
			v[k] = (int)astc_unquant_color(&b->crange, raw[pos + k]);
		pos += n;
		if (decode_mode(b->cem[i], v, ep[i]))
			hdr |= 1u << i;
	}
	return hdr;
}
