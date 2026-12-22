/* SPDX-License-Identifier: GPL-3.0-only */
/* dtc_astc_decode_block_hdr: hand-computed blocks (spec 23.18, 23.22), then the
 * astcenc black box vectors in tests/vectors-hdr compared bit-exactly, every
 * texel and component, with the half floats astcenc's -dh wrote. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "blockbuild.h"
#include "check.h"
#include "texturecodec/texturecodec.h"

/* A void-extent block with D = 1 and the four stored half floats. */
static void hdr_void(uint8_t *blk, const uint16_t c[4])
{
	uint32_t k;

	void_block(blk);
	put(blk, 9, 1, 1);
	for (k = 0; k < 4; k++)
		put(blk, 64 + 16 * k, 16, c[k]);
}

static void check_void(const uint8_t *blk, const uint16_t want[4])
{
	uint16_t o[144 * 4];
	uint32_t i, k;
	int err = 1;

	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 12, 12, o, &err), DTC_OK);
	CHECK_EQ(err, 0);
	for (i = 0; i < 144; i++)
		for (k = 0; k < 4; k++)
			CHECK_EQ(o[4 * i + k], want[k]);
}

/* UNORM16 colour to half, round toward zero, 65535 is 1.0 (spec 23.18.1). */
static void test_ldr_void(void)
{
	static const uint16_t in[2][4] = {
		{ 0, 1, 3, 4 }, { 0x8000, 0xC000, 0xFFFE, 0xFFFF } };
	static const uint16_t want[2][4] = {
		{ 0, 0x0100, 0x0300, 0x0400 },
		{ 0x3800, 0x3A00, 0x3BFF, 0x3C00 } };
	uint8_t blk[16];
	uint32_t i, k;

	for (i = 0; i < 2; i++) {
		void_block(blk);
		for (k = 0; k < 4; k++)
			put(blk, 64 + 16 * k, 16, in[i][k]);
		check_void(blk, want[i]);
	}
}

/* D = 1: the colour is the stored half float; Inf and NaN give 0x7BFF (G25). */
static void test_hdr_void(void)
{
	static const uint16_t same[4] = { 0x3C00, 0xC000, 0x0001, 0x7BFF };
	static const uint16_t in[4] = { 0x7C00, 0xFC00, 0x7E00, 0xFFFF };
	static const uint16_t want[4] = { 0x7BFF, 0xFBFF, 0x7BFF, 0xFBFF };
	uint8_t blk[16];
	uint16_t o[16 * 4];
	int err = 0;

	hdr_void(blk, same);
	check_void(blk, same);
	hdr_void(blk, in);
	check_void(blk, want);
	/* the LDR decoders still call D = 1 an error */
	CHECK_EQ(dtc_astc_decode_block16(blk, 4, 4, 0, o, &err), DTC_OK);
	CHECK_EQ(err, 1);
	CHECK_EQ(o[0], 0xFFFF);
	CHECK_EQ(o[1], 0);
	/* the extent rules still apply: min >= max is illegal unless all ones */
	put(blk, 12, 13, 5);
	put(blk, 25, 13, 5);
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, o, &err), DTC_OK);
	CHECK_EQ(err, 1);
}

static void normal_block(uint8_t *blk, uint32_t cem, const uint8_t *vals,
			 uint32_t nvals)
{
	static const uint8_t wpat[16] = { 0, 1, 2, 3, 3, 2, 1, 0,
					  1, 1, 2, 2, 3, 0, 3, 0 };
	uint32_t bm, i;

	memset(blk, 0, 16);
	encode_mode(4, 4, 4, 0, 0, &bm);
	put(blk, 0, 11, bm);
	put(blk, 13, 4, cem);
	for (i = 0; i < nvals; i++)
		put(blk, 17 + 8 * i, 8, vals[i]);
	put_weights(blk, 0, 16, 2, wpat);
}

/* Mode 11 with major component bits 11 (23.14.2.4, direct values): R from
 * 0x100 to 0xF00, G 0x200 to 0x300, B 0x800 to 0xC00, alpha 1.0. The 2-bit
 * weights unquantize to 0, 21, 43, 64; the halves are hand-computed with
 * 23.18.2 (for example w = 21: R C = 22912, E = 11, Mt = 1152, Cf = 0x2C90). */
