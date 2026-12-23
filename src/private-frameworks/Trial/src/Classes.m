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

@interface TRIActiveExperimentsSysdiagnoseProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIActiveExperimentsSysdiagnoseProvider)
@interface TRIActiveFactorProvidersParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIActiveFactorProvidersParser)
@interface TRIActiveFactorProvidersParserGuardedData : NSObject {
	id hasIssuedWarnings;
	id overrideFactorPackDeploymentMap;
	id plplistGlobal;
	id plplistLocal;
	id targetedExperimentFactorPackDeploymentMap;
	id targetedRolloutDeploymentMap;
}
@end
STUBGEN_CLASS_IMPL(TRIActiveFactorProvidersParserGuardedData)
@interface TRIActiveRolloutsSysdiagnoseProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIActiveRolloutsSysdiagnoseProvider)
@interface TRIAllocationStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatus)
@interface TRIAllocationStatusCursor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatusCursor)
@interface TRIAllocationStatusDefaultProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatusDefaultProvider)
@interface TRIAllocationStatusProviderGuardedData : NSObject {
	id callbackTokens;
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatusProviderGuardedData)
@interface TRIAppContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAppContainer)
@interface TRIAssetIdFactorName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAssetIdFactorName)
@interface TRIBlockBasedSysdiagnoseInfoProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIBlockBasedSysdiagnoseInfoProvider)
@interface TRICCommandRunner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRICCommandRunner)
@interface TRICEnvironmentManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRICEnvironmentManager)
@interface TRICPrinter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRICPrinter)
@interface TRIClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClient)
@interface TRIClientFactorPackStreamingParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClientFactorPackStreamingParser)
@interface TRIClientFactorPackStreamingWriter : NSObject {
