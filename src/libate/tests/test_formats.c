/* SPDX-License-Identifier: GPL-3.0-only */
/* Host test of the format tables. argv[1] is Metal/MTLPixelFormat.h: the expected pixel format
 * values are looked up in it by enumerator name, so the tables are checked against the header
 * and not against themselves. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/core/formats.h"

/* Numeric ABI values, written out from the SDK header independently of our own header. */
#define PIN(name, val) _Static_assert((long long)(name) == (val), #name)
PIN(at_alpha_not_premultiplied, 0);
PIN(at_alpha_opaque, 1);
PIN(at_alpha_premultiplied, 2);
PIN(at_alpha_count, 3);
PIN(at_texel_format_invalid, 0);
PIN(at_texel_format_l8_unorm, 1);
PIN(at_texel_format_rgba16_float, 10);
PIN(at_texel_format_count, 11);
PIN(at_block_format_invalid, 0);
PIN(at_block_format_astc_4x4_ldr, 1);
PIN(at_block_format_astc_12x12_ldr, 14);
PIN(at_block_format_astc_4x4_hdr, 17);
PIN(at_block_format_astc_12x12_hdr, 30);
PIN(at_block_format_bc1, 33);
PIN(at_block_format_bc7, 42);
PIN(at_block_format_count, 43);
PIN(at_flags_default, 0);
PIN(at_flags_skip_parameter_checking, 1);
PIN(at_flags_print_debug_info, 2);
PIN(at_flags_disable_multithreading, 4);
PIN(at_flags_skip_error_calculation, 8);
PIN(at_flags_flip_texel_region_vertically, 16);
PIN(at_flags_srgb_linear_texels, 32);
PIN(at_flags_weight_channels_equally, 64);
PIN(at_error_success, 0);
PIN(at_error_invalid_parameter, -1);
PIN(at_error_operation_unsupported, -2);
PIN(at_error_invalid_source_data, -3);
PIN(at_error_invalid_flag, -4);
PIN(at_error_hdr_block_format_required, -5);
_Static_assert(sizeof(at_size_t) == 12, "at_size_t");
_Static_assert(sizeof(at_block_features_t) == 8, "at_block_features_t");
_Static_assert(sizeof(at_texel_region_t) == 8 + 12 + 4 + 8 + 8, "at_texel_region_t");
_Static_assert(sizeof(at_block_buffer_t) == 24, "at_block_buffer_t");
/* Field layout on LP64, from the SDK struct definitions (sizes: 8 for pointers and size_t). */
#include <stddef.h>
_Static_assert(offsetof(at_size_t, x) == 0 && offsetof(at_size_t, y) == 4 && offsetof(at_size_t, z) == 8, "at_size_t");
_Static_assert(offsetof(at_texel_region_t, texels) == 0, "texels");
_Static_assert(offsetof(at_texel_region_t, validSize) == 8, "validSize");
_Static_assert(offsetof(at_texel_region_t, rowBytes) == 24, "texel rowBytes");
_Static_assert(offsetof(at_texel_region_t, sliceBytes) == 32, "texel sliceBytes");
_Static_assert(offsetof(at_block_buffer_t, blocks) == 0, "blocks");
_Static_assert(offsetof(at_block_buffer_t, rowBytes) == 8, "block rowBytes");
_Static_assert(offsetof(at_block_buffer_t, sliceBytes) == 16, "block sliceBytes");
_Static_assert(sizeof(at_alpha_t) == 4, "at_alpha_t");
_Static_assert(sizeof(at_texel_format_t) == 8, "at_texel_format_t");
_Static_assert(sizeof(at_block_format_t) == 8, "at_block_format_t");
_Static_assert(sizeof(at_flags_t) == 8, "at_flags_t");
_Static_assert(sizeof(at_error_t) == 8, "at_error_t");

static char *header;

static long mtl(const char *name)
{
	char key[96];
	if (!name)
		return 0;
	snprintf(key, sizeof key, "MTLPixelFormat%s = ", name);
	char *p = strstr(header, key);
	if (!p) {
		printf("FAIL: %s not in Metal header\n", key);
		check_failures++;
		return -1;
	}
	return strtol(p + strlen(key), NULL, 10);
}

