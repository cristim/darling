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

@interface CinematicFramingSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CinematicFramingSession)
@interface CinematicFramingSessionFramingParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CinematicFramingSessionFramingParameters)
@interface CinematicFramingSessionInputMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CinematicFramingSessionInputMetadata)
@interface CinematicFramingSessionOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CinematicFramingSessionOptions)
@interface DeskCamSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DeskCamSession)
@interface DeskCamSessionInputMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DeskCamSessionInputMetadata)
@interface DeskCamSessionOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DeskCamSessionOptions)
@interface Detection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(Detection)
@interface SubjectSelectionSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SubjectSelectionSession)
@interface VCCamera : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCCamera)
@interface VCProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCProcessor)
@interface VCTuningParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCTuningParameters)