static void test_mode11(void)
{
	static const uint8_t vals[6] = { 0x10, 0xF0, 0x20, 0x30, 0xC0, 0xE0 };
	static const uint16_t want[4][4] = {
		{ 0x0800, 0x1000, 0x4000, 0x3C00 },
		{ 0x2C90, 0x1260, 0x4A40, 0x3C00 },
		{ 0x5310, 0x1520, 0x5540, 0x3C00 },
		{ 0x7800, 0x1800, 0x6000, 0x3C00 } };
	static const uint8_t wpat[16] = { 0, 1, 2, 3, 3, 2, 1, 0,
					  1, 1, 2, 2, 3, 0, 3, 0 };
	uint8_t blk[16];
	uint16_t o[16 * 4];
	uint32_t i, k;
	int err = 1;

	normal_block(blk, 11, vals, 6);
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, o, &err), DTC_OK);
	CHECK_EQ(err, 0);
	for (i = 0; i < 16; i++)
		for (k = 0; k < 4; k++)
			CHECK_EQ(o[4 * i + k], want[wpat[i]][k]);
}

/* Mode 14: the RGB of mode 11 as above, alpha 0x40 to 0xC0 as 8-bit UNORM
 * (G22): C = 0x4040 .. 0xC0C0 interpolated, then C / 65536 truncated to half. */
static void test_mode14_alpha(void)
{
	static const uint8_t vals[8] = { 0x10, 0xF0, 0x20, 0x30, 0xC0, 0xE0,
					 0x40, 0xC0 };
	static const uint16_t alpha[4] = { 0x3404, 0x36A6, 0x38B4, 0x3A06 };
	static const uint16_t rgb_r[4] = { 0x0800, 0x2C90, 0x5310, 0x7800 };
	static const uint8_t wpat[16] = { 0, 1, 2, 3, 3, 2, 1, 0,
					  1, 1, 2, 2, 3, 0, 3, 0 };
	uint8_t blk[16];
	uint16_t o[16 * 4];
	uint32_t i;

	normal_block(blk, 14, vals, 8);
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, o, NULL), DTC_OK);
	for (i = 0; i < 16; i++) {
		CHECK_EQ(o[4 * i], rgb_r[wpat[i]]);
		CHECK_EQ(o[4 * i + 3], alpha[wpat[i]]);
	}
}

/* An LDR block in HDR operation mode: luminance 10 .. 200, C is the UNORM16
 * value of 23.18.1, (10 * 257 * (64 - w) + 200 * 257 * w + 32) >> 6 = 2570,
 * 18592, 35378, 51400 for w = 0, 21, 43, 64, each as C / 65536 cut to half. */
static void test_ldr_block(void)
{
	static const uint8_t vals[2] = { 10, 200 };
	static const uint8_t wpat[16] = { 0, 1, 2, 3, 3, 2, 1, 0,
					  1, 1, 2, 2, 3, 0, 3, 0 };
	static const uint16_t want[4] = { 0x2905, 0x348A, 0x3851, 0x3A46 };
	uint8_t blk[16];
	uint16_t o[16 * 4];
	uint32_t i, k;

	normal_block(blk, 0, vals, 2);
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, o, NULL), DTC_OK);
	for (i = 0; i < 16; i++) {
		for (k = 0; k < 3; k++)
			CHECK_EQ(o[4 * i + k], want[wpat[i]]);
		CHECK_EQ(o[4 * i + 3], 0x3C00);
	}
}

/* The largest half float not above C / 65536, by search (65535 is 1.0). */
static uint16_t ref_unorm_half(uint32_t c)
{
	uint32_t h, e, m, best = 0;
	double v;

	if (c == 65535)
		return 0x3C00;
	for (h = 1; h < 0x3C00; h++) {
		e = h >> 10;
		m = h & 0x3FF;
		v = e ? (1.0 + m / 1024.0) * ((double)(1u << e) / 32768.0)
		      : m / 1024.0 / 16384.0;
		if (v * 65536.0 > (double)c)
			break;
		best = h;
	}
	return (uint16_t)best;
}

/* Spec 23.18.2 as written, for the test. */
static uint16_t ref_lns(uint32_t c)
{
	uint32_t e = (c & 0xF800) >> 11, m = c & 0x7FF, mt;

	mt = m < 512 ? 3 * m : (m >= 1536 ? 5 * m - 2048 : 4 * m - 512);
	return (uint16_t)((e << 10) + (mt >> 3));
}

