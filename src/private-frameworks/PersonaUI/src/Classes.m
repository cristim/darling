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

@interface PRImageView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRImageView)
@interface PRLikenessCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRLikenessCache)
@interface PRLikenessCacheContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRLikenessCacheContext)
@interface PRLikenessView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRLikenessView)
@interface PRMonogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRMonogram)
@interface PRMonogramColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRMonogramColor)
@interface PRMonogramStringFormatter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRMonogramStringFormatter)
@interface PRMonogramStringValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRMonogramStringValidator)
@interface PRMonogramView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PRMonogramView)
@interface _PRMonogramFontSpec : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PRMonogramFontSpec)
