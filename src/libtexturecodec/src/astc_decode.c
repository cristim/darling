/* SPDX-License-Identifier: GPL-3.0-only */
#include <string.h>

#include "astc_internal.h"
#include "texturecodec/texturecodec.h"

static void fill(uint16_t *out, uint32_t texels, const uint16_t px[4])
{
	uint32_t i;

	for (i = 0; i < texels; i++)
		memcpy(out + 4 * i, px, 4 * sizeof(*px));
}

static void fill_error(uint16_t *out, uint32_t texels)
{
	static const uint16_t magenta[4] = { 0xFFFF, 0, 0xFFFF, 0xFFFF };

	fill(out, texels, magenta);
}

/* Stream bit n of the weights is block bit 127 - n (spec 23.15). */
static void reverse_bits(const uint8_t blk[16], uint8_t rev[16])
{
	uint32_t n;

	memset(rev, 0, 16);
	for (n = 0; n < 128; n++)
		rev[n >> 3] |= (uint8_t)(((blk[(127 - n) >> 3] >>
					   ((127 - n) & 7)) & 1) << (n & 7));
}

/* Unquantized weights 0..64 of both planes in grid order. */
static void decode_weights(const uint8_t blk[16], const astc_block *b,
			   uint8_t w[2][64])
{
	uint8_t rev[16], raw[64];
	uint32_t i, n = (uint32_t)b->gw * b->gh, planes = 1u + b->dual;

	reverse_bits(blk, rev);
	astc_ise_decode(rev, 0, n * planes, &b->wrange, raw);
	for (i = 0; i < n; i++) {
		w[0][i] = (uint8_t)astc_unquant_weight(&b->wrange,
						       raw[planes * i]);
		if (b->dual)
			w[1][i] = (uint8_t)astc_unquant_weight(
				&b->wrange, raw[planes * i + 1]);
	}
}

static uint32_t grid_weight(const uint8_t *g, uint32_t n, uint32_t idx)
{
	return idx < n ? g[idx] : 0;
}

/* Weight infill of spec 23.17 (2D): scale factors ds and dt are precomputed
 * per block dimension. */
static uint32_t infill(const uint8_t *g, uint32_t gw, uint32_t gh,
		       uint32_t ds, uint32_t dt, uint32_t x, uint32_t y)
{
	uint32_t gs = (ds * x * (gw - 1) + 32) >> 6;
	uint32_t gt = (dt * y * (gh - 1) + 32) >> 6;
	uint32_t fs = gs & 15, ft = gt & 15, n = gw * gh;
	uint32_t v0 = (gs >> 4) + (gt >> 4) * gw;
	uint32_t w11 = (fs * ft + 8) >> 4, w10 = ft - w11, w01 = fs - w11;
	uint32_t w00 = 16 - fs - ft + w11;

	return (grid_weight(g, n, v0) * w00 + grid_weight(g, n, v0 + 1) * w01 +
		grid_weight(g, n, v0 + gw) * w10 +
		grid_weight(g, n, v0 + gw + 1) * w11 + 8) >> 4;
}

/* The infilled weight 0..64 of every texel and plane: out[plane][y * bw + x]
 * (plane 1 is only written for dual-plane blocks). Used by decode_normal and
 * checked by the tests. */
void astc_texel_weights(const uint8_t blk[16], const astc_block *b,
			uint32_t bw, uint32_t bh, uint8_t out[2][144])
{
	uint8_t w[2][64];
	uint32_t ds = (1024 + bw / 2) / (bw - 1), dt = (1024 + bh / 2) / (bh - 1);
	uint32_t x, y, p;

	decode_weights(blk, b, w);
	for (p = 0; p <= b->dual; p++)
		for (y = 0; y < bh; y++)
			for (x = 0; x < bw; x++)
				out[p][y * bw + x] = (uint8_t)infill(
					w[p], b->gw, b->gh, ds, dt, x, y);
}

/* A 16-bit void-extent component as 8 bits, DTC_COMPAT: the nearest of 255
 * steps over the full range, which is (v * 255 + 32767) / 65535 for every v,
 * not the top 8 bits. macOS ImageIO gives 0xBF for 0xC000 and 0x80 for 0x8000
 * (the top byte gives 0xC0 for the first).
 * QUIRK: the specification says nothing about this step. Evidence: black-box
 * observation through CGImageSource on macOS 26.7.3 and 10.14.4, tier 2
 * (vd-upstream cristim-mac-evidence.md, section 16).
 * Test: test_void_extent_compat in tests/test_astc_decode.c. */
static uint8_t void_component(uint32_t v, int compat)
{
	return (uint8_t)(compat ? (v + 128) / 257 : v >> 8);
}

/* One colour component: expand both 8-bit endpoints to 16 bits and blend
 * (spec 23.18.1). The result is the 16-bit value C of the specification; the
 * 8-bit decoders keep its top byte. */
