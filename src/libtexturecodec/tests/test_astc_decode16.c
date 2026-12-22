/* SPDX-License-Identifier: GPL-3.0-only */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "blockbuild.h"
#include "check.h"
#include "texturecodec/texturecodec.h"

static const char *dirs[] = { "tests/vectors", "tests/vectors-random" };

static uint8_t *slurp(const char *path, size_t *len)
{
	FILE *f = fopen(path, "rb");
	uint8_t *buf;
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

/* Every block of one vector: the 16-bit decode keeps what the 8-bit decode
 * returns in its top byte (linear), or is that byte times 257 (sRGB). */
static void check_blocks(const uint8_t *data, size_t nblocks, uint32_t bw,
			 uint32_t bh, int srgb, unsigned *nsame16)
{
	uint8_t o8[144 * 4];
	uint16_t o16[144 * 4];
	size_t i;
	uint32_t k;

	for (i = 0; i < nblocks; i++) {
		int e8 = 0, e16 = 0;

		CHECK_EQ(dtc_astc_decode_block(data + 16 * i, bw, bh, srgb, o8, &e8), DTC_OK);
		CHECK_EQ(dtc_astc_decode_block16(data + 16 * i, bw, bh, srgb, o16, &e16), DTC_OK);
		CHECK_EQ(e8, e16);
		for (k = 0; k < bw * bh * 4; k++) {
			CHECK_EQ(o16[k] >> 8, o8[k]);
			if (srgb)
				CHECK_EQ(o16[k], o8[k] * 257);
			else
				*nsame16 += o16[k] != o8[k] * 257u;
		}
	}
}

static unsigned run_dir(const char *dir, unsigned *nlow)
{
	char path[512], *tsv, *line, *eol;
	size_t tlen, alen;
	unsigned nvec = 0;

	snprintf(path, sizeof(path), "%s/vectors.tsv", dir);
	tsv = (char *)slurp(path, &tlen);
	CHECK(tsv != NULL);
	if (!tsv)
		return 0;
	tsv[tlen] = 0;
	for (line = tsv; *line; line = eol + 1) {
		char name[128];
		unsigned bw, bh, w, h;
		int srgb;
		uint8_t *astc;

		eol = strchr(line, '\n');
		if (!eol)
			eol = line + strlen(line) - 1;
		else
			*eol = 0;
		if (!strncmp(line, "name\t", 5))
			continue;
		CHECK_EQ(sscanf(line, "%127[^\t]\t%ux%u\t%u\t%u\t%d", name, &bw,
				&bh, &w, &h, &srgb), 6);
		snprintf(path, sizeof(path), "%s/%s.astc", dir, name);
		astc = slurp(path, &alen);
		CHECK(astc != NULL);
		if (!astc)
			continue;
		check_blocks(astc + 16, (alen - 16) / 16, bw, bh, srgb, nlow);
		free(astc);
		nvec++;
	}
	free(tsv);
	return nvec;
}

/* Gradient block: 4x4 footprint and weight grid, 2-bit weights (0, 21, 43, 64
 * unquantized), luminance endpoint mode 0 with endpoints 10 and 200. The
 * 16-bit value is spec 23.18.1 with both endpoints expanded by replication:
 * C = ((10 * 257 * (64 - w) + 200 * 257 * w + 32) >> 6). The 8-bit result
 * replicated (0x0A0A style) is not that value: that is what the probe checks. */
static void test_gradient(void)
{
	static const uint8_t unq2[4] = { 0, 21, 43, 64 };
	static const uint8_t wpat[16] = { 0, 1, 2, 3, 3, 2, 1, 0,
					  1, 1, 2, 2, 3, 0, 3, 0 };
	uint8_t blk[16], o8[64];
	uint16_t o16[64];
	uint32_t i, bm, differs = 0;

	memset(blk, 0, 16);
	encode_mode(4, 4, 4, 0, 0, &bm);
	put(blk, 0, 11, bm);
	put(blk, 13, 4, 0);
	put(blk, 17, 8, 10);
	put(blk, 25, 8, 200);
	put_weights(blk, 0, 16, 2, wpat);
	CHECK_EQ(dtc_astc_decode_block(blk, 4, 4, 0, o8, NULL), DTC_OK);
	CHECK_EQ(dtc_astc_decode_block16(blk, 4, 4, 0, o16, NULL), DTC_OK);
	for (i = 0; i < 16; i++) {
		uint32_t w = unq2[wpat[i]];
		uint32_t want = (10 * 257 * (64 - w) + 200 * 257 * w + 32) >> 6;
		uint32_t k;

		for (k = 0; k < 3; k++)
			CHECK_EQ(o16[4 * i + k], want);
		CHECK_EQ(o16[4 * i + 3], 0xFFFF);
		CHECK_EQ(o16[4 * i] >> 8, o8[4 * i]);
		differs += o16[4 * i] != o8[4 * i] * 257u;
	}
	CHECK(differs > 0);
}

/* A void-extent colour comes back as stored, also with DTC_COMPAT (which
 * rounds it only in the 8-bit decoder); in sRGB mode it is its top byte
 * times 257. An illegal block is magenta. */
static void test_void_and_error(void)
{
	uint8_t blk[16];
	uint16_t o[144 * 4];
	uint32_t i;
	int err = 0;

	void_block(blk);
	CHECK_EQ(dtc_astc_decode_block16(blk, 12, 12, 0, o, &err), DTC_OK);
	CHECK_EQ(err, 0);
	for (i = 0; i < 144; i++) {
		CHECK_EQ(o[4 * i], 0x1234);
		CHECK_EQ(o[4 * i + 1], 0x5678);
		CHECK_EQ(o[4 * i + 2], 0x9ABC);
		CHECK_EQ(o[4 * i + 3], 0xDEF0);
	}
	CHECK_EQ(dtc_astc_decode_block16(blk, 12, 12, DTC_COMPAT, o, &err), DTC_OK);
	CHECK_EQ(o[0], 0x1234);
	CHECK_EQ(dtc_astc_decode_block16(blk, 12, 12, DTC_SRGB, o, &err), DTC_OK);
	CHECK_EQ(o[0], 0x1212);
	CHECK_EQ(o[3], 0xDEDE);
	memset(blk, 0, 16);
	put(blk, 0, 11, 0x1FF);	/* reserved block mode */
	CHECK_EQ(dtc_astc_decode_block16(blk, 4, 4, 0, o, &err), DTC_OK);
	CHECK_EQ(err, 1);
	CHECK_EQ(o[0], 0xFFFF);
	CHECK_EQ(o[1], 0);
	CHECK_EQ(o[2], 0xFFFF);
	CHECK_EQ(o[3], 0xFFFF);
}

/* A block that is void-extent only under DTC_COMPAT (reserved bits cleared):
 * without the flag it is an error block, with it the colour comes back as
 * stored, while the 8-bit decoder rounds it to (v + 128) / 257. */
static void test_compat_void(void)
{
	uint8_t blk[16], o8[144 * 4];
	uint16_t o[144 * 4];
	int err = 1;

	void_block(blk);
	put(blk, 10, 2, 0);
	put(blk, 64, 16, 0xC000);
	CHECK_EQ(dtc_astc_decode_block16(blk, 12, 12, 0, o, &err), DTC_OK);
	CHECK_EQ(err, 1);
	CHECK_EQ(o[0], 0xFFFF);
	CHECK_EQ(dtc_astc_decode_block16(blk, 12, 12, DTC_COMPAT, o, &err), DTC_OK);
	CHECK_EQ(err, 0);
	CHECK_EQ(o[0], 0xC000);
	CHECK_EQ(o[1], 0x5678);
	CHECK_EQ(dtc_astc_decode_block(blk, 12, 12, DTC_COMPAT, o8, &err), DTC_OK);
	CHECK_EQ(o8[0], 0xBF);
}

static void test_arguments(void)
{
	uint8_t blk[16] = { 0 };
	uint16_t o[144 * 4];

	CHECK_EQ(dtc_astc_decode_block16(NULL, 4, 4, 0, o, NULL), DTC_E_ARG);
	CHECK_EQ(dtc_astc_decode_block16(blk, 4, 4, 0, NULL, NULL), DTC_E_ARG);
	CHECK_EQ(dtc_astc_decode_block16(blk, 5, 6, 0, o, NULL), DTC_E_ARG);
}

int main(void)
{
	unsigned nvec = 0, nlow = 0;
	size_t i;

	for (i = 0; i < sizeof(dirs) / sizeof(dirs[0]); i++)
		nvec += run_dir(dirs[i], &nlow);
	printf("%u vectors, %u linear components that are not the byte times 257\n",
	       nvec, nlow);
	CHECK(nvec >= 76);
	CHECK(nlow > 0);
	test_gradient();
	test_void_and_error();
	test_compat_void();
	test_arguments();
	CHECK_DONE();
}
