/* SPDX-License-Identifier: GPL-3.0-only */
/* at_encoder_compress_texels for BC1, BC4, BC5 and BC7. Blocks are checked through
 * at_encoder_decompress_texels, whose decoders have their own known-answer tests. The argument is
 * floors.tsv, the PSNR floors of the smooth images. */
#include <math.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/texel.h"
#include "../src/encoder.h"

#define BC1 at_block_format_bc1
#define BC4 at_block_format_bc4
#define BC5 at_block_format_bc5
#define BC7 at_block_format_bc7
#define RGBA8 at_texel_format_rgba8_unorm
#define STRAIGHT at_alpha_not_premultiplied
#define OPAQUE at_alpha_opaque

static const at_block_format_t formats[] = {BC1, BC4, BC5, BC7};
static const char *const format_name[] = {"bc1", "bc4", "bc5", "bc7"};

static size_t block_size(at_block_format_t b)
{
	return ate_block_info(b)->bytes;
}

static struct at_encoder make(at_texel_format_t t, at_alpha_t ta, at_block_format_t b, at_alpha_t ba)
{
	struct at_encoder e;
	memset(&e, 0, sizeof e);
	CHECK(ate_config_init(&e.cfg, t, ta, b, ba, NULL));
	return e;
}

/* tight buffers */
static float compress(struct at_encoder *e, const void *tex, uint32_t w, uint32_t h, void *blocks,
    float threshold, at_flags_t flags)
{
	at_texel_region_t src = {(void *)tex, {w, h, 1}, 0, 0};
	at_block_buffer_t dst = {blocks, 0, 0};
	return at_encoder_compress_texels(e, &src, &dst, threshold, flags);
}

static void decompress(at_block_format_t b, at_alpha_t ba, const void *blocks, uint32_t w, uint32_t h,
    at_texel_format_t t, void *tex, at_flags_t flags)
{
	struct at_encoder e = make(t, ba, b, ba);
	at_block_buffer_t src = {(void *)blocks, 0, 0};
	at_texel_region_t dst = {tex, {w, h, 1}, 0, 0};
	CHECK_EQ(at_encoder_decompress_texels(&e, &src, &dst, flags), at_error_success);
}

static uint32_t random_bits(uint32_t *state)
{
	*state = *state * 1664525u + 1013904223u;
	return *state >> 16;
}

static void noise(uint8_t *p, size_t n, uint32_t seed)
{
	for (size_t i = 0; i < n; i++)
		p[i] = (uint8_t)random_bits(&seed);
}

/* ---- first use from several threads (must run before anything else encodes) ---- */

#define THREADS 8

static uint8_t shared_image[16 * 16 * 4];
static uint8_t thread_blocks[THREADS][4][16 * 16];

/* CHECK is not thread safe, so the encoders are made without it */
static void *encode_all(void *arg)
{
	uint8_t(*out)[16 * 16] = arg;
	for (int f = 0; f < 4; f++) {
		struct at_encoder e = {0};
		ate_config_init(&e.cfg, RGBA8, OPAQUE, formats[f], OPAQUE, NULL);
		compress(&e, shared_image, 16, 16, out[f], 0, at_flags_skip_error_calculation);
	}
	return NULL;
}

static void test_threads(void)
{
	pthread_t thread[THREADS];
	static uint8_t alone[4][16 * 16];

	noise(shared_image, sizeof shared_image, 1);
	for (int i = 0; i < THREADS; i++)
		CHECK_EQ(pthread_create(&thread[i], NULL, encode_all, thread_blocks[i]), 0);
	for (int i = 0; i < THREADS; i++)
		pthread_join(thread[i], NULL);
	encode_all(alone);
	for (int i = 0; i < THREADS; i++)
		CHECK(memcmp(thread_blocks[i], alone, sizeof alone) == 0);
}

/* ---- PSNR floors and the returned error ---- */

#define SIDE 64

enum image { GRADIENT, LUMA, ALPHA, IMAGES };
static const char *const image_name[] = {"gradient", "luma", "alpha"};

static void draw(enum image kind, uint8_t *p)
{
	for (int y = 0; y < SIDE; y++)
		for (int x = 0; x < SIDE; x++, p += 4) {
			p[0] = (uint8_t)(x * 255 / (SIDE - 1)); /* uneven steps: not exact in BC4 */
			p[1] = (uint8_t)(y * 255 / (SIDE - 1));
			p[2] = (uint8_t)(255 - (x + y) * 2);
			p[3] = 255;
			if (kind == LUMA)
				p[0] = p[1] = p[2] = (uint8_t)lround(128 + 100 * sin(x / 9.0) * cos(y / 13.0));
			if (kind == ALPHA)
				p[3] = (uint8_t)((x + y) * 2);
		}
}

static unsigned stored_channels(at_block_format_t b, at_alpha_t ba)
{
	return b == BC4 ? 1 : b == BC5 ? 2 : ba == OPAQUE ? 3 : 4;
}

/* The mean squared error of the decoded blocks against the straight alpha image as the block alpha
 * type sees it (composited over black when opaque), over the w x h texels at (x0, y0). */