static uint16_t blend(uint32_t c0, uint32_t c1, uint32_t i, int srgb)
{
	uint32_t a = (c0 << 8) | (srgb ? 0x80 : c0);
	uint32_t b = (c1 << 8) | (srgb ? 0x80 : c1);

	return (uint16_t)(((a * (64 - i) + b * i + 32) >> 6));
}

/* The UNORM16 value C of an LDR component as an FP16 for decode_float16 (spec
 * 23.18.1): C = 65535 is 1.0, any other C is C / 65536 rounded toward zero. */
static uint16_t unorm16_to_half(uint32_t c)
{
	uint32_t n = 0;

	if (c == 65535)
		return 0x3C00;
	if (!c)
		return 0;
	while (c >> (n + 1))
		n++;
	if (n < 2)	/* subnormal half: units of 2^-24 */
		return (uint16_t)(c << 8);
	return (uint16_t)(((n - 1) << 10) |
			  ((n <= 10 ? c << (10 - n) : c >> (n - 10)) & 0x3FF));
}

/* One HDR colour component (spec 23.18.2): 12-bit endpoints are shifted up to
 * 16 bits, interpolated like LDR and read as a pseudo-logarithmic half float. */
static uint16_t blend_hdr(int c0, int c1, uint32_t i)
{
	uint32_t a = (uint32_t)c0 << 4, b = (uint32_t)c1 << 4;

	return (uint16_t)astc_hdr_to_half((a * (64 - i) + b * i + 32) >> 6);
}

/* Decodes a normal block. In HDR operation mode (hdr_mode) the output is FP16
 * per component, else UNORM16 (the value C) and a partition with an HDR
 * endpoint mode gets the error colour; returns 1 if any texel did. */
static int decode_normal(const uint8_t blk[16], const astc_block *b,
			 uint32_t bw, uint32_t bh, int srgb, int hdr_mode,
			 uint16_t *out)
{
	int ep[4][2][4];
	uint8_t part[144], wt[2][144];
	uint32_t hdr, x, y, k, p, i, errors = 0;

	hdr = astc_decode_endpoints(blk, b, ep);
	astc_partition_map(b->seed, b->nparts, bw, bh, part);
	astc_texel_weights(blk, b, bw, bh, wt);
	for (y = 0; y < bh; y++)
		for (x = 0; x < bw; x++) {
			uint16_t *px = out + 4 * (y * bw + x);

			p = part[y * bw + x];
			if ((hdr >> p & 1) && !hdr_mode) {
				fill_error(px, 1);
				errors++;
				continue;
			}
			for (k = 0; k < 4; k++) {
				i = wt[b->dual && b->ccs == k][y * bw + x];
				/* mode 14 alpha is an 8-bit LDR value (23.14.2.5, G22) */
				if ((hdr >> p & 1) && !(b->cem[p] == 14 && k == 3)) {
					px[k] = blend_hdr(ep[p][0][k], ep[p][1][k], i);
					continue;
				}
				px[k] = blend((uint32_t)ep[p][0][k],
					      (uint32_t)ep[p][1][k], i, srgb);
				if (hdr_mode)
					px[k] = unorm16_to_half(px[k]);
			}
		}
	return errors != 0;
}

/* A void-extent colour in HDR operation mode: FP16 as stored when D = 1 (Inf
 * and NaN become the largest finite value, keeping the sign, G25), else the
 * UNORM16 colour as an FP16. */
static void fill_void_hdr(uint16_t *out, uint32_t texels, const astc_block *b)
{
	uint16_t c[4];
	uint32_t k, v;

	for (k = 0; k < 4; k++) {
		v = b->color[k];
		if (!b->void_hdr)
			c[k] = unorm16_to_half(v);
		else
			c[k] = (uint16_t)((v & 0x7FFF) >= 0x7C00 ?
					  (v & 0x8000) | 0x7BFF : v);
	}
	fill(out, texels, c);
}

/* Shared by the 8-bit, 16-bit and FP16 block decoders: the 16-bit value C of
 * every texel (FP16 in HDR operation mode, hdr_mode), void-extent colours as
 * stored, *kind set to the block kind. */
static int decode16(const uint8_t block[16], uint32_t bw, uint32_t bh,
		    int srgb, int compat, int hdr_mode, uint16_t *out,
		    astc_kind *kind)
{
	static const uint16_t magenta_half[4] = { 0x3C00, 0, 0x3C00, 0x3C00 };
	astc_block b;
	int err = 0;

	*kind = hdr_mode ? astc_parse_block_hdr(block, bw, bh, &b) :
		astc_parse_block_ex(block, bw, bh, &b, compat);
	switch (*kind) {
	case ASTC_BLOCK_VOID:
		if (hdr_mode)
			fill_void_hdr(out, bw * bh, &b);
		else
			fill(out, bw * bh, b.color);
		break;
	case ASTC_BLOCK_NORMAL:
		err = decode_normal(block, &b, bw, bh, srgb, hdr_mode, out);
		break;
	default:
		if (hdr_mode)
			fill(out, bw * bh, magenta_half);
		else
			fill_error(out, bw * bh);
		err = 1;
	}
	return err;
}

