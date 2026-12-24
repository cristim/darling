// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
// CFLAGS: -I src/libdarlingstubs/include -L/usr/lib/darling -ldarlingstubs -lobjc
//
// The metadata that DARLING_STUB_SWIFT_TYPE returns, used the way a Swift caller and the runtime use it, and the
// error that DARLING_STUB_SWIFT_THROWS throws, with self and the callee-saved registers kept (checked on arm64). Also
// the descriptors of DARLING_STUB_SWIFT_DESCRIPTOR, resolved by the runtime through symbolic references.
// Guest: clang with the CFLAGS above, from the source root; needs /usr/lib/swift/libswiftCore.dylib.
#include <darling-stubs.h>
#include <dlfcn.h>
#import <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <pthread.h>
#include <signal.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

DARLING_STUB_SWIFT_TYPE(class_accessor, "_$s11DarlingTest1CCMa", DARLING_STUB_SWIFT_CLASS)
DARLING_STUB_SWIFT_TYPE(struct_accessor, "_$s11DarlingTest1SVMa", DARLING_STUB_SWIFT_STRUCT)
DARLING_STUB_SWIFT_TYPE(enum_accessor, "_$s11DarlingTest1EOMa", DARLING_STUB_SWIFT_ENUM)
DARLING_STUB_SWIFT_TYPE(paired_accessor, "_$s11DarlingTest1DCMa", DARLING_STUB_SWIFT_CLASS)

DARLING_STUB_SWIFT_DESCRIPTOR("$s11DarlingTest1PMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s11DarlingTest1SVMn", 0x51, "\"_$s11DarlingTest1SVMa\" - .")
DARLING_STUB_SWIFT_CLASS_DESCRIPTOR("$s11DarlingTest1CCMn", "\"_$s11DarlingTest1CCMa\" - .")
extern const char protocol_descriptor[] __asm__("_$s11DarlingTest1PMp");
extern const char struct_type_descriptor[] __asm__("_$s11DarlingTest1SVMn");
extern const char class_type_descriptor[] __asm__("_$s11DarlingTest1CCMn");

__attribute__((objc_runtime_name("_TtC11DarlingTest1D")))
@interface Paired : NSObject
@end
@implementation Paired
@end

#define SWIFTCALL __attribute__((swiftcall))
typedef SWIFTCALL darling_stub_metadata_t (*accessor_t)(long request);
typedef struct { const char *data; size_t length; } type_name_t;
typedef SWIFTCALL const void *(*lookup_t)(const char *name, size_t length, const void *context, const void *const *args);

static int failures;

static void check(int ok, const char *what) {
	if (!ok && ++failures)
		fprintf(stderr, "FAIL: %s\n", what);
}

// The accessors are C functions here: a call with another convention that the compiler can see becomes a trap.
__attribute__((noinline)) static void *first_call(void *volatile accessor) { return (void *)((accessor_t)accessor)(0).metadata; }

/* The type that a mangled name of a symbolic reference to a descriptor, then suffix, stands for. */
static const void *resolve(lookup_t lookup, const void *descriptor, const char *suffix) {
	static char name[8] = { 1 }; // 1: direct reference to a context. Static, to be within 32 bits of it
	int32_t offset = (int32_t)((const char *)descriptor - (name + 1));
	memcpy(name + 1, &offset, sizeof(offset));
	strcpy(name + 5, suffix);
	return lookup(name, 5 + strlen(suffix), NULL, NULL);
}

#define THROWER "_$s11DarlingTest1fyyKF"
DARLING_STUB_SWIFT_THROWS(thrower, THROWER, "")
typedef SWIFTCALL long (*thrower_t)(__attribute__((swift_context)) void *, __attribute__((swift_error_result)) void **);
#define SEND(type, object, selector) ((type (*)(id, SEL))objc_msgSend)(object, sel_registerName(selector))

