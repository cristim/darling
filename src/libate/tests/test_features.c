/* SPDX-License-Identifier: GPL-3.0-only */
/* Host test of at_block_get_features. Blocks are built by hand from the Khronos Data Format
 * Specification 1.4 layouts; the expected answer is the whole 64 bit word. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "AppleTextureEncoder.h"

static int failures;

static uint64_t word(unsigned ch, unsigned log2, unsigned w, unsigned h, unsigned hdr, unsigned alpha)
{
	return ch | (uint64_t)log2 << 5 | (uint64_t)w << 10 | (uint64_t)h << 22 | (uint64_t)hdr << 34 |
	    (uint64_t)alpha << 35;
}

static void check(int line, uint64_t got, uint64_t want)
{
	if (got != want) {
		printf("line %d: features %llx, want %llx\n", line, (unsigned long long)got,
		    (unsigned long long)want);
		failures++;
	}
}
#define CHECK(got, want) check(__LINE__, (got), (want))

static void put(uint8_t *blk, unsigned pos, unsigned n, uint32_t v)
{
	for (unsigned i = 0; i < n; i++, pos++)
		if (v >> i & 1)
			blk[pos >> 3] |= (uint8_t)(1u << (pos & 7));
}

/* The features of w x h texels of tightly packed blocks in a heap copy of exactly len bytes, so
 * that a read past len is an address sanitizer error. */
static uint64_t run(at_block_format_t fmt, const uint8_t *blocks, size_t len, uint32_t w, uint32_t h)
{
	uint8_t *copy = malloc(len ? len : 1);
	at_block_buffer_t buf = {copy, 0, 0};
	at_size_t v = {w, h, 1};

	memcpy(copy, blocks, len);
	uint64_t bits = at_block_get_features(fmt, &buf, v, len, NULL, 0).bits;
	free(copy);
	return bits;
}

/* ASTC void-extent block with all-ones extent; hdr selects half float colours. */
static void void_block(uint8_t blk[16], int hdr, uint16_t r, uint16_t g, uint16_t b, uint16_t a)
{
	const uint16_t c[4] = {r, g, b, a};

	memset(blk, 0xFF, 8);
	blk[0] = 0xFC;
	blk[1] = hdr ? 0xFF : 0xFD;
	for (int i = 0; i < 4; i++) {
		blk[8 + 2 * i] = (uint8_t)c[i];
		blk[9 + 2 * i] = (uint8_t)(c[i] >> 8);
	}
}

/* ASTC single partition block with a 4x4 grid of 2 bit weights and 8 bit endpoint values: every
 * texel takes the first endpoint except texel (3, 3), which takes the second. */
static void astc_block_of(uint8_t blk[16], unsigned cem, const uint8_t *v, unsigned n)
{
	memset(blk, 0, 16);
	put(blk, 0, 11, 0x42);
	put(blk, 13, 4, cem);
	for (unsigned i = 0; i < n; i++)
		put(blk, 17 + 8 * i, 8, v[i]);
	put(blk, 96, 2, 3);	/* weights are stored from bit 127 down */
}

