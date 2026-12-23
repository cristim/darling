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

@interface USKData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKData)
@interface USKLayerOffset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKLayerOffset)
@interface USKObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKObject)
@interface USKNode : USKObject {
}
@end
STUBGEN_CLASS_IMPL(USKNode)
@interface USKObjectPath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKObjectPath)
@interface USKProperty : USKObject {
}
@end
STUBGEN_CLASS_IMPL(USKProperty)
@interface USKResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKResource)
@interface USKResourcePath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKResourcePath)
@interface USKScene : USKObject {
}
@end
STUBGEN_CLASS_IMPL(USKScene)
@interface USKTimeCode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKTimeCode)
@interface USKToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKToken)
@interface USKUtility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKUtility)
@interface USKXForm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKXForm)
@interface USKXFormOp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(USKXFormOp)
