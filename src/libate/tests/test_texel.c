/* SPDX-License-Identifier: GPL-3.0-only */
/* Host test of the texel conversions. The half-float reference is derived from the IEEE 754
 * binary16 field layout with double arithmetic, not from the code under test. */
#include <math.h>
#include <stdint.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/texel.h"

/* IEEE 754 binary16: sign, 5 exponent bits (bias 15), 10 fraction bits. */
static double ref_half(unsigned h)
{
	int e = (h >> 10) & 31;
	double m = h & 1023, s = (h & 0x8000) ? -1.0 : 1.0;
	if (e == 31)
		return m ? NAN : s * INFINITY;
	if (e == 0)
		return s * ldexp(m, -24);
	return s * ldexp(1024.0 + m, e - 25);
}

static void test_half(void)
{
	for (unsigned h = 0; h < 65536; h++) {
		double r = ref_half(h);
		float f = ate_half_to_float((uint16_t)h);
		if (isnan(r)) {
			CHECK(isnan(f) && !signbit(f) == !(h & 0x8000));
			uint16_t back = ate_float_to_half(f);
			CHECK((back & 0x7c00) == 0x7c00 && (back & 0x3ff) && (back & 0x8000) == (h & 0x8000));
			continue;
		}
		CHECK(f == (float)r && !signbit(f) == !signbit(r));
		CHECK_EQ(ate_float_to_half(f), h);
	}
	/* Ties and neighbours of every pair of adjacent positive halves; above the largest half the
	 * next "value" is 65536, the first one that does not fit. */
	for (unsigned h = 0; h <= 0x7bff; h++) {
		double lo = ref_half(h), hi = h == 0x7bff ? 65536.0 : ref_half(h + 1), mid = (lo + hi) / 2;
		unsigned even = (h & 1) ? h + 1 : h;
		float m = (float)mid;
		CHECK_EQ(ate_float_to_half(m), even);
		CHECK_EQ(ate_float_to_half(-m), even | 0x8000);
		CHECK_EQ(ate_float_to_half(nextafterf(m, 1e30f)), h + 1);
		CHECK_EQ(ate_float_to_half(nextafterf(m, 0.0f)), h);
	}
	/* a signalling NaN keeps a payload bit and stays a NaN (the quiet bit is set) */
	{
		uint32_t bits = 0x7f800001;
		float snan;
		memcpy(&snan, &bits, sizeof snan);
		uint16_t hn = ate_float_to_half(snan);
		CHECK((hn & 0x7c00) == 0x7c00 && (hn & 0x3ff));
	}
	CHECK_EQ(ate_float_to_half(INFINITY), 0x7c00);
	CHECK_EQ(ate_float_to_half(-INFINITY), 0xfc00);
	CHECK_EQ(ate_float_to_half(1e30f), 0x7c00);
	CHECK_EQ(ate_float_to_half(1e-30f), 0);
	CHECK_EQ(ate_float_to_half(-0.0f), 0x8000);
	CHECK_EQ(ate_float_to_half(65504.0f), 0x7bff);
	CHECK_EQ(ate_float_to_half(65520.0f), 0x7c00);
}

static struct ate_config cfg(at_texel_format_t t, at_alpha_t ta, at_alpha_t ba, const float *bg)
{
	struct ate_config c;
	CHECK(ate_config_init(&c, t, ta, at_block_format_astc_4x4_ldr, ba, bg));
	return c;
}

static int near(float a, float b)
{
	return fabsf(a - b) < 1e-6f;
}