static void test_astc(void)
{
	const at_block_format_t ldr = at_block_format_astc_4x4_ldr, hdr = at_block_format_astc_4x4_hdr;
	uint8_t b[16];

	void_block(b, 0, 0x8000, 0x8000, 0x8000, 0xFFFF);
	CHECK(run(ldr, b, 16, 4, 4), word(1, 4, 4, 4, 0, 0));
	void_block(b, 0, 0x8000, 0x8001, 0x8000, 0xFFFF);
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	void_block(b, 0, 0x8000, 0x8000, 0x8001, 0xFFFF);
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	void_block(b, 0, 0x8001, 0x8000, 0x8000, 0xFFFF);
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	void_block(b, 0, 7, 7, 7, 0xFFFF);
	/* cleared reserved bits: the HDR decoder rejects the block, so it needs 3 channels (G24) */
	b[1] = 0xF1;
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	CHECK(run(hdr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	/* the alpha that decompress reads from it (G14) is still reported */
	void_block(b, 0, 0x25B6, 0x25B6, 0x25B6, 0xC5B8);
	b[1] = 0xF1;
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 1));
	void_block(b, 0, 7, 7, 7, 0xFFFE);
	CHECK(run(ldr, b, 16, 4, 4), word(1, 4, 4, 4, 0, 1));
	/* an HDR block is reported under either block format; 0x3C00 is an opaque alpha */
	void_block(b, 1, 0x4000, 0x4000, 0x4000, 0x3C00);
	CHECK(run(ldr, b, 16, 4, 4), word(1, 4, 4, 4, 1, 0));
	CHECK(run(hdr, b, 16, 4, 4), word(1, 4, 4, 4, 1, 0));
	void_block(b, 1, 0x4000, 0x3C00, 0x4000, 0x3800);
	CHECK(run(hdr, b, 16, 4, 4), word(3, 4, 4, 4, 1, 1));
	/* an LDR block under an HDR block format is not HDR */
	void_block(b, 0, 1, 1, 1, 0xFFFF);
	CHECK(run(hdr, b, 16, 4, 4), word(1, 4, 4, 4, 0, 0));

	/* CEM 0 luminance, CEM 4 luminance alpha, CEM 8 RGB, CEM 2 HDR luminance */
	astc_block_of(b, 0, (const uint8_t[]){10, 200}, 2);
	CHECK(run(ldr, b, 16, 4, 4), word(1, 4, 4, 4, 0, 0));
	astc_block_of(b, 4, (const uint8_t[]){10, 200, 255, 0}, 4);
	CHECK(run(ldr, b, 16, 4, 4), word(1, 4, 4, 4, 0, 1));
	CHECK(run(ldr, b, 16, 3, 4), word(1, 4, 4, 4, 0, 0));
	CHECK(run(ldr, b, 16, 4, 3), word(1, 4, 4, 4, 0, 0));
	astc_block_of(b, 8, (const uint8_t[]){50, 50, 50, 50, 50, 90}, 6);
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	CHECK(run(ldr, b, 16, 3, 3), word(1, 4, 4, 4, 0, 0));
	astc_block_of(b, 2, (const uint8_t[]){10, 200}, 2);
	CHECK(run(ldr, b, 16, 4, 4), word(1, 4, 4, 4, 1, 0));

	/* an illegal block decodes as magenta */
	memset(b, 0, sizeof b);
	CHECK(run(ldr, b, 16, 4, 4), word(3, 4, 4, 4, 0, 0));
	CHECK(run(at_block_format_astc_12x10_ldr, b, 16, 12, 10), word(3, 4, 12, 10, 0, 0));
}

/* An 8x8 block of luminance 10 whose alpha drops from 255 only where grid weights are set: grid
 * column 3 or row 3, which texels below x = 5 (or y = 5) do not reach (spec 23.17). */
static void test_astc_large_block(void)
{
	const at_block_format_t fmt = at_block_format_astc_8x8_ldr;
	const uint64_t opaque = word(1, 4, 8, 8, 0, 0), alpha = word(1, 4, 8, 8, 0, 1);
	uint8_t b[16];

	astc_block_of(b, 4, (const uint8_t[]){10, 10, 255, 0}, 4);
	for (unsigned k = 3; k < 16; k += 4)	/* weight k is at bits 126 - 2k and 127 - 2k */
		put(b, 126 - 2 * k, 2, 3);
	CHECK(run(fmt, b, 16, 8, 8), alpha);
	CHECK(run(fmt, b, 16, 4, 8), opaque);
	astc_block_of(b, 4, (const uint8_t[]){10, 10, 255, 0}, 4);
	for (unsigned k = 12; k < 16; k++)
		put(b, 126 - 2 * k, 2, 3);
	CHECK(run(fmt, b, 16, 8, 8), alpha);
	CHECK(run(fmt, b, 16, 8, 4), opaque);

	/* an HDR alpha above 1.0 is not 1.0 either */
	void_block(b, 1, 0x3C00, 0x3C00, 0x3C00, 0x4000);
	CHECK(run(at_block_format_astc_4x4_hdr, b, 16, 4, 4), word(1, 4, 4, 4, 1, 1));
}

