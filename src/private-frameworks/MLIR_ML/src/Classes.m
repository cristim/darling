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

@interface MLViewerGraphSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerGraphSPI)
@interface MLViewerNodePortSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodePortSPI)
@interface MLViewerNodePropertyDataSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodePropertyDataSPI)
@interface MLViewerNodePropertyEnumCaseSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodePropertyEnumCaseSPI)
@interface MLViewerNodePropertyEnumSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodePropertyEnumSPI)
@interface MLViewerNodePropertyStringSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodePropertyStringSPI)
@interface MLViewerNodeRegionSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodeRegionSPI)
@interface MLViewerNodeSPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MLViewerNodeSPI)
