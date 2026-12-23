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

@interface ANST3DPoseEstimate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANST3DPoseEstimate)
@interface ANSTActionClassifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionClassifier)
@interface ANSTConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTConfiguration)
@interface ANSTActionClassifierConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionClassifierConfiguration)
@interface ANSTAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTAlgorithm)
@interface ANSTActionDetector : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionDetector)
@interface ANSTActionDetectorConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionDetectorConfiguration)
@interface ANSTResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTResult)
@interface ANSTActionDetectorResult : ANSTResult {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionDetectorResult)
@interface ANSTObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTObject)
@interface ANSTActionDistribution : ANSTObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionDistribution)
@interface ANSTActionHighlightModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionHighlightModel)
@interface ANSTActionPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTActionPrediction)
@interface ANSTBaseNetworkEspresso : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTBaseNetworkEspresso)
@interface ANSTDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTDescriptor)
@interface ANSTE5MLNetwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTE5MLNetwork)
@interface ANSTExclaveAlgorithm : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTExclaveAlgorithm)
@interface ANSTExclaveAlgorithmConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTExclaveAlgorithmConfiguration)
@interface ANSTExclaveAlgorithmResult : ANSTResult {
}
@end
STUBGEN_CLASS_IMPL(ANSTExclaveAlgorithmResult)
@interface ANSTExclaveAlgorithmV1 : ANSTExclaveAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTExclaveAlgorithmV1)
@interface ANSTEyeBlinkEstimate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTEyeBlinkEstimate)
@interface ANSTEyeRectEstimate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTEyeRectEstimate)
@interface ANSTFace : ANSTObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTFace)
@interface ANSTFaceAttributeAlgorithm : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTFaceAttributeAlgorithm)
@interface ANSTFaceAttributeAlgorithmConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTFaceAttributeAlgorithmConfiguration)
@interface ANSTForegroundSegmentation : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTForegroundSegmentation)
@interface ANSTForegroundSegmentationConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTForegroundSegmentationConfiguration)
@interface ANSTForegroundSegmentationResult : ANSTResult {
}
@end
STUBGEN_CLASS_IMPL(ANSTForegroundSegmentationResult)
@interface ANSTForegroundSegmentation_Internal : ANSTForegroundSegmentation {
}
@end
STUBGEN_CLASS_IMPL(ANSTForegroundSegmentation_Internal)
@interface ANSTHand : ANSTObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTHand)
@interface ANSTISPAlgorithm : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPAlgorithm)
@interface ANSTISPAlgorithmConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPAlgorithmConfiguration)
@interface ANSTISPAlgorithmResult : ANSTResult {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPAlgorithmResult)
@interface ANSTISPAlgorithmV1 : ANSTISPAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPAlgorithmV1)
@interface ANSTISPAlgorithmV3 : ANSTISPAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPAlgorithmV3)
@interface ANSTISPInferenceConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPInferenceConfiguration)
@interface ANSTInferenceDescriptor : ANSTDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTInferenceDescriptor)
@interface ANSTISPInferenceDescriptor : ANSTInferenceDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPInferenceDescriptor)
@interface ANSTISPInferenceDescriptorV1 : ANSTISPInferenceDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPInferenceDescriptorV1)
@interface ANSTISPInferenceDescriptorV3 : ANSTISPInferenceDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPInferenceDescriptorV3)
@interface ANSTInferencePostprocessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTInferencePostprocessor)
@interface ANSTISPInferencePostprocessor : ANSTInferencePostprocessor {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPInferencePostprocessor)
@interface ANSTISPInferencePostprocessorV3 : ANSTISPInferencePostprocessor {
}
@end
STUBGEN_CLASS_IMPL(ANSTISPInferencePostprocessorV3)
@interface ANSTLabelDetection : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTLabelDetection)
@interface ANSTLabelDetectionConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTLabelDetectionConfiguration)
@interface ANSTLabelDetectionResult : ANSTResult {
}
@end
STUBGEN_CLASS_IMPL(ANSTLabelDetectionResult)
@interface ANSTLabelObject : ANSTObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTLabelObject)
@interface ANSTPersonInstanceSegmentation : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTPersonInstanceSegmentation)
@interface ANSTPersonInstanceSegmentationConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTPersonInstanceSegmentationConfiguration)
@interface ANSTPixelBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTPixelBuffer)
@interface ANSTPixelBufferDescriptor : ANSTDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTPixelBufferDescriptor)
@interface ANSTSkinToneEstimate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTSkinToneEstimate)
@interface ANSTSmileEstimate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTSmileEstimate)
@interface ANSTTensorData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTTensorData)
@interface ANSTTensorDescriptor : ANSTDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTTensorDescriptor)
@interface ANSTTensorSurface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTTensorSurface)
@interface ANSTUtility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTUtility)
@interface ANSTVMTrackerEspresso : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTVMTrackerEspresso)
@interface ANSTViSegHQInferenceConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTViSegHQInferenceConfiguration)
@interface ANSTViSegHQInitialFrameInferenceDescriptor : ANSTInferenceDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTViSegHQInitialFrameInferenceDescriptor)
@interface ANSTViSegHQRegularFrameInferenceDescriptor : ANSTInferenceDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTViSegHQRegularFrameInferenceDescriptor)
@interface ANSTViSegHQUpdateFrameInferenceDescriptor : ANSTInferenceDescriptor {
}
@end
STUBGEN_CLASS_IMPL(ANSTViSegHQUpdateFrameInferenceDescriptor)
@interface ANSTViSegHQUpdateFramePostProcessor : ANSTInferencePostprocessor {
}
@end
STUBGEN_CLASS_IMPL(ANSTViSegHQUpdateFramePostProcessor)
@interface ANSTVideoCaptionAlgorithm : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoCaptionAlgorithm)
@interface ANSTVideoCaptionAlgorithmCaptionState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoCaptionAlgorithmCaptionState)
@interface ANSTVideoCaptionAlgorithmConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoCaptionAlgorithmConfiguration)
@interface ANSTVideoFeatureExtractor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoFeatureExtractor)
@interface ANSTVideoFeatureExtractorConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoFeatureExtractorConfiguration)
@interface ANSTVideoFoundationModel : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoFoundationModel)
@interface ANSTVideoFoundationModelConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoFoundationModelConfiguration)
@interface ANSTVideoMaskRefineAlgorithm : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoMaskRefineAlgorithm)
@interface ANSTVideoMaskRefineAlgorithmConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoMaskRefineAlgorithmConfiguration)
@interface ANSTVideoMaskRefineAlgorithmResult : ANSTResult {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoMaskRefineAlgorithmResult)
@interface ANSTVideoMaskRefineAlgorithmV1 : ANSTVideoMaskRefineAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoMaskRefineAlgorithmV1)
@interface ANSTVideoMaskRefinerHQ : ANSTAlgorithm {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoMaskRefinerHQ)
@interface ANSTVideoMaskRefinerHQConfiguration : ANSTConfiguration {
}
@end
STUBGEN_CLASS_IMPL(ANSTVideoMaskRefinerHQConfiguration)
@interface _ANSTE5MLNetworkStateTensorTuple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANSTE5MLNetworkStateTensorTuple)
@interface _ANSTISPInferencePostprocessorV1 : ANSTISPInferencePostprocessor {
}
@end
STUBGEN_CLASS_IMPL(_ANSTISPInferencePostprocessorV1)
@interface _ANSTViSegHQUtility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANSTViSegHQUtility)
