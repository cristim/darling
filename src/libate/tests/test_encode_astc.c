/* SPDX-License-Identifier: GPL-3.0-only */
/* at_encoder_compress_texels for ASTC 4x4 and 8x8 LDR. Blocks are checked through
 * at_encoder_decompress_texels, whose decoder has its own known-answer tests. The argument is
 * floors.tsv, the PSNR floors of the smooth images. */
#include <pthread.h>
#include <stdlib.h>

#include "encode_check.h"

#define ASTC4 at_block_format_astc_4x4_ldr
#define ASTC8 at_block_format_astc_8x8_ldr
static const at_block_format_t formats[] = {ASTC4, ASTC8};
static const char *const format_name[] = {"astc4x4", "astc8x8"};

#define RGBA16 at_texel_format_rgba16_unorm
#define SRGB at_flags_srgb_linear_texels

/* ---- first use from several threads, ASTC and BC (must run before anything else encodes) ---- */

#define THREADS 8

/* format, level (a threshold of 1 keeps the fast blocks), flags */
static const struct {
	at_block_format_t format;
	float threshold;
	at_flags_t flags;
} jobs[] = {
	{ASTC4, 0, 0}, {ASTC8, 0, 0}, {ASTC4, 1, 0}, {ASTC8, 1, 0}, {ASTC4, 1, SRGB},
	{ASTC8, 0, SRGB}, {ASTC4, 1, at_flags_weight_channels_equally}, {at_block_format_bc1, 0, 0},
	{at_block_format_bc4, 0, 0}, {at_block_format_bc5, 0, 0}, {at_block_format_bc7, 0, 0},
};
#define JOBS (sizeof jobs / sizeof *jobs)

static uint8_t shared_image[16 * 16 * 4];
static uint8_t thread_blocks[THREADS][JOBS][16 * 16];

/* CHECK is not thread safe, so the encoders are made without it */
static void *encode_all(void *arg)
{
	uint8_t(*out)[16 * 16] = arg;
	for (unsigned j = 0; j < JOBS; j++) {
		struct at_encoder e = {0};
		ate_config_init(&e.cfg, RGBA8, OPAQUE, jobs[j].format, OPAQUE, NULL);
		compress(&e, shared_image, 16, 16, out[j], jobs[j].threshold, jobs[j].flags);
	}
	return NULL;
}

static void test_threads(void)
{
	pthread_t thread[THREADS];
	static uint8_t alone[JOBS][16 * 16];

	noise(shared_image, sizeof shared_image, 1);
	/* more than the contexts of one configuration, twice */
	for (int round = 0; round < 2; round++) {
		pthread_t more[THREADS];
		static uint8_t extra[THREADS][JOBS][16 * 16];
		memset(thread_blocks, 0, sizeof thread_blocks);
		for (int i = 0; i < THREADS; i++) {
			CHECK_EQ(pthread_create(&thread[i], NULL, encode_all, thread_blocks[i]), 0);
			CHECK_EQ(pthread_create(&more[i], NULL, encode_all, extra[i]), 0);
		}
		for (int i = 0; i < THREADS; i++) {
			pthread_join(thread[i], NULL);
			pthread_join(more[i], NULL);
		}
		encode_all(alone);
		for (int i = 0; i < THREADS; i++) {
			CHECK(memcmp(thread_blocks[i], alone, sizeof alone) == 0);
			CHECK(memcmp(extra[i], alone, sizeof alone) == 0);
		}
	}
}

/* ---- PSNR floors and the returned error ---- */

static void test_floors(const char *path)
{
	static uint8_t image[SIDE * SIDE * 4], blocks[SIDE / 4 * SIDE / 4 * 16];
	static uint16_t decoded[SIDE * SIDE * 4];

	for (int f = 0; f < 2; f++)
		for (int k = 0; k < IMAGES; k++) {
			at_block_format_t b = formats[f];
			uint32_t dim = ate_block_info(b)->width, at = 2 * dim;
			at_alpha_t ba = k == ALPHA ? STRAIGHT : OPAQUE;
			struct at_encoder e = make(RGBA8, STRAIGHT, b, ba);

			draw(k, image);
			float got = compress(&e, image, SIDE, SIDE, blocks, 0, 0);
			decompress(b, ba, blocks, SIDE, SIDE, RGBA16, decoded, 0);
			double mse = mse_of(image, decoded, SIDE, 0, 0, SIDE, SIDE, b, ba);
			double floor_db = floor_of(path, format_name[f], image_name[k]);

			printf("psnr\t%s\t%s\t%.2f\n", format_name[f], image_name[k], psnr(mse));
			CHECK(psnr(mse) >= floor_db);
			CHECK(fabs(got - mse) < 1e-6);

			/* The floor is tight enough to see one corrupted end point: bit 24 is the top
			 * bit of an 8-bit first end point of a one partition block, and belongs to
			 * the end points in every other coding too. */
			if (k == GRADIENT) {
				blocks[(2 * (SIDE / dim) + 2) * 16 + 3] ^= 0x01;
				decompress(b, ba, blocks, SIDE, SIDE, RGBA16, decoded, 0);
				CHECK(psnr(mse_of(image, decoded, SIDE, at, at, dim, dim, b, ba)) < floor_db);
			}
		}
}

