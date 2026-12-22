/* SPDX-License-Identifier: GPL-3.0-only */
/* HDR endpoint modes 2, 3, 7, 11, 14 and 15 (spec 23.14.2) and the LNS to half
 * step of 23.18.2.
 *
 * Part 1: every expectation was computed by hand from the pseudo-code of the
 * section named in the comment above it.
 * Part 2: the astcenc black box vectors in tests/vectors-hdr. They check the
 * endpoints and the weights end to end: the decoded endpoints of every HDR
 * partition are interpolated at the exact weight of each texel (astc_texel_weights,
 * the weight of the dual plane for the channel with ccs) and every texel the
 * reference decoded must equal, bit for bit, the half float of that. Alpha of
 * mode 14 (8-bit, G22) and partitions with LDR endpoint modes in an HDR block
 * are not checked. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "astc_internal.h"
#include "blockbuild.h"
#include "check.h"

static void one(uint8_t cem, const uint8_t *v, uint32_t n, int ep[4][2][4])
{
	CHECK_EQ(endpoints(v, n, &cem, 1, ep), 1);
}

/* 23.14.2.1 */
static void test_mode2(void)
{
	int ep[4][2][4];
	uint8_t a[] = { 10, 200 }, b[] = { 200, 10 }, c[] = { 7, 7 };

	one(2, a, 2, ep);
	expect(ep[0], 160, 160, 160, 0x780, 3200, 3200, 3200, 0x780);
	one(2, b, 2, ep);	/* v1 < v0: (v1 << 4) + 8 and (v0 << 4) - 8 */
	expect(ep[0], 168, 168, 168, 0x780, 3192, 3192, 3192, 0x780);
	one(2, c, 2, ep);	/* v1 >= v0 includes equality */
	expect(ep[0], 112, 112, 112, 0x780, 112, 112, 112, 0x780);
}

/* 23.14.2.2 */
static void test_mode3(void)
{
	int ep[4][2][4];
	uint8_t m1[] = { 0x95, 0xE7 }, m0[] = { 0x15, 0xF7 }, cl[] = { 0xFF, 0xFF };

	one(3, m1, 2, ep);	/* M = 1: y0 = 0xE00 | 21 << 2, d = 7 << 2 */
	expect(ep[0], 3668, 3668, 3668, 0x780, 3696, 3696, 3696, 0x780);
	one(3, m0, 2, ep);	/* M = 0: y0 = 0xF00 | 21 << 1, d = 7 << 1 */
	expect(ep[0], 3882, 3882, 3882, 0x780, 3896, 3896, 3896, 0x780);
	one(3, cl, 2, ep);	/* 4092 + 124 clamps to 0xFFF */
	expect(ep[0], 4092, 4092, 4092, 0x780, 4095, 4095, 4095, 0x780);
}

/* 23.14.2.3, tables 175 and 176 */
static void test_mode7(void)
{
	int ep[4][2][4];
	uint8_t m0[] = { 0x2A, 0x5B, 0x2D, 0xAA };	/* mode 0, major red */
	uint8_t m0g[] = { 0x2A, 0xDB, 0x2D, 0xAA };	/* modeval 4: major green */
	uint8_t m0b[] = { 0x2A, 0x5B, 0xAD, 0xAA };	/* modeval 8: major blue */
	uint8_t m4[] = { 0x15, 0xC7, 0xC3, 0x45 };	/* modeval 0xC: mode 4 */
	uint8_t m5[] = { 0xD5, 0xE3, 0xA5, 0xC9 };	/* modeval 0xF: mode 5 */

	/* R = 42|64|512|1024 = 1642 <<1, G = 27 -> 3230, B = 13 -> 3258, S = 42 <<1 */
	one(7, m0, 4, ep);
	expect(ep[0], 3200, 3146, 3174, 0x780, 3284, 3230, 3258, 0x780);
	one(7, m0g, 4, ep);	/* red and green swapped after the subtraction */
	expect(ep[0], 3146, 3200, 3174, 0x780, 3230, 3284, 3258, 0x780);
	one(7, m0b, 4, ep);
	expect(ep[0], 3174, 3146, 3200, 0x780, 3258, 3230, 3284, 0x780);
	one(7, m4, 4, ep);	/* R = 149, G = 71, B = 67, S = 5, shift 4 */
	expect(ep[0], 2304, 1168, 1232, 0x780, 2384, 1248, 1312, 0x780);
	one(7, m5, 4, ep);	/* mode 5: no differences; B - S clamps to 0 */
	expect(ep[0], 384, 832, 0, 0x780, 2720, 3168, 1184, 0x780);
}