dtc_status dtc_astc_decode_block(const uint8_t block[16], uint32_t block_w,
				 uint32_t block_h, int srgb,
				 uint8_t *rgba_out, int *error_block)
{
	uint16_t tmp[144 * 4];
	astc_kind kind;
	uint32_t i;
	int err, compat = (srgb & DTC_COMPAT) != 0;

	srgb &= DTC_SRGB;

	if (!block || !rgba_out || !dtc_astc_footprint_valid(block_w, block_h))
		return DTC_E_ARG;
	err = decode16(block, block_w, block_h, srgb, compat, 0, tmp, &kind);
	for (i = 0; i < block_w * block_h * 4; i++)
		rgba_out[i] = kind == ASTC_BLOCK_VOID ?
			void_component(tmp[i], compat) : (uint8_t)(tmp[i] >> 8);
	if (error_block)
		*error_block = err;
	return DTC_OK;
}

/* sRGB operation mode ignores the decode mode and always returns 8-bit
 * values (spec 23.18), so its 16-bit output is that byte times 257. */
dtc_status dtc_astc_decode_block16(const uint8_t block[16], uint32_t block_w,
				   uint32_t block_h, int srgb,
				   uint16_t *rgba_out, int *error_block)
{
	astc_kind kind;
	uint32_t i;
	int err, compat = (srgb & DTC_COMPAT) != 0;

	srgb &= DTC_SRGB;

	if (!block || !rgba_out || !dtc_astc_footprint_valid(block_w, block_h))
		return DTC_E_ARG;
	err = decode16(block, block_w, block_h, srgb, compat, 0, rgba_out,
		       &kind);
	if (srgb)
		for (i = 0; i < block_w * block_h * 4; i++)
			rgba_out[i] = (uint16_t)((rgba_out[i] >> 8) * 257);
	if (error_block)
		*error_block = err;
	return DTC_OK;
}

dtc_status dtc_astc_decode_block_hdr(const uint8_t block[16], uint32_t block_w,
				     uint32_t block_h, uint16_t *rgba_out,
				     int *error_block)
{
	astc_kind kind;
	int err;

	if (!block || !rgba_out || !dtc_astc_footprint_valid(block_w, block_h))
		return DTC_E_ARG;
	err = decode16(block, block_w, block_h, 0, 0, 1, rgba_out, &kind);
	if (error_block)
		*error_block = err;
	return DTC_OK;
}

dtc_status dtc_astc_decode_ex(const uint8_t *data, size_t len,
			      uint32_t block_w, uint32_t block_h,
			      uint32_t width, uint32_t height, int srgb,
			      uint8_t *rgba_out, dtc_decode_report *report)
{
	uint64_t bx, by, nblocks, row, bi;
	uint8_t tmp[144 * 4];
	uint32_t x0, y0, y, w, h;
	int err;

	if (report)
		memset(report, 0, sizeof(*report));
	if (!data || !rgba_out || !dtc_astc_footprint_valid(block_w, block_h) ||
	    !width || !height)
		return DTC_E_ARG;
	if ((uint64_t)width * height > SIZE_MAX / 4)
		return DTC_E_OVERFLOW;
	bx = ((uint64_t)width + block_w - 1) / block_w;
	by = ((uint64_t)height + block_h - 1) / block_h;
	nblocks = bx * by;
	if (nblocks > (uint64_t)len / DTC_ASTC_BLOCK_BYTES)
		return DTC_E_TRUNCATED;
	for (bi = 0; bi < nblocks; bi++) {
		dtc_astc_decode_block(data + bi * DTC_ASTC_BLOCK_BYTES,
				      block_w, block_h, srgb, tmp, &err);
		x0 = (uint32_t)(bi % bx) * block_w;
		y0 = (uint32_t)(bi / bx) * block_h;
		w = width - x0 < block_w ? width - x0 : block_w;
		h = height - y0 < block_h ? height - y0 : block_h;
		for (y = 0; y < h; y++) {
			row = ((uint64_t)(y0 + y) * width + x0) * 4;
			memcpy(rgba_out + row, tmp + 4 * y * block_w, 4 * w);
		}
		if (report) {
			report->blocks++;
			report->error_blocks += (uint64_t)err;
		}
	}
	return DTC_OK;
}

dtc_status dtc_astc_decode(const uint8_t *data, size_t len, uint32_t block_w,
			   uint32_t block_h, uint32_t width, uint32_t height,
			   int srgb, uint8_t *rgba_out)
{
	return dtc_astc_decode_ex(data, len, block_w, block_h, width, height,
				  srgb, rgba_out, NULL);
}
