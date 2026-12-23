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

#ifdef __arm64__
@interface ASEProcessing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ASEProcessing)
@interface ASEProcessingT0 : NSObject {
	id _FD_state;
	id _FG_count;
	id _NFG_count;
	id _asePlatform;
	id _aseProcessingType;
	id _aseProcessingVersion;
	id _completionQueue;
	id _destinationHeight;
	id _destinationWidth;
	id _enhancementStrength;
	id _inputHeight;
	id _inputType;
	id _inputWidth;
	id _noiseMeterStepSize;
	id _numberOfProcessedFrames;
	id _numberOfRequestedFrames;
	id _numberOfScheduledFrames;
	id _prev_H1_7;
	id _prev_V1_7;
	id _prev_ratio_2D_1D;
	id _productType;
	id _scheduleQueue;
	id _scheduleSemaphone;
}
@end
STUBGEN_CLASS_IMPL(ASEProcessingT0)
@interface ASEProcessingT1 : ASEProcessingT0 {
}
@end
STUBGEN_CLASS_IMPL(ASEProcessingT1)
#endif
