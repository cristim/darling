/* SPDX-License-Identifier: GPL-3.0-only */
/* Native test of the encoder object, run in a Darling guest against the built libate.dylib. */
#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <os/object.h>
#include <stdio.h>
#include <string.h>

#include "AppleTextureEncoder.h"

static int failures, checks;
#define CHECK(c) do { checks++; if (!(c)) { failures++; printf("FAIL %s:%d: %s\n", __FILE__, __LINE__, #c); } } while (0)

int main(void)
{
	/* valid combinations; that HDR/signed block formats and any block alpha are accepted with
	 * every texel format is a GUESS (probe P3) */
	for (unsigned long t = 1; t < at_texel_format_count; t++) {
		for (unsigned long b = at_block_format_astc_4x4_ldr; b < at_block_format_count; b++) {
			if (b == 15 || b == 16 || (b > 30 && b < 33))
				continue;
			at_alpha_t ta = (t == 1 || t == 2 || t == 8) ? at_alpha_opaque : at_alpha_premultiplied;
			at_encoder_t e = at_encoder_create(t, ta, b, at_alpha_not_premultiplied, NULL);
			CHECK(e != nil);
			if (!e)
				continue;
			CHECK(at_encoder_get_texel_format(e) == t);
			CHECK(at_encoder_get_block_format(e) == b);
			CHECK(at_encoder_get_texel_alpha(e) == ta);
			CHECK(at_encoder_get_block_alpha(e) == at_alpha_not_premultiplied);
			os_release(e);
		}
	}

	/* invalid combinations (the rejections of invalid enums and a luma texel with alpha follow the
	 * header; the full matrix is probe P3) */
	float bg[3] = {0, 0, 0};
	CHECK(at_encoder_create(0, at_alpha_opaque, at_block_format_bc7, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_count, at_alpha_opaque, at_block_format_bc7, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_opaque, 0, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_opaque, 15, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_opaque, 32, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_opaque, at_block_format_count, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_count, at_block_format_bc7, at_alpha_opaque, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_opaque, at_block_format_bc7, at_alpha_count, bg) == nil);
	CHECK(at_encoder_create(at_texel_format_l8_unorm, at_alpha_premultiplied, at_block_format_bc4, at_alpha_opaque, bg) == nil);

	at_encoder_t e = at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied,
	    at_block_format_astc_8x8_ldr, at_alpha_premultiplied, bg);
	CHECK(e != nil);
	if (!e)
		return 1;

	/* the shell is an OS_object subclass with libdispatch reference counting */
	CHECK(strcmp(class_getName(object_getClass(e)), "OS_at_encoder") == 0);
	CHECK(strcmp(class_getName(class_getSuperclass(object_getClass(e))), "OS_object") == 0);
	CHECK([(NSObject *)e retainCount] == 1);
	os_retain(e);
	CHECK([(NSObject *)e retainCount] == 2);
	os_release(e);
	CHECK([(NSObject *)e retainCount] == 1);

	/* -copy, -hash, -isEqual: identity semantics are a GUESS (probe P13): only reported, not checked */
	id c = [(NSObject *)e copy];
	printf("GUESS(P13) copy returns the same object: %d\n", c == (id)e);
	os_release(c);
	CHECK([(NSObject *)e hash] == [(NSObject *)e hash]);
	CHECK([(NSObject *)e isEqual:(id)e]);
	at_encoder_t other = at_encoder_create(at_texel_format_rgba8_unorm, at_alpha_not_premultiplied,
	    at_block_format_astc_8x8_ldr, at_alpha_premultiplied, bg);
	printf("GUESS(P13) equal configurations are different objects: %d\n", ![(NSObject *)e isEqual:(id)other]);
	os_release(other);

	/* accessors */
	at_size_t d = at_encoder_get_block_dimensions(e);
	CHECK(d.x == 8 && d.y == 8 && d.z == 1);
	CHECK(at_encoder_get_block_size(e) == 16);
	at_size_t image = {17, 9, 1};
	at_size_t n = at_encoder_get_block_counts(e, image);
	CHECK(n.x == 3 && n.y == 2 && n.z == 1);
	CHECK(!at_encoder_is_compression_monolithic(e, 0));
	CHECK(!at_encoder_is_decompression_monolithic(e, ~0ULL));
	CHECK(at_encoder_get_version() == 0x00030009);

	os_release(e);
	printf("test_object: %d checks, %d failures\n", checks, failures);
	return failures != 0;
}
