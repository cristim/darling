// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Answers every message it does not implement with a zero result and reports it to libdarlingstubs.
#define STUBGEN_CLASS_IMPL(name) \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	@end

@interface _TtC26GenerativeModelsFoundation23ReadDataResponseWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26GenerativeModelsFoundation23ReadDataResponseWrapper)
@interface _TtCE26GenerativeModelsFoundationCSo14NSUserDefaults6Global : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCE26GenerativeModelsFoundationCSo14NSUserDefaults6Global)
@interface _TtCE26GenerativeModelsFoundationCSo14NSUserDefaults6Secure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCE26GenerativeModelsFoundationCSo14NSUserDefaults6Secure)
