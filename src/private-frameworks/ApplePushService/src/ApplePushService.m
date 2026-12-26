// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

__attribute__((visibility("default"))) NSString *const APSEnvironmentDevelopment = @"development";
__attribute__((visibility("default"))) NSString *const APSEnvironmentProduction = @"production";

// Stubs: the methods of these classes are not known. Each class answers every message that it does not implement with
// nil, NO or 0, and logs it.
#define STUB_CLASS(name) \
	__attribute__((visibility("default"))) \
	@interface name : NSObject \
	@end \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector \
	{ \
		return [super methodSignatureForSelector:selector] ?: DarlingStubMethodSignature(selector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)invocation \
	{ \
		DarlingStubForwardInvocation(self, invocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)selector \
	{ \
		return [super methodSignatureForSelector:selector] ?: DarlingStubMethodSignature(selector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)invocation \
	{ \
		DarlingStubForwardInvocation(self, invocation); \
	} \
	@end

STUB_CLASS(APSConnection)
