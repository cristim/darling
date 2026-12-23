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

@interface MCResourceInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MCResourceInformation)
@interface MCResourceStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MCResourceStatus)
@interface _TtC12ModelCatalog17ResourceContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog17ResourceContainer)
@interface _TtC12ModelCatalog20SafetyFailureWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog20SafetyFailureWrapper)
@interface _TtC12ModelCatalog22GuardrailResultWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog22GuardrailResultWrapper)
@interface _TtC12ModelCatalog23DebugInformationWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog23DebugInformationWrapper)
@interface _TtC12ModelCatalog23ResourceBundleContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog23ResourceBundleContainer)
@interface _TtC12ModelCatalog23UseCaseAvailabilityInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog23UseCaseAvailabilityInfo)
@interface _TtC12ModelCatalog24AvailableUseCasesWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog24AvailableUseCasesWrapper)
@interface _TtC12ModelCatalog24UseCaseIdentifierWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog24UseCaseIdentifierWrapper)
@interface _TtC12ModelCatalog28SiriResourceAvailabilityInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog28SiriResourceAvailabilityInfo)
@interface _TtC12ModelCatalog29AcquireCoherenceTokenResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12ModelCatalog29AcquireCoherenceTokenResponse)