/* Table 176, one block per bit mode with every extra bit X0..X6 set (so each
 * destination bit of the table is present; modeval = v0 bits 7..6, v1 bit 7
 * as bit 2, v2 bit 7 as bit 3). The comment gives the assembled
 * unshifted fields; e1 = (R, R - G, R - B) << shift and e0 = e1 - S << shift,
 * none clamps. */
static void test_mode7_bitmodes(void)
{
	static const struct { uint8_t v[4]; int e[8]; } t[6] = {
		/* R = 40|0x7C0 = 2024, G = 9, B = 24, S = 12|0x60 = 108, shift 1 */
		{ { 0x28, 0x69, 0x78, 0xEC }, { 3832, 3814, 3784, 1920, 4048, 4030, 4000, 1920 } },
		/* R = 51|0x7C0 = 2035, G = 23|32 = 55, B = 31|32 = 63, S = 27, shift 1 */
		{ { 0x73, 0x77, 0x7F, 0xFB }, { 4016, 3906, 3890, 1920, 4070, 3960, 3944, 1920 } },
		/* R = 48|0x3C0 = 1008, G = 21, B = 30, S = 17|0xE0 = 241, shift 2 */
		{ { 0xB0, 0x75, 0x7E, 0xF1 }, { 3068, 2984, 2948, 1920, 4032, 3948, 3912, 1920 } },
		/* R = 2|0x1C0 = 450, G = 27|32 = 59, B = 15|32 = 47, S = 25|0x60 = 121, shift 3 */
		{ { 0xC2, 0x7B, 0x6F, 0xF9 }, { 2632, 2160, 2256, 1920, 3600, 3128, 3224, 1920 } },
		/* R = 61|0xC0 = 253, G = 8|0x60 = 104, B = 21|0x60 = 117, S = 2|32 = 34, shift 4 */
		{ { 0x3D, 0xE8, 0xF5, 0xE2 }, { 3504, 1840, 1632, 1920, 4048, 2384, 2176, 1920 } },
		/* R = 50|64 = 114, G = 7|0x60 = 103, B = 31|0x60 = 127, S = 6|0x60 = 102, shift 5 */
		{ { 0xF2, 0xE7, 0xFF, 0xE6 }, { 384, 32, 800, 1920, 3648, 3296, 4064, 1920 } },
	};
	int ep[4][2][4], i;

	/* Mode 5 has no differences: e1 = (R, G, B) directly. */
	for (i = 0; i < 6; i++) {
		one(7, t[i].v, 4, ep);
		expect(ep[0], t[i].e[0], t[i].e[1], t[i].e[2], t[i].e[3],
		       t[i].e[4], t[i].e[5], t[i].e[6], t[i].e[7]);
	}
}

/* 23.14.2.4, tables 177 to 179 */
static void test_mode11(void)
{
	int ep[4][2][4];
	uint8_t dir[] = { 0x12, 0x34, 0x56, 0x78, 0xAB, 0xFF };
	uint8_t m0[] = { 0xC8, 0x4A, 0x53, 0x05, 0x43, 0x3F };
	uint8_t m0g[] = { 0xC8, 0x4A, 0x53, 0x05, 0xC3, 0x3F };	/* mj = 1 */
	uint8_t m0b[] = { 0xC8, 0x4A, 0x53, 0x05, 0x43, 0xBF };	/* mj = 2 */
	uint8_t m7[] = { 0x55, 0xD1, 0xE1, 0x8F, 0x65, 0x4C };
	uint8_t m6[] = { 0xFF, 0x40, 0x80, 0x80, 0x70, 0x20 };
	uint8_t zero[] = { 0x00, 0x3F, 0x3F, 0x3F, 0x00, 0x00 };

	one(11, dir, 6, ep);	/* major components 1 and 1: direct values */
	expect(ep[0], 288, 1376, 1376, 0x780, 832, 1920, 4064, 0x780);
	/* mode 0: a = 456 << 3, b0 = 83 << 3, b1 = 5 << 3, c = 10 << 3, d0 = -61 << 3 */
	one(11, m0, 6, ep);
	expect(ep[0], 3568, 3392, 3024, 0x780, 3648, 2984, 3608, 0x780);
	one(11, m0g, 6, ep);
	expect(ep[0], 3392, 3568, 3024, 0x780, 2984, 3648, 3608, 0x780);
	one(11, m0b, 6, ep);
	expect(ep[0], 3024, 3392, 3568, 0x780, 3608, 2984, 3648, 0x780);
	/* mode 7: a = 341|512|2048 (no shift), c = 17|64, d0 = -27, d1 = 12 */
	one(11, m7, 6, ep);
	expect(ep[0], 2820, 2814, 2793, 0x780, 2901, 2868, 2886, 0x780);
	/* mode 6: a = 0xFFF, d0 = -16 pushes e0.g above 0xFFF: clamp */
	one(11, m6, 6, ep);
	expect(ep[0], 4095, 4095, 4095, 0x780, 4095, 4095, 4095, 0x780);
	one(11, zero, 6, ep);	/* everything below zero clamps */
	expect(ep[0], 0, 0, 0, 0x780, 0, 0, 0, 0x780);
}

