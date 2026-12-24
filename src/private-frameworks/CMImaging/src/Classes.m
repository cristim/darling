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

@interface CMIBareMetalTexture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIBareMetalTexture)
@interface CMIBarePixelBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIBarePixelBuffer)
@interface CMIBlackLevelShadingCorrectionThumbnails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIBlackLevelShadingCorrectionThumbnails)
@interface CMIDeferredObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIDeferredObject)
@interface CMIDistortionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIDistortionModel)
@interface CMIExternalMemoryConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIExternalMemoryConfiguration)
@interface CMIExternalMemoryDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIExternalMemoryDescriptor)
@interface CMIExternalMemoryResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIExternalMemoryResource)
@interface CMIFFT : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFT)
@interface CMIFFTContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFTContext)
@interface CMIFFTDimension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFTDimension)
@interface CMIFFTEncode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFTEncode)
@interface CMIFFTExecutor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFTExecutor)
@interface CMIFFTPrime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFTPrime)
@interface CMIFFTTransformInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFFTTransformInternal)
@interface CMIFlexGTCStage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFlexGTCStage)
@interface CMIFuture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIFuture)
@interface CMIGuidedFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIGuidedFilter)
@interface CMIImmutableSmartStyleV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIImmutableSmartStyleV1)
@interface CMIInferenceResourceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIInferenceResourceDescriptor)
@interface CMIMetalEventSynchronizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIMetalEventSynchronizer)
@interface CMIModuleCalibration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIModuleCalibration)
@interface CMINoiseModels : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMINoiseModels)
@interface CMIRangeAllocator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIRangeAllocator)
@interface CMIResourceMetalTexture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIResourceMetalTexture)
@interface CMIResourceMetalTextureBiPlanarYUV : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIResourceMetalTextureBiPlanarYUV)
@interface CMIResourceMetalTextureDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIResourceMetalTextureDescriptor)
@interface CMISRLHumanFace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISRLHumanFace)
@interface CMISRLHumanFaceHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISRLHumanFaceHistory)
@interface CMISRLPlist : NSObject {
	id aETargetGainTh;
	id blueSigmaMaskC;
	id blueSigmaMaskM;
	id boostModelA;
	id boostModelB;
	id brightestFaceMaxLumaT0;
	id brightestFaceMaxLumaT1;
	id enableHRStrength;
	id extraBoostBlueMedianWeight;
	id extraBoostNonSkinLumaWhitePointT0;
	id extraBoostNonSkinLumaWhitePointT1;
	id extraBoostRedBlackPointT0;
	id extraBoostRedBlackPointT1;
	id extraBoostRedBlueMedianSumT0;
	id extraBoostRedBlueMedianSumT1;
	id extraBoostRedMedianWeight;
	id globalLimitStr;
	id globalLimitT0;
	id globalLimitT1;
	id globalLimitT2;
	id globalLimitT3;
	id hRboostModelA;
	id hRboostModelB;
	id hazeMaxT0;
	id hazeMaxT1;
	id localExtraBoost;
	id localLimitStr;
	id localLimitT0;
	id localLimitT1;
	id lumaSigmaMaskC;
	id lumaSigmaMaskM;
	id maxProfileFaceOrientation;
	id maxWhitePointNonSkinT0;
	id maxWhitePointNonSkinT1;
	id maxWhitePointSkinRedT0;
	id maxWhitePointSkinRedT1;
	id minFaceSizeT0;
	id minFaceSizeT0Landmarks;
	id minFaceSizeT1;
	id minFaceSizeT1Landmarks;
	id personMaskT0;
	id personMaskT1;
	id saturationStr;
	id saturationT0;
	id saturationT1;
	id skinMaskDefinitelyT;
	id skinMaskMaybeT;
}
@end
STUBGEN_CLASS_IMPL(CMISRLPlist)
@interface CMISRLv2Plist : NSObject {
	id biasFactorSRLv2;
	id faceExpDifThreshold;
	id maskThreshold;
	id matchPreview;
	id maxBoost_I;
	id maxBoost_II;
	id maxBoost_III;
	id maxBoost_IV;
	id maxBoost_V;
	id maxBoost_VI;
	id maxCurveBoost;
	id maxTargetRatioDarkening;
	id maxTargetRatioLimit;
	id minCurveBoost;
	id minDarken_I;
	id minDarken_II;
	id minDarken_III;
	id minDarken_IV;
	id minDarken_V;
	id minDarken_VI;
	id minFaceSize;
	id relightOnlyPersonMask;
	id targetMedian_I;
	id targetMedian_II;
	id targetMedian_III;
	id targetMedian_IV;
	id targetMedian_V;
	id targetMedian_VI;
	id toneSimilaritySigma;
}
@end
STUBGEN_CLASS_IMPL(CMISRLv2Plist)
@interface CMISSIM : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISSIM)
@interface CMISSIMConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISSIMConfig)
@interface CMIShadingFPNCorrectionImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIShadingFPNCorrectionImage)
@interface CMISharpnessScore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISharpnessScore)
@interface CMISharpnessScoreResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISharpnessScoreResult)
@interface CMISmartStyleCCMPriorGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleCCMPriorGenerator)
@interface CMISmartStyleCommonSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleCommonSettings)
@interface CMISmartStyleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleConfiguration)
@interface CMISmartStyleMetalRendererV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleMetalRendererV1)
@interface CMISmartStylePixelBufferRendererV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStylePixelBufferRendererV1)
@interface CMISmartStyleProxyRendererV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleProxyRendererV1)
@interface CMISmartStyleTuning : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleTuning)
@interface CMISmartStyleUtilitiesV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleUtilitiesV1)
@interface CMISmartStyleV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISmartStyleV1)
@interface CMIStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStatistics)
@interface CMIStatisticsResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStatisticsResult)
@interface CMIStyleEngineApplyStyle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineApplyStyle)
@interface CMIStyleEngineCoefficientConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCoefficientConverter)
@interface CMIStyleEngineCoefficientConverterF16ToF32 : CMIStyleEngineCoefficientConverter {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCoefficientConverterF16ToF32)
@interface CMIStyleEngineCoefficientConverterF32ToF16 : CMIStyleEngineCoefficientConverter {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCoefficientConverterF32ToF16)
@interface CMIStyleEngineCoefficientsFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCoefficientsFilter)
@interface CMIStyleEngineCoefficientsProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCoefficientsProcessor)
@interface CMIStyleEngineCoefficientsRingBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCoefficientsRingBuffer)
@interface CMIStyleEngineCommonSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCommonSettings)
@interface CMIStyleEngineConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineConfiguration)
@interface CMIStyleEngineCreateISPSTENCoefficients : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCreateISPSTENCoefficients)
@interface CMIStyleEngineCreateLinearSystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCreateLinearSystem)
@interface CMIStyleEngineCreateSpotlights : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCreateSpotlights)
@interface CMIStyleEngineCreateWeightPlanes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineCreateWeightPlanes)
@interface CMIStyleEngineDownScaler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineDownScaler)
@interface CMIStyleEngineIdentityCoefficientCreator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineIdentityCoefficientCreator)
@interface CMIStyleEngineImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineImage)
@interface CMIStyleEngineImageFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineImageFactory)
@interface CMIStyleEngineIntegrateCoefficients : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineIntegrateCoefficients)
@interface CMIStyleEngineProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineProcessor)
@interface CMIStyleEngineProcessorUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineProcessorUtilities)
@interface CMIStyleEngineSolveLinearSystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineSolveLinearSystem)
@interface CMIStyleEngineSolveLinearSystemAccelerate : CMIStyleEngineSolveLinearSystem {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineSolveLinearSystemAccelerate)
@interface CMIStyleEngineSolveLinearSystemGPU : CMIStyleEngineSolveLinearSystem {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineSolveLinearSystemGPU)
@interface CMIStyleEngineSolveLinearSystemMPS : CMIStyleEngineSolveLinearSystem {
}
@end
STUBGEN_CLASS_IMPL(CMIStyleEngineSolveLinearSystemMPS)
@interface CMISubjectRelightingANSTSkinToneLevelFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISubjectRelightingANSTSkinToneLevelFilter)
@interface CMISubjectRelightingShared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISubjectRelightingShared)
@interface CMISubjectRelightingStage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMISubjectRelightingStage)
@interface CMITileEngine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMITileEngine)
@interface CMITiledInferenceProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMITiledInferenceProcessor)
@interface CMITiledInferenceProcessorConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMITiledInferenceProcessorConfig)
@interface CMITiledInferenceProcessorNetworkConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMITiledInferenceProcessorNetworkConfig)
@interface CMITiledInferenceProcessorTilePipelineStage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMITiledInferenceProcessorTilePipelineStage)
@interface CMIVNRPrepareDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIVNRPrepareDescriptor)
@interface CMIVNRProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIVNRProcessor)
@interface CMIWarpStage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CMIWarpStage)
@interface CRGDimensions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGDimensions)
@interface CRGDerivedDimensions : CRGDimensions {
}
@end
STUBGEN_CLASS_IMPL(CRGDerivedDimensions)
@interface CRGPixelFormat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGPixelFormat)
@interface CRGDerivedPixelFormat : CRGPixelFormat {
}
@end
STUBGEN_CLASS_IMPL(CRGDerivedPixelFormat)
@interface CRGExplicitDimensions : CRGDimensions {
}
@end
STUBGEN_CLASS_IMPL(CRGExplicitDimensions)
@interface CRGExplicitPixelFormat : CRGPixelFormat {
}
@end
STUBGEN_CLASS_IMPL(CRGExplicitPixelFormat)
@interface CRGExternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGExternal)
@interface CRGExternalInput : CRGExternal {
}
@end
STUBGEN_CLASS_IMPL(CRGExternalInput)
@interface CRGExternalOutput : CRGExternal {
}
@end
STUBGEN_CLASS_IMPL(CRGExternalOutput)
@interface CRGGraph : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGGraph)
@interface CRGGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGGroup)
@interface CRGInputDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGInputDescriptor)
@interface CRGNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGNode)
@interface CRGOutputConstraints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGOutputConstraints)
@interface CRGOutputDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGOutputDescriptor)
@interface CRGPlanConstraints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGPlanConstraints)
@interface CRGStaticSupportROI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGStaticSupportROI)
@interface CRGStaticSupportROIWithReferencePort : CRGStaticSupportROI {
}
@end
STUBGEN_CLASS_IMPL(CRGStaticSupportROIWithReferencePort)
@interface CRGTextureDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CRGTextureDescriptor)
@interface CoefficientsDataWindow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CoefficientsDataWindow)
@interface CoefficientsRingData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CoefficientsRingData)
@interface FigM2MController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigM2MController)
@interface FigMetalAllocator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalAllocator)
@interface FigMetalAllocatorBackend : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalAllocatorBackend)
@interface FigMetalAllocatorBackendDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalAllocatorBackendDescriptor)
@interface FigMetalAllocatorDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalAllocatorDescriptor)
@interface FigMetalBufferDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalBufferDescriptor)
@interface FigMetalContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalContext)
@interface FigMetalExecutionStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalExecutionStatus)
@interface FigMetalTextureDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigMetalTextureDescriptor)
@interface FigRegToolboxGPU : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigRegToolboxGPU)
@interface FigRegWarpPPGPU : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigRegWarpPPGPU)
@interface FigRegWarpPPGPUShared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigRegWarpPPGPUShared)
@interface FigRegWarpPPGPUTuningParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FigRegWarpPPGPUTuningParams)
@interface GDCTransform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GDCTransform)
@interface RegWarpPP : NSObject {
}
@end
STUBGEN_CLASS_IMPL(RegWarpPP)
@interface SSCHistogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SSCHistogram)
@interface SSCHistogramResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SSCHistogramResult)
@interface STFIBPProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STFIBPProvider)
@interface VISProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VISProvider)