static double mse_of(const uint8_t *image, const uint16_t *decoded, uint32_t stride, uint32_t x0,
    uint32_t y0, uint32_t w, uint32_t h, at_block_format_t b, at_alpha_t ba)
{
	unsigned channels = stored_channels(b, ba);
	double sum = 0;
	for (uint32_t y = y0; y < y0 + h; y++)
		for (uint32_t x = x0; x < x0 + w; x++) {
			const uint8_t *in = image + (y * stride + x) * 4;
			for (unsigned c = 0; c < channels; c++) {
				double want = in[c] / 255.0;
				if (ba == OPAQUE)
					want *= in[3] / 255.0;
				double d = decoded[(y * stride + x) * 4 + c] / 65535.0 - want;
				sum += d * d;
			}
		}
	return sum / ((double)w * h * channels);
}

static double psnr(double mse)
{
	return mse > 0 ? -10 * log10(mse) : 200;
}

static double floor_of(const char *path, const char *format, const char *image)
{
	FILE *f = fopen(path, "r");
	char line[256], a[32], b[32];
	double measured, floor_db = 1000; /* no row: fail */

	if (!f)
		return floor_db;
	while (fgets(line, sizeof line, f)) {
		double value;
		if (sscanf(line, "%31s %31s %lf %lf", a, b, &measured, &value) == 4 && !strcmp(a, format) &&
		    !strcmp(b, image))
			floor_db = value;
	}
	fclose(f);
	return floor_db;
}

/* the most significant bit of the first end point (BC7: of mode 1 and mode 6, bit 13) */
static void flip_endpoint_msb(at_block_format_t b, uint8_t *blk)
{
	if (b == BC1)
		blk[1] ^= 0x80;
	else if (b == BC7)
		blk[1] ^= 0x20;
	else
		blk[0] ^= 0x80;
}

static void test_floors(const char *path)
{
	static uint8_t image[SIDE * SIDE * 4], blocks[SIDE / 4 * SIDE / 4 * 16];
	static uint16_t decoded[SIDE * SIDE * 4];

	for (int f = 0; f < 4; f++)
		for (int k = 0; k < IMAGES; k++) {
			at_block_format_t b = formats[f];
			/* only BC7 stores an alpha ramp */
			at_alpha_t ba = k == ALPHA && b == BC7 ? STRAIGHT : OPAQUE;
			struct at_encoder e = make(RGBA8, STRAIGHT, b, ba);

			draw(k, image);
			float got = compress(&e, image, SIDE, SIDE, blocks, 0, 0);
			decompress(b, ba, blocks, SIDE, SIDE, at_texel_format_rgba16_unorm, decoded, 0);
			double mse = mse_of(image, decoded, SIDE, 0, 0, SIDE, SIDE, b, ba);
			double floor_db = floor_of(path, format_name[f], image_name[k]);

			printf("psnr\t%s\t%s\t%.2f\n", format_name[f], image_name[k], psnr(mse));
			CHECK(psnr(mse) >= floor_db);
			CHECK(fabs(got - mse) < 1e-6);

			/* the floor is tight enough to see one corrupted end point */
			if (k == GRADIENT) {
				flip_endpoint_msb(b, blocks + (5 * SIDE / 4 + 5) * block_size(b));
				decompress(b, ba, blocks, SIDE, SIDE, at_texel_format_rgba16_unorm, decoded, 0);
				CHECK(psnr(mse_of(image, decoded, SIDE, 20, 20, 4, 4, b, ba)) < floor_db);
			}
		}
}

/* ---- geometry: flip, slices, strides, edges ---- */

#define W 10
#define H 7
#define BX 3
#define BY 2

static void test_flip_and_edges(void)
{
	uint8_t image[H][W][4], flipped[H][W][4], padded[BY * 4][BX * 4][4];
	uint8_t a[BY * BX * 16], b[BY * BX * 16];

	noise(&image[0][0][0], sizeof image, 2);
	for (int y = 0; y < H; y++)
		memcpy(flipped[y], image[H - 1 - y], sizeof flipped[y]);
	for (int y = 0; y < BY * 4; y++)
		for (int x = 0; x < BX * 4; x++)
			memcpy(padded[y][x], image[y < H ? y : H - 1][x < W ? x : W - 1], 4);

	for (int f = 0; f < 4; f++) {
		struct at_encoder e = make(RGBA8, OPAQUE, formats[f], OPAQUE);
		size_t len = BY * BX * block_size(formats[f]);

		float plain = compress(&e, flipped, W, H, a, 0, 0);
		float flip = compress(&e, image, W, H, b, 0, at_flags_flip_texel_region_vertically);
		CHECK(memcmp(a, b, len) == 0);
		CHECK(plain == flip);

		/* the replicated texels are encoded but not counted in the error */
		float cut = compress(&e, image, W, H, a, 0, 0);
		float whole = compress(&e, padded, BX * 4, BY * 4, b, 0, 0);
		CHECK(memcmp(a, b, len) == 0);
		CHECK(cut > 0 && cut != whole);

		uint16_t decoded[H][W][4];
		decompress(formats[f], OPAQUE, a, W, H, at_texel_format_rgba16_unorm, decoded, 0);
		unsigned channels = stored_channels(formats[f], OPAQUE);
		double sum = 0;
		for (int y = 0; y < H; y++)
			for (int x = 0; x < W; x++)
				for (unsigned c = 0; c < channels; c++) {
					double d = decoded[y][x][c] / 65535.0 - image[y][x][c] / 255.0;
					sum += d * d;
				}
		CHECK(fabs(cut - sum / (W * H * channels)) < 1e-6);
	}
}

