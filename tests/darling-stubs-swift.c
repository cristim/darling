// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
// CFLAGS: -I src/libdarlingstubs/include -L/usr/lib/darling -ldarlingstubs -lobjc
//
// The metadata that DARLING_STUB_SWIFT_TYPE returns, used the way a Swift caller and the runtime use it.
// Guest: clang with the CFLAGS above, from the source root; needs /usr/lib/swift/libswiftCore.dylib.
#include <darling-stubs.h>
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

DARLING_STUB_SWIFT_TYPE(class_accessor, "_$s10DarlingTest1CCMa", DARLING_STUB_SWIFT_CLASS)
DARLING_STUB_SWIFT_TYPE(struct_accessor, "_$s10DarlingTest1SVMa", DARLING_STUB_SWIFT_STRUCT)
DARLING_STUB_SWIFT_TYPE(enum_accessor, "_$s10DarlingTest1EOMa", DARLING_STUB_SWIFT_ENUM)

#define SWIFTCALL __attribute__((swiftcall))
typedef SWIFTCALL darling_stub_metadata_t (*accessor_t)(long request);

typedef struct {
	const char *data;
	size_t length;
} type_name_t;

static int failures;

static void check(int ok, const char *what)
{
	if (!ok) {
		fprintf(stderr, "FAIL: %s\n", what);
		failures++;
	}
}

#define THREADS 8

static void *first_call(void *accessor)
{
	return (void *)((accessor_t)accessor)(0).metadata;
}

int main(void)
{
	void *core = dlopen("/usr/lib/swift/libswiftCore.dylib", RTLD_NOW | RTLD_GLOBAL);
	if (!core) {
		fprintf(stderr, "FAIL: %s\n", dlerror());
		return 1;
	}
	void *(*alloc_object)(const void *, size_t, size_t) = dlsym(core, "swift_allocObject");
	void *(*retain)(void *) = dlsym(core, "swift_retain");
	void (*release)(void *) = dlsym(core, "swift_release");
	SWIFTCALL type_name_t (*type_name)(const void *, bool) = dlsym(core, "swift_getTypeName");
	if (!alloc_object || !retain || !release || !type_name) {
		fprintf(stderr, "FAIL: a libswiftCore entry is missing\n");
		return 1;
	}

	static const char *const names[] = { "class", "struct", "enum" };
	const accessor_t accessors[] = { (accessor_t)(void *)class_accessor, (accessor_t)(void *)struct_accessor,
	    (accessor_t)(void *)enum_accessor };
	const void *metadata[3];

	for (int i = 0; i < 3; i++) {
		// the first calls race, so that one build has to win
		pthread_t threads[THREADS];
		void *seen[THREADS];
		for (int t = 0; t < THREADS; t++)
			pthread_create(&threads[t], NULL, first_call, (void *)accessors[i]);
		for (int t = 0; t < THREADS; t++)
			pthread_join(threads[t], &seen[t]);
		darling_stub_metadata_t r = accessors[i](0);
		metadata[i] = r.metadata;
		check(r.state == 0 && r.metadata, names[i]);
		for (int t = 0; t < THREADS; t++)
			check(seen[t] == r.metadata, "same pointer from every call");
		if (!r.metadata)
			return 1;
		type_name_t name = type_name(r.metadata, true);
		check(name.length && strstr(name.data, "DarlingTest"), "swift_getTypeName");
		if (name.data)
			printf("%s: %.*s\n", names[i], (int)name.length, name.data);
	}

	Class cls = (Class)metadata[0];
	uint32_t size;
	memcpy(&size, (const char *)metadata[0] + 0x30, sizeof(size));
	check(size == 256, "class instance size");
	check(strstr(class_getName(cls), "DarlingTest") != NULL, "class_getName");

	id object = alloc_object(metadata[0], size, 15);
	check(object != NULL, "swift_allocObject");
	retain(object);
	release(object);
	check(((id (*)(id, SEL))objc_msgSend)(object, sel_registerName("retain")) == object, "-retain");
	((void (*)(id, SEL))objc_msgSend)(object, sel_registerName("release"));
	check(((Class (*)(id, SEL))objc_msgSend)(object, sel_registerName("class")) == cls, "-class");
	SEL is_kind = sel_registerName("isKindOfClass:");
	check(((BOOL (*)(id, SEL, Class))objc_msgSend)(object, is_kind, cls), "isKindOfClass: own class");
	check(((BOOL (*)(id, SEL, Class))objc_msgSend)(object, is_kind, objc_getClass("_TtCs12_SwiftObject")),
	    "isKindOfClass: superclass");
	retain(object);
	release(object);
	release(object); // the last reference

	for (int i = 1; i < 3; i++) {
		const uintptr_t *words = metadata[i];
		check(words[0] == (i == 1 ? 0x200 : 0x201), "metadata kind");
		// the value witness table: destroy is entry 1, initializeWithCopy 2, size 8
		void *const *table = (void *const *)words[-1];
		check((size_t)table[8] == 0, "value size");
		SWIFTCALL void *(*copy)(void *, void *, const void *) = table[2];
		SWIFTCALL void (*destroy)(void *, const void *) = table[1];
		char from = 0, to = 0;
		check(copy(&to, &from, metadata[i]) == &to, "initializeWithCopy");
		destroy(&to, metadata[i]);
	}

	if (failures)
		return 1;
	puts("PASS");
	return 0;
}
