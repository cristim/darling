/* SPDX-License-Identifier: GPL-3.0-only */
/* at_encoder_compress_texels for ASTC 4x4 and 8x8 LDR. Blocks are checked through
 * at_encoder_decompress_texels, whose decoder has its own known-answer tests. The argument is
 * floors.tsv, the PSNR floors of the smooth images. */
#define _POSIX_C_SOURCE 200112L /* pthread_barrier_t */
#include <pthread.h>
#include <stdlib.h>
#include <unistd.h>

#include "astcenc.h"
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

/* ---- contexts: failed creation, and children that share the tables of the first ---- */

/* The link wraps astcenc_context_alloc: contexts_left more creations succeed, a negative number
 * any. libate creates contexts under its lock. */
static int contexts_left = -1, contexts_refused;

enum astcenc_error __real_astcenc_context_alloc(const struct astcenc_config *config,
    unsigned int thread_count, struct astcenc_context **context,
    const struct astcenc_context *parent);
enum astcenc_error __wrap_astcenc_context_alloc(const struct astcenc_config *config,
    unsigned int thread_count, struct astcenc_context **context,
    const struct astcenc_context *parent);

enum astcenc_error __wrap_astcenc_context_alloc(const struct astcenc_config *config,
    unsigned int thread_count, struct astcenc_context **context,
    const struct astcenc_context *parent)
{
	if (!contexts_left) {
		contexts_refused++;
		return ASTCENC_ERR_OUT_OF_MEM;
	}
	if (contexts_left > 0)
		contexts_left--;
	return __real_astcenc_context_alloc(config, thread_count, context, parent);
}

static uint8_t noisy[SIDE * SIDE * 4];

/* a configuration no other thread test uses, so that its pool starts empty */
static float encode_refused(void *blocks)
{
	struct at_encoder e = {0};
	ate_config_init(&e.cfg, RGBA8, OPAQUE, ASTC4, OPAQUE, NULL);
	return compress(&e, noisy, SIDE, SIDE, blocks, 0, SRGB | at_flags_weight_channels_equally);
}

static pthread_barrier_t refused_start;
static float refused_error[THREADS];
static uint8_t refused_blocks[THREADS][SIDE / 4 * SIDE / 4 * 16];

static void *refused_thread(void *arg)
{
	int i = *(const int *)arg;
	pthread_barrier_wait(&refused_start);
	refused_error[i] = encode_refused(refused_blocks[i]);
	return NULL;
}

static void test_failed_creation(void)
{
	static uint8_t alone[sizeof refused_blocks[0]];
	pthread_t thread[THREADS];
	int number[THREADS];

	noise(noisy, sizeof noisy, 8);
	/* no context at all: an error */
	contexts_left = 0;
	CHECK(encode_refused(alone) == at_error_operation_unsupported);

	/* one context only: the other threads wait for it */
	contexts_left = 1;
	contexts_refused = 0;
	CHECK_EQ(pthread_barrier_init(&refused_start, NULL, THREADS), 0);
	for (int i = 0; i < THREADS; i++) {
		number[i] = i;
		CHECK_EQ(pthread_create(&thread[i], NULL, refused_thread, &number[i]), 0);
	}
	for (int i = 0; i < THREADS; i++)
		pthread_join(thread[i], NULL);
	CHECK(contexts_refused > 0 || sysconf(_SC_NPROCESSORS_ONLN) == 1);
	float error = encode_refused(alone);
	CHECK(error >= 0);
	for (int i = 0; i < THREADS; i++) {
		CHECK(refused_error[i] == error);
		CHECK(memcmp(refused_blocks[i], alone, sizeof alone) == 0);
	}
	contexts_left = -1;
}

