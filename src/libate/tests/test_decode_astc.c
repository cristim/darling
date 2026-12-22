/* SPDX-License-Identifier: GPL-3.0-only */
/* at_encoder_decompress_texels for ASTC: the vectors of libtexturecodec decoded through the API
 * into every texel format and compared with a reference computed here from the block decoders
 * (dtc_astc_decode_block*) and an own double precision packer, then the error paths, the flags,
 * edges, strides and illegal blocks. Buffers are allocated with exactly the size the call may
 * touch, so AddressSanitizer sees any overrun. usage: test_decode_astc DIR-OF-libtexturecodec/tests */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <texturecodec/texturecodec.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/encoder.h"

static const char *dir;

static uint8_t *slurp(const char *path, size_t *len)
{
	FILE *f = fopen(path, "rb");
	uint8_t *buf = NULL;
	long n;
	if (!f)
		return NULL;
	fseek(f, 0, SEEK_END);
	n = ftell(f);
	fseek(f, 0, SEEK_SET);
	buf = malloc((size_t)n + 1);
	if (buf && fread(buf, 1, (size_t)n, f) != (size_t)n) {
		free(buf);
		buf = NULL;
	}
	fclose(f);
	*len = (size_t)n;
	return buf;
}

static void put(uint8_t *b, uint32_t pos, uint32_t n, uint32_t v)
{
	for (uint32_t i = 0; i < n; i++) {
		b[(pos + i) >> 3] &= (uint8_t)~(1u << ((pos + i) & 7));
		b[(pos + i) >> 3] |= (uint8_t)(((v >> i) & 1) << ((pos + i) & 7));
	}
}

/* A void-extent block (spec 23.22): constant colour c, D = 1 for half floats. */
static void void_block(uint8_t *blk, bool hdr, const uint16_t c[4])
{
	memset(blk, 0, 16);
	put(blk, 0, 9, 0x1FC);
	put(blk, 9, 1, hdr);
	put(blk, 10, 2, 3);
	for (int k = 0; k < 4; k++) {
		put(blk, 12 + 13 * k, 13, 0x1FFF);
		put(blk, 64 + 16 * k, 16, c[k]);
	}
}

static at_block_format_t block_of(unsigned bw, unsigned bh, bool hdr)
{
	for (at_block_format_t f = 1; f < 64; f++) {
		const struct ate_block_info *b = ate_block_info(f);
		if (b && b->is_astc && b->width == bw && b->height == bh && b->is_hdr == hdr)
			return f;
	}
	return 0;
}

static void make(struct at_encoder *e, at_texel_format_t t, at_alpha_t ta, at_block_format_t b,
    at_alpha_t ba, const float *bg)
{
	memset(e, 0, sizeof *e);
	CHECK(ate_config_init(&e->cfg, t, ta, b, ba, bg));
}

static at_error_t run(struct at_encoder *e, const void *blocks, size_t brow, size_t bslice, void *tex,
    at_size_t v, size_t trow, size_t tslice, at_flags_t flags)
{
	at_block_buffer_t src = {(void *)blocks, brow, bslice};
	at_texel_region_t dst = {tex, v, trow, tslice};
	return at_encoder_decompress_texels(e, &src, &dst, flags);
}

/* ---- the reference: block decoders and an own packer ---- */

static double half_val(unsigned h)
{
	unsigned e = (h >> 10) & 31, m = h & 1023;
	return e ? ldexp(1024.0 + m, (int)e - 25) : ldexp((double)m, -24);
}

/* nearest half of v >= 0, ties to even; 0x7C00 is infinity */
static unsigned half_ref(double v)
{
	unsigned lo = 0, hi = 0x7C00;
	while (hi - lo > 1) {
		unsigned mid = (lo + hi) / 2;
		if (half_val(mid) <= v)
			lo = mid;
		else
			hi = mid;
	}
	double a = v - half_val(lo), b = half_val(lo + 1) - v;
	return a < b || (a == b && !(lo & 1)) ? lo : lo + 1;
}

static unsigned unorm_ref(double v, unsigned max)
{
	return v <= 0 ? 0 : v >= 1 ? max : (unsigned)floor(v * max + 0.5);
}

/* Packs one RGBA double as the texel format wants it; returns the channel values (the stored
 * integers, half floats as bit patterns) in storage order and their count. */