/* Two partitions, CEM 8 (LDR RGB direct, partition 0) and CEM 11 (HDR RGB
 * direct, partition 1), a 3 x 4 grid of 2-bit weights, 6-bit colour values
 * (which unquantize to v << 2 | v >> 4). Partition 0 texels take the LDR path
 * (23.18.1), partition 1 the HDR path (23.18.2); the partition of a texel and
 * its weight come from astc_partition_map and astc_texel_weights. Layout:
 * Tables 165 and 166 (selector 3 is class 2 for both, C = 0, M0 = 0, M1 = 3,
 * M1 just below the weights), colours from bit 29. */
static void test_mixed_partitions(void)
{
	static const uint8_t c8[6] = { 4, 60, 8, 50, 12, 40 };
	static const uint8_t c11[6] = { 4, 60, 8, 50, 48, 56 };
	static const uint8_t wts[12] = { 0, 1, 2, 3, 3, 2, 1, 0, 2, 2, 1, 3 };
	uint32_t seed, i, k, x, y, bm, both = 0;

	for (seed = 0; seed < 40; seed++) {
		uint8_t blk[16], part[16], wt[2][144], n[2] = { 0, 0 };
		uint16_t o[16 * 4];
		astc_block b;

		memset(blk, 0, 16);
		encode_mode(3, 4, 4, 0, 0, &bm);
		put(blk, 0, 11, bm);
		put(blk, 11, 2, 1);
		put(blk, 13, 10, seed);
		put(blk, 23, 2, 3);
		put(blk, 102, 2, 3);
		for (i = 0; i < 6; i++) {
			put(blk, 29 + 6 * i, 6, c8[i]);
			put(blk, 65 + 6 * i, 6, c11[i]);
		}
		put_weights(blk, 0, 12, 2, wts);
		CHECK_EQ(astc_parse_block(blk, 4, 4, &b), ASTC_BLOCK_NORMAL);
		CHECK_EQ(b.cem[0], 8);
		CHECK_EQ(b.cem[1], 11);
		CHECK_EQ(b.crange.max, 63);
		astc_partition_map(seed, 2, 4, 4, part);
		astc_texel_weights(blk, &b, 4, 4, wt);
		CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, o, NULL), DTC_OK);
		for (y = 0; y < 4; y++)
			for (x = 0; x < 4; x++) {
				uint32_t t = y * 4 + x, w = wt[0][t], p = part[t];

				n[p]++;
				for (k = 0; k < 3; k++) {
					uint32_t lo = c8[2 * k], hi = c8[2 * k + 1];
					uint32_t a, bb, c;

					if (p == 0) {
						a = (lo << 2 | lo >> 4) * 257;
						bb = (hi << 2 | hi >> 4) * 257;
						c = (a * (64 - w) + bb * w + 32) >> 6;
						CHECK_EQ(o[4 * t + k], ref_unorm_half(c));
					}
				}
				if (p == 1) {
					uint32_t u[6], e0, e1, c;

					for (k = 0; k < 6; k++)
						u[k] = c11[k] << 2 | c11[k] >> 4;
					for (k = 0; k < 3; k++) {
						e0 = k < 2 ? u[2 * k] << 4 : (u[4] & 0x7F) << 5;
						e1 = k < 2 ? u[2 * k + 1] << 4 : (u[5] & 0x7F) << 5;
						c = ((e0 << 4) * (64 - w) + (e1 << 4) * w + 32) >> 6;
						CHECK_EQ(o[4 * t + k], ref_lns(c));
					}
				}
				CHECK_EQ(o[4 * t + 3], 0x3C00);
			}
		both += n[0] && n[1];
	}
	CHECK(both >= 20);
}

static void test_error_and_args(void)
{
	uint8_t blk[16] = { 0 };
	uint16_t o[144 * 4];
	int err = 0;

	put(blk, 0, 11, 0x1FF);	/* reserved block mode */
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, o, &err), DTC_OK);
	CHECK_EQ(err, 1);
	CHECK_EQ(o[0], 0x3C00);
	CHECK_EQ(o[1], 0);
	CHECK_EQ(o[2], 0x3C00);
	CHECK_EQ(o[3], 0x3C00);
	CHECK_EQ(o[63], 0x3C00);
	CHECK_EQ(dtc_astc_decode_block_hdr(NULL, 4, 4, o, NULL), DTC_E_ARG);
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 4, 4, NULL, NULL), DTC_E_ARG);
	CHECK_EQ(dtc_astc_decode_block_hdr(blk, 5, 6, o, NULL), DTC_E_ARG);
}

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