#define SLICES 3
#define TROW (W * 4 + 12)
#define TSLICE (TROW * H + 20)

static void test_slices_and_strides(void)
{
	uint8_t image[SLICES][H][W][4];
	noise(&image[0][0][0][0], sizeof image, 3);

	for (int f = 0; f < 4; f++)
		for (int flip = 0; flip < 2; flip++) {
			at_flags_t flags = flip ? at_flags_flip_texel_region_vertically : 0;
			struct at_encoder e = make(RGBA8, OPAQUE, formats[f], OPAQUE);
			size_t len = BY * BX * block_size(formats[f]);
			size_t brow = BX * block_size(formats[f]) + 16, bslice = brow * BY + 32;
			/* exactly the bytes the layout needs */
			size_t tlen = TSLICE * (SLICES - 1) + TROW * (H - 1) + W * 4;
			size_t blen = bslice * (SLICES - 1) + brow * (BY - 1) + BX * block_size(formats[f]);
			uint8_t *tex = malloc(tlen), *blocks = malloc(blen), *tight = malloc(SLICES * len);
			uint8_t one[SLICES][BY * BX * 16];
			float each = 0;

			memset(tex, 0x5A, tlen);
			memset(blocks, 0xA5, blen);
			for (int z = 0; z < SLICES; z++) {
				for (int y = 0; y < H; y++)
					memcpy(tex + z * TSLICE + y * TROW, image[z][y], W * 4);
				each += compress(&e, image[z], W, H, one[z], 0, flags);
			}

			at_texel_region_t region = {tex, {W, H, SLICES}, TROW, TSLICE};
			at_block_buffer_t wide = {blocks, brow, bslice}, packed = {tight, 0, 0};
			float got = at_encoder_compress_texels(&e, &region, &wide, 0, flags);
			CHECK(fabsf(got - each / SLICES) < 1e-6f);
			at_texel_region_t whole = {image, {W, H, SLICES}, 0, 0};
			CHECK(at_encoder_compress_texels(&e, &whole, &packed, 0, flags) == got);
			size_t stray = 0;
			for (size_t i = 0; i < blen; i++)
				if (i % bslice >= brow * BY || i % bslice % brow >= BX * block_size(formats[f]))
					stray += blocks[i] != 0xA5;
			CHECK_EQ(stray, 0);
			for (int z = 0; z < SLICES; z++) {
				for (int by = 0; by < BY; by++)
					CHECK(memcmp(blocks + z * bslice + by * brow, one[z] + by * len / BY, len / BY) == 0);
				CHECK(memcmp(tight + z * len, one[z], len) == 0);
			}

			/* decompress of several slices: each is what decompressing it alone gives */
			uint8_t out[SLICES][H][W][4], alone[H][W][4];
			at_texel_region_t all = {out, {W, H, SLICES}, 0, 0};
			CHECK_EQ(at_encoder_decompress_texels(&e, &wide, &all, flags), at_error_success);
			for (int z = 0; z < SLICES; z++) {
				decompress(formats[f], OPAQUE, one[z], W, H, RGBA8, alone, flags);
				CHECK(memcmp(out[z], alone, sizeof alone) == 0);
			}
			free(tex);
			free(blocks);
			free(tight);
		}
}

static void test_one_texel_and_channels(void)
{
	for (int f = 0; f < 4; f++) {
		uint8_t *in = malloc(4), *out = malloc(4), *blk = malloc(block_size(formats[f]));
		struct at_encoder e = make(RGBA8, OPAQUE, formats[f], OPAQUE);
		memcpy(in, (uint8_t[4]){200, 30, 90, 255}, 4);
		float mse = compress(&e, in, 1, 1, blk, 0, 0);
		CHECK(mse >= 0 && mse < 1e-4f);
		decompress(formats[f], OPAQUE, blk, 1, 1, RGBA8, out, 0);
		CHECK(abs(out[0] - 200) <= 4);
		if (formats[f] != BC4)
			CHECK(abs(out[1] - 30) <= 4); /* red and green are not swapped */
		if (formats[f] == BC1 || formats[f] == BC7)
			CHECK(abs(out[2] - 90) <= 4);
		CHECK_EQ(out[3], 255); /* also BC7's opaque alpha is exact */
		free(in);
		free(out);
		free(blk);
	}
}

int main(int argc, char **argv)
{
	test_threads();
	test_floors(argc > 1 ? argv[1] : "floors.tsv");
	test_flip_and_edges();
	test_slices_and_strides();
	test_one_texel_and_channels();
	CHECK_DONE();
}