static int pack_ref(at_texel_format_t f, const double *c, unsigned *out)
{
	const struct ate_texel_info *t = ate_texel_info(f);
	bool half = f == at_texel_format_l16_float || f == at_texel_format_la16_float ||
	    f == at_texel_format_rgba16_float;
	unsigned max = t->bytes_per_texel / t->channels == 1 ? 255 : 65535;
	double v[4] = {c[0], c[1], c[2], c[3]};
	if (t->channels <= 2) {
		v[0] = 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
		v[1] = c[3];
	} else if (f == at_texel_format_bgra8_unorm) {
		v[0] = c[2];
		v[2] = c[0];
	}
	for (int i = 0; i < t->channels; i++)
		out[i] = half ? half_ref(v[i]) : unorm_ref(v[i], max);
	return t->channels;
}

static unsigned get_channel(const uint8_t *p, size_t width)
{
	uint16_t v;
	if (width == 1)
		return *p;
	memcpy(&v, p, 2);
	return v;
}

struct vec {
	char name[96];
	unsigned bw, bh, w, h;
	int srgb;
	uint8_t *astc;	/* blocks, header cut */
	size_t nblocks;
	double *ref[3];	/* RGBA doubles of the 8-bit, the 16-bit and the sRGB decode */
	uint8_t *rgba8;	/* the astcenc reference, or NULL */
};

static void ref_images(struct vec *v)
{
	unsigned nbx = (v->w + v->bw - 1) / v->bw;
	for (int m = 0; m < 3; m++) {
		v->ref[m] = malloc((size_t)v->w * v->h * 4 * sizeof(double));
		for (unsigned y = 0; y < v->h; y++)
			for (unsigned x = 0; x < v->w; x++) {
				const uint8_t *blk = v->astc + 16 * ((y / v->bh) * nbx + x / v->bw);
				uint8_t o8[144 * 4];
				uint16_t o16[144 * 4];
				int err;
				unsigned i = ((y % v->bh) * v->bw + x % v->bw) * 4;
				double *r = v->ref[m] + ((size_t)y * v->w + x) * 4;
				if (m == 1) {
					dtc_astc_decode_block16(blk, v->bw, v->bh, DTC_COMPAT, o16, &err);
					for (int c = 0; c < 4; c++)
						r[c] = o16[i + c] / 65535.0;
				} else {
					dtc_astc_decode_block(blk, v->bw, v->bh, DTC_COMPAT | (m ? DTC_SRGB : 0), o8,
					    &err);
					for (int c = 0; c < 4; c++) {
						double s = o8[i + c] / 255.0;
						r[c] = m == 2 && c < 3 ?
						    (double)(s <= 0.04045L ? s / 12.92L : powl((s + 0.055L) / 1.055L, 2.4L)) : s;
					}
				}
			}
	}
}

/* Counts the channels of a w x h region (row stride row) that differ from the reference by more
 * than tol (in stored units), rows flipped when flip. */
static unsigned diff_region(at_texel_format_t f, const uint8_t *got, size_t row, const double *ref,
    unsigned w, unsigned h, bool flip, unsigned tol)
{
	const struct ate_texel_info *t = ate_texel_info(f);
	size_t cw = t->bytes_per_texel / t->channels;
	unsigned bad = 0, want[4];
	for (unsigned y = 0; y < h; y++)
		for (unsigned x = 0; x < w; x++) {
			const uint8_t *p = got + (flip ? h - 1 - y : y) * row + (size_t)x * t->bytes_per_texel;
			int n = pack_ref(f, ref + ((size_t)y * w + x) * 4, want);
			for (int c = 0; c < n; c++) {
				unsigned g = get_channel(p + c * cw, cw);
				bad += (g > want[c] ? g - want[c] : want[c] - g) > tol;
			}
		}
	return bad;
}

static unsigned wide(at_texel_format_t f)
{
	const struct ate_texel_info *t = ate_texel_info(f);
	return t->bytes_per_texel / t->channels > 1;
}