typedef struct tally {
	uint32_t blocks, void_blocks, void_nonzero, texels, bad_texels;
	uint32_t bad_blocks, err_blocks;
} tally;

static void check_block(const uint8_t *blk, const uint16_t *img, uint32_t iw,
			uint32_t bx, uint32_t by, uint32_t bw, uint32_t bh,
			tally *t)
{
	uint16_t o[144 * 4];
	uint32_t x, y, k, bad = 0;
	int err = 0;

	CHECK_EQ(dtc_astc_decode_block_hdr(blk, bw, bh, o, &err), DTC_OK);
	t->blocks++;
	t->err_blocks += (uint32_t)err;
	if (blk[0] == 0xFC && (blk[1] & 3) == 3) {	/* void-extent, D = 1 */
		t->void_blocks++;
		for (k = 8; k < 14 && !blk[k]; k++)
			;
		t->void_nonzero += k < 14;
	}
	for (y = 0; y < bh; y++)
		for (x = 0; x < bw; x++) {
			const uint16_t *px =
				img + 4 * ((by * bh + y) * iw + bx * bw + x);

			t->texels++;
			for (k = 0; k < 4; k++)
				if (o[4 * (y * bw + x) + k] != px[k])
					break;
			bad += k != 4;
		}
	t->bad_texels += bad;
	t->bad_blocks += bad != 0;
}

static int run_vector(const char *dir, const char *name, uint32_t bw,
		      uint32_t bh, uint32_t iw, uint32_t ih, tally *t)
{
	char path[512];
	uint8_t *astc;
	uint16_t *img;
	size_t alen, ilen, n, i;

	snprintf(path, sizeof(path), "%s/%s.astc", dir, name);
	astc = slurp(path, &alen);
	snprintf(path, sizeof(path), "%s/%s.f16", dir, name);
	img = (uint16_t *)slurp(path, &ilen);
	if (!astc || !img || ilen != (size_t)iw * ih * 8 || alen < 16) {
		printf("FAIL cannot read %s\n", name);
		free(astc);
		free(img);
		return 1;
	}
	n = (size_t)(iw / bw) * (ih / bh);
	CHECK_EQ(alen, 16 + 16 * n);
	for (i = 0; i < n && alen == 16 + 16 * n; i++)
		check_block(astc + 16 + 16 * i, img, iw, (uint32_t)(i % (iw / bw)),
			    (uint32_t)(i / (iw / bw)), bw, bh, t);
	free(astc);
	free(img);
	return 0;
}

static void test_vectors(void)
{
	const char *dir = getenv("DTC_HDR_VECTOR_DIR");
	char path[512], line[512], name[128], prof[16], preset[32];
	unsigned bw, bh, iw, ih;
	tally t;
	FILE *f;
	uint32_t vectors = 0;

	if (!dir)
		dir = "tests/vectors-hdr";
	memset(&t, 0, sizeof(t));
	snprintf(path, sizeof(path), "%s/vectors.tsv", dir);
	f = fopen(path, "r");
	if (!f) {
		printf("FAIL cannot open %s\n", path);
		check_failures++;
		return;
	}
	if (!fgets(line, sizeof(line), f))
		line[0] = 0;
	while (fgets(line, sizeof(line), f)) {
		if (sscanf(line, "%127s %ux%u %u %u %15s %31s", name, &bw, &bh,
			   &iw, &ih, prof, preset) != 7)
			continue;
		check_failures += run_vector(dir, name, bw, bh, iw, ih, &t);
		vectors++;
	}
	fclose(f);
	printf("%u vectors, %u blocks (%u void-extent, %u of them with a non-zero colour), %u texels, %u wrong in %u blocks, %u error blocks\n",
	       vectors, t.blocks, t.void_blocks, t.void_nonzero, t.texels,
	       t.bad_texels, t.bad_blocks, t.err_blocks);
	CHECK(vectors >= 20);
	CHECK_EQ(t.bad_texels, 0);
	CHECK_EQ(t.err_blocks, 0);
	CHECK(t.void_blocks >= 60);
	CHECK(t.void_nonzero >= 40);
}

int main(void)
{
	test_ldr_void();
	test_hdr_void();
	test_mode11();
	test_mode14_alpha();
	test_ldr_block();
	test_mixed_partitions();
	test_error_and_args();
	test_vectors();
	CHECK_DONE();
}