static void test_roundtrip(void)
{
	uint8_t b8[256], r8[256];
	float f[1024];
	for (int i = 0; i < 256; i++)
		b8[i] = (uint8_t)i;
	ate_texel_unpack(at_texel_format_l8_unorm, b8, 256, f);
	for (int i = 0; i < 256; i++)
		CHECK(f[4 * i] == i / 255.0f && f[4 * i + 1] == f[4 * i] && f[4 * i + 2] == f[4 * i] && f[4 * i + 3] == 1.0f);
	ate_texel_pack(at_texel_format_l8_unorm, f, 256, r8);
	CHECK(!memcmp(b8, r8, 256));

	/* l16_unorm: every value */
	static uint16_t w[65536], wr[65536];
	static float big[65536 * 4];
	for (int i = 0; i < 65536; i++)
		w[i] = (uint16_t)i;
	ate_texel_unpack(at_texel_format_l16_unorm, w, 65536, big);
	ate_texel_pack(at_texel_format_l16_unorm, big, 65536, wr);
	CHECK(!memcmp(w, wr, sizeof w));
	CHECK(big[4 * 65535] == 1.0f && big[0] == 0.0f);

	/* l16_float and rgba16_float: every non-NaN half; luma-float of (h,h,h) is exact */
	for (int i = 0; i < 65536; i++)
		w[i] = ((i & 0x7c00) == 0x7c00 && (i & 0x3ff)) ? 0x3c00 : (uint16_t)i;
	ate_texel_unpack(at_texel_format_l16_float, w, 65536, big);
	ate_texel_pack(at_texel_format_l16_float, big, 65536, wr);
	CHECK(!memcmp(w, wr, sizeof w));
	static uint16_t q[65536 * 4], qr[65536 * 4];
	static float bigq[65536 * 4];
	for (int i = 0; i < 65536 * 4; i++)
		q[i] = w[(i * 7 + i / 4) & 0xffff];
	ate_texel_unpack(at_texel_format_rgba16_float, q, 65536, bigq);
	ate_texel_pack(at_texel_format_rgba16_float, bigq, 65536, qr);
	CHECK(!memcmp(q, qr, sizeof q));
	/* rgba16_unorm */
	for (int i = 0; i < 65536 * 4; i++)
		q[i] = (uint16_t)(i * 2654435761u >> 7);
	ate_texel_unpack(at_texel_format_rgba16_unorm, q, 65536, bigq);
	ate_texel_pack(at_texel_format_rgba16_unorm, bigq, 65536, qr);
	CHECK(!memcmp(q, qr, sizeof q));
	CHECK(bigq[1] == q[1] / 65535.0f);

	/* la8 / la16 / la16_float keep both channels; rgba8 every byte */
	uint8_t la[2 * 256], lar[2 * 256], px[4 * 256], pxr[4 * 256];
	for (int i = 0; i < 256; i++) {
		la[2 * i] = (uint8_t)i;
		la[2 * i + 1] = (uint8_t)(255 - i);
		for (int c = 0; c < 4; c++)
			px[4 * i + c] = (uint8_t)(i * (c + 1) + c);
	}
	ate_texel_unpack(at_texel_format_la8_unorm, la, 256, f);
	CHECK(f[3] == 1.0f && f[7] == 254 / 255.0f && f[4] == 1 / 255.0f);
	ate_texel_pack(at_texel_format_la8_unorm, f, 256, lar);
	CHECK(!memcmp(la, lar, sizeof la));
	for (at_texel_format_t t = at_texel_format_l8_unorm; t < at_texel_format_count; t++) {
		static const char *names[] = {"", "l8", "l16", "la8", "la16", "rgba8", "bgra8", "rgba16", "l16f", "la16f", "rgba16f"};
		const struct ate_texel_info *ti = ate_texel_info(t);
		uint8_t buf[8] = {0x12, 0x34, 0x56, 0x78, 0x1a, 0x2b, 0x3c, 0x3d}, out[8] = {0};
		if (ti->is_float)
			memcpy(buf, (uint16_t[]){0x3555, 0x3800, 0xb400, 0x3c00}, 8);
		float one[4];
		ate_texel_unpack(t, buf, 1, one);
		ate_texel_pack(t, one, 1, out);
		int same = !memcmp(buf, out, ti->bytes_per_texel);
		if (!same)
			printf("%s mismatch\n", names[t]);
		CHECK(same);
	}
	ate_texel_unpack(at_texel_format_rgba8_unorm, px, 256, f);
	ate_texel_pack(at_texel_format_rgba8_unorm, f, 256, pxr);
	CHECK(!memcmp(px, pxr, sizeof px));
}

