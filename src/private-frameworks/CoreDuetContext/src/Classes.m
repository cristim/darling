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

@interface _CDClientContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDClientContext)
@interface _CDContextMonitorManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextMonitorManager)
@interface _CDContextPredictionQueries : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextPredictionQueries)
@interface _CDContextQueries : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextQueries)
@interface _CDContextValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextValue)
@interface _CDContextualChangeRegistration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualChangeRegistration)
@interface _CDContextualChangeRegistrationMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualChangeRegistrationMO)
@interface _CDContextualKeyPath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualKeyPath)
@interface _CDContextualKeyPathAndValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualKeyPathAndValue)
@interface _CDContextualKeyPathMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualKeyPathMO)
@interface _CDContextualLocationRegistrationMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualLocationRegistrationMonitor)
@interface _CDContextualPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContextualPredicate)
@interface _CDCoreDataContextPersisting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDCoreDataContextPersisting)
@interface _CDDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDevice)
@interface _CDInMemoryContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInMemoryContext)
@interface _CDInMemoryUserContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInMemoryUserContext)
@interface _CDMDCSContextualPredicate : _CDContextualPredicate {
}
@end
STUBGEN_CLASS_IMPL(_CDMDCSContextualPredicate)
@interface _CDNetworkContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDNetworkContext)
@interface _CDPolicyBasedPersisting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPolicyBasedPersisting)
@interface _CDPredicateValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPredicateValidator)
@interface _CDSharedMemoryContextPersisting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSharedMemoryContextPersisting)
@interface _CDSystemTimeCallbackScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSystemTimeCallbackScheduler)
@interface _CDUserContextQueries : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDUserContextQueries)
@interface _CDUserContextServerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDUserContextServerClient)
@interface _CDUserContextService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDUserContextService)
@interface _CDXPCContextCodecs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDXPCContextCodecs)