/* Table 179, one block per bit mode with every extra bit X0..X5 and a8 set.
 * The comment gives the assembled fields (a b0 b1 c d0 d1, d sign extended)
 * already shifted by 12 - bits(a); e1 = (a, a - b0, a - b1), e0 = (a - c,
 * a - b0 - c - d0, a - b1 - c - d1), none clamps. */
static void test_mode11_bitmodes(void)
{
	static const struct { uint8_t v[6]; int e[8]; } t[8] = {
		/* a = 3840, b0 = 600, b1 = 664, c = 168, d0 = -160, d1 = -152 */
		{ { 0xE0, 0x55, 0x4B, 0x53, 0x6C, 0x6D }, { 3672, 3232, 3160, 1920, 3840, 3240, 3176, 1920 } },
		/* a = 2424, b0 = 2024, b1 = 2032, c = 360, d0 = -160, d1 = -64 */
		{ { 0x2F, 0xED, 0x7D, 0x7E, 0x6C, 0x78 }, { 2064, 200, 96, 1920, 2424, 400, 392, 1920 } },
		/* a = 3380, b0 = 8, b1 = 96, c = 364, d0 = -88, d1 = -92 */
		{ { 0x4D, 0x5B, 0xC2, 0x58, 0x6A, 0x69 }, { 3016, 3096, 3012, 1920, 3380, 3372, 3284, 1920 } },
		/* a = 3344, b0 = 276, b1 = 344, c = 336, d0 = -128, d1 = -44 */
		{ { 0x44, 0xD4, 0xC5, 0x56, 0x60, 0x75 }, { 3008, 2860, 2708, 1920, 3344, 3068, 3000, 1920 } },
		/* a = 3618, b0 = 424, b1 = 430, c = 106, d0 = -26, d1 = -4 */
		{ { 0x11, 0x75, 0x54, 0xD7, 0x73, 0x7E }, { 3512, 3114, 3086, 1920, 3618, 3194, 3188, 1920 } },
		/* a = 3942, b0 = 42, b1 = 24, c = 446, d0 = -4, d1 = -42 */
		{ { 0xB3, 0xDF, 0x55, 0xCC, 0x7E, 0x6B }, { 3496, 3458, 3514, 1920, 3942, 3900, 3918, 1920 } },
		/* a = 3855, b0 = 81, b1 = 127, c = 125, d0 = 1, d1 = -10 */
		{ { 0x0F, 0x7D, 0xD1, 0xFF, 0x61, 0x76 }, { 3730, 3648, 3613, 1920, 3855, 3774, 3728, 1920 } },
		/* a = 4057, b0 = 26, b1 = 2, c = 100, d0 = -6, d1 = -9 */
		{ { 0xD9, 0xE4, 0xDA, 0xC2, 0x7A, 0x77 }, { 3957, 3937, 3964, 1920, 4057, 4031, 4055, 1920 } },
	};
	int ep[4][2][4], i;

	for (i = 0; i < 8; i++) {
		one(11, t[i].v, 6, ep);
		expect(ep[0], t[i].e[0], t[i].e[1], t[i].e[2], t[i].e[3],
		       t[i].e[4], t[i].e[5], t[i].e[6], t[i].e[7]);
	}
}

/* 23.14.2.5: RGB as mode 11, alpha raw 8-bit */
static void test_mode14(void)
{
	int ep[4][2][4];
	uint8_t v[] = { 0x12, 0x34, 0x56, 0x78, 0xAB, 0xFF, 0x12, 0xF0 };

	one(14, v, 8, ep);
	expect(ep[0], 288, 1376, 1376, 0x12, 832, 1920, 4064, 0xF0);
}

/* 23.14.2.6, table 180 */
static void test_mode15(void)
{
	int ep[4][2][4];
	uint8_t v[] = { 0x12, 0x34, 0x56, 0x78, 0xAB, 0xFF, 0, 0 };
	static const struct { uint8_t v6, v7; int a0, a1; } t[] = {
		{ 0xA1, 0x8F, 1056, 480 },	/* mode 3: 33 << 5, 15 << 5 */
		{ 0x35, 0x45, 2896, 2976 },	/* mode 0: (53|128) << 4, +5 << 4 */
		{ 0x90, 0x7B, 3200, 3160 },	/* mode 1: 400 << 3, -5 << 3 */
		{ 0x05, 0xFF, 3604, 3600 },	/* mode 2: 901 << 2, -1 << 2 */
		{ 0x7F, 0xF7, 4092, 4095 },	/* mode 2: delta clamps to 0xFFF */
	};
	size_t i;

	for (i = 0; i < sizeof(t) / sizeof(t[0]); i++) {
		v[6] = t[i].v6;
		v[7] = t[i].v7;
		one(15, v, 8, ep);
		expect(ep[0], 288, 1376, 1376, t[i].a0, 832, 1920, 4064, t[i].a1);
	}
}