static void *call_thrower(void) {
	void *error = NULL;
#ifdef __arm64__
	register thrower_t x16 __asm__("x16") = (thrower_t)thrower;
	register long x19 __asm__("x19") = 19, x20 __asm__("x20") = 20, x21 __asm__("x21") = 0, x22 __asm__("x22") = 22,
	    x23 __asm__("x23") = 23, x24 __asm__("x24") = 24, x25 __asm__("x25") = 25, x26 __asm__("x26") = 26,
	    x27 __asm__("x27") = 27, x28 __asm__("x28") = 28;
	register double d8 __asm__("d8") = 8, d15 __asm__("d15") = 15;
	__asm__ volatile("blr x16" : "+r"(x16), "+r"(x19), "+r"(x20), "+r"(x21), "+r"(x22), "+r"(x23), "+r"(x24),
	    "+r"(x25), "+r"(x26), "+r"(x27), "+r"(x28), "+w"(d8), "+w"(d15) :: "x0", "x1", "x2", "x3", "x4", "x5", "x6", "x7",
	    "x8", "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x17", "x30", "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7",
	    "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23", "v24", "v25", "v26", "v27", "v28", "v29", "v30", "v31",
	    "cc", "memory");
	check(x20 == 20, "self");
	check(x19 == 19 && x22 == 22 && x23 == 23 && x24 == 24 && x25 == 25 && x26 == 26 && x27 == 27 && x28 == 28
	    && d8 == 8 && d15 == 15, "callee-saved registers");
	error = (void *)x21;
#else
	((thrower_t)thrower)(NULL, &error);
#endif
	return error;
}

// in a child, so that the Foundation it loads (and what that brings in) is absent from the metadata checks
static void throws_check(void) {
	int status = 0;
	pid_t checks = fork();
	if (checks) {
		check(checks > 0 && waitpid(checks, &status, 0) == checks && !status, "throwing placeholder");
		return;
	}
	failures = 0;
	// without Foundation there is no error to throw, and a success would be a lie
	pid_t child = fork();
	if (!child) {
		call_thrower();
		_exit(0);
	}
	waitpid(child, &status, 0);
	check(WIFSIGNALED(status) && WTERMSIG(status) == SIGABRT, "abort without Foundation");
	check(dlopen("/System/Library/Frameworks/Foundation.framework/Foundation", RTLD_NOW | RTLD_GLOBAL) != NULL, "Foundation");
	id error = (id)call_thrower();
	check(error && !strcmp(SEND(const char *, SEND(id, error, "domain"), "UTF8String"), "DarlingStubs")
	    && SEND(long, error, "code") == 78, "NSError domain and code");
	check(error && !strcmp(SEND(const char *, SEND(id, error, "localizedDescription"), "UTF8String"), THROWER), "symbol");
	SEND(void, error, "release"); // Swift releases an error box with objc_release
	_exit(!!failures);
}