/* One BC1 block, all 16 texels of it using the same code. */
static uint64_t bc1_of(uint16_t c0, uint16_t c1, unsigned code)
{
	uint8_t b[8] = {(uint8_t)c0, (uint8_t)(c0 >> 8), (uint8_t)c1, (uint8_t)(c1 >> 8)};

	memset(b + 4, (int)(code * 0x55), 4);
	return run(at_block_format_bc1, b, 8, 4, 4);
}

/* Codes 2 and 3, grey only as the interpolation of section 18 gives it: neither endpoint is. */
static void test_bc1_interpolation(void)
{
	const uint64_t grey = word(1, 3, 4, 4, 0, 0), colour = word(3, 3, 4, 4, 0, 0);

	/* c0 > c1: (2 c0 + c1) / 3 of (15, 31, 15) and (1, 1, 1) is (31, 63, 31) / 3 */
	CHECK(bc1_of(0x7BEF, 0x0821, 2), grey);
	CHECK(bc1_of(0x7BEF, 0x0821, 3), colour);
	/* (c0 + 2 c1) / 3 of (29, 61, 29) and (1, 1, 1) is (31, 63, 31) / 3 */
	CHECK(bc1_of(0xEFBD, 0x0821, 3), grey);
	CHECK(bc1_of(0xEFBD, 0x0821, 2), colour);
	/* c0 <= c1: (c0 + c1) / 2 of (15, 31, 15) and (16, 32, 16) is (31, 63, 31) / 2 */
	CHECK(bc1_of(0x7BEF, 0x8410, 2), grey);
	/* code 3 is black, not a mix of the endpoints */
	CHECK(bc1_of(0x7BEF, 0x7BEF, 3), word(1, 3, 4, 4, 0, 1));
	/* yellow: red and green agree, blue does not */
	CHECK(bc1_of(0xFFE0, 0, 0), colour);
}

/* The features of a BC6H mode 3 block in which every texel has the first endpoint. */
static uint64_t bc6_of(at_block_format_t fmt, unsigned r, unsigned g, unsigned blue)
{
	const unsigned e[3] = {r, g, blue};
	uint8_t b[16] = {0};

	put(b, 0, 5, 3);
	for (int c = 0; c < 6; c++)
		put(b, 5 + 10 * c, 10, e[c % 3]);
	return run(fmt, b, 16, 4, 4);
}

static void test_bc6_channels(void)
{
	const uint64_t grey = word(1, 4, 4, 4, 1, 0), colour = word(3, 4, 4, 4, 1, 0);

	CHECK(bc6_of(at_block_format_bc6u, 200, 100, 100), colour);
	CHECK(bc6_of(at_block_format_bc6u, 100, 100, 200), colour);
	/* signed, 512 and 513 are -512 and -511, which both unquantize to the lowest value
	 * (section 20.2); unsigned they are two different values */
	CHECK(bc6_of(at_block_format_bc6, 512, 513, 512), grey);
	CHECK(bc6_of(at_block_format_bc6u, 512, 513, 512), colour);
}