static void test_channel_order(void)
{
	const uint8_t bgra[4] = {10, 20, 30, 40};
	float f[4];
	uint8_t out[4];
	ate_texel_unpack(at_texel_format_bgra8_unorm, bgra, 1, f);
	CHECK(f[0] == 30 / 255.0f && f[1] == 20 / 255.0f && f[2] == 10 / 255.0f && f[3] == 40 / 255.0f);
	ate_texel_pack(at_texel_format_bgra8_unorm, f, 1, out);
	CHECK(!memcmp(out, bgra, 4));
	const uint8_t rgba[4] = {10, 20, 30, 40};
	ate_texel_unpack(at_texel_format_rgba8_unorm, rgba, 1, f);
	CHECK(f[0] == 10 / 255.0f && f[2] == 30 / 255.0f);
	ate_texel_pack(at_texel_format_bgra8_unorm, f, 1, out);
	CHECK(out[0] == 30 && out[2] == 10);
}

static void test_pack_edges(void)
{
	float in[8] = {-1.0f, 2.0f, NAN, 0.5f, 0.0f, 1.0f, 0.0f, 1.0f};
	uint8_t o[8];
	ate_texel_pack(at_texel_format_rgba8_unorm, in, 2, o);
	CHECK_EQ(o[0], 0);
	CHECK_EQ(o[1], 255);
	CHECK_EQ(o[2], 0);
	CHECK_EQ(o[3], 128); /* 127.5 rounds up */
	/* luma weights (GUESS P8): primaries map to their weight */
	float pr[12] = {1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1};
	uint8_t l[3];
	ate_texel_pack(at_texel_format_l8_unorm, pr, 3, l);
	CHECK_EQ(l[0], 54);
	CHECK_EQ(l[1], 182);
	CHECK_EQ(l[2], 18);
	/* grey stays grey through the float weights for every unorm8, unorm16 and half value */
	for (unsigned i = 0; i < 65536; i++) {
		float v = i / 65535.0f, g4[4] = {v, v, v, 1.0f};
		uint16_t g;
		ate_texel_pack(at_texel_format_l16_unorm, g4, 1, &g);
		CHECK_EQ(g, i);
		float hv = ate_half_to_float((uint16_t)i);
		if (hv == hv) {
			float h4[4] = {hv, hv, hv, 1.0f};
			uint16_t hg;
			ate_texel_pack(at_texel_format_l16_float, h4, 1, &hg);
			CHECK(hg == i || (i & 0x7c00) == 0x7c00);
		}
	}
	/* half floats are not clamped */
	float big[4] = {70000.0f, -2.0f, 0.25f, 1.0f};
	uint16_t h[4];
	ate_texel_pack(at_texel_format_rgba16_float, big, 1, h);
	CHECK_EQ(h[0], 0x7c00);
	CHECK_EQ(h[1], 0xc000);
}

static void check_alpha(at_alpha_t from, at_alpha_t to, float cin, float ain, float ec, float ea, bool clamp)
{
	const float bg[3] = {0.2f, 0.2f, 0.2f};
	float p[4] = {cin, cin, cin, ain};
	ate_alpha_convert(p, 1, from, to, bg, clamp);
	int ok = near(p[0], ec) && near(p[1], ec) && near(p[2], ec) && near(p[3], ea);
	if (!ok)
		printf("alpha %d->%d: got %g %g, want %g %g\n", (int)from, (int)to, p[0], p[3], ec, ea);
	CHECK(ok);
}

/* Exact reference of the chosen unorm rule: floor(v * max + 1/2) in extended precision (v * max is
 * exact there). For both unorm8 and unorm16: every float within 4 ulps of every
 * rounding boundary plus a stride over the range. */
static uint32_t ref_unorm(float v, uint32_t max)
{
	return (uint32_t)floorl((long double)v * max + 0.5L);
}

static void check_unorm8(float v)
{
	float c4[4] = {v, v, v, 1.0f};
	uint8_t o[4];
	ate_texel_pack(at_texel_format_rgba8_unorm, c4, 1, o);
	if (o[0] != ref_unorm(v, 255)) {
		CHECK(0);
		printf("unorm8 %a -> %d\n", v, o[0]);
	}
}

