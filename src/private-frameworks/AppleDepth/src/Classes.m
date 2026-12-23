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
STUBGEN_CLASS_IMPL(ADEspressoPearlColorInFieldCalibrationFrontendInferenceDescriptor)
@interface ADEspressoStereoInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoStereoInferenceDescriptor)
@interface ADEspressoStereoV2InferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoStereoV2InferenceDescriptor)
@interface ADEspressoStillImageInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoStillImageInferenceDescriptor)
@interface ADLogManagerHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLogManagerHandler)
@interface ADFileLoggerHandler : ADLogManagerHandler {
}
@end
STUBGEN_CLASS_IMPL(ADFileLoggerHandler)
@interface ADFlowFrameInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADFlowFrameInput)
@interface ADFlowFrameOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADFlowFrameOutput)
@interface ADFlowFrameOutputPool : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADFlowFrameOutputPool)
@interface ADFusedDepthLoggerHandler : ADLogManagerHandler {
}
@end
STUBGEN_CLASS_IMPL(ADFusedDepthLoggerHandler)
@interface ADInFieldCalibrationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADInFieldCalibrationMetadata)
@interface ADInFieldCalibrationColorMetadata : ADInFieldCalibrationMetadata {
}
@end
STUBGEN_CLASS_IMPL(ADInFieldCalibrationColorMetadata)
@interface ADInFieldCalibrationInterSessionData : NSObject {
	id _isf;
	id _isfParameters;
}
@end
STUBGEN_CLASS_IMPL(ADInFieldCalibrationInterSessionData)
@interface ADInFieldCalibrationJasperMetadata : ADInFieldCalibrationMetadata {
}
@end
STUBGEN_CLASS_IMPL(ADInFieldCalibrationJasperMetadata)
@interface ADInFieldCalibrationPearlMetadata : ADInFieldCalibrationMetadata {
}
@end
STUBGEN_CLASS_IMPL(ADInFieldCalibrationPearlMetadata)
@interface ADJasperColorExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorExecutor)
@interface ADJasperColorExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorExecutorParameters)
@interface ADJasperColorFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorFlow)
@interface ADJasperColorInFieldCalibrationControllerParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationControllerParameters)
@interface ADJasperColorInFieldCalibrationExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationExecutor)
@interface ADJasperColorInFieldCalibrationExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationExecutorParameters)
@interface ADJasperColorInFieldCalibrationInterSessionData : ADInFieldCalibrationInterSessionData {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationInterSessionData)
@interface ADJasperColorInFieldCalibrationPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationPipeline)
@interface ADJasperColorInFieldCalibrationPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationPipelineParameters)
@interface ADJasperColorInFieldCalibrationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationResult)
@interface ADJasperColorInFieldCalibrationTelemetryData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInFieldCalibrationTelemetryData)
@interface ADJasperColorInfieldCalibrationFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorInfieldCalibrationFlow)
@interface ADJasperColorPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorPipeline)
@interface ADJasperColorPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorPipelineParameters)
@interface ADJasperColorStillsExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorStillsExecutor)
@interface ADJasperColorStillsExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorStillsExecutorParameters)
@interface ADJasperColorStillsPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorStillsPipeline)
@interface ADJasperColorStillsPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorStillsPipelineParameters)
@interface ADJasperColorV2Executor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorV2Executor)
@interface ADJasperColorV2ExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorV2ExecutorParameters)
@interface ADJasperColorV2Pipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorV2Pipeline)
@interface ADJasperColorV2PipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperColorV2PipelineParameters)
@interface ADJasperPearlInFieldCalibrationExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationExecutor)
@interface ADJasperPearlInFieldCalibrationExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationExecutorParameters)
@interface ADJasperPearlInFieldCalibrationInterSessionData : ADInFieldCalibrationInterSessionData {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationInterSessionData)
@interface ADJasperPearlInFieldCalibrationJasperInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationJasperInput)
@interface ADJasperPearlInFieldCalibrationPearlInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationPearlInput)
@interface ADJasperPearlInFieldCalibrationPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationPipeline)
@interface ADJasperPearlInFieldCalibrationPipelineParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationPipelineParameters)
@interface ADJasperPearlInFieldCalibrationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationResult)
@interface ADJasperPearlInFieldCalibrationTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlInFieldCalibrationTelemetry)
@interface ADJasperPearlTelemetryData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlTelemetryData)
@interface ADJasperPearlTriggeringTelemetryData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPearlTriggeringTelemetryData)
@interface ADJasperToColorTransformCorrectionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperToColorTransformCorrectionResult)
@interface ADLKTConfidenceParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLKTConfidenceParameters)
@interface ADLKTExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADLKTExecutor)
@interface ADLKTExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADLKTExecutorParameters)
@interface ADLKTFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADLKTFlow)
@interface ADLKTOpticalFlow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLKTOpticalFlow)
@interface ADLKTStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLKTStatistics)
@interface ADLKTTexturesDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLKTTexturesDescriptor)
@interface ADLineRansacParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLineRansacParameters)
@interface ADLogManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLogManager)
@interface ADMetalUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMetalUtils)
@interface ADMetricDepthExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADMetricDepthExecutor)
@interface ADMetricDepthExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMetricDepthExecutorParameters)
@interface ADMetricDepthFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADMetricDepthFlow)
@interface ADMetricDepthFrameStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMetricDepthFrameStatistics)
@interface ADMetricDepthPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMetricDepthPipeline)
@interface ADMetricDepthPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMetricDepthPipelineParameters)
@interface ADMonocularExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularExecutor)
@interface ADMonocularExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularExecutorParameters)
@interface ADMonocularFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularFlow)
@interface ADMonocularPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularPipeline)
@interface ADMonocularPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularPipelineParameters)
@interface ADMonocularStillsExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularStillsExecutor)
@interface ADMonocularStillsExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularStillsExecutorParameters)
@interface ADMonocularStillsPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularStillsPipeline)
@interface ADMonocularStillsPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularStillsPipelineParameters)
@interface ADMonocularV2Executor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularV2Executor)
@interface ADMonocularV2ExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularV2ExecutorParameters)
@interface ADMonocularV2Flow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularV2Flow)
@interface ADMonocularV2Pipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularV2Pipeline)
@interface ADMonocularV2PipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularV2PipelineParameters)
@interface ADMonocularVideoExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularVideoExecutor)
@interface ADMonocularVideoExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularVideoExecutorParameters)
@interface ADMonocularVideoFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularVideoFlow)
@interface ADMonocularVideoPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularVideoPipeline)
@interface ADMonocularVideoPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADMonocularVideoPipelineParameters)
@interface ADNetworkProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADNetworkProvider)
@interface ADNetworkProviderLayoutShape : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADNetworkProviderLayoutShape)
@interface ADNormals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADNormals)
@interface ADNormalsBuffer : NSObject {
	id _vertices;
}
@end
STUBGEN_CLASS_IMPL(ADNormalsBuffer)
@interface ADPCEDisparityColorExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADPCEDisparityColorExecutor)
@interface ADPCEDisparityColorExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADPCEDisparityColorExecutorParameters)
@interface ADPCEDisparityColorPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPCEDisparityColorPipeline)
@interface ADPCEDisparityColorPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADPCEDisparityColorPipelineParameters)
@interface ADPearlColorInFieldCalibrationControllerParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationControllerParameters)
@interface ADPearlColorInFieldCalibrationExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationExecutor)
@interface ADPearlColorInFieldCalibrationExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationExecutorParameters)
@interface ADPearlColorInFieldCalibrationInterSessionData : ADInFieldCalibrationInterSessionData {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationInterSessionData)
@interface ADPearlColorInFieldCalibrationPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationPipeline)
@interface ADPearlColorInFieldCalibrationPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationPipelineParameters)
@interface ADPearlColorInFieldCalibrationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationResult)
@interface ADPearlColorInFieldCalibrationTelemetryData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInFieldCalibrationTelemetryData)
@interface ADPearlColorInfieldCalibrationFlow : ADFlow {
}
@end
STUBGEN_CLASS_IMPL(ADPearlColorInfieldCalibrationFlow)
@interface ADRansacLine1DSolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADRansacLine1DSolver)
@interface ADRansacLine2DSolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADRansacLine2DSolver)
@interface ADRansacLineResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADRansacLineResult)
@interface ADSignpostUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADSignpostUtils)
@interface ADStereoExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADStereoExecutor)
@interface ADStereoExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADStereoExecutorParameters)
@interface ADStereoPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADStereoPipeline)
@interface ADStereoPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADStereoPipelineParameters)
@interface ADStereoV2Executor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADStereoV2Executor)
@interface ADStereoV2ExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADStereoV2ExecutorParameters)
@interface ADStereoV2Pipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADStereoV2Pipeline)
@interface ADStereoV2PipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADStereoV2PipelineParameters)
@interface ADTimeProfiler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADTimeProfiler)
@interface ADUserNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADUserNotifier)
@interface ADUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADUtils)
@interface ADVisualDepthBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthBuffer)
@interface ADVisualDepthExecutor : ADExecutor {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthExecutor)
@interface ADVisualDepthExecutorParameters : ADExecutorParameters {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthExecutorParameters)
@interface ADVisualDepthGeometry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthGeometry)
@interface ADVisualDepthKeyframeInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthKeyframeInput)
@interface ADVisualDepthMeshChunk : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthMeshChunk)
@interface ADVisualDepthMeshInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthMeshInput)
@interface ADVisualDepthMetalDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthMetalDescriptor)
@interface ADVisualDepthOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthOutput)
@interface ADVisualDepthPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthPipeline)
@interface ADVisualDepthPipelineParameters : ADPipelineParameters {
}
@end
STUBGEN_CLASS_IMPL(ADVisualDepthPipelineParameters)
@interface ADVisualLoggerHandler : ADLogManagerHandler {
}
@end
STUBGEN_CLASS_IMPL(ADVisualLoggerHandler)
@interface ADWorldToImageProjection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADWorldToImageProjection)
@interface AggregatedDataWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AggregatedDataWrapper)
@interface CVPixelBufferARCWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CVPixelBufferARCWrapper)
