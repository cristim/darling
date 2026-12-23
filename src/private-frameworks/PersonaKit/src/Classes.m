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

@interface PRLikeness : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRLikeness)
@interface PRLikenessChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRLikenessChange)
@interface PRManagedLikeness : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRManagedLikeness)
@interface PRManagedLikenessChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRManagedLikenessChange)
@interface PRManagedPropagationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRManagedPropagationEvent)
@interface PRManagedScreenName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRManagedScreenName)
@interface PRPersonaServiceInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRPersonaServiceInterface)
@interface PRPersonaStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRPersonaStore)