/* 23.18.2: C = E << 11 | M, Mt by range of M, Cf = E << 10 + Mt >> 3 */
static void test_lns(void)
{
	static const struct { uint32_t c, h; } t[] = {
		{ 0x0000, 0x0000 }, { 100, 37 }, { 511, 191 },
		{ 0x0200, 0x00C0 }, { 0x05FF, 703 }, { 0x0600, 704 },
		{ 0x07FF, 0x03FF }, { 0x7800, 0x3C00 },	/* 1.0 */
		{ 0xF000, 0x7800 }, { 0xF7FF, 0x7BFF },
		{ 0xF800, 0x7BFF },	/* +Inf */
		{ 0xFFFF, 0x7BFF },	/* NaN */
	};
	size_t i;

	for (i = 0; i < sizeof(t) / sizeof(t[0]); i++)
		CHECK_EQ(astc_hdr_to_half(t[i].c), t[i].h);
}

/* ---- astcenc vectors ---- */

static void *slurp(const char *path, size_t *len)
{
	FILE *f = fopen(path, "rb");
	void *buf = NULL;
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

static uint32_t interp_half(int c0, int c1, uint32_t w)
{
	uint32_t a = (uint32_t)c0 << 4, b = (uint32_t)c1 << 4;

	return astc_hdr_to_half((a * (64 - w) + b * w + 32) >> 6);
}

typedef struct tally {
	uint32_t blocks[16], bad_blocks[16], texels, bad_texels, swapped_ok;
} tally;

static void check_block(const uint8_t *blk, const uint16_t *img, uint32_t iw,
			uint32_t bx, uint32_t by, uint32_t bw, uint32_t bh,
			tally *t)
{
	astc_block b;
	int ep[4][2][4];
	uint8_t part[144];
	uint32_t hdr, x, y, p, k, w, bad, ok, sw;
	uint8_t wt[2][144];

	if (astc_parse_block(blk, bw, bh, &b) != ASTC_BLOCK_NORMAL)
		return;
	hdr = astc_decode_endpoints(blk, &b, ep);
	astc_partition_map(b.seed, b.nparts, bw, bh, part);
	astc_texel_weights(blk, &b, bw, bh, wt);
	for (p = 0; p < b.nparts; p++) {
		if (!(hdr >> p & 1))
			continue;
		t->blocks[b.cem[p]]++;
		bad = 0;
		for (y = 0; y < bh; y++)
			for (x = 0; x < bw; x++) {
				const uint16_t *px =
					img + 4 * ((by * bh + y) * iw + bx * bw + x);
				uint32_t mask = b.cem[p] == 14 ? 7 : 15;

				if (part[y * bw + x] != p)
					continue;
				t->texels++;
				ok = sw = 1;
				for (k = 0; k < 4; k++) {
					if (k == 3 && mask == 7)
						continue;
					w = wt[b.dual && b.ccs == k][y * bw + x];
					ok &= interp_half(ep[p][0][k], ep[p][1][k], w) == px[k];
					sw &= interp_half(ep[p][1][k], ep[p][0][k], w) == px[k];
				}
				t->swapped_ok += ok == 0 ? 0 : sw;
				if (!ok) {
					bad++;
					t->bad_texels++;
				}
			}
		t->bad_blocks[b.cem[p]] += bad != 0;
	}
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
	img = slurp(path, &ilen);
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
	uint32_t m, vectors = 0;
	static const uint32_t modes[] = { 2, 3, 7, 11, 14, 15 };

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
	printf("%u vectors, %u HDR texels, %u with the wrong half float, %u that swapped endpoints would also pass\n",
	       vectors, t.texels, t.bad_texels, t.swapped_ok);
	CHECK_EQ(vectors, 20);
	CHECK_EQ(t.bad_texels, 0);
	for (m = 0; m < sizeof(modes) / sizeof(modes[0]); m++) {
		printf("  mode %2u: %u partitions, %u with wrong texels\n",
		       modes[m], t.blocks[modes[m]], t.bad_blocks[modes[m]]);
		CHECK(t.blocks[modes[m]] >= 100);
		CHECK_EQ(t.bad_blocks[modes[m]], 0);
	}
}

int main(void)
{
	test_mode2();
	test_mode3();
	test_mode7();
	test_mode7_bitmodes();
	test_mode11();
	test_mode11_bitmodes();
	test_mode14();
	test_mode15();
	test_lns();
	test_vectors();
	CHECK_DONE();
}