static void test_bc(void)
{
	const at_block_format_t bc1 = at_block_format_bc1, bc2 = at_block_format_bc2,
	    bc3 = at_block_format_bc3, bc6 = at_block_format_bc6, bc7 = at_block_format_bc7;
	uint8_t b[16] = {0};

	/* BC1: black and white are the grey RGB565 colours; codes 0 to 3 in the first row */
	memcpy(b, (const uint8_t[]){0xFF, 0xFF, 0, 0, 0xE4, 0, 0, 0}, 8);
	CHECK(run(bc1, b, 8, 4, 4), word(1, 3, 4, 4, 0, 0));
	/* (16, 32, 16) is not grey: 32 / 63 != 16 / 31 */
	memcpy(b, (const uint8_t[]){0x10, 0x84, 0, 0, 0, 0, 0, 0}, 8);
	CHECK(run(bc1, b, 8, 4, 4), word(3, 3, 4, 4, 0, 0));
	/* red only, green only and blue only, each as colour 1 of texel (3, 3) */
	static const uint16_t tint[3] = {0x0800, 0x0020, 0x0001};
	for (int i = 0; i < 3; i++) {
		memcpy(b, (const uint8_t[]){0xFF, 0xFF, (uint8_t)tint[i], (uint8_t)(tint[i] >> 8), 0, 0,
		    0, 0x40}, 8);
		CHECK(run(bc1, b, 8, 4, 4), word(3, 3, 4, 4, 0, 0));
		CHECK(run(bc1, b, 8, 3, 4), word(1, 3, 4, 4, 0, 0));
		CHECK(run(bc1, b, 8, 4, 3), word(1, 3, 4, 4, 0, 0));
		/* the same tint as colour 0 */
		memcpy(b, (const uint8_t[]){(uint8_t)tint[i], (uint8_t)(tint[i] >> 8), 0, 0, 0, 0, 0, 0}, 8);
		CHECK(run(bc1, b, 8, 4, 4), word(3, 3, 4, 4, 0, 0));
	}
	/* equal colours are the three colour mode */
	memcpy(b, (const uint8_t[]){0, 0, 0, 0, 3, 0, 0, 0}, 8);
	CHECK(run(bc1, b, 8, 4, 4), word(1, 3, 4, 4, 0, 1));
	/* c0 <= c1: code 3 of texel (1, 0) is transparent black, the midpoint is grey */
	memcpy(b, (const uint8_t[]){0, 0, 0xFF, 0xFF, 0x0E, 0, 0, 0}, 8);
	CHECK(run(bc1, b, 8, 4, 4), word(1, 3, 4, 4, 0, 1));
	CHECK(run(bc1, b, 8, 1, 4), word(1, 3, 4, 4, 0, 0));
	/* c0 > c1: code 3 is a colour */
	memcpy(b, (const uint8_t[]){0xFF, 0xFF, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF}, 8);
	CHECK(run(bc1, b, 8, 4, 4), word(1, 3, 4, 4, 0, 0));

	/* BC2: c0 <= c1 has no transparent code; alpha nibbles decide, colour is at byte 8 */
	memset(b, 0xFF, 16);
	b[8] = b[9] = 0;
	CHECK(run(bc2, b, 16, 4, 4), word(1, 4, 4, 4, 0, 0));
	b[7] = 0xEF;	/* texel (3, 3) */
	CHECK(run(bc2, b, 16, 4, 4), word(1, 4, 4, 4, 0, 1));
	CHECK(run(bc2, b, 16, 3, 4), word(1, 4, 4, 4, 0, 0));
	b[7] = 0xFF;
	b[1] = 0x0F;	/* texel (3, 0) */
	CHECK(run(bc2, b, 16, 4, 1), word(1, 4, 4, 4, 0, 1));
	CHECK(run(bc2, b, 16, 3, 4), word(1, 4, 4, 4, 0, 0));
	b[9] = 0x08;
	b[12] = 0;
	CHECK(run(bc2, b, 16, 1, 1), word(3, 4, 4, 4, 0, 0));

	/* BC3: alpha endpoints, then 3 bit codes; every code in both modes, one texel */
	static const uint8_t ends[3][2] = {{255, 0}, {0, 255}, {255, 255}};
	static const uint8_t opaque[3] = {0x01, 0x82, 0xBF};	/* bit k: code k is 1.0 */
	for (int e = 0; e < 3; e++)
		for (unsigned code = 0; code < 8; code++) {
			memset(b, 0, 16);
			b[0] = ends[e][0];
			b[1] = ends[e][1];
			put(b, 16, 3, code);
			CHECK(run(bc3, b, 16, 1, 1), word(1, 4, 4, 4, 0, !(opaque[e] >> code & 1)));
		}
	memset(b, 0, 16);
	b[0] = 255;
	put(b, 16 + 3 * 15, 3, 1);
	CHECK(run(bc3, b, 16, 4, 4), word(1, 4, 4, 4, 0, 1));
	CHECK(run(bc3, b, 16, 4, 3), word(1, 4, 4, 4, 0, 0));
	b[9] = 0x08;
	CHECK(run(bc3, b, 16, 4, 3), word(3, 4, 4, 4, 0, 0));
	memset(b, 0, 16);
	b[0] = 255;
	put(b, 16 + 3 * 3, 3, 1);	/* texel (3, 0) */
	CHECK(run(bc3, b, 16, 4, 1), word(1, 4, 4, 4, 0, 1));
	CHECK(run(bc3, b, 16, 3, 4), word(1, 4, 4, 4, 0, 0));

	/* BC6H mode 3: 10 bit endpoints R0 G0 B0 R1 G1 B1 from bit 5, indices from bit 65 */
	memset(b, 0, 16);
	put(b, 0, 5, 3);
	for (int c = 0; c < 6; c++)
		put(b, 5 + 10 * c, 10, 100);
	CHECK(run(bc6, b, 16, 4, 4), word(1, 4, 4, 4, 1, 0));
	CHECK(run(at_block_format_bc6u, b, 16, 4, 4), word(1, 4, 4, 4, 1, 0));
	put(b, 45, 10, 1023);	/* G1, reached by texel (3, 3) only */
	put(b, 124, 4, 15);
	CHECK(run(bc6, b, 16, 4, 4), word(3, 4, 4, 4, 1, 0));
	CHECK(run(bc6, b, 16, 3, 3), word(1, 4, 4, 4, 1, 0));

	/* BC7: the mode is the number of zeros below the first one bit; 0 is reserved */
	for (unsigned mode = 0; mode <= 8; mode++) {
		memset(b, 0, 16);
		b[0] = (uint8_t)(mode < 8 ? 1u << mode : 0);
		CHECK(run(bc7, b, 16, 4, 4), word(3, 4, 4, 4, 0, mode >= 4));
	}

	/* BC4 and BC5 need no scan: the format fixes the answer */
	memset(b, 0x5A, 16);
	CHECK(run(at_block_format_bc4, b, 8, 4, 4), word(1, 3, 4, 4, 0, 0));
	CHECK(run(at_block_format_bc4s, b, 8, 4, 4), word(1, 3, 4, 4, 1, 0));
	CHECK(run(at_block_format_bc5, b, 16, 4, 4), word(2, 4, 4, 4, 0, 0));
	CHECK(run(at_block_format_bc5s, b, 16, 4, 4), word(2, 4, 4, 4, 1, 0));
}

static void test_null_and_formats(void)
{
	/* channels, hdr, alpha of BC1 to BC7 */
	static const uint8_t bc[10][3] = {{3, 0, 1}, {3, 0, 1}, {3, 0, 1}, {1, 0, 0}, {1, 1, 0},
	    {2, 0, 0}, {2, 1, 0}, {3, 1, 0}, {3, 1, 0}, {3, 0, 1}};
	static const uint8_t dim[14][2] = {{4, 4}, {5, 4}, {5, 5}, {6, 5}, {6, 6}, {8, 5}, {8, 6},
	    {8, 8}, {10, 5}, {10, 6}, {10, 8}, {10, 10}, {12, 10}, {12, 12}};
	const at_size_t v = {24, 24, 1};

	for (at_block_format_t f = 0; f <= at_block_format_count; f++) {
		uint64_t want = 0;
		size_t need = 0, out = 99;
		if ((f >= 1 && f <= 14) || (f >= 17 && f <= 30)) {
			const uint8_t *d = dim[(f - 1) % 16];
			want = word(3, 4, d[0], d[1], 1, 1);
			need = 16u * ((24 + d[0] - 1) / d[0]) * ((24 + d[1] - 1) / d[1]);
		} else if (f >= at_block_format_bc1 && f < at_block_format_count) {
			const uint8_t *e = bc[f - at_block_format_bc1];
			unsigned log2 = f == at_block_format_bc1 || f == at_block_format_bc4 ||
			    f == at_block_format_bc4s ? 3 : 4;
			want = word(e[0], log2, 4, 4, e[1], e[2]);
			need = 36u << log2;
		}
		CHECK(at_block_get_features(f, NULL, v, 0, &out, 0).bits, want);
		CHECK(out, need);
		at_block_buffer_t no_blocks = {NULL, 0, 0};
		CHECK(at_block_get_features(f, &no_blocks, v, 1u << 20, NULL, ~0ull).bits, want);
	}
}