static void test_unorm_exhaustive(void)
{
	/* unorm8: every rounding boundary +-4 ulps, a stride over [0, 1], and the ends */
	for (uint32_t k = 1; k <= 255; k++) {
		float v = ((float)k - 0.5f) / 255.0f;
		for (int i = 0; i < 4; i++)
			v = nextafterf(v, 0.0f);
		for (int i = 0; i < 9; i++, v = nextafterf(v, 2.0f))
			check_unorm8(v);
	}
	for (uint32_t b = 0; b <= 0x3f800000u; b += 997) {
		float v;
		memcpy(&v, &b, sizeof v);
		check_unorm8(v);
	}
	check_unorm8(0.0f);
	check_unorm8(1.0f);
	float one4[4] = {2.0f, -0.0f, 1e-30f, NAN};
	uint8_t o[4];
	ate_texel_pack(at_texel_format_rgba8_unorm, one4, 1, o);
	CHECK(o[0] == 255 && o[1] == 0 && o[2] == 0 && o[3] == 0);

	for (uint32_t k = 1; k <= 65535; k++) {
		float centre = ((float)k - 0.5f) / 65535.0f, v = centre;
		for (int i = 0; i < 4; i++)
			v = nextafterf(v, 0.0f);
		for (int i = 0; i < 9; i++, v = nextafterf(v, 2.0f)) {
			uint16_t g[4];
			float c4[4] = {v, v, v, 1.0f};
			ate_texel_pack(at_texel_format_rgba16_unorm, c4, 1, g);
			CHECK_EQ(g[0], ref_unorm(v, 65535));
		}
	}
	for (uint32_t b = 0; b <= 0x3f800000u; b += 997) {
		float v;
		uint16_t g[4];
		memcpy(&v, &b, sizeof v);
		float c4[4] = {v, v, v, 1.0f};
		ate_texel_pack(at_texel_format_rgba16_unorm, c4, 1, g);
		CHECK_EQ(g[0], ref_unorm(v, 65535));
	}
}

static void test_alpha(void)
{
	enum { NP = at_alpha_not_premultiplied, O = at_alpha_opaque, P = at_alpha_premultiplied };
	/* colour 0.4, alpha 0.5, background 0.2 */
	check_alpha(NP, NP, 0.4f, 0.5f, 0.4f, 0.5f, true);
	check_alpha(NP, P, 0.4f, 0.5f, 0.2f, 0.5f, true);
	check_alpha(NP, O, 0.4f, 0.5f, 0.3f, 1.0f, true);
	check_alpha(P, NP, 0.4f, 0.5f, 0.8f, 0.5f, true);
	check_alpha(P, P, 0.4f, 0.5f, 0.4f, 0.5f, true);
	check_alpha(P, O, 0.4f, 0.5f, 0.5f, 1.0f, true);
	check_alpha(O, NP, 0.4f, 0.25f, 0.4f, 1.0f, true);
	check_alpha(O, P, 0.4f, 0.25f, 0.4f, 1.0f, true);
	check_alpha(O, O, 0.4f, 0.25f, 0.4f, 1.0f, true);
	/* premultiplied colour above alpha: clamped for LDR only */
	check_alpha(P, P, 0.7f, 0.5f, 0.5f, 0.5f, true);
	check_alpha(P, P, 0.7f, 0.5f, 0.7f, 0.5f, false);
	/* premultiplied colour above alpha is clamped for every target when LDR */
	check_alpha(P, NP, 0.7f, 0.5f, 1.0f, 0.5f, true);
	check_alpha(P, NP, 0.7f, 0.5f, 1.4f, 0.5f, false);
	{
		const float black[3] = {0, 0, 0};
		float p[4] = {0.8f, 0.8f, 0.8f, 0.2f};
		ate_alpha_convert(p, 1, P, O, black, true);
		CHECK(near(p[0], 0.2f) && near(p[3], 1.0f));
	}
	/* alpha 0: unpremultiply gives 0 (GUESS P8), composite gives the background */
	check_alpha(P, NP, 0.3f, 0.0f, 0.0f, 0.0f, true);
	check_alpha(P, NP, 0.3f, 0.0f, 0.0f, 0.0f, false); /* HDR path */
	check_alpha(NP, O, 0.9f, 0.0f, 0.2f, 1.0f, true);
	check_alpha(P, O, 0.0f, 0.0f, 0.2f, 1.0f, true);
}

