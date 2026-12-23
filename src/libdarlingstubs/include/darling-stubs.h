/* SPDX-License-Identifier: GPL-3.0-only
 * Copyright (C) 2026 Darling Developers */

#ifndef DARLING_STUBS_H
#define DARLING_STUBS_H

#include <stddef.h>
#include <stdint.h>

/* Paths inside the guest. DARLING_STUBS_ROOT exists only so that the runtime test can run outside a prefix. */
#ifndef DARLING_STUBS_ROOT
#define DARLING_STUBS_ROOT ""
#endif
#define DARLING_STUBS_LOG_DIR DARLING_STUBS_ROOT "/private/var/log/darling-stubs/"
#define DARLING_STUBS_CONF DARLING_STUBS_ROOT "/private/etc/darling-stubs.conf"

#if defined(__x86_64__)
#define DARLING_STUBS_GPRS 6 /* rdi rsi rdx rcx r8 r9; a6 and a7 would be stack slots and are not logged */
#else
#define DARLING_STUBS_GPRS 8
#endif

/* One per generated stub function, a function-static; the runtime links it into a list on the first call. */
typedef struct darling_stub {
	const char *label;
	const char *argspec;
	_Atomic uint64_t calls;
	struct darling_stub *next;
} darling_stub_t;

void darling_stub_hit(darling_stub_t *stub, const void *caller, const long *gpr, const double *fpr);
void darling_stub_objc_hit(const char *class_name, const char *selector, const void *receiver, int is_meta);

/* The Objective-C entry, called by DarlingStubForwardInvocationLogged (darling-stub-forwarding.h). */
#ifdef __OBJC__
#include <objc/objc.h>
void darling_stub_objc_forward(id receiver, SEL selector);
#endif

/* Defines a C stub whose symbol is the exact .tbd name: it reports the call and returns 0. */
#define DARLING_STUB_FUNCTION(function, symbol, spec) \
	long function(long a0, long a1, long a2, long a3, long a4, long a5, long a6, long a7, \
	    double d0, double d1, double d2, double d3, double d4, double d5, double d6, double d7) __asm__(symbol); \
	long function(long a0, long a1, long a2, long a3, long a4, long a5, long a6, long a7, \
	    double d0, double d1, double d2, double d3, double d4, double d5, double d6, double d7) \
	{ \
		static darling_stub_t stub = { .label = symbol, .argspec = spec }; \
		const long gpr[8] = { a0, a1, a2, a3, a4, a5, a6, a7 }; \
		const double fpr[8] = { d0, d1, d2, d3, d4, d5, d6, d7 }; \
		darling_stub_hit(&stub, __builtin_return_address(0), gpr, fpr); \
		return 0; \
	}

/* A Swift type metadata accessor (a symbol that ends in Ma) returns MetadataResponse. A zero result would be read
 * through, so it returns minimal metadata that values can be allocated, copied and destroyed with; state 0 is
 * complete. The metadata is null without libswiftCore. */
typedef struct {
	const void *metadata;
	size_t state;
} darling_stub_metadata_t;

typedef enum { DARLING_STUB_SWIFT_CLASS, DARLING_STUB_SWIFT_STRUCT, DARLING_STUB_SWIFT_ENUM } darling_stub_swift_kind_t;

const void *darling_stub_swift_metadata(_Atomic(const void *) *cache, const char *symbol, darling_stub_swift_kind_t kind);

#define DARLING_STUB_SWIFT_TYPE(function, symbol, kind) \
	darling_stub_metadata_t function(long a0, long a1, long a2, long a3, long a4, long a5, long a6, long a7, \
	    double d0, double d1, double d2, double d3, double d4, double d5, double d6, double d7) __asm__(symbol); \
	darling_stub_metadata_t function(long a0, long a1, long a2, long a3, long a4, long a5, long a6, long a7, \
	    double d0, double d1, double d2, double d3, double d4, double d5, double d6, double d7) \
	{ \
		static darling_stub_t stub = { .label = symbol, .argspec = "" }; \
		static _Atomic(const void *) cache; \
		const long gpr[8] = { a0, a1, a2, a3, a4, a5, a6, a7 }; \
		const double fpr[8] = { d0, d1, d2, d3, d4, d5, d6, d7 }; \
		darling_stub_hit(&stub, __builtin_return_address(0), gpr, fpr); \
		return (darling_stub_metadata_t){ darling_stub_swift_metadata(&cache, symbol, kind), 0 }; \
	}

/* For a library whose zero results would pass for real successes, such as a key store: names the function and aborts. */
void darling_stub_abort(const char *label) __attribute__((noreturn));
#define DARLING_STUB_ABORT_FUNCTION(function, symbol) \
	void function(void) __asm__(symbol); \
	void function(void) \
	{ \
		darling_stub_abort(symbol); \
	}

#endif
