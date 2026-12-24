/* SPDX-License-Identifier: GPL-3.0-only
 * Copyright (C) 2026 Darling Developers */

#include <darling-stubs.h>
#include <dlfcn.h>
#include <errno.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* objc-internal.h, not in the SDK */
extern Class objc_initializeClassPair(Class superclass, const char *name, Class cls, Class metacls);

#define NAME_PREFIX "DarlingStub_"
#define ACCESSOR_OF "type metadata accessor for "
#define INSTANCE_BYTES (16 + 240)
#define FAILED ((const void *)1)

/* A module context and, from flags on, a type context in it. Every pointer is relative to its own field. */
typedef struct {
	uint32_t module_flags;
	int32_t module_parent, module_name;
	uint32_t flags;
	int32_t parent, name, access_function, fields;
	uint32_t kind_specific[7]; /* zero but a class's metadata bounds: no superclass, fields, payload cases or vtable */
	char module[12];
} descriptor_t;

/* What follows the five words of objc_class in Swift class metadata. */
typedef struct {
	uint32_t flags, instance_address_point, instance_size, align_mask /* u16, then a reserved u16 of 0 */;
	uint32_t class_size, class_address_point;
	const void *description, *ivar_destroyer;
} class_fields_t;

typedef struct block {
	struct block *next;
	uintptr_t enum_witnesses[14]; /* the 88 bytes without the enum entries, then the three of those */
	/* classes: destroy, value witnesses; else only the latter, in [1] */
	uintptr_t prefix[DARLING_STUB_CLASS_PREFIX_WORDS] __attribute__((aligned(16)));
	uintptr_t metadata[DARLING_STUB_CLASS_METADATA_WORDS]; /* classes: header, then zero field offsets and vtable slots */
	uintptr_t metaclass[32]; /* OBJC_MAX_CLASS_SIZE */
	descriptor_t descriptor;
	char name[];
} block_t;

/* one per type, so that libraries that export the same accessor agree on its identity */
static block_t *blocks;

static void relative(int32_t *field, const void *target) { *field = (int32_t)((const char *)target - (const char *)field); }

/* The object leaks on purpose: nothing here knows what a method of the real class would have put into it. */
static void keep_object(void) {}
static unsigned unknown_case(void) { return ~0u; }

/* The Objective-C class of the same Swift type in the accessor's own library, which the metadata must descend from. */
static Class paired_class(const void *in_image, const char *symbol)
{
	char *(*demangle)(const char *, size_t, char *, size_t *, uint32_t) = dlsym(RTLD_DEFAULT, "swift_demangle");
	Class found = Nil;
	unsigned count = 0;
	Dl_info image;

	if (!demangle || !dladdr(in_image, &image))
		return Nil;
	char *want = demangle(symbol, strlen(symbol), NULL, NULL, 0);
	if (want && !strncmp(want, ACCESSOR_OF, strlen(ACCESSOR_OF))) {
		const char **names = objc_copyClassNamesForImage(image.dli_fname, &count);
		for (unsigned i = 0; i < count && !found; i++) {
			char *type = demangle(names[i], strlen(names[i]), NULL, NULL, 0);
			if (!strcmp(type ? type : names[i], want + strlen(ACCESSOR_OF)))
				found = objc_getClass(names[i]);
			free(type);
		}
		free(names);
		/* the class may be in another library that exports this type; objc4 takes the Module.Class form */
		if (!found)
			found = objc_getClass(want + strlen(ACCESSOR_OF));
	}
	free(want);
	return found;
}

/* The type descriptor that the accessor's own library exports (Mn for Ma), which its clients compare and subclass by. */
static const uint32_t *exported_descriptor(const void *in_image, const char *type, uint32_t flags)
{
	Dl_info image, at;
	const uint32_t *found = NULL;
	char *name = strdup(type);

	if (name && dladdr(in_image, &image)) {
		void *handle = dlopen(image.dli_fname, RTLD_LAZY | RTLD_NOLOAD);
		if (handle) {
			name[strlen(name) - 1] = 'n';
			found = dlsym(handle, name);
			/* dlsym also searches what the image links to */
			if (found && (!dladdr(found, &at) || at.dli_fbase != image.dli_fbase || *found != flags))
				found = NULL;
			if (!found) /* else the metadata, which stays for good, points into the image */
				dlclose(handle);
		}
	}
	free(name);
	return found;
}

