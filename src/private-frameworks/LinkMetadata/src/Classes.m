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

@interface LNAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAction)
@interface LNActionConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfiguration)
@interface LNActionConfigurationCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationCondition)
@interface LNActionConfigurationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationContext)
@interface LNActionConfigurationSwitch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationSwitch)
@interface LNActionConfigurationSwitchCase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationSwitchCase)
@interface LNActionConfigurationWhen : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationWhen)
@interface LNActionConstraint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConstraint)
@interface LNActionDeprecationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDeprecationMetadata)
@interface LNActionDescriptionIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionIcon)
@interface LNActionDescriptionIconImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionIconImage)
@interface LNActionDescriptionIconNamed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionIconNamed)
@interface LNActionDescriptionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionMetadata)
@interface LNActionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionMetadata)
@interface LNActionParameterMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionParameterMetadata)
@interface LNActionPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionPrediction)
@interface LNActionSideEffect : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionSideEffect)
@interface LNActionSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionSummary)
@interface LNActionSummaryString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionSummaryString)
@interface LNAlternativeValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAlternativeValueType)
@interface LNAnyAppValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAnyAppValueType)
@interface LNAnyEntityType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAnyEntityType)
@interface LNAppShortcutNegativePhrase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAppShortcutNegativePhrase)
@interface LNAppShortcutOptionsCollectionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAppShortcutOptionsCollectionMetadata)
@interface LNAppShortcutParameterPresentationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAppShortcutParameterPresentationMetadata)
@interface LNApplicationActionsMetadata : NSObject {
