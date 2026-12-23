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

@interface SCMLAnalysisConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLAnalysisConfiguration)
@interface SCMLAnalysisResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLAnalysisResult)
@interface SCMLDetectionBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLDetectionBox)
@interface SCMLHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLHandler)
@interface SCMLImageAnalysisResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageAnalysisResult)
@interface SCMLModelBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLModelBase)
@interface SCMLImageAnalyzer : SCMLModelBase {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageAnalyzer)
@interface SCMLImageDetectionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageDetectionResult)
@interface SCMLImageLabelCoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageLabelCoder)
@interface SCMLImageModelThresholds : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageModelThresholds)
@interface SCMLImageSanitization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageSanitization)
@interface SCMLImageSanitizationSignal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageSanitizationSignal)
@interface SCMLImageSanitizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageSanitizer)
@interface SCMLImageSanitizerConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageSanitizerConfiguration)
@interface SCMLImageSanitizerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLImageSanitizerRequest)
@interface SCMLLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLLog)
@interface SCMLMADEmbeddingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLMADEmbeddingResult)
@interface SCMLMADImageEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLMADImageEncoder)
@interface SCMLMADTextEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLMADTextEncoder)
@interface SCMLPeopleDetection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLPeopleDetection)
@interface SCMLPeopleDetectionAttributeSpan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLPeopleDetectionAttributeSpan)
@interface SCMLPeopleDetectionSpan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLPeopleDetectionSpan)
@interface SCMLPeopleDetector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLPeopleDetector)
@interface SCMLPeopleDetectorConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLPeopleDetectorConfiguration)
@interface SCMLPerformance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLPerformance)
@interface SCMLPerformanceResult : NSObject {
	id cpuInstructions;
	id cpuTime;
	id current;
	id maxpeak;
	id peakdelta;
	id recentpeak;
	id timeInterval;
}
@end
STUBGEN_CLASS_IMPL(SCMLPerformanceResult)
@interface SCMLTextSanitization : NSObject {
}
@end
