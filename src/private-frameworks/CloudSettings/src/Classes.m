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

@interface CloudSettingsDispatchingMediator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudSettingsDispatchingMediator)
@interface CloudSettingsManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudSettingsManager)
@interface CloudSettingsService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudSettingsService)
@interface CloudSettingsServiceDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudSettingsServiceDelegate)
@interface CloudSettingsStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudSettingsStore)
