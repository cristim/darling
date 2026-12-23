/* SPDX-License-Identifier: GPL-3.0-only */
#include "texel.h"

#include <string.h>

float ate_half_to_float(uint16_t h)
{
	uint32_t sign = (uint32_t)(h & 0x8000) << 16, e = (h >> 10) & 0x1f, m = h & 0x3ff, bits;
	if (e == 31) {
		bits = sign | 0x7f800000 | (m << 13);
	} else if (e) {
		bits = sign | ((e + 112) << 23) | (m << 13);
	} else if (m) {
		/* denormal: m * 2^-24 is exact in a float */
		float v = (float)m * 0x1p-24f;
		memcpy(&bits, &v, sizeof bits);
		bits |= sign;
	} else {
		bits = sign;
	}
	float f;
	memcpy(&f, &bits, sizeof f);
	return f;
}

uint16_t ate_float_to_half(float f)
{
	uint32_t x;
	memcpy(&x, &f, sizeof x);
	uint32_t sign = (x >> 16) & 0x8000, e = (x >> 23) & 0xff, m = x & 0x7fffff;
	if (e == 0xff)
		return (uint16_t)(sign | 0x7c00 | (m ? 0x200 | (m >> 13) : 0));
	int exp = (int)e - 127 + 15;
	if (exp >= 31)
		return (uint16_t)(sign | 0x7c00);
	uint32_t h, rem, half;
	if (exp <= 0) {
		if (exp < -10)
			return (uint16_t)sign;
		m |= 0x800000;
		unsigned shift = 14 - exp;
		h = m >> shift;
		rem = m & ((1u << shift) - 1);
		half = 1u << (shift - 1);
	} else {
		h = ((uint32_t)exp << 10) | (m >> 13);
		rem = m & 0x1fff;
		half = 0x1000;
	}
	/* a carry out of the mantissa correctly bumps the exponent, up to infinity */
	if (rem > half || (rem == half && (h & 1)))
		h++;
	return (uint16_t)(sign | h);
}

/* GUESS (Mac probe P8): luma of RGB uses the Rec. 709 weights. A grey input may come out one float
 * ulp off, which no unorm or half packing can show (checked exhaustively in the tests). */
static float luma(const float *c)
{
	return 0.2126f * c[0] + 0.7152f * c[1] + 0.0722f * c[2];
}

/* GUESS (Mac probe P8): unorm output is clamped to [0, 1], NaN is 0, and rounding is to nearest
 * with ties up. */
static uint32_t to_unorm(float v, uint32_t max)
{
	if (!(v > 0.0f))
		return 0;
	if (v >= 1.0f)
		return max;
	return (uint32_t)((double)v * max + 0.5);
}

static uint16_t rd16(const uint8_t *p)
{
	uint16_t v;
	memcpy(&v, p, sizeof v);
	return v;
}

static void wr16(uint8_t *p, uint32_t v)
{
	uint16_t s = (uint16_t)v;
	memcpy(p, &s, sizeof s);
}

static float get(at_texel_format_t f, const uint8_t *p)
{
	switch (f) {
	case at_texel_format_l8_unorm:
	case at_texel_format_la8_unorm:
	case at_texel_format_rgba8_unorm:
	case at_texel_format_bgra8_unorm:
		return (float)*p / 255.0f;
	case at_texel_format_l16_float:
	case at_texel_format_la16_float:
	case at_texel_format_rgba16_float:
		return ate_half_to_float(rd16(p));
	default:
		return (float)rd16(p) / 65535.0f;
	}
}

static void put(at_texel_format_t f, uint8_t *p, float v)
{
	switch (f) {
	case at_texel_format_l8_unorm:
	case at_texel_format_la8_unorm:
	case at_texel_format_rgba8_unorm:
	case at_texel_format_bgra8_unorm:
		*p = (uint8_t)to_unorm(v, 255);
		break;
	case at_texel_format_l16_float:
	case at_texel_format_la16_float:
	case at_texel_format_rgba16_float:
		wr16(p, ate_float_to_half(v));
		break;
	default:
		wr16(p, to_unorm(v, 65535));
	}
}

void ate_texel_unpack(at_texel_format_t f, const void *src, size_t n, float *rgba)
{
	const struct ate_texel_info *t = ate_texel_info(f);
	size_t cs = t->bytes_per_texel / t->channels;
	const uint8_t *p = src;
	for (size_t i = 0; i < n; i++, p += t->bytes_per_texel, rgba += 4) {
		if (t->channels == 4) {
			bool bgra = f == at_texel_format_bgra8_unorm;
			for (int c = 0; c < 4; c++)
				rgba[c] = get(f, p + c * cs);
			if (bgra) {
				float b = rgba[0];
				rgba[0] = rgba[2];
				rgba[2] = b;
			}
		} else {
			rgba[0] = rgba[1] = rgba[2] = get(f, p);
			rgba[3] = t->channels == 2 ? get(f, p + cs) : 1.0f;
		}
	}
}

void ate_texel_pack(at_texel_format_t f, const float *rgba, size_t n, void *dst)
{
	const struct ate_texel_info *t = ate_texel_info(f);
	size_t cs = t->bytes_per_texel / t->channels;
	uint8_t *p = dst;
	for (size_t i = 0; i < n; i++, p += t->bytes_per_texel, rgba += 4) {
		if (t->channels == 4) {
			bool bgra = f == at_texel_format_bgra8_unorm;
			for (int c = 0; c < 4; c++)
				put(f, p + c * cs, rgba[c < 3 && bgra ? 2 - c : c]);
		} else {
			put(f, p, luma(rgba));
			if (t->channels == 2)
				put(f, p + cs, rgba[3]);
		}
	}
}