/* ---- channels, solid colours and alpha ---- */

static void test_channels(void)
{
	for (int f = 0; f < 2; f++) {
		uint8_t *in = malloc(4), *out = malloc(4), *blk = malloc(16), other[16];
		struct at_encoder e = make(RGBA8, STRAIGHT, formats[f], STRAIGHT);
		struct at_encoder bgra = make(at_texel_format_bgra8_unorm, STRAIGHT, formats[f], STRAIGHT);

		memcpy(in, (uint8_t[4]){200, 30, 90, 160}, 4);
		float mse = compress(&e, in, 1, 1, blk, 0, 0);
		CHECK(mse >= 0 && mse < 1e-4f);
		decompress(formats[f], STRAIGHT, blk, 1, 1, RGBA8, out, 0);
		for (int c = 0; c < 4; c++)
			CHECK(abs(out[c] - in[c]) <= 2);
		compress(&bgra, (uint8_t[4]){90, 30, 200, 160}, 1, 1, other, 0, 0);
		CHECK(memcmp(blk, other, 16) == 0);
		free(in);
		free(out);
		free(blk);
	}
}

/* Solid black, white and transparent black come back exactly, and whatever is opaque, by its texels
 * or by the block alpha, decodes to alpha 255 exactly. */
static void test_solid_and_opaque(void)
{
	enum { N = 32 };
	static uint8_t image[N * N * 4], out[N * N * 4], blocks[N / 4 * N / 4 * 16];
	static const uint8_t solid[][4] = {{0, 0, 0, 255}, {255, 255, 255, 255}, {0, 0, 0, 0}};

	for (int f = 0; f < 2; f++)
		for (int level = 0; level < 2; level++) {
			for (int k = 0; k < 3; k++) {
				struct at_encoder e = make(RGBA8, STRAIGHT, formats[f], STRAIGHT);
				for (int i = 0; i < N * N; i++)
					memcpy(image + i * 4, solid[k], 4);
				CHECK(compress(&e, image, N, N, blocks, (float)level, 0) == 0);
				decompress(formats[f], STRAIGHT, blocks, N, N, RGBA8, out, 0);
				CHECK(memcmp(out, image, sizeof image) == 0);
			}
			/* noise, then a ramp: opaque texels, then opaque block alpha over any */
			for (int k = 0; k < 4; k++) {
				at_alpha_t ba = k < 2 ? STRAIGHT : OPAQUE;
				struct at_encoder e = make(RGBA8, STRAIGHT, formats[f], ba);
				noise(image, sizeof image, 7);
				for (int i = 0; i < N * N; i++) {
					uint8_t *p = image + i * 4;
					if (k % 2) {
						p[0] = (uint8_t)(i % N * 8);
						p[1] = (uint8_t)(i / N * 8);
						p[2] = 40;
					}
					if (k < 2)
						p[3] = 255;
				}
				compress(&e, image, N, N, blocks, (float)level, 0);
				decompress(formats[f], STRAIGHT, blocks, N, N, RGBA8, out, 0);
				size_t clear = 0;
				for (size_t i = 3; i < sizeof out; i += 4)
					clear += out[i] != 255;
				CHECK_EQ(clear, 0);
			}
		}
}

/* Each pair of alpha types stores the texel the alpha conversion gives. */
static void test_alpha_types(void)
{
	const float background[3] = {0.2f, 0.4f, 0.6f};
	const uint8_t in[4] = {120, 60, 30, 128};

	for (int f = 0; f < 2; f++)
		for (at_alpha_t ta = 0; ta < at_alpha_count; ta++)
			for (at_alpha_t ba = 0; ba < at_alpha_count; ba++) {
				struct at_encoder e = make(RGBA8, ta, formats[f], ba);
				uint8_t blk[16], out[4];
				float want[4];

				CHECK(ate_config_init(&e.cfg, RGBA8, ta, formats[f], ba, background));
				float mse = compress(&e, in, 1, 1, blk, 0, 0);
				CHECK(mse >= 0 && mse < 1e-4f);
				ate_texel_unpack(RGBA8, in, 1, want);
				ate_alpha_convert(want, 1, ta, ba, background, true);
				decompress(formats[f], ba, blk, 1, 1, RGBA8, out, 0);
				for (int c = 0; c < 4; c++)
					CHECK(fabsf(out[c] / 255.0f - want[c]) <= 2.0f / 255);
			}
}

int main(int argc, char **argv)
{
	test_threads();
	test_floors(argc > 1 ? argv[1] : "floors.tsv");
	test_channels();
	test_solid_and_opaque();
	test_alpha_types();
	CHECK_DONE();
}
