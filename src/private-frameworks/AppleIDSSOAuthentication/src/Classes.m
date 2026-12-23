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

@interface AIDAAccountManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AIDAAccountManager)
@interface AIDAAnalyticsReporterRTC : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AIDAAnalyticsReporterRTC)
@interface AIDAMutableServiceContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AIDAMutableServiceContext)
@interface AIDAServiceContext : NSObject {
	id __telemetryTimeSeries;
	id _aaSignInFlowControllerDelegate;
	id _aaSignOutFlowControllerDelegate;
	id _authenticationResults;
	id _cdpUiProvider;
	id _hostWindow;
	id _operationUIPermissions;
	id _shouldForceOperation;
	id _signInContexts;
	id _signOutContexts;
}
@end
STUBGEN_CLASS_IMPL(AIDAServiceContext)
@interface AIDAServiceOperationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AIDAServiceOperationResult)
@interface AIDAServiceOwnersManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AIDAServiceOwnersManager)