static void test_ldr_vector(struct vec *v)
{
	at_block_format_t bf = block_of(v->bw, v->bh, false);
	size_t blen = v->nblocks * 16;
	unsigned nbx = (v->w + v->bw - 1) / v->bw;
	uint8_t *blocks = malloc(blen);
	memcpy(blocks, v->astc, blen);	/* exact size for ASan */
	for (at_texel_format_t f = 1; f < at_texel_format_count; f++) {
		const struct ate_texel_info *t = ate_texel_info(f);
		at_alpha_t a = t->has_alpha ? at_alpha_not_premultiplied : at_alpha_opaque;
		struct at_encoder e;
		make(&e, f, a, bf, a, NULL);
		for (int flip = 0; flip < 2; flip++)
			for (int srgb = 0; srgb < 2; srgb++) {
				at_flags_t flags = (flip ? at_flags_flip_texel_region_vertically : 0) |
				    (srgb ? at_flags_srgb_linear_texels : 0);
				size_t row = (size_t)v->w * t->bytes_per_texel;
				uint8_t *tex = malloc(row * v->h);
				at_size_t sz = {v->w, v->h, 1};
				CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, flags), 0);
				const double *ref = v->ref[srgb ? 2 : wide(f)];
				/* only luma is inexact (GUESS G10): the EOTF and C / 65535 are exact (G13) */
				unsigned bad = diff_region(f, tex, row, ref, v->w, v->h, flip, t->channels <= 2 ? 1 : 0);
				if (bad)
					printf("  %s texel %lu flags %lu: %u channels differ\n", v->name, (unsigned long)f,
					    (unsigned long)flags, bad);
				CHECK_EQ(bad, 0);
				/* explicit strides equal to the tight ones decode alike */
				uint8_t *tex2 = malloc(row * v->h);
				CHECK_EQ(run(&e, blocks, (size_t)nbx * 16, 0, tex2, sz, row, row * v->h, flags), 0);
				CHECK(memcmp(tex, tex2, row * v->h) == 0);
				free(tex2);
				free(tex);
			}
	}
	/* rgba8 without flags is what astcenc wrote, bit for bit (not for the sRGB mode vectors) */
	if (v->rgba8 && !v->srgb) {
		struct at_encoder e;
		make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, bf, at_alpha_not_premultiplied,
		    NULL);
		uint8_t *tex = malloc((size_t)v->w * v->h * 4);
		at_size_t sz = {v->w, v->h, 1};
		CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), 0);
		CHECK(memcmp(tex, v->rgba8, (size_t)v->w * v->h * 4) == 0);
		free(tex);
	}
	free(blocks);
}

static unsigned vectors_ldr;

static void test_ldr_vectors(void)
{
	char path[600], line[600];
	snprintf(path, sizeof path, "%s/vectors/vectors.tsv", dir);
	FILE *f = fopen(path, "r");
	CHECK(f != NULL);
	if (!f)
		return;
	if (!fgets(line, sizeof line, f))
		line[0] = 0;
	while (fgets(line, sizeof line, f)) {
		struct vec v;
		char fp[16];
		size_t len, rlen;
		memset(&v, 0, sizeof v);
		if (sscanf(line, "%95s %15s %u %u %d", v.name, fp, &v.w, &v.h, &v.srgb) != 5 ||
		    sscanf(fp, "%ux%u", &v.bw, &v.bh) != 2)
			continue;
		snprintf(path, sizeof path, "%s/vectors/%s.astc", dir, v.name);
		uint8_t *raw = slurp(path, &len);
		CHECK(raw && len >= 16);
		if (!raw || len < 16)
			continue;
		v.astc = raw + 16;
		v.nblocks = (len - 16) / 16;
		CHECK_EQ(v.nblocks, (size_t)((v.w + v.bw - 1) / v.bw) * ((v.h + v.bh - 1) / v.bh));
		snprintf(path, sizeof path, "%s/vectors/%s.rgba", dir, v.name);
		v.rgba8 = slurp(path, &rlen);
		if (v.rgba8 && rlen != (size_t)v.w * v.h * 4)
			v.rgba8 = NULL;
		ref_images(&v);
		test_ldr_vector(&v);
		vectors_ldr++;
		for (int m = 0; m < 3; m++)
			free(v.ref[m]);
		free(raw);
		free(v.rgba8);
	}
	fclose(f);
	CHECK(vectors_ldr >= 70);
}

