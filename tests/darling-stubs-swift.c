// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
// CFLAGS: -x objective-c -I src/libdarlingstubs/include -L/usr/lib/darling -ldarlingstubs -lobjc
//
// The metadata that DARLING_STUB_SWIFT_TYPE returns, used the way a Swift caller and the runtime use it.
// Guest: clang with the CFLAGS above, from the source root; needs /usr/lib/swift/libswiftCore.dylib.
#include <darling-stubs.h>
#include <dlfcn.h>
#import <objc/NSObject.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
#include <fcntl.h>
#include <execinfo.h>

DARLING_STUB_SWIFT_TYPE(class_accessor, "_$s11DarlingTest1CCMa", DARLING_STUB_SWIFT_CLASS)
DARLING_STUB_SWIFT_TYPE(struct_accessor, "_$s11DarlingTest1SVMa", DARLING_STUB_SWIFT_STRUCT)
DARLING_STUB_SWIFT_TYPE(enum_accessor, "_$s11DarlingTest1EOMa", DARLING_STUB_SWIFT_ENUM)
DARLING_STUB_SWIFT_TYPE(paired_accessor, "_$s11DarlingTest1DCMa", DARLING_STUB_SWIFT_CLASS)

__attribute__((objc_runtime_name("_TtC11DarlingTest1D")))
@interface Paired : NSObject
@end
@implementation Paired
@end

#define SWIFTCALL __attribute__((swiftcall))
typedef SWIFTCALL darling_stub_metadata_t (*accessor_t)(long request);
typedef struct { const char *data; size_t length; } type_name_t;

static int failures;

static void check(int ok, const char *what) {
	if (!ok && ++failures)
		fprintf(stderr, "FAIL: %s\n", what);
}

// not inlined: the accessors are C functions here, and a visible call with another convention compiles to a trap
__attribute__((noinline)) static void *first_call(void *volatile accessor) { return (void *)((accessor_t)accessor)(0).metadata; }

static int g_saved = 2, g_pipe = -1;
static const char *volatile g_step = "start";
static void died(int sig)
{
	char b[2048]; void *pcs[32]; ssize_t n;
	dup2(g_saved, 2);
	dprintf(2, "DIED signal %d at step: %s\n", sig, g_step);
	if (g_pipe >= 0) { fcntl(g_pipe, F_SETFL, O_NONBLOCK); while ((n = read(g_pipe, b, sizeof b)) > 0) write(2, b, n); }
	backtrace_symbols_fd(pcs, backtrace(pcs, 32), 2);
	_exit(99);
}

int main(void)
{
	signal(SIGTRAP, died); signal(SIGSEGV, died); signal(SIGBUS, died); signal(SIGILL, died); signal(SIGABRT, died);
	static _Atomic(const void *) early, twin;
	char said[2048] = "";
	int fds[2], saved = dup(2);

	// without libswiftCore there is no metadata, and the reason is printed once
	pipe(fds);
	g_saved = saved; g_pipe = fds[0]; g_step = "without core";
	dup2(fds[1], 2);
	for (int i = 0; i < 2; i++)
		darling_stub_swift_metadata(&early, "_$s11DarlingTest1XVMa", DARLING_STUB_SWIFT_STRUCT);

	g_step = "dlopen core";
	void *core = dlopen("/usr/lib/swift/libswiftCore.dylib", RTLD_NOW | RTLD_GLOBAL);
	void *(*alloc_object)(const void *, size_t, size_t) = dlsym(core, "swift_allocObject");
	void *(*retain)(void *) = dlsym(core, "swift_retain");
	void (*release)(void *) = dlsym(core, "swift_release");
	SWIFTCALL type_name_t (*type_name)(const void *, bool) = dlsym(core, "swift_getTypeName");

	g_step = "paired accessor";
	Class paired = (Class)first_call((void *)paired_accessor);
	g_step = "after";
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
	g_step = "paired instance";
	id instance = [[paired alloc] init];
	check([instance isKindOfClass:[Paired class]], "paired isKindOfClass");
	[instance release];
	g_step = "other image";
	Class other = objc_allocateClassPair([NSObject class], "DarlingTest.F", 0); // in no image
	objc_registerClassPair(other);
	static _Atomic(const void *) late;
	Class far = (Class)darling_stub_swift_metadata(&late, "_$s11DarlingTest1FCMa", DARLING_STUB_SWIFT_CLASS);
	check(far && class_getSuperclass(far) == other, "superclass from another image");

	void *volatile accessors[] = { (void *)class_accessor, (void *)struct_accessor, (void *)enum_accessor };
	const void *metadata[3];
	g_step = "accessor threads";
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

	g_step = "class object";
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

	g_step = "value witnesses";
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

	puts(failures ? "FAIL" : "PASS");
	return !!failures;
}