/* GUESS (Mac probe P8): unpremultiplying a texel of alpha 0 gives colour 0; compositing uses
 * c * a + bg * (1 - a), with c already premultiplied for premultiplied input. */
void ate_alpha_convert(float *rgba, size_t n, at_alpha_t from, at_alpha_t to, const float bg_rgb[3],
    bool clamp_ldr)
{
	for (size_t i = 0; i < n; i++, rgba += 4) {
		float a = from == at_alpha_opaque ? 1.0f : rgba[3];
		for (int c = 0; c < 3; c++) {
			float v = rgba[c];
			if (from == at_alpha_premultiplied && clamp_ldr && v > a)
				v = a;
			if (from == at_alpha_opaque)
				;
			else if (to == at_alpha_opaque)
				v = (from == at_alpha_premultiplied ? v : v * a) + (1.0f - a) * bg_rgb[c];
			else if (from == at_alpha_not_premultiplied && to == at_alpha_premultiplied)
				v *= a;
			else if (from == at_alpha_premultiplied && to == at_alpha_not_premultiplied)
				v = a == 0.0f ? 0.0f : v / a;
			rgba[c] = v;
		}
		rgba[3] = to == at_alpha_opaque ? 1.0f : a;
	}
}

static void bg_rgb(const struct ate_config *cfg, float bg[3])
{
	bool luma_only = ate_texel_info(cfg->texel)->channels <= 2;
	for (int c = 0; c < 3; c++)
		bg[c] = cfg->background[luma_only ? 0 : c];
}

/* GUESS (Mac probe P6): zero rowBytes or sliceBytes means tightly packed. */
static bool layout(const struct ate_config *cfg, const at_texel_region_t *r, size_t *row, size_t *slice)
{
	if (!r || !r->texels || !r->validSize.x || !r->validSize.y || !r->validSize.z)
		return false;
	size_t bpt = ate_texel_info(cfg->texel)->bytes_per_texel;
	*row = r->rowBytes ? r->rowBytes : (size_t)r->validSize.x * bpt;
	*slice = r->sliceBytes ? r->sliceBytes : *row * r->validSize.y;
	return true;
}

bool ate_texels_load(const struct ate_config *cfg, const at_texel_region_t *r, bool flip,
    at_size_t padded, bool clamp_ldr, float *out)
{
	size_t row, slice;
	if (!layout(cfg, r, &row, &slice))
		return false;
	at_size_t v = r->validSize;
	if (padded.x < v.x || padded.y < v.y || padded.z < v.z)
		return false;
	size_t orow = (size_t)padded.x * 4;
	float bg[3];
	bg_rgb(cfg, bg);
	for (uint32_t z = 0; z < padded.z; z++) {
		float *oslice = out + (size_t)z * padded.y * orow;
		if (z >= v.z) {
			memcpy(oslice, out + (size_t)(v.z - 1) * padded.y * orow, padded.y * orow * sizeof *out);
			continue;
		}
		for (uint32_t y = 0; y < padded.y; y++) {
			float *o = oslice + y * orow;
			if (y >= v.y) {
				memcpy(o, oslice + (size_t)(v.y - 1) * orow, orow * sizeof *o);
				continue;
			}
			uint32_t sy = flip ? v.y - 1 - y : y;
			ate_texel_unpack(cfg->texel, (const uint8_t *)r->texels + z * slice + sy * row, v.x, o);
			/* half floats leave the LDR range, which the conversion must not see */
			for (size_t i = 0; clamp_ldr && i < (size_t)v.x * 4; i++)
				o[i] = !(o[i] > 0) ? 0 : o[i] > 1 ? 1 : o[i];
			ate_alpha_convert(o, v.x, cfg->texel_alpha, cfg->block_alpha, bg, clamp_ldr);
			for (uint32_t x = v.x; x < padded.x; x++)
				memcpy(o + (size_t)x * 4, o + (size_t)(v.x - 1) * 4, 4 * sizeof *o);
		}
	}
	return true;
}

bool ate_texels_store(const struct ate_config *cfg, const at_texel_region_t *r, bool flip,
    at_size_t padded, bool clamp_ldr, float *rgba)
{
	size_t row, slice;
	if (!layout(cfg, r, &row, &slice))
		return false;
	at_size_t v = r->validSize;
	if (padded.x < v.x || padded.y < v.y || padded.z < v.z)
		return false;
	size_t orow = (size_t)padded.x * 4;
	float bg[3];
	bg_rgb(cfg, bg);
	for (uint32_t z = 0; z < v.z; z++)
		for (uint32_t y = 0; y < v.y; y++) {
			float *o = rgba + ((size_t)z * padded.y + y) * orow;
			uint32_t dy = flip ? v.y - 1 - y : y;
			ate_alpha_convert(o, v.x, cfg->block_alpha, cfg->texel_alpha, bg, clamp_ldr);
			ate_texel_pack(cfg->texel, o, v.x, (uint8_t *)r->texels + z * slice + dy * row);
		}
	return true;
}
