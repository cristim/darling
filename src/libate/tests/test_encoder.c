/* SPDX-License-Identifier: GPL-3.0-only */
/* Host test of the encoder configuration, geometry and C accessors. The object shell (object.m)
 * needs libdispatch and the Objective-C runtime and is covered by test_object.m in a guest. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "../../libtexturecodec/tests/check.h"
#include "../src/encoder.h"

static int make(struct ate_config *c, unsigned long t, unsigned ta, unsigned long b, unsigned ba)
{
	return ate_config_init(c, t, ta, b, ba, NULL);
}

int main(void)
{
	struct ate_config c;
	float bg[4] = {0.25f, 0.5f, 0.75f, 1.0f};

	/* valid and invalid creation */
	CHECK(make(&c, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied, at_block_format_bc7, at_alpha_opaque));
	CHECK(make(&c, at_texel_format_rgba16_float, at_alpha_premultiplied, at_block_format_astc_4x4_hdr, at_alpha_premultiplied));
	CHECK(make(&c, at_texel_format_l8_unorm, at_alpha_opaque, at_block_format_astc_12x12_ldr, at_alpha_opaque));
	CHECK(!make(&c, at_texel_format_l8_unorm, at_alpha_premultiplied, at_block_format_bc4, at_alpha_opaque));
	CHECK(!make(&c, at_texel_format_l16_float, at_alpha_not_premultiplied, at_block_format_bc4, at_alpha_opaque));
	CHECK(!make(&c, at_texel_format_invalid, at_alpha_opaque, at_block_format_bc7, at_alpha_opaque));
	CHECK(!make(&c, at_texel_format_count, at_alpha_opaque, at_block_format_bc7, at_alpha_opaque));
	for (unsigned long b = 0; b < 64; b++) {
		int valid = ate_block_info(b) != NULL;
		CHECK_EQ(make(&c, at_texel_format_rgba8_unorm, at_alpha_opaque, b, at_alpha_opaque), valid);
	}
	CHECK(!make(&c, at_texel_format_rgba8_unorm, at_alpha_count, at_block_format_bc7, at_alpha_opaque));
	CHECK(!make(&c, at_texel_format_rgba8_unorm, at_alpha_opaque, at_block_format_bc7, at_alpha_count));
	CHECK(!make(&c, at_texel_format_rgba8_unorm, 0xffffffffu, at_block_format_bc7, at_alpha_opaque));

	/* the configuration is stored as given, background defaults to zero */
	CHECK(ate_config_init(&c, at_texel_format_bgra8_unorm, at_alpha_premultiplied, at_block_format_bc3,
	    at_alpha_not_premultiplied, bg));
	CHECK_EQ(c.texel, at_texel_format_bgra8_unorm);
	CHECK_EQ(c.texel_alpha, at_alpha_premultiplied);
	CHECK_EQ(c.block, at_block_format_bc3);
	CHECK_EQ(c.block_alpha, at_alpha_not_premultiplied);
	CHECK(memcmp(c.background, bg, 3 * sizeof *bg) == 0 && c.background[3] == 0); /* 3 colour channels */
	CHECK(make(&c, at_texel_format_bgra8_unorm, at_alpha_opaque, at_block_format_bc3, at_alpha_opaque));
	CHECK(c.background[0] == 0 && c.background[1] == 0 && c.background[2] == 0 && c.background[3] == 0);

	/* the background array has one float per colour channel (3 for RGBA, 1 for luma): exact-length
	 * heap arrays make AddressSanitizer fail a read of four floats */
	float *rgb = malloc(3 * sizeof *rgb), *grey = malloc(sizeof *grey);
	rgb[0] = 0.25f; rgb[1] = 0.5f; rgb[2] = 0.75f;
	grey[0] = 0.5f;
	CHECK(ate_config_init(&c, at_texel_format_rgba8_unorm, at_alpha_opaque, at_block_format_bc7, at_alpha_opaque, rgb));
	CHECK(c.background[0] == 0.25f && c.background[1] == 0.5f && c.background[2] == 0.75f && c.background[3] == 0);
	CHECK(ate_config_init(&c, at_texel_format_l8_unorm, at_alpha_opaque, at_block_format_bc4, at_alpha_opaque, grey));
	CHECK(c.background[0] == 0.5f && c.background[1] == 0 && c.background[2] == 0 && c.background[3] == 0);
	free(rgb);
	free(grey);

	/* accessors on an encoder built by hand (the object shell is not linked on the host) */
	struct at_encoder e;
	memset(&e, 0, sizeof e);
	CHECK(ate_config_init(&e.cfg, at_texel_format_rgba8_unorm, at_alpha_not_premultiplied,
	    at_block_format_astc_10x6_ldr, at_alpha_premultiplied, NULL));
	CHECK_EQ(at_encoder_get_texel_format(&e), at_texel_format_rgba8_unorm);
	CHECK_EQ(at_encoder_get_block_format(&e), at_block_format_astc_10x6_ldr);
	CHECK_EQ(at_encoder_get_texel_alpha(&e), at_alpha_not_premultiplied);
	CHECK_EQ(at_encoder_get_block_alpha(&e), at_alpha_premultiplied);
	at_size_t d = at_encoder_get_block_dimensions(&e);
	CHECK(d.x == 10 && d.y == 6 && d.z == 1);
	CHECK_EQ(at_encoder_get_block_size(&e), 16);
	CHECK(!at_encoder_is_compression_monolithic(&e, 0));
	CHECK(!at_encoder_is_decompression_monolithic(&e, ~0ULL));
	CHECK_EQ(at_encoder_get_version(), 0x00030009);

	/* block counts round up; empty image gives zero blocks */
	at_size_t img = {21, 13, 1}, n = at_encoder_get_block_counts(&e, img);
	CHECK(n.x == 3 && n.y == 3 && n.z == 1);
	at_size_t exact = {20, 12, 1};
	n = at_encoder_get_block_counts(&e, exact);
	CHECK(n.x == 2 && n.y == 2);
	at_size_t empty = {0, 0, 0};
	n = at_encoder_get_block_counts(&e, empty);
	CHECK(n.x == 0 && n.y == 0 && n.z == 0);

	/* block addresses (zero strides, NULL results and z handling are GUESSes, probe P6):
	 * tightly packed (row 0) and padded rows and slices */
	static char buf[16 * 64];
	at_block_buffer_t packed = {buf, 0, 0}, padded = {buf, 100, 1000};
	at_size_t p00 = {0, 0, 0}, p1 = {9, 5, 0}, p2 = {10, 6, 0}, p3 = {20, 12, 0}, p4 = {5, 0, 1};
	at_size_t slab = {21, 13, 2};
	CHECK(at_encoder_get_block_address(&e, p00, slab, &packed) == buf);
	CHECK(at_encoder_get_block_address(&e, p1, slab, &packed) == buf);          /* rounds down */
	CHECK(at_encoder_get_block_address(&e, p2, slab, &packed) == buf + 4 * 16); /* block (1,1): 3 + 1 */
	CHECK(at_encoder_get_block_address(&e, p3, slab, &packed) == buf + (2 * 3 + 2) * 16);
	CHECK(at_encoder_get_block_address(&e, p4, slab, &packed) == buf + 9 * 16); /* slice = 3 * 3 blocks */
	CHECK(at_encoder_get_block_address(&e, p2, slab, &padded) == buf + 100 + 16);
	CHECK(at_encoder_get_block_address(&e, p4, slab, &padded) == buf + 1000);
	at_size_t out_x = {21, 0, 0}, out_y = {0, 13, 0}, out_z = {0, 0, 2};
	CHECK(at_encoder_get_block_address(&e, out_x, slab, &packed) == NULL);
	CHECK(at_encoder_get_block_address(&e, out_y, slab, &packed) == NULL);
	CHECK(at_encoder_get_block_address(&e, out_z, slab, &packed) == NULL);
	at_block_buffer_t none = {NULL, 0, 0};
	CHECK(at_encoder_get_block_address(&e, p00, slab, &none) == NULL);
	CHECK(at_encoder_get_block_address(&e, p00, slab, NULL) == NULL);

	/* set_capabilities_mask (GUESS, probe P7): the argument is stored, never dereferenced */
	CHECK(ate_get_capabilities_mask() == 0);
	CHECK(at_encoder_set_capabilities_mask(0x1234) == 0);
	CHECK(ate_get_capabilities_mask() == 0x1234);
	CHECK(at_encoder_set_capabilities_mask((uint64_t)(uintptr_t)0xdead0000dead0000ull) == 0);
	CHECK(ate_get_capabilities_mask() == 0xdead0000dead0000ull);

	printf("test_encoder: %d checks, %d failures\n", check_count, check_failures);
	return check_failures != 0;
}
