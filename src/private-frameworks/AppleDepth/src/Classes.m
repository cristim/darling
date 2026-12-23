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

@interface ADAdaptiveCorrectionDualCameraCalibrationModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADAdaptiveCorrectionDualCameraCalibrationModel)
@interface ADAdaptiveCorrectionPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADAdaptiveCorrectionPipeline)
@interface ADAdaptiveCorrectionPipelineParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADAdaptiveCorrectionPipelineParameters)
@interface ADAnchoredVector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADAnchoredVector)
@interface ADExecutor : NSObject {
	id _engineType;
	id _espressoRunner;
	id _inputOrientation;
	id _inputRoi;
	id _rotationConstant;
	id _rotationPreference;
}
@end
STUBGEN_CLASS_IMPL(ADExecutor)
@interface ADBinocularDepthExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthExecutor)
@interface ADExecutorParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADExecutorParameters)
@interface ADBinocularDepthExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthExecutorParameters)
@interface ADFlow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADFlow)
@interface ADBinocularDepthFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthFlow)
@interface ADBinocularDepthOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthOutput)
@interface ADBinocularDepthPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthPipeline)
@interface ADPipelineParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPipelineParameters)
@interface ADBinocularDepthPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthPipelineParameters)
@interface ADBinocularDepthWarperMesh : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADBinocularDepthWarperMesh)
@interface ADConfidenceLevelRanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADConfidenceLevelRanges)
@interface ADDensifiedLiDARFocusAssistExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADDensifiedLiDARFocusAssistExecutor)
@interface ADDensifiedLiDARFocusAssistExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADDensifiedLiDARFocusAssistExecutorParameters)
@interface ADDensifiedLiDARFocusAssistFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADDensifiedLiDARFocusAssistFlow)
@interface ADDensifiedLiDARFocusAssistPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDensifiedLiDARFocusAssistPipeline)
@interface ADDensifiedLiDARFocusAssistPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADDensifiedLiDARFocusAssistPipelineParameters)
@interface ADDepthScaler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDepthScaler)
@interface ADDeviceConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDeviceConfiguration)
@interface ADDisparityToDepthFitEstimatorParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDisparityToDepthFitEstimatorParameters)
@interface ADDisparityToDepthFitResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDisparityToDepthFitResult)
@interface ADDisparityToDepthLRUParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDisparityToDepthLRUParameters)
@interface ADDisparityToDepthWorldPointsContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDisparityToDepthWorldPointsContainer)
@interface ADDispartiyToDepthFitEstimator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADDispartiyToDepthFitEstimator)
@interface ADEmbeddings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEmbeddings)
@interface ADEspressoBinocularDepthInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoBinocularDepthInferenceDescriptor)
@interface ADEspressoDensifiedLiDARFocusAssistInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoDensifiedLiDARFocusAssistInferenceDescriptor)
@interface ADEspressoJasperColorInFieldCalibrationBackendInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoJasperColorInFieldCalibrationBackendInferenceDescriptor)
@interface ADEspressoJasperColorInFieldCalibrationFrontendInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoJasperColorInFieldCalibrationFrontendInferenceDescriptor)
@interface ADEspressoJasperColorInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoJasperColorInferenceDescriptor)
@interface ADEspressoJasperColorV2InferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoJasperColorV2InferenceDescriptor)
@interface ADEspressoJasperToColorTransformCorrectionBackendInfrerenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoJasperToColorTransformCorrectionBackendInfrerenceDescriptor)
@interface ADEspressoJasperToColorTransformCorrectionFrontendInfrerenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoJasperToColorTransformCorrectionFrontendInfrerenceDescriptor)
@interface ADEspressoMetricDepthInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoMetricDepthInferenceDescriptor)
@interface ADEspressoMonocularInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoMonocularInferenceDescriptor)
@interface ADEspressoMonocularStillsInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoMonocularStillsInferenceDescriptor)
@interface ADEspressoMonocularV2InferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoMonocularV2InferenceDescriptor)
@interface ADEspressoMonocularVideoInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoMonocularVideoInferenceDescriptor)
@interface ADEspressoPCEDisparityColorInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoPCEDisparityColorInferenceDescriptor)
@interface ADEspressoPearlColorInFieldCalibrationBackendInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoPearlColorInFieldCalibrationBackendInferenceDescriptor)
@interface ADEspressoPearlColorInFieldCalibrationFrontendInferenceDescriptor : NSObject {
}
@end
