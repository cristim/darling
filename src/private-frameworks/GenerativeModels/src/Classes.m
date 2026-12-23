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

@interface GMAvailabilityWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GMAvailabilityWrapper)
@interface GMLanguageRecognizerRunner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GMLanguageRecognizerRunner)
@interface GMLanguageScriptValidatorRunner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GMLanguageScriptValidatorRunner)
@interface _TtC16GenerativeModels17CloudAvailability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC16GenerativeModels17CloudAvailability)