static void test_region(void)
{
	/* 3x2 rgba8, row stride 16 bytes with 0xee padding, loaded into 4x3 */
	uint8_t src[32];
	memset(src, 0xee, sizeof src);
	for (int y = 0; y < 2; y++)
		for (int x = 0; x < 3; x++) {
			uint8_t *p = src + y * 16 + x * 4;
			p[0] = (uint8_t)(10 * y + x);
			p[1] = 0;
			p[2] = 0;
			p[3] = 255;
		}
	struct ate_config c = cfg(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_alpha_not_premultiplied, NULL);
	at_texel_region_t r = {src, {3, 2, 1}, 16, 0};
	float out[4 * 3 * 4];
	CHECK(ate_texels_load(&c, &r, false, (at_size_t){4, 3, 1}, true, out));
	for (int y = 0; y < 3; y++)
		for (int x = 0; x < 4; x++) {
			int sx = x > 2 ? 2 : x, sy = y > 1 ? 1 : y; /* edge replication */
			CHECK(out[(y * 4 + x) * 4] == (10 * sy + sx) / 255.0f && out[(y * 4 + x) * 4 + 3] == 1.0f);
		}
	/* flipped: output row 0 is source row 1; padding repeats the last output row */
	CHECK(ate_texels_load(&c, &r, true, (at_size_t){4, 3, 1}, true, out));
	CHECK(out[0] == 10 / 255.0f && out[(1 * 4) * 4] == 0.0f && out[(2 * 4 + 3) * 4] == 2 / 255.0f);
	/* padded smaller than the region, and an empty region, fail */
	CHECK(!ate_texels_load(&c, &r, false, (at_size_t){2, 2, 1}, true, out));
	at_texel_region_t empty = {src, {0, 2, 1}, 16, 0};
	CHECK(!ate_texels_load(&c, &empty, false, (at_size_t){4, 3, 1}, true, out));
	CHECK(!ate_texels_load(&c, &(at_texel_region_t){NULL, {3, 2, 1}, 0, 0}, false, (at_size_t){4, 3, 1}, true, out));

	/* store: only the valid part is written, padding bytes stay, flip mirrors rows */
	uint8_t dst[32];
	memset(dst, 0xee, sizeof dst);
	at_texel_region_t d = {dst, {3, 2, 1}, 16, 0};
	CHECK(ate_texels_load(&c, &r, false, (at_size_t){4, 3, 1}, true, out));
	CHECK(ate_texels_store(&c, &d, true, (at_size_t){4, 3, 1}, true, out));
	for (int x = 0; x < 3; x++) {
		CHECK_EQ(dst[x * 4], x + 10);
		CHECK_EQ(dst[16 + x * 4], x);
	}
	CHECK_EQ(dst[12], 0xee);
	CHECK_EQ(dst[28], 0xee);

	/* two slices, default (tight) strides */
	uint8_t s3[2 * 2 * 2 * 2] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};
	struct ate_config l = cfg(at_texel_format_la8_unorm, at_alpha_not_premultiplied, at_alpha_not_premultiplied, NULL);
	float o3[3 * 2 * 3 * 4];
	at_texel_region_t r3 = {s3, {2, 2, 2}, 0, 0};
	CHECK(ate_texels_load(&l, &r3, false, (at_size_t){3, 2, 3}, true, o3));
	CHECK(o3[0] == 1 / 255.0f && o3[3] == 2 / 255.0f);
	CHECK(o3[(1 * 3 + 0) * 4] == 5 / 255.0f);
	CHECK(o3[(1 * 6 + 0) * 4] == 9 / 255.0f);
	CHECK(o3[(2 * 6 + 2) * 4] == 11 / 255.0f); /* slice 2 replicates slice 1, column 2 the last */
}

