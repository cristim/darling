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

@interface BrightnessSystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BrightnessSystem)
@interface BrightnessSystemClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BrightnessSystemClient)
@interface BrightnessSystemClientInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BrightnessSystemClientInternal)
@interface CBAdaptationClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBAdaptationClient)
@interface CBBlueLightClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBBlueLightClient)
@interface CBClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBClient)
@interface CBKeyboardPreferencesManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBKeyboardPreferencesManager)
#ifdef __arm64__
@interface CBPMPlatformMac : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBPMPlatformMac)
@interface CBPowerManagementModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBPowerManagementModule)
#endif
@interface CBTrueToneClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CBTrueToneClient)
@interface DisplayServicesClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DisplayServicesClient)
@interface KeyboardBrightnessClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(KeyboardBrightnessClient)