static void test_hdr_vectors(void)
{
	char path[600], line[600], name[128], prof[16], preset[32];
	unsigned bw, bh, w, h, count = 0;
	snprintf(path, sizeof path, "%s/vectors-hdr/vectors.tsv", dir);
	FILE *f = fopen(path, "r");
	CHECK(f != NULL);
	if (!f)
		return;
	if (!fgets(line, sizeof line, f))
		line[0] = 0;
	while (fgets(line, sizeof line, f)) {
		if (sscanf(line, "%127s %ux%u %u %u %15s %31s", name, &bw, &bh, &w, &h, prof, preset) != 7)
			continue;
		size_t alen, ilen;
		snprintf(path, sizeof path, "%s/vectors-hdr/%s.astc", dir, name);
		uint8_t *astc = slurp(path, &alen);
		snprintf(path, sizeof path, "%s/vectors-hdr/%s.f16", dir, name);
		uint16_t *img = (uint16_t *)slurp(path, &ilen);
		CHECK(astc && img && ilen == (size_t)w * h * 8);
		if (!astc || !img || ilen != (size_t)w * h * 8)
			continue;
		size_t blen = alen - 16;
		uint8_t *blocks = malloc(blen);
		memcpy(blocks, astc + 16, blen);
		at_size_t sz = {w, h, 1};
		struct at_encoder e;
		make(&e, at_texel_format_rgba16_float, at_alpha_not_premultiplied, block_of(bw, bh, true),
		    at_alpha_not_premultiplied, NULL);
		uint16_t *out = malloc(ilen);
		CHECK_EQ(run(&e, blocks, 0, 0, out, sz, 0, 0, 0), 0);
		CHECK(memcmp(out, img, ilen) == 0);
		/* flipped, into 1 and 2 channel formats (luma is a GUESS, so within a half ulp) */
		CHECK_EQ(run(&e, blocks, 0, 0, out, sz, 0, 0, at_flags_flip_texel_region_vertically), 0);
		unsigned bad = 0;
		for (unsigned y = 0; y < h; y++)
			bad += memcmp(out + (size_t)y * w * 4, img + (size_t)(h - 1 - y) * w * 4, (size_t)w * 8) != 0;
		CHECK_EQ(bad, 0);
		double *ref = malloc((size_t)w * h * 4 * sizeof *ref);
		for (size_t i = 0; i < (size_t)w * h * 4; i++)
			ref[i] = half_val(img[i]);
		for (at_texel_format_t tf = at_texel_format_l16_float; tf <= at_texel_format_rgba16_float; tf++) {
			const struct ate_texel_info *t = ate_texel_info(tf);
			at_alpha_t a = t->has_alpha ? at_alpha_not_premultiplied : at_alpha_opaque;
			make(&e, tf, a, block_of(bw, bh, true), a, NULL);
			uint8_t *tex = malloc((size_t)w * h * t->bytes_per_texel);
			CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), 0);
			CHECK_EQ(diff_region(tf, tex, (size_t)w * t->bytes_per_texel, ref, w, h, false,
			    t->channels == 4 ? 0 : 1), 0);
			free(tex);
		}
		/* the same data in an LDR block format: HDR blocks are reported, not decoded silently */
		make(&e, at_texel_format_rgba16_float, at_alpha_not_premultiplied, block_of(bw, bh, false),
		    at_alpha_not_premultiplied, NULL);
		CHECK_EQ(run(&e, blocks, 0, 0, out, sz, 0, 0, 0), at_error_hdr_block_format_required);
		/* and a float texel format is required, and no srgb flag */
		make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, block_of(bw, bh, true),
		    at_alpha_not_premultiplied, NULL);
		CHECK_EQ(run(&e, blocks, 0, 0, out, sz, 0, 0, 0), at_error_operation_unsupported);
		make(&e, at_texel_format_rgba16_float, at_alpha_not_premultiplied, block_of(bw, bh, true),
		    at_alpha_not_premultiplied, NULL);
		CHECK_EQ(run(&e, blocks, 0, 0, out, sz, 0, 0, at_flags_srgb_linear_texels), at_error_invalid_flag);
		free(ref);
		free(out);
		free(blocks);
		free(astc);
		free(img);
		count++;
	}
	fclose(f);
	CHECK(count >= 20);
}

/* ---- edges, strides, slices, flags and errors ---- */

/* 4 x 4 blocks of known colours: block (bx, by) is the constant colour (by * 3 + bx) * 7 + 1 in
 * every channel but alpha (255), so the output tells which block a texel came from. */
static uint8_t *colour_blocks(unsigned nbx, unsigned nby, bool hdr)
{
	uint8_t *b = malloc((size_t)nbx * nby * 16);
	for (unsigned i = 0; i < nbx * nby; i++) {
		uint16_t v = (uint16_t)(((i * 7 + 1) & 0xFF) * 257), c[4] = {v, v, v, 0xFFFF};
		if (hdr) {
			c[0] = c[1] = c[2] = (uint16_t)(0x3000 + i);
			c[3] = 0x3C00;
		}
		void_block(b + 16 * i, hdr, c);
	}
	return b;
}

