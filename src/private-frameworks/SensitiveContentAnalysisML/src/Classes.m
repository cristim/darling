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
STUBGEN_CLASS_IMPL(SCMLTextSanitization)
@interface SCMLTextSanitizationSignal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLTextSanitizationSignal)
@interface SCMLTextSanitizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLTextSanitizer)
@interface SCMLTextSanitizerConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLTextSanitizerConfiguration)
@interface SCMLTextSanitizerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLTextSanitizerRequest)
@interface SCMLVideoAnalysisConfiguration : SCMLAnalysisConfiguration {
}
@end
STUBGEN_CLASS_IMPL(SCMLVideoAnalysisConfiguration)
@interface SCMLVideoAnalysisResult : SCMLAnalysisResult {
}
@end
STUBGEN_CLASS_IMPL(SCMLVideoAnalysisResult)
@interface SCMLVideoAnalyzer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLVideoAnalyzer)
@interface SCMLVideoDecoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLVideoDecoder)
@interface SCMLVideoFrame : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLVideoFrame)
@interface SCMLVideoFrameProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SCMLVideoFrameProcessor)
@interface _TtC26SensitiveContentAnalysisML10SCMLLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML10SCMLLocale)
@interface _TtC26SensitiveContentAnalysisML14SCMLNormalizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML14SCMLNormalizer)
@interface _TtC26SensitiveContentAnalysisML15SCMLPeopleCount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML15SCMLPeopleCount)
@interface _TtC26SensitiveContentAnalysisML16SCMLUserDefaults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML16SCMLUserDefaults)
@interface _TtC26SensitiveContentAnalysisML19SCMLSafetyGuardrail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML19SCMLSafetyGuardrail)
@interface _TtC26SensitiveContentAnalysisML20SCMLPersonAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML20SCMLPersonAttributes)
@interface _TtC26SensitiveContentAnalysisML22SCMLPeopleDetectorImpl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML22SCMLPeopleDetectorImpl)
@interface _TtC26SensitiveContentAnalysisML25SCMLSafetyGuardrailResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML25SCMLSafetyGuardrailResult)
@interface _TtC26SensitiveContentAnalysisML28SCMLPeopleDetectionAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML28SCMLPeopleDetectionAttribute)
@interface _TtC26SensitiveContentAnalysisML28SCMLPeopleDetectorImplResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML28SCMLPeopleDetectorImplResult)
@interface _TtC26SensitiveContentAnalysisML33SCMLCombinedImageSanitizerBackend : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26SensitiveContentAnalysisML33SCMLCombinedImageSanitizerBackend)
