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

@interface UAAccessibilityReaderSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAAccessibilityReaderSettings)
@interface UABaseSystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UABaseSystem)
@interface UAExpressionUserSwitch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAExpressionUserSwitch)
@interface UAHIDUserSwitch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAHIDUserSwitch)
@interface UALoginWindowFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UALoginWindowFeature)
@interface UALoginWindowFeatureManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UALoginWindowFeatureManager)
@interface UANameRecognitionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UANameRecognitionManager)
@interface UAPronunciationSubstitutionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAPronunciationSubstitutionModel)
@interface UASettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UASettings)
@interface UASettingsTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UASettingsTransaction)
@interface UAShortcutCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAShortcutCategory)
@interface UAShortcutFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAShortcutFeature)
@interface UAShortcutManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAShortcutManager)
@interface UASpeechSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UASpeechSettings)
@interface UASwitchUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UASwitchUtilities)
@interface UASystemSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UASystemSettings)
@interface UAUserSwitch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAUserSwitch)
@interface UAZoomSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAZoomSettings)