static void test_edges(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t *blocks = colour_blocks(3, 3, false);
	/* every size from 1 x 1 to 12 x 12: whole blocks are read, only validSize is written */
	for (unsigned h = 1; h <= 12; h++)
		for (unsigned w = 1; w <= 12; w++)
			for (int flip = 0; flip < 2; flip++) {
				unsigned nbx = (w + 3) / 4, nby = (h + 3) / 4;
				size_t blen = (size_t)nbx * nby * 16, row = (size_t)w * 4;
				uint8_t *b = malloc(blen), *tex = malloc(row * h);
				for (unsigned by = 0; by < nby; by++)	/* the 3 x 3 blocks, cropped */
					memcpy(b + (size_t)by * nbx * 16, blocks + (size_t)by * 3 * 16, (size_t)nbx * 16);
				at_size_t sz = {w, h, 1};
				CHECK_EQ(run(&e, b, nbx * 16, 0, tex, sz, 0, 0,
				    flip ? at_flags_flip_texel_region_vertically : 0), 0);
				unsigned bad = 0;
				for (unsigned y = 0; y < h; y++)
					for (unsigned x = 0; x < w; x++) {
						unsigned sy = flip ? h - 1 - y : y;
						unsigned want = (((sy / 4) * 3 + x / 4) * 7 + 1) & 0xFF;
						const uint8_t *p = tex + (size_t)y * row + x * 4;
						bad += p[0] != want || p[1] != want || p[2] != want || p[3] != 255;
					}
				CHECK_EQ(bad, 0);
				free(b);
				free(tex);
			}
	/* padded rows leave the gap alone, and the texel pointer may be unaligned */
	{
		at_size_t sz = {6, 5, 1};
		size_t row = 40, total = row * 4 + 24;
		uint8_t *buf = malloc(total + 1), *tex = buf + 1;
		memset(buf, 0xA5, total + 1);
		CHECK_EQ(run(&e, blocks, 3 * 16, 0, tex, sz, row, 0, 0), 0);
		unsigned bad = 0;
		for (size_t i = 0; i < total; i++) {
			size_t r = i / row, c = i % row;
			bool inside = r < 5 && c < 24;
			bad += !inside && tex[i] != 0xA5;
			bad += inside && c % 4 == 3 && tex[i] != 255;
			bad += inside && c % 4 < 3 && tex[i] != (((r / 4) * 3 + c / 16) * 7 + 1) % 256;
		}
		bad += buf[0] != 0xA5;
		CHECK_EQ(bad, 0);
		free(buf);
	}
	/* two slices, the second one's blocks and texels at the slice strides */
	{
		at_size_t sz = {4, 4, 2};
		size_t bslice = 32, tslice = 100;
		uint8_t *b = malloc(bslice + 16), *tex = malloc(tslice + 65);
		memset(tex, 0xA5, tslice + 65);
		void_block(b, false, (uint16_t[4]){0x1111, 0x1111, 0x1111, 0xFFFF});
		void_block(b + bslice, false, (uint16_t[4]){0x8080, 0x8080, 0x8080, 0xFFFF});
		CHECK_EQ(run(&e, b, 0, bslice, tex, sz, 0, tslice, 0), 0);
		CHECK_EQ(tex[0], 0x11);
		CHECK_EQ(tex[63], 255);
		CHECK_EQ(tex[64], 0xA5);
		CHECK_EQ(tex[tslice], 0x80);
		CHECK_EQ(tex[tslice + 63], 255);
		CHECK_EQ(tex[tslice + 64], 0xA5);
		free(b);
		free(tex);
	}
	free(blocks);
}

/* Images wider than one conversion strip: the strips join up, flipped or not, for the narrowest and
 * the widest footprint and a width that leaves a one block strip at the end. */
static void test_wide(at_block_format_t bf, unsigned w, unsigned h)
{
	const struct ate_block_info *b = ate_block_info(bf);
	unsigned nbx = (w + b->width - 1) / b->width, nby = (h + b->height - 1) / b->height;
	uint8_t *blocks = colour_blocks(nbx, nby, false), *tex = malloc((size_t)w * h * 4);
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, bf, at_alpha_not_premultiplied, NULL);
	for (int flip = 0; flip < 2; flip++) {
		at_size_t sz = {w, h, 1};
		CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, flip ? at_flags_flip_texel_region_vertically : 0), 0);
		unsigned bad = 0;
		for (unsigned y = 0; y < h; y++)
			for (unsigned x = 0; x < w; x++) {
				unsigned sy = flip ? h - 1 - y : y;
				unsigned want = (((sy / b->height) * nbx + x / b->width) * 7 + 1) & 0xFF;
				bad += tex[((size_t)y * w + x) * 4] != want || tex[((size_t)y * w + x) * 4 + 3] != 255;
			}
		CHECK_EQ(bad, 0);
	}
	free(blocks);
	free(tex);
}