/* libate relies on a child encoding like its root (our fix in the submodule) */
static void test_child_context(void)
{
	static uint8_t image[SIDE * SIDE * 4], blocks[2][SIDE / 4 * SIDE / 4 * 16];
	void *slice = image;
	struct astcenc_image in = {SIDE, SIDE, 1, ASTCENC_TYPE_U8, &slice};
	const struct astcenc_swizzle swizzle = {ASTCENC_SWZ_R, ASTCENC_SWZ_G, ASTCENC_SWZ_B,
	    ASTCENC_SWZ_A};
	struct astcenc_config config;
	struct astcenc_context *context[2] = {NULL, NULL};

	draw(GRADIENT, image);
	CHECK_EQ(astcenc_config_init(ASTCENC_PRF_LDR, 4, 4, 1, ASTCENC_PRE_FAST, 0, &config), 0);
	CHECK_EQ(astcenc_context_alloc(&config, 1, &context[0], NULL), 0);
	CHECK_EQ(astcenc_context_alloc(NULL, 1, &context[1], context[0]), 0);
	for (int i = 0; i < 2; i++)
		CHECK_EQ(astcenc_compress_image(context[i], &in, &swizzle, blocks[i], sizeof blocks[i], 0), 0);
	CHECK(memcmp(blocks[0], blocks[1], sizeof blocks[0]) == 0);
	astcenc_context_free(context[1]);
	astcenc_context_free(context[0]);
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

/* Large opaque noise reaches the rare endpoint codings: no texel may lose its alpha, though the
 * returned error would not show it for an opaque block alpha. */
static void test_opaque_noise(void)
{
	enum { N = 256 };
	static uint8_t image[N * N * 4], out[N * N * 4], blocks[N / 4 * N / 4 * 16];

	noise(image, sizeof image, 9);
	for (int i = 0; i < N * N; i++)
		image[i * 4 + 3] = 255;
	for (int f = 0; f < 2; f++)
		for (int level = 0; level < 2; level++)
			for (int srgb = 0; srgb < 2; srgb++) {
				struct at_encoder e = make(RGBA8, STRAIGHT, formats[f], STRAIGHT);
				compress(&e, image, N, N, blocks, (float)level, srgb ? SRGB : 0);
				decompress(formats[f], STRAIGHT, blocks, N, N, RGBA8, out, 0);
				size_t clear = 0;
				for (size_t i = 3; i < sizeof out; i += 4)
					clear += out[i] != 255;
				if (clear)
					printf("opaque noise: %s level %d srgb %d: %zu texels below 255\n",
					    format_name[f], level, srgb, clear);
				CHECK_EQ(clear, 0);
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

/* ---- geometry: edges, flip, slices, strides, guard bytes ---- */

#define W 11
#define H 10
#define SLICES 3
#define TROW (W * 4 + 12)
#define TSLICE (TROW * H + 20)
#define GUARD 64

static void test_geometry(void)
{
	static uint8_t image[SLICES][H][W][4], flipped[H][W][4], padded[16][16][4];

	noise(&image[0][0][0][0], sizeof image, 3);
	for (size_t i = 3; i < sizeof image; i += 4) /* opaque, as the encoder is told */
		(&image[0][0][0][0])[i] = 255;
	for (int f = 0; f < 2; f++) {
		struct at_encoder e = make(RGBA8, OPAQUE, formats[f], OPAQUE);
		uint32_t dim = ate_block_info(formats[f])->width;
		uint32_t bx = (W + dim - 1) / dim, by = (H + dim - 1) / dim;
		size_t row = bx * 16, len = by * row;
		size_t brow = row + 16, bslice = brow * by + 32;
		/* exactly the bytes the layouts need, with guards around the blocks */
		size_t tlen = TSLICE * (SLICES - 1) + TROW * (H - 1) + W * 4;
		size_t blen = bslice * (SLICES - 1) + brow * (by - 1) + row;
		uint8_t *tex = malloc(tlen), *wide = malloc(blen + 2 * GUARD), *tight = malloc(SLICES * len);
		uint8_t one[SLICES][9 * 16], other[9 * 16];
		float each = 0;

		memset(tex, 0x5A, tlen);
		memset(wide, 0xA5, blen + 2 * GUARD);
		for (int z = 0; z < SLICES; z++) {
			for (int y = 0; y < H; y++)
				memcpy(tex + z * TSLICE + y * TROW, image[z][y], W * 4);
			each += compress(&e, image[z], W, H, one[z], 0, 0);
		}

		at_texel_region_t region = {tex, {W, H, SLICES}, TROW, TSLICE};
		at_block_buffer_t blocks = {wide + GUARD, brow, bslice}, packed = {tight, 0, 0};
		float got = at_encoder_compress_texels(&e, &region, &blocks, 0, 0);
		CHECK(fabsf(got - each / SLICES) < 1e-6f);
		at_texel_region_t whole = {image, {W, H, SLICES}, 0, 0};
		CHECK(at_encoder_compress_texels(&e, &whole, &packed, 0, 0) == got);
		size_t stray = 0;
		for (size_t i = 0; i < blen + 2 * GUARD; i++) {
			size_t at = i - GUARD;
			if (i < GUARD || at >= blen || at % bslice >= brow * by || at % bslice % brow >= row)
				stray += wide[i] != 0xA5;
		}
		CHECK_EQ(stray, 0);
		for (int z = 0; z < SLICES; z++) {
			for (uint32_t y = 0; y < by; y++)
				CHECK(memcmp(wide + GUARD + z * bslice + y * brow, one[z] + y * row, row) == 0);
			CHECK(memcmp(tight + z * len, one[z], len) == 0);
		}

		/* flip */
		for (int y = 0; y < H; y++)
			memcpy(flipped[y], image[0][H - 1 - y], sizeof flipped[y]);
		float plain = compress(&e, flipped, W, H, other, 0, 0);
		CHECK(compress(&e, image[0], W, H, one[0], 0, at_flags_flip_texel_region_vertically) == plain);
		CHECK(memcmp(one[0], other, len) == 0);

		/* the replicated texels are encoded but not counted in the error */
		for (uint32_t y = 0; y < by * dim; y++)
			for (uint32_t x = 0; x < bx * dim; x++)
				memcpy((uint8_t *)padded + (y * bx * dim + x) * 4,
				    image[0][y < H ? y : H - 1][x < W ? x : W - 1], 4);
		float cut = compress(&e, image[0], W, H, one[0], 0, 0);
		float full = compress(&e, padded, bx * dim, by * dim, other, 0, 0);
		CHECK(memcmp(one[0], other, len) == 0);
		CHECK(cut > 0 && cut != full);
		uint16_t decoded[H][W][4];
		decompress(formats[f], OPAQUE, one[0], W, H, RGBA16, decoded, 0);
		CHECK(fabs(cut - mse_of(&image[0][0][0][0], &decoded[0][0][0], W, 0, 0, W, H, formats[f],
		    OPAQUE)) < 1e-6);

		/* an empty region: refused, and with no checks nothing is written and no 0 / 0 */
		for (int axis = 0; axis < 3; axis++) {
			at_texel_region_t none = {tex, {4, 4, 1}, 0, 0};
			(&none.validSize.x)[axis] = 0;
			memset(tight, 0xA5, 16);
			CHECK(at_encoder_compress_texels(&e, &none, &packed, 0, 0) == at_error_invalid_parameter);
			CHECK(at_encoder_compress_texels(&e, &none, &packed, 0,
			    at_flags_skip_parameter_checking) == 0);
			CHECK(tight[0] == 0xA5 && tight[15] == 0xA5);
		}
		free(tex);
		free(wide);
		free(tight);
	}
}

/* ---- sRGB ---- */

static void test_srgb(void)
{
	float in[8][8][4], got[8][8][4];
	uint16_t half[8][8][4], back[8][8][4];
	uint8_t blk[64], plain[64], stored[8][8][4];

	/* dark linear values, where the transfer function matters most */
	for (int y = 0; y < 8; y++)
		for (int x = 0; x < 8; x++) {
			float v = 0.01f + 0.005f * x;
			in[y][x][0] = v;
			in[y][x][1] = 2 * v;
			in[y][x][2] = 3 * v;
			in[y][x][3] = 0.25f;
		}
	ate_texel_pack(at_texel_format_rgba16_float, &in[0][0][0], 64, half);
	for (int f = 0; f < 2; f++) {
		at_block_format_t b = formats[f];
		size_t len = f ? 16 : 64;
		struct at_encoder e = make(at_texel_format_rgba16_float, STRAIGHT, b, STRAIGHT);
		float mse = compress(&e, half, 8, 8, blk, 0, SRGB);
		CHECK(mse >= 0 && mse < 2e-4f);

		decompress(b, STRAIGHT, blk, 8, 8, at_texel_format_rgba16_float, back, SRGB);
		ate_texel_unpack(at_texel_format_rgba16_float, back, 64, &got[0][0][0]);
		double sum = 0;
		for (int i = 0; i < 64 * 4; i++) {
			double d = (&got[0][0][0])[i] - (&in[0][0][0])[i];
			sum += d * d;
		}
		CHECK(fabs(mse - sum / (64 * 4)) < 1e-6);

		/* the block holds sRGB values, and alpha as it is */
		decompress(b, STRAIGHT, blk, 8, 8, RGBA8, stored, 0);
		for (int x = 0; x < 8; x++)
			CHECK(fabs(stored[0][x][0] / 255.0 - to_srgb(in[0][x][0])) < 0.05);
		CHECK(abs(stored[0][0][3] - 64) <= 2);
		compress(&e, half, 8, 8, plain, 0, 0);
		CHECK(memcmp(plain, blk, len) != 0);
	}

	/* Under the flag the blocks are made for the sRGB decode mode, not merely from sRGB values:
	 * the same stored bytes give other blocks without it. */
	static uint8_t bytes[32 * 32 * 4], with[64 * 16], without[64 * 16];
	static float linear[32 * 32 * 4];
	static uint16_t wide[32 * 32 * 4];
	noise_ramp(bytes, 32);
	for (int i = 0; i < 32 * 32 * 4; i++) {
		double s = bytes[i] / 255.0;
		linear[i] = (float)(i % 4 == 3 ? s : s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4));
	}
	ate_texel_pack(at_texel_format_rgba16_float, linear, 32 * 32, wide);
	for (int f = 0; f < 2; f++) {
		struct at_encoder s = make(at_texel_format_rgba16_float, OPAQUE, formats[f], OPAQUE);
		struct at_encoder u = make(RGBA8, OPAQUE, formats[f], OPAQUE);
		compress(&s, wide, 32, 32, with, 0, SRGB);
		compress(&u, bytes, 32, 32, without, 0, 0);
		CHECK(memcmp(with, without, f ? 16 * 16 : 64 * 16) != 0);
	}
}

/* ---- formats, flags and effort ---- */

static void test_formats_and_flags(void)
{
	uint8_t tex[4 * 4 * 8] = {0}, blk[16];

	for (at_block_format_t b = 1; b < at_block_format_bc1; b++) {
		if (!ate_block_info(b))
			continue;
		struct at_encoder e = make(RGBA8, OPAQUE, b, OPAQUE);
		memset(blk, 0xA5, sizeof blk);
		float r = compress(&e, tex, 4, 4, blk, 0, 0);
		if (b == ASTC4 || b == ASTC8) {
			CHECK(r == 0);
		} else {
			CHECK(r == at_error_operation_unsupported);
			CHECK(blk[0] == 0xA5 && blk[15] == 0xA5);
		}
	}
	for (int f = 0; f < 2; f++)
		for (at_texel_format_t t = 1; t < at_texel_format_count; t++) {
			struct at_encoder e = make(t, OPAQUE, formats[f], OPAQUE);
			CHECK(compress(&e, tex, 4, 4, blk, 0, 0) == 0);
		}

	/* weight_channels_equally changes the blocks, and skipping the error does not */
	static uint8_t image[32 * 32 * 4], best[64 * 16], mixed[64 * 16];
	noise_ramp(image, 32);
	for (int f = 0; f < 2; f++) {
		struct at_encoder e = make(RGBA8, OPAQUE, formats[f], OPAQUE);
		size_t len = f ? 16 * 16 : 64 * 16;
		compress(&e, image, 32, 32, best, 0, 0);
		CHECK(compress(&e, image, 32, 32, mixed, 0, at_flags_skip_error_calculation) == 0);
		CHECK(memcmp(mixed, best, len) == 0);
		compress(&e, image, 32, 32, mixed, 0, at_flags_weight_channels_equally);
		CHECK(memcmp(mixed, best, len) != 0);
		check_threshold(formats[f]);
	}
}

int main(int argc, char **argv)
{
	test_threads();
	test_failed_creation();
	test_child_context();
	test_floors(argc > 1 ? argv[1] : "floors.tsv");
	test_channels();
	test_solid_and_opaque();
	test_opaque_noise();
	test_alpha_types();
	test_geometry();
	test_srgb();
	test_formats_and_flags();
	CHECK_DONE();
}
