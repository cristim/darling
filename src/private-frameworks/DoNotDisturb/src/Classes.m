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

@interface DNDAccountFeatureSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAccountFeatureSupport)
@interface DNDAppAction : NSObject {
	id _bundleIdentifier;
	id _enabled;
	id _encodedAction;
	id _identifier;
	id _rawAction;
}
@end
STUBGEN_CLASS_IMPL(DNDAppAction)
@interface DNDAppActionsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppActionsBox)
@interface DNDAppConfigurationService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppConfigurationService)
@interface DNDAppConfigurationTargetContentIdentifierPrefixesBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppConfigurationTargetContentIdentifierPrefixesBox)
@interface DNDAppInfo : NSObject {
	id _applicationIdentifier;