static void test_errors(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t *blocks = colour_blocks(2, 2, false), *tex = malloc(8 * 8 * 4 * 2);
	at_size_t sz = {8, 8, 1}, none = {0, 8, 1};
	at_block_buffer_t src = {blocks, 0, 0}, nosrc = {NULL, 0, 0};
	at_texel_region_t dst = {tex, sz, 0, 0}, notex = {NULL, sz, 0, 0};
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &dst, 0), 0);
	CHECK_EQ(at_encoder_decompress_texels(&e, NULL, &dst, 0), at_error_invalid_parameter);
	CHECK_EQ(at_encoder_decompress_texels(&e, &nosrc, &dst, 0), at_error_invalid_parameter);
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, NULL, 0), at_error_invalid_parameter);
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &notex, 0), at_error_invalid_parameter);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, none, 0, 0, 0), at_error_invalid_parameter);
	none = (at_size_t){8, 0, 1};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, none, 0, 0, 0), at_error_invalid_parameter);
	none = (at_size_t){8, 8, 0};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, none, 0, 0, 0), at_error_invalid_parameter);
	/* strides below the data they must hold (GUESS G12), and sizes beyond size_t */
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 31, 0, 0), at_error_invalid_parameter);
	CHECK_EQ(run(&e, blocks, 31, 0, tex, sz, 0, 0, 0), at_error_invalid_parameter);
	at_size_t two = {8, 8, 2};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, two, 0, 255, 0), at_error_invalid_parameter);
	CHECK_EQ(run(&e, blocks, 0, 63, tex, two, 0, 0, 0), at_error_invalid_parameter);
	at_size_t huge = {0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, huge, 0, 0, 0), at_error_invalid_parameter);
	/* only the slice size overflows, only the total of the slices overflows */
	huge = (at_size_t){0xFFFFFFFFu, 0xFFFFFFFFu, 1};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, huge, 0, 0, 0), at_error_invalid_parameter);
	huge = (at_size_t){0xFFFFFFFFu, 0x10000u, 0x10000u};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, huge, 0, 0, 0), at_error_invalid_parameter);
	huge = (at_size_t){0xFFFFFFFFu, 1, 1};
	CHECK_EQ(run(&e, blocks, 16, 0, tex, huge, 16, 0, 0), at_error_invalid_parameter);
	/* flags: the encode-only one and unknown bits are refused, the rest is accepted */
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_weight_channels_equally), at_error_invalid_flag);
	for (int bit = 7; bit < 64; bit++)
		CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 1ULL << bit), at_error_invalid_flag);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, ~0ULL), at_error_invalid_flag);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_disable_multithreading |
	    at_flags_skip_error_calculation | at_flags_srgb_linear_texels), 0);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_print_debug_info), 0);
	/* skip_parameter_checking: valid input still decodes; the checks are off, not the decoder */
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, at_flags_skip_parameter_checking), 0);
	/* the BC formats are not decoded yet */
	for (at_block_format_t f = at_block_format_bc1; f <= at_block_format_bc7; f++) {
		struct at_encoder bc;
		make(&bc, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, f, at_alpha_not_premultiplied, NULL);
		CHECK_EQ(run(&bc, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_operation_unsupported);
	}
	free(blocks);
	free(tex);
}

/* A reserved block gives -3 and the magenta error colour, the other blocks are still decoded. */
static void test_illegal(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t *blocks = colour_blocks(2, 1, false), bad[16];
	int err = 0;
	uint8_t o[64];
	uint32_t s = 12345;
	do {	/* a random block the decoder calls illegal */
		for (int i = 0; i < 16; i++) {
			s = s * 1664525u + 1013904223u;
			bad[i] = (uint8_t)(s >> 24);
		}
		dtc_astc_decode_block(bad, 4, 4, DTC_COMPAT, o, &err);
	} while (!err);
	memcpy(blocks + 16, bad, 16);
	uint8_t tex[8 * 4 * 4];
	at_size_t sz = {8, 4, 1};
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_invalid_source_data);
	CHECK(tex[0] == 1 && tex[3] == 255);	/* the legal block */
	CHECK(memcmp(tex + 16, (uint8_t[4]){255, 0, 255, 255}, 4) == 0);	/* the bad one */
	CHECK(memcmp(tex + 28, (uint8_t[4]){255, 0, 255, 255}, 4) == 0);
	free(blocks);
}

