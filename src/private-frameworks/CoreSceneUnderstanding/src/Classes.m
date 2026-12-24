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

@interface CSUBeamSearchConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUBeamSearchConfiguration)
@interface CSUCLIPImageEncoderV3 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPImageEncoderV3)
@interface CSUCLIPImageEncoderV3Configuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPImageEncoderV3Configuration)
@interface CSUCLIPImageEncoderV3NetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPImageEncoderV3NetworkOutput)
@interface CSUCLIPTextEncoderV3 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPTextEncoderV3)
@interface CSUCLIPTextEncoderV3Configuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPTextEncoderV3Configuration)
@interface CSUCLIPTextEncoderV3NetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPTextEncoderV3NetworkOutput)
@interface CSUCLIPV3 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPV3)
@interface CSUCLIPV3Configuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPV3Configuration)
@interface CSUCLIPV3Embedding : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCLIPV3Embedding)
@interface CSUCaptionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCaptionResult)
@interface CSUCaptionResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUCaptionResults)
@interface CSUDetectionPrintNetwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUDetectionPrintNetwork)
@interface CSUDetectionPrintNetworkConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUDetectionPrintNetworkConfiguration)
@interface CSUDetectionPrintNetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUDetectionPrintNetworkOutput)
@interface CSUDetectionPrintShape : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUDetectionPrintShape)
@interface CSUDistanceUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUDistanceUtils)
@interface CSUError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUError)
@interface CSUEspressoBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUEspressoBuffer)
@interface CSUImageCaptioner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUImageCaptioner)
@interface CSUImageCaptionerConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUImageCaptionerConfiguration)
@interface CSUImageCaptioningDecoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUImageCaptioningDecoder)
@interface CSUImageCaptioningDecoderConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUImageCaptioningDecoderConfiguration)
@interface CSUImageCaptioningEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUImageCaptioningEncoder)
@interface CSUImageCaptioningEncoderConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUImageCaptioningEncoderConfiguration)
@interface CSUKnowledgeEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUKnowledgeEntity)
@interface CSUKnowledgeEntityStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUKnowledgeEntityStore)
@interface CSUMetricOperatingPointCurve : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUMetricOperatingPointCurve)
@interface CSUObjectDetectionOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUObjectDetectionOptions)
@interface CSUObjectDetectionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUObjectDetectionResult)
@interface CSUPixelBufferDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUPixelBufferDescriptor)
@interface CSUSceneNetV5 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5)
@interface CSUSceneNetV5AestheticsTaxonomy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5AestheticsTaxonomy)
@interface CSUSceneNetV5Configuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5Configuration)
@interface CSUSceneNetV5CustomClassifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5CustomClassifier)
@interface CSUSceneNetV5CustomClassifierConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5CustomClassifierConfiguration)
@interface CSUSceneNetV5CustomClassifierNetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5CustomClassifierNetworkOutput)
@interface CSUSceneNetV5CustomClassifierTaxonomy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5CustomClassifierTaxonomy)
@interface CSUSceneNetV5DetectionTaxonomy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5DetectionTaxonomy)
@interface CSUSceneNetV5NetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5NetworkOutput)
@interface CSUSceneNetV5SceneLabelAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5SceneLabelAttributes)
@interface CSUSceneNetV5SceneTaxonomy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSceneNetV5SceneTaxonomy)
@interface CSUSearchableKnowledgeObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSearchableKnowledgeObject)
@interface CSUSearchableKnowledgeObjectStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSearchableKnowledgeObjectStore)
@interface CSUSmileySpotter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSmileySpotter)
@interface CSUSmileySpotterConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSmileySpotterConfiguration)
@interface CSUSmileySpotterModelInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSmileySpotterModelInput)
@interface CSUSmileySpotterModelOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSmileySpotterModelOutput)
@interface CSUTextEncoderInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderInput)
@interface CSUString : CSUTextEncoderInput {
}
@end
STUBGEN_CLASS_IMPL(CSUString)
@interface CSUSystemSearchTextEncoderV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1)
@interface CSUSystemSearchTextEncoderV1Configuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1Configuration)
@interface CSUSystemSearchTextEncoderV1Input : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1Input)
@interface CSUSystemSearchTextEncoderV1NetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1NetworkOutput)
@interface CSUSystemSearchTextEncoderV1StringInput : CSUSystemSearchTextEncoderV1Input {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1StringInput)
@interface CSUSystemSearchTextEncoderV1TokenEmbeddingInput : CSUSystemSearchTextEncoderV1Input {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1TokenEmbeddingInput)
@interface CSUSystemSearchTextEncoderV1TokenIDInput : CSUSystemSearchTextEncoderV1Input {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTextEncoderV1TokenIDInput)
@interface CSUSystemSearchTokenizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUSystemSearchTokenizer)
@interface CSUTaxonomy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTaxonomy)
@interface CSUTextEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoder)
@interface CSUTextEncoderConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderConfiguration)
@interface CSUTextEncoderE5ML : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5ML)
@interface CSUTextEncoderE5MLConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5MLConfiguration)
@interface CSUTextEncoderE5MLInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5MLInput)
@interface CSUTextEncoderE5MLNetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5MLNetworkOutput)
@interface CSUTextEncoderE5MLStringInput : CSUTextEncoderE5MLInput {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5MLStringInput)
@interface CSUTextEncoderE5MLTokenEmbeddingInput : CSUTextEncoderE5MLInput {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5MLTokenEmbeddingInput)
@interface CSUTextEncoderE5MLTokenIDInput : CSUTextEncoderE5MLInput {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderE5MLTokenIDInput)
@interface CSUTextEncoderOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTextEncoderOutput)
@interface CSUTokenEmbedding : CSUTextEncoderInput {
}
@end
STUBGEN_CLASS_IMPL(CSUTokenEmbedding)
@interface CSUTokenID : CSUTextEncoderInput {
}
@end
STUBGEN_CLASS_IMPL(CSUTokenID)
@interface CSUTokenizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUTokenizer)
@interface CSUVideoCaptioner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUVideoCaptioner)
@interface CSUVideoCaptionerConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUVideoCaptionerConfiguration)
@interface CSUVisualGenerationTextEncoderV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUVisualGenerationTextEncoderV1)
@interface CSUVisualGenerationTextEncoderV1Configuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUVisualGenerationTextEncoderV1Configuration)
@interface CSUVisualGenerationTextEncoderV1Input : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUVisualGenerationTextEncoderV1Input)
@interface CSUVisualGenerationTextEncoderV1NetworkOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSUVisualGenerationTextEncoderV1NetworkOutput)