struct texel_exp { at_texel_format_t f; int ch, bpt, flt, alpha; const char *mtl; };
struct block_exp {
	at_block_format_t f; int w, h, bytes, astc, hdr, sgn, enc;
	const char *mtl, *srgb; /* NULL: Invalid */
};

static const struct texel_exp texels[] = {
	{at_texel_format_l8_unorm, 1, 1, 0, 0, "R8Unorm"},
	{at_texel_format_l16_unorm, 1, 2, 0, 0, "R16Unorm"},
	{at_texel_format_la8_unorm, 2, 2, 0, 1, NULL},
	{at_texel_format_la16_unorm, 2, 4, 0, 1, NULL},
	{at_texel_format_rgba8_unorm, 4, 4, 0, 1, "RGBA8Unorm"},
	{at_texel_format_bgra8_unorm, 4, 4, 0, 1, "BGRA8Unorm"},
	{at_texel_format_rgba16_unorm, 4, 8, 0, 1, "RGBA16Unorm"},
	{at_texel_format_l16_float, 1, 2, 1, 0, "R16Float"},
	{at_texel_format_la16_float, 2, 4, 1, 1, NULL},
	{at_texel_format_rgba16_float, 4, 8, 1, 1, "RGBA16Float"},
};

#define L(n, w, h, enc) {at_block_format_astc_##n##_ldr, w, h, 16, 1, 0, 0, enc, "ASTC_" #n "_LDR", "ASTC_" #n "_sRGB"}
#define H(n, w, h) {at_block_format_astc_##n##_hdr, w, h, 16, 1, 1, 0, 0, "ASTC_" #n "_HDR", "ASTC_" #n "_HDR"}
static const struct block_exp blocks[] = {
	L(4x4, 4, 4, 1), L(5x4, 5, 4, 0), L(5x5, 5, 5, 0), L(6x5, 6, 5, 0), L(6x6, 6, 6, 0),
	L(8x5, 8, 5, 0), L(8x6, 8, 6, 0), L(8x8, 8, 8, 1), L(10x5, 10, 5, 0), L(10x6, 10, 6, 0),
	L(10x8, 10, 8, 0), L(10x10, 10, 10, 0), L(12x10, 12, 10, 0), L(12x12, 12, 12, 0),
	H(4x4, 4, 4), H(5x4, 5, 4), H(5x5, 5, 5), H(6x5, 6, 5), H(6x6, 6, 6), H(8x5, 8, 5),
	H(8x6, 8, 6), H(8x8, 8, 8), H(10x5, 10, 5), H(10x6, 10, 6), H(10x8, 10, 8),
	H(10x10, 10, 10), H(12x10, 12, 10), H(12x12, 12, 12),
	{at_block_format_bc1, 4, 4, 8, 0, 0, 0, 1, "BC1_RGBA", "BC1_RGBA_sRGB"},
	{at_block_format_bc2, 4, 4, 16, 0, 0, 0, 0, "BC2_RGBA", "BC2_RGBA_sRGB"},
	{at_block_format_bc3, 4, 4, 16, 0, 0, 0, 0, "BC3_RGBA", "BC3_RGBA_sRGB"},
	{at_block_format_bc4, 4, 4, 8, 0, 0, 0, 1, "BC4_RUnorm", "BC4_RUnorm"},
	{at_block_format_bc4s, 4, 4, 8, 0, 0, 1, 0, "BC4_RSnorm", "BC4_RSnorm"},
	{at_block_format_bc5, 4, 4, 16, 0, 0, 0, 1, "BC5_RGUnorm", "BC5_RGUnorm"},
	{at_block_format_bc5s, 4, 4, 16, 0, 0, 1, 0, "BC5_RGSnorm", "BC5_RGSnorm"},
	{at_block_format_bc6, 4, 4, 16, 0, 1, 1, 0, "BC6H_RGBFloat", "BC6H_RGBFloat"},
	{at_block_format_bc6u, 4, 4, 16, 0, 1, 0, 0, "BC6H_RGBUfloat", "BC6H_RGBUfloat"},
	{at_block_format_bc7, 4, 4, 16, 0, 0, 0, 1, "BC7_RGBAUnorm", "BC7_RGBAUnorm_sRGB"},
};