/* GUESS G14: void-extent blocks follow ImageIO (DTC_COMPAT): cleared reserved bits are fine and the
 * 16-bit colour rounds to 8 bits. */
static void test_compat(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	uint8_t blk[16], tex[64];
	uint16_t c[4] = {0x00FF, 0x8000, 0xFFFF, 0xFFFF};
	at_size_t sz = {4, 4, 1};
	void_block(blk, false, c);
	CHECK_EQ(run(&e, blk, 0, 0, tex, sz, 0, 0, 0), 0);
	CHECK(tex[0] == 1 && tex[1] == 128 && tex[2] == 255 && tex[3] == 255);
	put(blk, 10, 2, 0);
	CHECK_EQ(run(&e, blk, 0, 0, tex, sz, 0, 0, 0), 0);
	CHECK(tex[0] == 1 && tex[63] == 255);
}

/* A random block the decoder calls illegal, in LDR or HDR operation mode. */
static void illegal_block(uint8_t blk[16], bool hdr)
{
	uint8_t o8[16 * 4];
	uint16_t o16[16 * 4];
	int err = 0;
	uint32_t s = 777;
	do {
		for (int i = 0; i < 16; i++) {
			s = s * 1664525u + 1013904223u;
			blk[i] = (uint8_t)(s >> 24);
		}
		if (hdr)
			dtc_astc_decode_block_hdr(blk, 4, 4, o16, &err);
		else
			dtc_astc_decode_block(blk, 4, 4, DTC_COMPAT, o8, &err);
	} while (!err);
}

/* G15: HDR blocks under an LDR format win over illegal ones, in either order; an illegal block under
 * an HDR format is invalid_source_data; the clamp to alpha is for LDR formats only. */
static void test_precedence(void)
{
	struct at_encoder e;
	uint8_t blocks[32], tex[8 * 4 * 8];
	uint16_t hc[4] = {0x3C00, 0x3C00, 0x3C00, 0x3C00};
	at_size_t sz = {8, 4, 1};
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	void_block(blocks, true, hc);
	illegal_block(blocks + 16, false);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_hdr_block_format_required);
	memcpy(blocks + 16, blocks, 16);
	illegal_block(blocks, false);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_hdr_block_format_required);
	make(&e, at_texel_format_rgba16_float, at_alpha_not_premultiplied, at_block_format_astc_4x4_hdr,
	    at_alpha_not_premultiplied, NULL);
	illegal_block(blocks, true);
	CHECK_EQ(run(&e, blocks, 0, 0, tex, sz, 0, 0, 0), at_error_invalid_source_data);
	/* colour above alpha above 1 stays as decoded: premultiplied HDR is not clamped */
	make(&e, at_texel_format_rgba16_float, at_alpha_premultiplied, at_block_format_astc_4x4_hdr,
	    at_alpha_premultiplied, NULL);
	uint16_t big[4] = {0x4000, 0x4200, 0x4400, 0x3E00}, out[8 * 4 * 4];
	void_block(blocks, true, big);
	void_block(blocks + 16, true, big);
	CHECK_EQ(run(&e, blocks, 0, 0, out, sz, 0, 0, 0), 0);
	CHECK(out[0] == 0x4000 && out[1] == 0x4200 && out[2] == 0x4400 && out[3] == 0x3E00);
	/* every half float of C / 65535 through the 16-bit path is the exactly rounded one (G13) */
	make(&e, at_texel_format_rgba16_float, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	at_size_t one = {4, 4, 1};
	unsigned bad = 0;
	uint16_t px[64];
	for (unsigned c = 0; c < 65536; c += 4) {
		uint16_t cc[4] = {(uint16_t)c, (uint16_t)(c + 1), (uint16_t)(c + 2), (uint16_t)(c + 3)};
		void_block(blocks, false, cc);
		CHECK_EQ(run(&e, blocks, 0, 0, px, one, 0, 0, 0), 0);
		for (int k = 0; k < 4; k++)
			bad += px[k] != half_ref(cc[k] / 65535.0);
	}
	CHECK_EQ(bad, 0);
}

