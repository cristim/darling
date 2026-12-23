// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_ADExecutorCalibrationAttachmentName") = NULL;
void *stub_p0001 __asm__("_ADJasperPearlInFieldCalibration_DX_ATTACHMENT_KEY") = NULL;
void *stub_p0002 __asm__("_ADJasperPearlInFieldCalibration_DY_ATTACHMENT_KEY") = NULL;
void *stub_p0003 __asm__("_ADJasperPearlInFieldCalibration_PEARL_DEPTH_ATTACHMENTS_KEY") = NULL;
void *stub_p0004 __asm__("_ADJasperPearlInFieldCalibration_SCORE_ATTACHMENT_KEY") = NULL;
void *stub_p0005 __asm__("_AppleDepthRuntimeAPIVersion") = NULL;
void *stub_p0006 __asm__("_AppleDepthRuntimeVersionString") = NULL;
void *stub_p0007 __asm__("_JPC_MODULE") = NULL;
void *stub_p0008 __asm__("_OUTPUT_DISPARITY_BIAS_METADATA_KEY") = NULL;
void *stub_p0009 __asm__("_PCE_BIAS_METADATA_KEY") = NULL;
void *stub_p0010 __asm__("_RGBJ_MODULE") = NULL;
void *stub_p0011 __asm__("_RGBP_MODULE") = NULL;
void *stub_p0012 __asm__("_TRAINING_WIDTH_METADATA_KEY") = NULL;
void *stub_p0013 __asm__("_metricDepthCameraEmbeddingPadded") = NULL;
void *stub_p0014 __asm__("_metricDepthCameraEmbeddingPaddedLen") = NULL;
void *stub_p0015 __asm__("_metricDepthSensorsMask") = NULL;
void *stub_p0016 __asm__("_metricDepthSensorsMaskLen") = NULL;
const CFStringRef stub_s0000 __asm__("_kADDeviceConfigurationDomainName") = CFSTR("kADDeviceConfigurationDomainName");
const CFStringRef stub_s0001 __asm__("_kADDeviceConfigurationKeyEnabledLoggers") = CFSTR("kADDeviceConfigurationKeyEnabledLoggers");
const CFStringRef stub_s0002 __asm__("_kADDeviceConfigurationKeyJasperColorInFieldAngularVelocityThreshold") = CFSTR("kADDeviceConfigurationKeyJasperColorInFieldAngularVelocityThreshold");
const CFStringRef stub_s0003 __asm__("_kADDeviceConfigurationKeyJasperColorInFieldDisableSDF") = CFSTR("kADDeviceConfigurationKeyJasperColorInFieldDisableSDF");
const CFStringRef stub_s0004 __asm__("_kADDeviceConfigurationKeyJasperColorInFieldForceAngularVelocityLogic") = CFSTR("kADDeviceConfigurationKeyJasperColorInFieldForceAngularVelocityLogic");
const CFStringRef stub_s0005 __asm__("_kADDeviceConfigurationKeyJasperColorInFieldForceRun") = CFSTR("kADDeviceConfigurationKeyJasperColorInFieldForceRun");
const CFStringRef stub_s0006 __asm__("_kADDeviceConfigurationKeyJasperColorInFieldSDFHistorySize") = CFSTR("kADDeviceConfigurationKeyJasperColorInFieldSDFHistorySize");
const CFStringRef stub_s0007 __asm__("_kADDeviceConfigurationKeyJasperColorIsfCapacity") = CFSTR("kADDeviceConfigurationKeyJasperColorIsfCapacity");
const CFStringRef stub_s0008 __asm__("_kADDeviceConfigurationKeyJasperColorIsfOutliers") = CFSTR("kADDeviceConfigurationKeyJasperColorIsfOutliers");
const CFStringRef stub_s0009 __asm__("_kADDeviceConfigurationKeyJasperColorRemoveShortRangeOccludedPointsOnLargeBaselineDevices") = CFSTR("kADDeviceConfigurationKeyJasperColorRemoveShortRangeOccludedPointsOnLargeBaselineDevices");
const CFStringRef stub_s0010 __asm__("_kADDeviceConfigurationKeyJasperPearlInFieldMaxJasperGlareSpots") = CFSTR("kADDeviceConfigurationKeyJasperPearlInFieldMaxJasperGlareSpots");
const CFStringRef stub_s0011 __asm__("_kADDeviceConfigurationKeyJasperPearlInFieldMaxJasperReflectiveSpots") = CFSTR("kADDeviceConfigurationKeyJasperPearlInFieldMaxJasperReflectiveSpots");
const CFStringRef stub_s0012 __asm__("_kADDeviceConfigurationKeyJasperPearlInFieldMaxRotationBetweenFrames") = CFSTR("kADDeviceConfigurationKeyJasperPearlInFieldMaxRotationBetweenFrames");
const CFStringRef stub_s0013 __asm__("_kADDeviceConfigurationKeyJasperPearlInFieldMaxTranslationBetweenFrames") = CFSTR("kADDeviceConfigurationKeyJasperPearlInFieldMaxTranslationBetweenFrames");
const CFStringRef stub_s0014 __asm__("_kADDeviceConfigurationKeyJasperPearlInFieldMinRotationBetweenFrames") = CFSTR("kADDeviceConfigurationKeyJasperPearlInFieldMinRotationBetweenFrames");
const CFStringRef stub_s0015 __asm__("_kADDeviceConfigurationKeyJasperPearlInFieldMinTranslationBetweenFrames") = CFSTR("kADDeviceConfigurationKeyJasperPearlInFieldMinTranslationBetweenFrames");
const CFStringRef stub_s0016 __asm__("_kADDeviceConfigurationKeyLogFolder") = CFSTR("kADDeviceConfigurationKeyLogFolder");
const CFStringRef stub_s0017 __asm__("_kADDeviceConfigurationKeyLoggingForceCounterAsTimestamp") = CFSTR("kADDeviceConfigurationKeyLoggingForceCounterAsTimestamp");
const CFStringRef stub_s0018 __asm__("_kADDeviceConfigurationKeyLoggingHostName") = CFSTR("kADDeviceConfigurationKeyLoggingHostName");
const CFStringRef stub_s0019 __asm__("_kADDeviceConfigurationKeyLoggingPriorityForceAll") = CFSTR("kADDeviceConfigurationKeyLoggingPriorityForceAll");
const CFStringRef stub_s0020 __asm__("_kADDeviceConfigurationKeyMetricDepthActiveMaskMode") = CFSTR("kADDeviceConfigurationKeyMetricDepthActiveMaskMode");
const CFStringRef stub_s0021 __asm__("_kADDeviceConfigurationKeyMetricDepthEmulatePeridot") = CFSTR("kADDeviceConfigurationKeyMetricDepthEmulatePeridot");
const CFStringRef stub_s0022 __asm__("_kADDeviceConfigurationKeyMetricDepthGraphJPEGDumpPath") = CFSTR("kADDeviceConfigurationKeyMetricDepthGraphJPEGDumpPath");
const CFStringRef stub_s0023 __asm__("_kADDeviceConfigurationKeyMetricDepthIgnoreActiveSensors") = CFSTR("kADDeviceConfigurationKeyMetricDepthIgnoreActiveSensors");
const CFStringRef stub_s0024 __asm__("_kADDeviceConfigurationKeyMetricDepthPearlJasperCoFilteringMaxAllowedDisagreement") = CFSTR("kADDeviceConfigurationKeyMetricDepthPearlJasperCoFilteringMaxAllowedDisagreement");
const CFStringRef stub_s0025 __asm__("_kADDeviceConfigurationKeyMetricDepthPearlJasperCoFilteringMaxPearlDepth") = CFSTR("kADDeviceConfigurationKeyMetricDepthPearlJasperCoFilteringMaxPearlDepth");
const CFStringRef stub_s0026 __asm__("_kADDeviceConfigurationKeyModelConfigurationFolder") = CFSTR("kADDeviceConfigurationKeyModelConfigurationFolder");
const CFStringRef stub_s0027 __asm__("_kADDeviceConfigurationKeyMonocularStillsNominalEFL") = CFSTR("kADDeviceConfigurationKeyMonocularStillsNominalEFL");
const CFStringRef stub_s0028 __asm__("_kADDeviceConfigurationKeyMonocularVideoNominalScaleFactor") = CFSTR("kADDeviceConfigurationKeyMonocularVideoNominalScaleFactor");
const CFStringRef stub_s0029 __asm__("_kADDeviceConfigurationKeyOverrideDeviceName") = CFSTR("kADDeviceConfigurationKeyOverrideDeviceName");
const CFStringRef stub_s0030 __asm__("_kADDeviceConfigurationKeyPearlColorIsfCapacity") = CFSTR("kADDeviceConfigurationKeyPearlColorIsfCapacity");
const CFStringRef stub_s0031 __asm__("_kADDeviceConfigurationKeyPearlColorIsfOutliers") = CFSTR("kADDeviceConfigurationKeyPearlColorIsfOutliers");
const CFStringRef stub_s0032 __asm__("_kADDeviceConfigurationKeyPearlColorMinimumLuxLevel") = CFSTR("kADDeviceConfigurationKeyPearlColorMinimumLuxLevel");
const CFStringRef stub_s0033 __asm__("_kADDeviceConfigurationKeyPearlColorStdThreshold") = CFSTR("kADDeviceConfigurationKeyPearlColorStdThreshold");
const CFStringRef stub_s0034 __asm__("_kADDeviceConfigurationKeyPearlColorStdThresholdNoOverride") = CFSTR("kADDeviceConfigurationKeyPearlColorStdThresholdNoOverride");
const CFStringRef stub_s0035 __asm__("_kADDeviceConfigurationKeyVerboseLogs") = CFSTR("kADDeviceConfigurationKeyVerboseLogs");
const CFStringRef stub_s0036 __asm__("_kADDeviceConfigurationKeyVisualDepthFovScale") = CFSTR("kADDeviceConfigurationKeyVisualDepthFovScale");
const CFStringRef stub_s0037 __asm__("_kADDeviceConfigurationKeyVisualDepthMeshRenderRatio") = CFSTR("kADDeviceConfigurationKeyVisualDepthMeshRenderRatio");
const CFStringRef stub_s0038 __asm__("_kADDeviceConfigurationKeyVisualDepthMinLevel") = CFSTR("kADDeviceConfigurationKeyVisualDepthMinLevel");
const CFStringRef stub_s0039 __asm__("_kADDeviceConfigurationKeyVisualDepthOcclusionScale") = CFSTR("kADDeviceConfigurationKeyVisualDepthOcclusionScale");
const CFStringRef stub_s0040 __asm__("_kADDeviceConfigurationKeyVisualDepthOutputDisparity") = CFSTR("kADDeviceConfigurationKeyVisualDepthOutputDisparity");
const CFStringRef stub_s0041 __asm__("_kADDeviceConfigurationKeyWriteCoverage") = CFSTR("kADDeviceConfigurationKeyWriteCoverage");
const double stub_n0000 __asm__("_AppleDepthVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_AppleDepthVersionString") = "";
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZTV16CRandomGenerator") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZTVN16DisparityToDepth15RansacLineModelE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZTVN16DisparityToDepth17RansacLine2DModelE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZTVN16DisparityToDepth22WorldToImageProjectionE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZTVN3jpc11PORIFABlockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZTVN3jpc12JPCExceptionE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("__ZTVN3jpc13PORGMCJ_BlockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("__ZTVN3jpc16IFA_FilterRunnerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("__ZTVN3jpc17IFAPRGScoreFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("__ZTVN3jpc17IFAPoseDiffFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("__ZTVN3jpc19IFASimpleAggregatorE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("__ZTVN3jpc20IFAJConfidenceFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("__ZTVN3jpc20IFAJDepthRangeFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("__ZTVN3jpc20IFAPJDepthDiffFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("__ZTVN3jpc20PORPreprocessorBlockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("__ZTVN3jpc21IFAPullCriteriaRunnerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("__ZTVN3jpc23IFAPLocalDepthVarFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("__ZTVN3jpc24IFADepthCoverageCriteriaE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("__ZTVN3jpc24IFASpatialCoverageFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("__ZTVN3jpc25IFAJPtsIDCoverageCriteriaE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("__ZTVN3jpc25IFAThermalTransientFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("__ZTVN3jpc26IFAPJWorkDistOverlapFilterE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("__ZTVN3jpc26PORPreprocessorFilterBlockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("__ZTVN3jpc27IFAPearlFovCoverageCriteriaE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("__ZTVN3jpc30PORGMCJ_OutputValidation_BlockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("__ZTVN3jpc3JPCE") __attribute__((aligned(16))) = {0};