static int is_block(at_block_format_t f)
{
	for (size_t i = 0; i < sizeof blocks / sizeof *blocks; i++)
		if (blocks[i].f == f)
			return 1;
	return 0;
}

int main(int argc, char **argv)
{
	if (argc != 2) {
		fprintf(stderr, "usage: %s MTLPixelFormat.h\n", argv[0]);
		return 2;
	}
	FILE *fp = fopen(argv[1], "rb");
	if (!fp) {
		perror(argv[1]);
		return 2;
	}
	header = calloc(1, 1 << 20);
	if (!header || fread(header, 1, (1 << 20) - 1, fp) == 0)
		return 2;
	fclose(fp);

	for (size_t i = 0; i < sizeof texels / sizeof *texels; i++) {
		const struct texel_exp *e = &texels[i];
		const struct ate_texel_info *t = ate_texel_info(e->f);
		CHECK(t != NULL);
		if (t) {
			CHECK_EQ(t->channels, e->ch);
			CHECK_EQ(t->bytes_per_texel, e->bpt);
			CHECK_EQ(t->is_float, e->flt);
			CHECK_EQ(t->has_alpha, e->alpha);
		}
		CHECK_EQ(at_texel_format_to_MTLPixelFormat(e->f), mtl(e->mtl));
	}
	CHECK_EQ(at_texel_format_to_MTLPixelFormat(at_texel_format_l16_float), mtl("R16Float"));
	CHECK(ate_texel_info(at_texel_format_invalid) == NULL);
	CHECK(ate_texel_info(at_texel_format_count) == NULL);
	CHECK_EQ(at_texel_format_to_MTLPixelFormat(at_texel_format_count), 0);
	CHECK_EQ(at_texel_format_to_MTLPixelFormat(~0UL), 0);

	for (size_t i = 0; i < sizeof blocks / sizeof *blocks; i++) {
		const struct block_exp *e = &blocks[i];
		const struct ate_block_info *b = ate_block_info(e->f);
		CHECK(b != NULL);
		if (b) {
			CHECK_EQ(b->width, e->w);
			CHECK_EQ(b->height, e->h);
			CHECK_EQ(b->bytes, e->bytes);
			CHECK_EQ(b->is_astc, e->astc);
			CHECK_EQ(b->is_hdr, e->hdr);
			CHECK_EQ(b->is_signed, e->sgn);
			CHECK_EQ(b->encodable, e->enc);
		}
		CHECK_EQ(at_block_format_to_MTLPixelFormat(e->f), mtl(e->mtl));
		CHECK_EQ(at_block_format_convert_to_MTLPixelFormat(e->f, 0), mtl(e->mtl));
		CHECK_EQ(at_block_format_convert_to_MTLPixelFormat(e->f, at_flags_srgb_linear_texels),
		    mtl(e->srgb));
		/* other flag bits do not change the variant */
		CHECK_EQ(at_block_format_convert_to_MTLPixelFormat(e->f, at_flags_weight_channels_equally),
		    mtl(e->mtl));
	}
	/* 10x8 is the real 10x8 pixel format, not 10x5 */
	CHECK_EQ(at_block_format_to_MTLPixelFormat(at_block_format_astc_10x8_ldr), mtl("ASTC_10x8_LDR"));
	CHECK(mtl("ASTC_10x8_LDR") != mtl("ASTC_10x5_LDR"));
	CHECK_EQ(at_block_format_to_MTLPixelFormat(at_block_format_astc_10x8_hdr), mtl("ASTC_10x8_HDR"));

	/* every value that is not a listed format is invalid */
	for (unsigned long f = 0; f < 80; f++) {
		if (is_block(f))
			continue;
		CHECK(ate_block_info(f) == NULL);
		CHECK_EQ(at_block_format_to_MTLPixelFormat(f), 0);
		CHECK_EQ(at_block_format_convert_to_MTLPixelFormat(f, at_flags_srgb_linear_texels), 0);
	}
	CHECK(ate_block_info(~0UL) == NULL);

	printf("test_formats: %d checks, %d failures\n", check_count, check_failures);
	return check_failures != 0;
}