static void test_store_alpha(void)
{
	const float bg = 0.5f;
	float in[4];
	uint8_t o[8];
	/* premultiplied blocks -> not premultiplied texels: 0.4 / 0.5 = 0.8 */
	struct ate_config c = cfg(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_alpha_premultiplied, NULL);
	memcpy(in, (float[]){0.4f, 0.4f, 0.4f, 0.5f}, sizeof in);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){o, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, in));
	CHECK(o[0] == 204 && o[1] == 204 && o[2] == 204 && o[3] == 128);
	/* and the other way: 0.5 * 0.5 = 0.25 */
	c = cfg(at_texel_format_rgba8_unorm, at_alpha_premultiplied, at_alpha_not_premultiplied, NULL);
	memcpy(in, (float[]){0.5f, 0.5f, 0.5f, 0.5f}, sizeof in);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){o, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, in));
	CHECK(o[0] == 64 && o[3] == 128);
	/* blocks -> opaque texels composite on the background: 0.5 + 0.5 * 0.5 */
	c = cfg(at_texel_format_rgba8_unorm, at_alpha_opaque, at_alpha_not_premultiplied, (float[]){bg, bg, bg});
	memcpy(in, (float[]){1.0f, 1.0f, 1.0f, 0.5f}, sizeof in);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){o, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, in));
	CHECK(o[0] == 191 && o[1] == 191 && o[2] == 191 && o[3] == 255);
	c = cfg(at_texel_format_rgba8_unorm, at_alpha_opaque, at_alpha_premultiplied, (float[]){bg, bg, bg});
	memcpy(in, (float[]){0.5f, 0.5f, 0.5f, 0.5f}, sizeof in);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){o, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, in));
	CHECK(o[0] == 191 && o[3] == 255);
	/* luma + alpha texel: 0.2 / 0.5 -> 0.4 -> 102, alpha 128 */
	c = cfg(at_texel_format_la8_unorm, at_alpha_not_premultiplied, at_alpha_premultiplied, NULL);
	memcpy(in, (float[]){0.2f, 0.2f, 0.2f, 0.5f}, sizeof in);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){o, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, in));
	CHECK(o[0] == 102 && o[1] == 128);
	/* luma opaque texel from a not premultiplied block over the luma background */
	c = cfg(at_texel_format_l8_unorm, at_alpha_opaque, at_alpha_not_premultiplied, &bg);
	memcpy(in, (float[]){1.0f, 1.0f, 1.0f, 0.5f}, sizeof in);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){o, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, in));
	CHECK_EQ(o[0], 191);
	/* two slices, 2x1 each, flipped, tight strides: only the valid part of a 3-wide block is used */
	c = cfg(at_texel_format_l8_unorm, at_alpha_opaque, at_alpha_opaque, NULL);
	float two[3 * 1 * 2 * 4];
	for (int i = 0; i < 6; i++)
		two[4 * i] = two[4 * i + 1] = two[4 * i + 2] = (float)(i + 1) / 255.0f, two[4 * i + 3] = 1.0f;
	uint8_t d[2 * 2];
	memset(d, 0xee, sizeof d);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){d, {2, 1, 2}, 0, 0}, true, (at_size_t){3, 1, 2}, true, two));
	CHECK(d[0] == 1 && d[1] == 2 && d[2] == 4 && d[3] == 5);
	CHECK(ate_texels_store(&c, &(at_texel_region_t){d, {2, 1, 2}, 0, 0}, false, (at_size_t){3, 1, 2}, true, two));
	CHECK(d[0] == 1 && d[3] == 5);
}

static void test_background(void)
{
	/* la8 non-premultiplied -> opaque blocks: composite on the single luma background */
	const float bg = 0.5f;
	struct ate_config c = cfg(at_texel_format_la8_unorm, at_alpha_not_premultiplied, at_alpha_opaque, &bg);
	uint8_t px[2] = {255, 0};
	float out[4];
	CHECK(ate_texels_load(&c, &(at_texel_region_t){px, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, out));
	CHECK(near(out[0], 0.5f) && near(out[1], 0.5f) && out[3] == 1.0f);
	/* rgba8 with a three-float background */
	const float bg3[3] = {1.0f, 0.0f, 0.0f};
	c = cfg(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_alpha_opaque, bg3);
	uint8_t q[4] = {0, 0, 255, 0};
	CHECK(ate_texels_load(&c, &(at_texel_region_t){q, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, out));
	CHECK(near(out[0], 1.0f) && near(out[1], 0.0f) && near(out[2], 0.0f));
	/* opaque texel formats ignore the alpha channel's absence */
	c = cfg(at_texel_format_l8_unorm, at_alpha_opaque, at_alpha_premultiplied, NULL);
	uint8_t g = 128;
	CHECK(ate_texels_load(&c, &(at_texel_region_t){&g, {1, 1, 1}, 0, 0}, false, (at_size_t){1, 1, 1}, true, out));
	CHECK(out[3] == 1.0f && near(out[0], 128 / 255.0f));
}

int main(void)
{
	test_half();
	test_roundtrip();
	test_channel_order();
	test_pack_edges();
	test_alpha();
	test_region();
	test_background();
	test_store_alpha();
	test_unorm_exhaustive();
	CHECK_DONE();
}