int main(void)
{
	static _Atomic(const void *) early, twin;
	char said[2048] = "";
	int fds[2], saved = dup(2);

	throws_check(); // first, while neither Foundation nor libswiftCore is loaded

	// without libswiftCore there is no metadata, and the reason is printed once
	pipe(fds);
	dup2(fds[1], 2);
	for (int i = 0; i < 2; i++)
		darling_stub_swift_metadata(&early, "_$s11DarlingTest1XVMa", DARLING_STUB_SWIFT_STRUCT);

	void *core = dlopen("/usr/lib/swift/libswiftCore.dylib", RTLD_NOW | RTLD_GLOBAL);
	void *(*alloc_object)(const void *, size_t, size_t) = dlsym(core, "swift_allocObject");
	void *(*retain)(void *) = dlsym(core, "swift_retain");
	void (*release)(void *) = dlsym(core, "swift_release");
	SWIFTCALL type_name_t (*type_name)(const void *, bool) = dlsym(core, "swift_getTypeName");

	Class paired = (Class)first_call((void *)paired_accessor);
	dup2(saved, 2);
	ssize_t got = read(fds[0], said, sizeof(said) - 1);
	char *why = strstr(said, "no metadata: ");
	check(got > 0 && why && !strstr(why + 1, "no metadata: "), "one reason line");
	check(strstr(said, "DCMa is a placeholder, returning placeholder metadata\n") != NULL, "notice");
	if (!paired || !alloc_object || !retain || !release || !type_name) {
		fprintf(stderr, "FAIL: no paired class or libswiftCore entry: %s\n", said);
		return 1;
	}
	check(class_getSuperclass(paired) == [Paired class], "paired superclass");
	check(class_getInstanceSize(paired) == 256, "paired instance size");
	id instance = [[paired alloc] init];
	check([instance isKindOfClass:[Paired class]], "paired isKindOfClass");
	[instance release];
	Class other = objc_allocateClassPair([NSObject class], "DarlingTest.F", 0); // in no image
	objc_registerClassPair(other);
	static _Atomic(const void *) late;
	Class far = (Class)darling_stub_swift_metadata(&late, "_$s11DarlingTest1FCMa", DARLING_STUB_SWIFT_CLASS);
	check(far && class_getSuperclass(far) == other, "superclass from another image");

	void *volatile accessors[] = { (void *)class_accessor, (void *)struct_accessor, (void *)enum_accessor };
	const void *metadata[3];
	for (int i = 0; i < 3; i++) {
		// the first calls race, so that one build has to win
		pthread_t threads[8];
		void *seen;
		for (int t = 0; t < 8; t++)
			pthread_create(&threads[t], NULL, first_call, accessors[i]);
		darling_stub_metadata_t r = ((accessor_t)accessors[i])(0);
		metadata[i] = r.metadata;
		check(r.state == 0 && r.metadata, "metadata");
		for (int t = 0; t < 8; t++) {
			pthread_join(threads[t], &seen);
			check(seen == r.metadata, "same pointer from every call");
		}
		if (!r.metadata)
			return 1;
		type_name_t name = type_name(r.metadata, true);
		check(name.length && strstr(name.data, "DarlingTest"), "swift_getTypeName");
	}

	Class cls = (Class)metadata[0];
	uint32_t size;
	memcpy(&size, (const char *)metadata[0] + 0x30, sizeof(size));
	check(size == 256 && class_getInstanceSize(cls) == size, "class instance size");
	check(darling_stub_swift_metadata(&twin, "_$s11DarlingTest1CCMa", DARLING_STUB_SWIFT_CLASS) == metadata[0],
	    "one metadata per symbol");
	check(strstr(class_getName(cls), "DarlingTest") != NULL, "class_getName");
	[[cls alloc] release];
	id object = alloc_object(metadata[0], size, 15);
	retain(object), release(object);
	check([object retain] == object, "-retain");
	[object release];
	check([object class] == cls, "-class");
	check([object isKindOfClass:cls] && [object isKindOfClass:objc_getClass("_TtCs12_SwiftObject")], "isKindOfClass");
	retain(object), release(object), release(object); // the last reference

	for (int i = 1; i < 3; i++) {
		const uintptr_t *words = metadata[i];
		check(words[0] == (i == 1 ? 0x200 : 0x201), "metadata kind");
		// entries: destroy 1, initializeWithCopy 2, size 8, and for enums 11 to 13; the flags are at byte 80
		void *const *table = (void *const *)words[-1];
		SWIFTCALL void (*destroy)(void *, const void *) = table[1];
		SWIFTCALL void *(*copy)(void *, void *, const void *) = table[2];
		char from = 0, to = 0;
		check(table[8] == 0 && copy(&to, &from, metadata[i]) == &to, "value witnesses");
		destroy(&to, metadata[i]);
		check(!(*(const uint32_t *)(table + 10) & 0x200000) == (i == 1), "HasEnumWitnesses");
		if (i == 2) {
			SWIFTCALL unsigned (*tag)(const void *, const void *) = table[11];
			SWIFTCALL void (*project)(void *, const void *) = table[12];
			SWIFTCALL void (*inject)(void *, unsigned, const void *) = table[13];
			check(tag(&to, metadata[i]) == ~0u, "getEnumTag");
			project(&to, metadata[i]), inject(&to, 0, metadata[i]);
		}
	}

	/* the metadata names the exported descriptor, and the built one where none is exported (the enum) */
	check(((const void *const *)metadata[0])[8] == class_type_descriptor, "class description");
	check(((const void *const *)metadata[1])[1] == struct_type_descriptor, "struct description");
	const uint32_t *bounds = (const uint32_t *)class_type_descriptor + 6;
	check(bounds[0] == 2 && bounds[1] == 512, "class metadata bounds");
	check(strstr(type_name(metadata[1], true).data, "DarlingStub.$s11DarlingTest1SVMn") != NULL, "struct name");

	lookup_t lookup = (lookup_t)dlsym(core, "swift_getTypeByMangledNameInContext");
	check(lookup != NULL, "swift_getTypeByMangledNameInContext");
	if (lookup) {
		check(resolve(lookup, struct_type_descriptor, "") == metadata[1], "symbolic reference to a struct");
		const uintptr_t *any = resolve(lookup, protocol_descriptor, "_p");
		/* 3 words of inline buffer, the type and one witness table; value witness 8 is the size */
		check(any && ((const uintptr_t *)any[-1])[8] == 40, "size of any P");
		check(any && strstr(type_name(any, true).data, "DarlingStub.$s11DarlingTest1PMp"), "name of any P");
	}

	puts(failures ? "FAIL" : "PASS");
	return !!failures;
}
