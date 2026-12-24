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

@interface SNAudioConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNAudioConfiguration)
@interface SNAudioCorrelationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNAudioCorrelationResult)
@interface SNAudioFileAnalyzer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNAudioFileAnalyzer)
@interface SNAudioOffsetResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNAudioOffsetResult)
@interface SNAudioStreamAnalyzer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNAudioStreamAnalyzer)
@interface SNClassification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNClassification)
@interface SNClassificationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNClassificationResult)
@interface SNClassifySoundRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNClassifySoundRequest)
@interface SNCopyFilesRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNCopyFilesRequest)
@interface SNCorrelateAudioRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNCorrelateAudioRequest)
@interface SNCreateFeaturePrintRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNCreateFeaturePrintRequest)
@interface SNDeleteFilesRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDeleteFilesRequest)
@interface SNDetectSignalThresholdRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDetectSignalThresholdRequest)
@interface SNDetectSoundActionsRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDetectSoundActionsRequest)
@interface SNDetectSoundRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDetectSoundRequest)
@interface SNDetectSpeechUtteranceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDetectSpeechUtteranceRequest)
@interface SNDetectionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDetectionResult)
@interface SNDirectionOfArrivalResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDirectionOfArrivalResult)
@interface SNDiscoverFileServerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDiscoverFileServerRequest)
@interface SNDistanceClassifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNDistanceClassifier)
@interface SNEstimateAudioOffsetRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNEstimateAudioOffsetRequest)
@interface SNEstimateDirectionOfArrivalRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNEstimateDirectionOfArrivalRequest)
@interface SNEstimateSpeechDistanceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNEstimateSpeechDistanceRequest)
@interface SNEstimateSpeechEmotionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNEstimateSpeechEmotionRequest)
@interface SNExceptionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNExceptionRequest)
@interface SNFeaturePrint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFeaturePrint)
@interface SNFileCopyingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileCopyingResult)
@interface SNFileDeletionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileDeletionResult)
@interface SNFileListingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileListingResult)
@interface SNFileServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileServer)
@interface SNFileServerDiscoveryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileServerDiscoveryResult)
@interface SNFileServerInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileServerInfo)
@interface SNFileSystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNFileSystem)
@interface SNGenerateShazamSignatureRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNGenerateShazamSignatureRequest)
@interface SNKShotFeaturizationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotFeaturizationResult)
@interface SNKShotFeaturizationStreamCompletion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotFeaturizationStreamCompletion)
@interface SNKShotFeaturizationStreamResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotFeaturizationStreamResult)
@interface SNKShotFeaturizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotFeaturizer)
@interface SNKShotLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotLabel)
@interface SNKShotSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotSegment)
@interface SNKShotSegmentationRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotSegmentationRequest)
@interface SNKShotSegmentationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNKShotSegmentationResult)
@interface SNLKFSResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNLKFSResult)
@interface SNLanguageAlignedAVFuser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNLanguageAlignedAVFuser)
@interface SNListFilesRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNListFilesRequest)
@interface SNMeasureLKFSRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNMeasureLKFSRequest)
@interface SNNullRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNNullRequest)
@interface SNNullResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNNullResult)
@interface SNResultsCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNResultsCollector)
@interface SNShazamSignatureResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNShazamSignatureResult)
@interface SNSignalThresholdResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSignalThresholdResult)
@interface SNSoundActionCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSoundActionCommand)
@interface SNSoundActionsResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSoundActionsResult)
@interface SNSpeechDistanceResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSpeechDistanceResult)
@interface SNSpeechEmotionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSpeechEmotionResult)
@interface SNSpeechUtteranceResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSpeechUtteranceResult)
@interface SNSystemAudioAnalyzer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSystemAudioAnalyzer)
@interface SNSystemService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNSystemService)
@interface SNTimeDurationConstraint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNTimeDurationConstraint)
@interface SNTimeUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SNTimeUtils)
@interface _SNAudioFileAnalyzer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_SNAudioFileAnalyzer)
@interface _SNClassification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_SNClassification)
@interface _SNClassificationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_SNClassificationResult)
@interface _SNClassifySoundRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_SNClassifySoundRequest)
@interface _SNTimeDurationConstraint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_SNTimeDurationConstraint)