/* The EOTF of all 256 stored values, through the API, against powl. */
static void test_eotf(void)
{
	struct at_encoder e;
	make(&e, at_texel_format_rgba16_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	unsigned worst = 0;
	for (unsigned v = 0; v < 256; v++) {
		uint8_t blk[16];
		uint16_t px[16 * 4], c[4] = {(uint16_t)(v * 257), (uint16_t)(v * 257), (uint16_t)(v * 257), 0xFFFF};
		void_block(blk, false, c);
		at_size_t sz = {4, 4, 1};
		CHECK_EQ(run(&e, blk, 0, 0, px, sz, 0, 0, at_flags_srgb_linear_texels), 0);
		long double s = v / 255.0L, lin = s <= 0.04045L ? s / 12.92L : powl((s + 0.055L) / 1.055L, 2.4L);
		unsigned want = unorm_ref((double)lin, 65535), got = px[0];
		unsigned d = got > want ? got - want : want - got;
		worst = d > worst ? d : worst;
		CHECK(px[0] == px[1] && px[1] == px[2] && px[3] == 65535);
	}
	CHECK(worst <= 1);
	CHECK_EQ(worst, 0);
}

static void test_alpha(void)
{
	char path[600];
	size_t len;
	snprintf(path, sizeof path, "%s/vectors/alpha_4x4_srgb_exh.astc", dir);
	uint8_t *raw = slurp(path, &len);
	CHECK(raw != NULL);
	if (!raw)
		return;
	size_t n = (len - 16) / 16;
	unsigned w = 4 * 8, h = 4 * (unsigned)(n / 8);	/* any whole number of 8-block rows */
	CHECK(n % 8 == 0 && n >= 8);
	unsigned count = w * h;
	uint8_t *base = malloc(count * 4), *conv = malloc(count * 4);
	at_size_t sz = {w, h, 1};
	struct at_encoder e;
	float bg[3] = {0.25f, 0.5f, 0.75f};
	make(&e, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_astc_4x4_ldr,
	    at_alpha_not_premultiplied, NULL);
	CHECK_EQ(run(&e, raw + 16, 0, 0, base, sz, 0, 0, 0), 0);
	static const at_alpha_t kinds[3] = {at_alpha_not_premultiplied, at_alpha_opaque, at_alpha_premultiplied};
	for (int bk = 0; bk < 3; bk++)
		for (int tk = 0; tk < 3; tk++) {
			make(&e, at_texel_format_rgba8_unorm, kinds[tk], at_block_format_astc_4x4_ldr, kinds[bk], bg);
			CHECK_EQ(run(&e, raw + 16, 0, 0, conv, sz, 0, 0, 0), 0);
			unsigned bad = 0;
			for (unsigned i = 0; i < count; i++) {
				double a = base[4 * i + 3] / 255.0, want[4];
				bool bp = bk == 2, to = tk == 1;
				/* blocks hold (c, a) read as the block alpha kind says, so base is the same bytes */
				for (int c = 0; c < 3; c++) {
					double v = base[4 * i + c] / 255.0, bgc = bg[c];
					if (bk == 1)
						want[c] = v;
					else if (to)
						want[c] = (bp ? (v > a ? a : v) : v * a) + (1 - a) * bgc;
					else if (bk == 0 && tk == 2)
						want[c] = v * a;
					else if (bk == 2 && tk == 0)
						want[c] = a == 0 ? 0 : (v > a ? a : v) / a;
					else
						want[c] = bp ? (v > a ? a : v) : v;
				}
				want[3] = to ? 1 : bk == 1 ? 1 : a;
				for (int c = 0; c < 4; c++)
					bad += abs((int)conv[4 * i + c] - (int)unorm_ref(want[c], 255)) > 1;
			}
			if (bad)
				printf("  block alpha %d texel alpha %d: %u channels differ\n", bk, tk, bad);
			CHECK_EQ(bad, 0);
		}
	free(base);
	free(conv);
	free(raw);
}

int main(int argc, char **argv)
{
	if (argc < 2) {
		fprintf(stderr, "usage: %s DIR-OF-libtexturecodec/tests\n", argv[0]);
		return 2;
	}
	dir = argv[1];
	test_errors();
	test_edges();
	test_wide(at_block_format_astc_4x4_ldr, 300, 10);
	test_wide(at_block_format_astc_12x12_ldr, 262, 25);
	test_wide(at_block_format_astc_10x6_ldr, 1001, 13);
	test_illegal();
	test_compat();
	test_precedence();
	test_eotf();
	test_alpha();
	test_ldr_vectors();
	test_hdr_vectors();
	printf("%u LDR vectors\n", vectors_ldr);
	CHECK_DONE();
}
