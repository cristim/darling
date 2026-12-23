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

#ifdef __arm64__
@interface OAHSUAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSUAnalytics)
@interface OAHSUError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSUError)
@interface OAHSULog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSULog)
@interface OAHSUNVRAM : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSUNVRAM)
@interface OAHSUPrefs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSUPrefs)
@interface OAHSoftwareUpdateConstants : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSoftwareUpdateConstants)
@interface OAHSoftwareUpdateController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSoftwareUpdateController)
@interface OAHSoftwareUpdateDownloader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSoftwareUpdateDownloader)
@interface OAHSoftwareUpdateWindowController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHSoftwareUpdateWindowController)
@interface OAHUpdateServiceController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OAHUpdateServiceController)
#endif