static const void *build(const void *in_image, const char *symbol, darling_stub_swift_kind_t kind, const char **why)
{
	const char *type = symbol[0] == '_' ? symbol + 1 : symbol;
	int is_class = kind == DARLING_STUB_SWIFT_CLASS;
	Class paired = is_class ? paired_class(in_image, symbol) : Nil;
	Class superclass = paired ? paired : objc_getClass("_TtCs12_SwiftObject");
	/* Builtin.UnknownObject for an Objective-C ancestry, Builtin.NativeObject, else the empty tuple */
	const void *witnesses = dlsym(RTLD_DEFAULT, !is_class ? "$sytWV" : paired ? "$sBOWV" : "$sBoWV");

	*why = "no value witnesses or SwiftObject, is libswiftCore loaded?";
	if (!witnesses || (is_class && !superclass))
		return NULL;

	size_t name_size = sizeof(NAME_PREFIX) + strlen(type);
	block_t *b = calloc(1, sizeof(*b) + name_size);
	*why = "out of memory";
	if (!b)
		return NULL;
	snprintf(b->name, name_size, NAME_PREFIX "%s", type);

	descriptor_t *d = &b->descriptor;
	memcpy(d->module, "DarlingStub", sizeof(d->module));
	d->module_flags = 0x40; /* unique, kind module */
	relative(&d->module_name, d->module);
	/* unique, kind class 16, struct 17 or enum 18 */
	d->flags = 0x40 | (is_class ? 16 : kind == DARLING_STUB_SWIFT_STRUCT ? 17 : 18);
	/* without a parent module the runtime's type name builder reads a null node */
	relative(&d->parent, &d->module_flags);
	relative(&d->name, b->name + sizeof(NAME_PREFIX) - 1);
	if (is_class) {
		d->kind_specific[1] = DARLING_STUB_CLASS_PREFIX_WORDS;
		d->kind_specific[2] = DARLING_STUB_CLASS_METADATA_WORDS;
	}
	const uint32_t *description = exported_descriptor(in_image, type, d->flags);
	if (!description)
		description = &d->flags;

	if (kind == DARLING_STUB_SWIFT_ENUM) {
		/* a switch over the enum calls these; no value is a known case, as the case constants are zeros */
		memcpy(b->enum_witnesses, witnesses, 88);
		b->enum_witnesses[11] = (uintptr_t)unknown_case;
		b->enum_witnesses[12] = b->enum_witnesses[13] = (uintptr_t)keep_object;
		*(uint32_t *)&b->enum_witnesses[10] |= 0x200000; /* flags: HasEnumWitnesses */
		witnesses = b->enum_witnesses;
	}
	b->prefix[1] = (uintptr_t)witnesses;
	if (!is_class) {
		b->metadata[0] = kind == DARLING_STUB_SWIFT_STRUCT ? 0x200 : 0x201; /* MetadataKind */
		b->metadata[1] = (uintptr_t)description;
	} else {
		Class cls = objc_initializeClassPair(superclass, b->name, (Class)b->metadata, (Class)b->metaclass);
		if (!cls) {
			*why = "the Objective-C class name is in use";
			free(b);
			return NULL;
		}
		/* +alloc sizes an object by the Objective-C instance size, Swift by the field below */
		size_t inherited = class_getInstanceSize(superclass);
		if (inherited < INSTANCE_BYTES)
			class_addIvar(cls, "placeholder", INSTANCE_BYTES - inherited, 3, "");
		b->prefix[0] = (uintptr_t)keep_object;
		class_fields_t *f = (class_fields_t *)&b->metadata[5];
		f->flags = paired ? 0 : 2; /* ClassFlags::UsesSwiftRefcounting */
		f->instance_size = class_getInstanceSize(cls);
		f->align_mask = 15;
		f->class_size = sizeof(b->prefix) + sizeof(b->metadata);
		f->class_address_point = sizeof(b->prefix);
		f->description = description;
		/* FAST_IS_SWIFT_STABLE in objc4, SWIFT_CLASS_IS_SWIFT_MASK in Swift: the fields above are read only with it */
		__atomic_fetch_or(&b->metadata[4], 2, __ATOMIC_RELEASE);
		objc_registerClassPair(cls);
	}
	b->next = blocks;
	blocks = b;
	return b->metadata;
}

const void *darling_stub_swift_metadata(_Atomic(const void *) *cache, const char *symbol, darling_stub_swift_kind_t kind)
{
	static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
	const void *metadata = *cache;

	if (!metadata) {
		pthread_mutex_lock(&lock);
		metadata = *cache;
		if (!metadata) {
			const char *type = symbol[0] == '_' ? symbol + 1 : symbol, *why;
			block_t *b = blocks;
			while (b && strcmp(b->name + sizeof(NAME_PREFIX) - 1, type))
				b = b->next;
			metadata = b ? b->metadata : build(cache, symbol, kind, &why);
			if (!metadata) {
				dprintf(2, "darling-stubs: %s: no metadata: %s\n", symbol, why);
				metadata = FAILED;
			}
			*cache = metadata;
		}
		pthread_mutex_unlock(&lock);
	}
	return metadata == FAILED ? NULL : metadata;
}

/* objc-internal.h and objc-auto.h */
extern void *objc_autoreleasePoolPush(void), objc_autoreleasePoolPop(void *), *objc_retain(void *);

/* fixed arguments only: arm64 passes variadic ones on the stack, and the methods read them from registers */
typedef void *(*send_string_t)(void *, SEL, const char *);
typedef void *(*send_pair_t)(void *, SEL, void *, void *);
typedef void *(*send_error_t)(void *, SEL, void *, long, void *);

void *darling_stub_swift_error(const char *symbol)
{
	int saved = errno;
	void *pool = objc_autoreleasePoolPush();
	void *string = objc_getClass("NSString"), *class = objc_getClass("NSError"), *error = NULL;
	send_string_t make = (send_string_t)objc_msgSend;
	SEL utf8 = sel_registerName("stringWithUTF8String:");

	if (class && string) {
		void *info = ((send_pair_t)objc_msgSend)(objc_getClass("NSDictionary"),
		    sel_registerName("dictionaryWithObject:forKey:"), make(string, utf8, symbol),
		    make(string, utf8, "NSLocalizedDescription"));
		/* 78 is ENOSYS */
		error = objc_retain(((send_error_t)objc_msgSend)(class, sel_registerName("errorWithDomain:code:userInfo:"),
		    make(string, utf8, "DarlingStubs"), 78, info));
	}
	objc_autoreleasePoolPop(pool);
	if (!error) {
		dprintf(2, "darling-stubs: %s: cannot create the NSError to throw, is Foundation loaded? aborting\n", symbol);
		abort();
	}
	errno = saved;
	return error;
}
