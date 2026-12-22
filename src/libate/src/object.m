/* SPDX-License-Identifier: GPL-3.0-only */
/* The os_object shell of at_encoder_t: OS_at_encoder is a subclass of OS_object, allocated through
 * libdispatch's _os_object_alloc_realized as libxpc does for os_transaction, so os_retain/os_release,
 * ARC and -retainCount behave like any libdispatch object. */
#include <objc/message.h>
#include <objc/runtime.h>
#include <os/object_private.h>
#include <stdio.h>

#include "AppleTextureEncoder.h"
#include "encoder.h"

// libxpc builds its objects on _OS_OBJECT_HEADER; _os_object_s itself is private to libdispatch.
struct os_object_header {
	_OS_OBJECT_HEADER(const void *isa, ref_cnt, xref_cnt);
};

_Static_assert(sizeof(struct at_encoder) >= sizeof(struct os_object_header), "at_encoder header");
_Static_assert(__builtin_offsetof(struct at_encoder, ref_cnt) ==
    __builtin_offsetof(struct os_object_header, ref_cnt), "ref_cnt offset");
_Static_assert(__builtin_offsetof(struct at_encoder, xref_cnt) ==
    __builtin_offsetof(struct os_object_header, xref_cnt), "xref_cnt offset");

_OS_OBJECT_DECL_SUBCLASS_INTERFACE(at_encoder, object)

OS_OBJECT_NONLAZY_CLASS
@implementation OS_OBJECT_CLASS(at_encoder)

OS_OBJECT_NONLAZY_CLASS_LOAD

+ (instancetype)allocWithZone:(struct _NSZone *)zone
{
	return (id)_os_object_alloc_realized([self class], sizeof(struct at_encoder));
}

// libdispatch makes -init crash on OS_objects, so super is deliberately not called.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)init
{
	return self;
}
#pragma clang diagnostic pop

// GUESS (Mac probe P13): an encoder never changes after creation, so a copy is the same object.
- (id)copy
{
	return [self retain];
}

- (id)copyWithZone:(struct _NSZone *)zone
{
	return [self retain];
}

- (id)debugDescription
{
	const struct ate_config *c = &((struct at_encoder *)self)->cfg;
	char buf[256];
	snprintf(buf, sizeof buf, "<%s: %p> {texel %lu alpha %u, block %lu alpha %u}",
	    object_getClassName(self), (void *)self, c->texel, (unsigned)c->texel_alpha, c->block,
	    (unsigned)c->block_alpha);
	// Foundation is not a dependency: build the NSString through the runtime when it is loaded
	Class string = objc_lookUpClass("NSString");
	if (!string)
		return nil;
	return ((id (*)(Class, SEL, const char *))objc_msgSend)(string,
	    sel_registerName("stringWithUTF8String:"), buf);
}

@end

at_encoder_t at_encoder_create(at_texel_format_t texelType, at_alpha_t texelAlphaType,
    at_block_format_t blockType, at_alpha_t blockAlphaType, const float *backgroundColor)
{
	struct ate_config cfg;
	if (!ate_config_init(&cfg, texelType, texelAlphaType, blockType, blockAlphaType, backgroundColor))
		return nil;
	id o = [OS_OBJECT_CLASS(at_encoder) alloc];
	((struct at_encoder *)o)->cfg = cfg;
	return (at_encoder_t)o;
}
