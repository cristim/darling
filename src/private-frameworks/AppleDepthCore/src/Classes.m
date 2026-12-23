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

@interface ADAggregatedPointCloudRefiner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADAggregatedPointCloudRefiner)
@interface ADAggregationParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADAggregationParameters)
@interface ADArgumentParserCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADArgumentParserCommand)
@interface ADArgumentParser : ADArgumentParserCommand {
}
@end
STUBGEN_CLASS_IMPL(ADArgumentParser)
@interface ADArgumentParserOptionalArgument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADArgumentParserOptionalArgument)
@interface ADArgumentParserPositionalArgument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADArgumentParserPositionalArgument)
@interface ADCameraCalibration : NSObject {
	id _cameraToPlatformTransform;
	id _distortionModel;
	id _intrinsicMatrix;
	id _pixelSize;
	id _referenceDimensions;
}
@end
STUBGEN_CLASS_IMPL(ADCameraCalibration)
@interface ADPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPreferences)
@interface ADCoreDeviceConfiguration : ADPreferences {
}
@end
STUBGEN_CLASS_IMPL(ADCoreDeviceConfiguration)
@interface ADPolynomialsLensDistortionModel : NSObject {
	id _polynomials;
}
@end
STUBGEN_CLASS_IMPL(ADPolynomialsLensDistortionModel)
@interface ADDynamicPolynomialsLensDistortionModel : ADPolynomialsLensDistortionModel {
}
@end
STUBGEN_CLASS_IMPL(ADDynamicPolynomialsLensDistortionModel)
@interface ADEspressoBufferHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoBufferHandle)
@interface ADEspressoImageDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoImageDescriptor)
@interface ADEspressoInferenceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoInferenceDescriptor)
@interface ADEspressoRunner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoRunner)
@interface ADEspressoRunnerV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoRunnerV1)
@interface ADEspressoRunnerV2 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADEspressoRunnerV2)
@interface ADFigCameraCalibrationSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADFigCameraCalibrationSource)
@interface ADImageDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADImageDescriptor)
@interface ADImageDimensions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADImageDimensions)
@interface ADImageSupportedSize : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADImageSupportedSize)
@interface ADInterSessionFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADInterSessionFilter)
@interface ADInterSessionFilterParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADInterSessionFilterParameters)
@interface ADJasperPointCloud : NSObject {
	id _additionalData;
	id _dataBuffer;
	id _pc;
}
@end
STUBGEN_CLASS_IMPL(ADJasperPointCloud)
@interface ADJasperPointCloudFilterParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPointCloudFilterParameters)
@interface ADJasperPointCloudFilterParamaters : ADJasperPointCloudFilterParameters {
}
@end
STUBGEN_CLASS_IMPL(ADJasperPointCloudFilterParamaters)
@interface ADLayoutUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADLayoutUtils)
@interface ADMagnificationForRadiusLensDistortionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMagnificationForRadiusLensDistortionModel)
@interface ADMillimeterRadiusPairsLensDistortionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADMillimeterRadiusPairsLensDistortionModel)
@interface ADModelBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADModelBuilder)
@interface ADMutableCameraCalibration : ADCameraCalibration {
}
@end
STUBGEN_CLASS_IMPL(ADMutableCameraCalibration)
@interface ADMutableJasperPointCloud : ADJasperPointCloud {
}
@end
STUBGEN_CLASS_IMPL(ADMutableJasperPointCloud)
@interface ADNilDistortionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADNilDistortionModel)
@interface ADPointCloudAggregator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPointCloudAggregator)
@interface ADPreferencesObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADPreferencesObserver)
@interface ADRefinedPolynomialsLensDistortionModel : ADDynamicPolynomialsLensDistortionModel {
}
@end
STUBGEN_CLASS_IMPL(ADRefinedPolynomialsLensDistortionModel)
@interface ADReprojection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADReprojection)
@interface ADStreamSync : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADStreamSync)
@interface ADStreamSyncMatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADStreamSyncMatch)
@interface ADStreamSyncTimestampedObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADStreamSyncTimestampedObject)
@interface ADWarperMeshLensDistortionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADWarperMeshLensDistortionModel)
@interface ADXThetaDistortionModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ADXThetaDistortionModel)
@interface UtilsForTests : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UtilsForTests)
