/* SPDX-License-Identifier: GPL-3.0-only
 * Copyright (C) 2026 Darling Developers */

#include <darling-stubs.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* objc-internal.h, not in the SDK */
extern Class objc_initializeClassPair(Class superclass, const char *name, Class cls, Class metacls);

#define NAME_PREFIX "DarlingStub_"
#define CLASS_WORDS 512 /* address point onwards: header, then zero field offsets and vtable slots */
#define METACLASS_WORDS 32 /* OBJC_MAX_CLASS_SIZE */
#define INSTANCE_BYTES (16 + 240)

enum { CONTEXT_MODULE = 0, CONTEXT_CLASS = 16, CONTEXT_STRUCT = 17, CONTEXT_ENUM = 18, CONTEXT_UNIQUE = 0x40 };
enum { KIND_STRUCT = 0x200, KIND_ENUM = 0x201 };

/* A module context and a type context in it. Every pointer is relative to its own field. */
typedef struct {
	uint32_t module_flags;
	int32_t module_parent, module_name;
	uint32_t flags;
	int32_t parent, name, access_function, fields;
	uint32_t kind_specific[7]; /* zero: no superclass, fields, payload cases or vtable */
	char module[12];
} descriptor_t;

/* What follows the five words of objc_class in Swift class metadata. */
typedef struct {
	uint32_t flags, instance_address_point, instance_size;
	uint16_t instance_align_mask, reserved;
	uint32_t class_size, class_address_point;
	const void *description;
	const void *ivar_destroyer;
} class_fields_t;

typedef struct {
	uintptr_t prefix[2]; /* classes: destroy and value witnesses; structs and enums: only the latter, in [1] */
	uintptr_t metadata[CLASS_WORDS];
	uintptr_t metaclass[METACLASS_WORDS];
	descriptor_t descriptor;
	char name[];
} block_t;

static void relative(int32_t *field, const void *target)
{
	*field = (int32_t)((const char *)target - (const char *)field);
}

/* The object leaks on purpose: nothing here knows what a method of the real class would have put into it. */
static void keep_object(void)
{
}

static const void *build(const char *symbol, darling_stub_swift_kind_t kind)
{
	const void *witnesses = dlsym(RTLD_DEFAULT, kind == DARLING_STUB_SWIFT_CLASS ? "$sBoWV" : "$sytWV");
	const char *type = symbol[0] == '_' ? symbol + 1 : symbol;
	Class superclass = Nil;

	if (kind == DARLING_STUB_SWIFT_CLASS)
		superclass = objc_getClass("_TtCs12_SwiftObject");
	if (!witnesses || (kind == DARLING_STUB_SWIFT_CLASS && !superclass))
		return NULL;

	size_t name_size = sizeof(NAME_PREFIX) + strlen(type);
	block_t *b = calloc(1, sizeof(*b) + name_size);
	if (!b)
		return NULL;
	snprintf(b->name, name_size, NAME_PREFIX "%s", type);

	descriptor_t *d = &b->descriptor;
	memcpy(d->module, "DarlingStub", sizeof(d->module));
	d->module_flags = CONTEXT_MODULE | CONTEXT_UNIQUE;
	relative(&d->module_name, d->module);
	d->flags = CONTEXT_UNIQUE | (kind == DARLING_STUB_SWIFT_CLASS ? CONTEXT_CLASS :
	                             kind == DARLING_STUB_SWIFT_STRUCT ? CONTEXT_STRUCT : CONTEXT_ENUM);
	/* without a parent module the runtime's type name builder reads a null node */
	relative(&d->parent, &d->module_flags);
	relative(&d->name, b->name + sizeof(NAME_PREFIX) - 1);

	b->prefix[1] = (uintptr_t)witnesses;
	if (kind != DARLING_STUB_SWIFT_CLASS) {
		b->metadata[0] = kind == DARLING_STUB_SWIFT_STRUCT ? KIND_STRUCT : KIND_ENUM;
		b->metadata[1] = (uintptr_t)d;
		return b->metadata;
	}

	Class cls = objc_initializeClassPair(superclass, b->name, (Class)b->metadata, (Class)b->metaclass);
	if (!cls) {
		free(b);
		return NULL;
	}
	b->prefix[0] = (uintptr_t)keep_object;
	class_fields_t *f = (class_fields_t *)&b->metadata[5];
	f->flags = 2; /* ClassFlags::UsesSwiftRefcounting */
	f->instance_size = INSTANCE_BYTES;
	f->instance_align_mask = 15;
	f->class_size = sizeof(b->prefix) + sizeof(b->metadata);
	f->class_address_point = sizeof(b->prefix);
	f->description = d;
	/* FAST_IS_SWIFT_STABLE in objc4, SWIFT_CLASS_IS_SWIFT_MASK in Swift: the fields above are read only with it */
	__atomic_fetch_or(&b->metadata[4], 2, __ATOMIC_RELEASE);
	objc_registerClassPair(cls);
	return b->metadata;
}

const void *darling_stub_swift_metadata(_Atomic(const void *) *cache, const char *symbol, darling_stub_swift_kind_t kind)
{
	static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
	const void *metadata = *cache;

	if (metadata)
		return metadata;
	pthread_mutex_lock(&lock);
	metadata = *cache;
	if (!metadata)
		*cache = metadata = build(symbol, kind);
	pthread_mutex_unlock(&lock);
	return metadata;
}
