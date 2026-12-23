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

@interface INCAppLaunchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCAppLaunchRequest)
@interface INCAppProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCAppProxy)
@interface INCCarPlayUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCCarPlayUtils)
@interface INCWidgetIntentProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCWidgetIntentProvider)
@interface INCChronoIntentProvider : INCWidgetIntentProvider {
}
@end
STUBGEN_CLASS_IMPL(INCChronoIntentProvider)
@interface INCWidgetOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCWidgetOptions)
@interface INCChronoOptions : INCWidgetOptions {
}
@end
STUBGEN_CLASS_IMPL(INCChronoOptions)
@interface INCDisplayLayoutMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCDisplayLayoutMonitor)
@interface INCExecutionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExecutionInfo)
@interface INCExecutionInfoResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExecutionInfoResolver)
@interface INCExtensionConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionConnection)
@interface INCExtensionError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionError)
@interface INCExtensionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionManager)
@interface INCExtensionPlugInBundleManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionPlugInBundleManager)
@interface INCExtensionProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionProxy)
@interface INCExtensionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionRequest)
@interface INCExtensionTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionTransaction)
@interface INCExtensionTransactionState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCExtensionTransactionState)
@interface INCIntentDefaultValueProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCIntentDefaultValueProvider)
@interface INCIntentExecutionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCIntentExecutionInfo)
@interface INCIntentExecutionInfoResolver : INCExecutionInfoResolver {
}
@end
STUBGEN_CLASS_IMPL(INCIntentExecutionInfoResolver)
@interface INCLocalExtensionRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCLocalExtensionRegistry)
@interface INCUserActivityExecutionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCUserActivityExecutionInfo)
