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

@interface ELSDefaults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSDefaults)
@interface ELSDocumentHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSDocumentHelper)
@interface ELSEntitlementUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSEntitlementUtilities)
@interface ELSEnvironment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSEnvironment)
@interface ELSEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSEvent)
@interface ELSManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSManager)
@interface ELSPrivacyPolicyDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSPrivacyPolicyDescription)
@interface ELSQueueEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSQueueEntry)
@interface ELSSnapshot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSSnapshot)
@interface ELSWhitelist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSWhitelist)
@interface ELSWhitelistEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ELSWhitelistEntry)
