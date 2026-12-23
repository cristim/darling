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

@interface OS_sc_foveation_interface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_sc_foveation_interface)
@interface OS_sc_foveation_service : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_sc_foveation_service)
@interface OS_sc_invalidatable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_sc_invalidatable)
@interface OS_sc_server : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_sc_server)
@interface OS_sc_statistics_reporter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_sc_statistics_reporter)
@interface OS_sc_stereo_atlas_technique : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_sc_stereo_atlas_technique)