static void test_sizes_and_strides(void)
{
	const at_block_format_t fmt = at_block_format_astc_4x4_ldr;
	const uint64_t grey = word(1, 4, 4, 4, 0, 0), colour = word(3, 4, 4, 4, 0, 0),
	    guessed = word(3, 4, 4, 4, 1, 1);
	/* 2 x 2 blocks in 2 slices, rows 48 and slices 112 bytes apart: 112 + 48 + 32 bytes */
	uint8_t *mem = malloc(192);
	at_block_buffer_t buf = {mem, 48, 112};
	const at_size_t v = {8, 8, 2};
	size_t out = 0;

	memset(mem, 0, 192);	/* padding is illegal ASTC data: reading it would report 3 channels */
	for (int z = 0; z < 2; z++)
		for (int y = 0; y < 2; y++)
			for (int x = 0; x < 2; x++)
				void_block(mem + 112 * z + 48 * y + 16 * x, 0, 5, 5, 5, 0xFFFF);
	CHECK(at_block_get_features(fmt, &buf, v, 192, &out, 0).bits, grey);
	CHECK(out, 192);
	CHECK(buf.rowBytes, 48);
	CHECK(buf.sliceBytes, 112);
	void_block(mem + 176, 0, 5, 6, 5, 0xFFFF);	/* the last block */
	CHECK(at_block_get_features(fmt, &buf, v, 192, &out, 0).bits, colour);
	/* one byte short: the last block is not read, the full size is still reported */
	out = 0;
	CHECK(at_block_get_features(fmt, &buf, v, 191, &out, 0).bits, grey);
	CHECK(out, 192);
	/* not even one block: nothing is read, the answer is the guess */
	CHECK(at_block_get_features(fmt, &buf, v, 15, &out, 0).bits, guessed);
	CHECK(at_block_get_features(fmt, &buf, v, 0, &out, 0).bits, guessed);
	CHECK(out, 192);
	free(mem);

	/* a zero stride is inferred and written back; a given one is kept */
	uint8_t packed[64];
	for (int i = 0; i < 4; i++)
		void_block(packed + 16 * i, 0, 5, 5, 5, 0xFFFF);
	at_block_buffer_t zero = {packed, 0, 0};
	const at_size_t odd = {5, 7, 1};
	CHECK(at_block_get_features(fmt, &zero, odd, 64, &out, 0).bits, grey);
	CHECK(zero.rowBytes, 32);
	CHECK(zero.sliceBytes, 64);
	CHECK(out, 64);
	at_block_buffer_t wide = {NULL, 160, 0};
	at_block_get_features(fmt, &wide, odd, 0, &out, 0);
	CHECK(wide.rowBytes, 160);
	CHECK(wide.sliceBytes, 320);
	CHECK(out, 192);

	/* an empty image reads nothing */
	const at_size_t empty[3] = {{0, 4, 1}, {4, 0, 1}, {4, 4, 0}};
	for (int i = 0; i < 3; i++) {
		at_block_buffer_t e = {packed, 0, 0};
		out = 99;
		CHECK(at_block_get_features(fmt, &e, empty[i], 64, &out, 0).bits, guessed);
		CHECK(out, 0);
	}

	/* no texels need no bytes, whatever the strides say */
	const at_size_t none[3] = {{0, 8, 1}, {8, 0, 1}, {8, 8, 0}};
	for (int i = 0; i < 3; i++) {
		at_block_buffer_t e = {packed, 48, 112};
		out = 99;
		CHECK(at_block_get_features(fmt, &e, none[i], 64, &out, 0).bits, guessed);
		CHECK(out, 0);
	}

	/* a given row stride is used even where it is as small as one block: two rows of one BC1
	 * block, 16 bytes apart, with a yellow block in the padding between them */
	uint8_t gap[24] = {[8] = 0xE0, [9] = 0xFF};
	at_block_buffer_t g = {gap, 16, 0};
	const at_size_t tall = {4, 8, 1};
	CHECK(at_block_get_features(at_block_format_bc1, &g, tall, 24, &out, 0).bits,
	    word(1, 3, 4, 4, 0, 0));
	CHECK(out, 24);
	CHECK(g.rowBytes, 16);
	CHECK(g.sliceBytes, 32);
	gap[16] = 0xE0;
	gap[17] = 0xFF;
	CHECK(at_block_get_features(at_block_format_bc1, &g, tall, 24, &out, 0).bits,
	    word(3, 3, 4, 4, 0, 0));

	/* the part of the second block beyond validSize does not count, along x and along y */
	uint8_t two[32];
	astc_block_of(two, 4, (const uint8_t[]){10, 10, 255, 255}, 4);
	astc_block_of(two + 16, 4, (const uint8_t[]){10, 10, 255, 0}, 4);
	CHECK(run(fmt, two, 32, 7, 4), grey);
	CHECK(run(fmt, two, 32, 8, 3), grey);
	CHECK(run(fmt, two, 32, 8, 4), word(1, 4, 4, 4, 0, 1));
	CHECK(run(fmt, two, 32, 4, 7), grey);
	CHECK(run(fmt, two, 32, 3, 8), grey);
	CHECK(run(fmt, two, 32, 4, 8), word(1, 4, 4, 4, 0, 1));

	/* a size beyond size_t saturates and stops at the buffer */
	const at_size_t huge = {UINT32_MAX, UINT32_MAX, UINT32_MAX};
	uint8_t *one = malloc(16);
	void_block(one, 0, 5, 5, 5, 0xFFFF);
	at_block_buffer_t h = {one, 0, 0};
	CHECK(at_block_get_features(fmt, &h, huge, 16, &out, 0).bits, grey);
	CHECK(out, SIZE_MAX);
	const at_size_t deep = {4, 4, 2};
	at_block_buffer_t far = {one, 16, SIZE_MAX - 8};
	CHECK(at_block_get_features(fmt, &far, deep, 16, &out, 0).bits, grey);
	CHECK(out, SIZE_MAX);
	free(one);
}

static void test_random(void)
{
	uint64_t x = 0x9E3779B97F4A7C15ull;
	uint8_t b[64];

	for (int i = 0; i < 20000; i++) {
		for (int k = 0; k < 64; k++) {
			x ^= x << 13;
			x ^= x >> 7;
			x ^= x << 17;
			b[k] = (uint8_t)x;
		}
		at_block_format_t f = x % at_block_format_count;
		run(f, b, x >> 8 & 63, 1 + (x >> 16) % 24, 1 + (x >> 24) % 24);
	}
}

int main(void)
{
	test_astc();
	test_astc_large_block();
	test_bc();
	test_bc1_interpolation();
	test_bc6_channels();
	test_null_and_formats();
	test_sizes_and_strides();
	test_random();
	printf("%d failures\n", failures);
	return failures != 0;
}
