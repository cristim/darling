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

@interface BMASRContextualReplayRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMASRContextualReplayRecord)
@interface BMASRContextualReplayRecordJoinIds : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMASRContextualReplayRecordJoinIds)
@interface BMASRContextualReplayRecordRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMASRContextualReplayRecordRequestMetadata)
@interface BMASRRequestMetricsRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMASRRequestMetricsRecord)
@interface BMAccessibilityClassicInvert : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityClassicInvert)
@interface BMAccessibilityColorFilters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityColorFilters)
@interface BMAccessibilityContrast : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityContrast)
@interface BMAccessibilityMotionCues : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityMotionCues)
@interface BMAccessibilityReduceMotion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityReduceMotion)
@interface BMAccessibilityReduceTransparency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityReduceTransparency)
@interface BMAccessibilitySmartInvert : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilitySmartInvert)
@interface BMAccessibilitySoundDetection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilitySoundDetection)
@interface BMAccessibilityVoiceControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityVoiceControl)
@interface BMAccessibilityVoiceOver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityVoiceOver)
@interface BMAccessibilityWhitePoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityWhitePoint)
@interface BMAccessibilityZoom : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessibilityZoom)
@interface BMActivityLevel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMActivityLevel)
@interface BMActivitySchedulerActivityProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMActivitySchedulerActivityProfile)
@interface BMActivitySchedulerDependencyCompletion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMActivitySchedulerDependencyCompletion)
@interface BMActivitySchedulerDependencyResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMActivitySchedulerDependencyResult)
@interface BMAdPlatformsCandidate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAdPlatformsCandidate)
@interface BMAdPlatformsDiscardReasons : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAdPlatformsDiscardReasons)
@interface BMAdPlatformsOpportunity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAdPlatformsOpportunity)
@interface BMAdPlatformsTrainingRows : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAdPlatformsTrainingRows)
@interface BMAeroMLPhotosSearchDataCorrelations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAeroMLPhotosSearchDataCorrelations)
@interface BMAeroMLPhotosSearchInsights : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAeroMLPhotosSearchInsights)
@interface BMAeroMLPhotosSearchLabeledData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAeroMLPhotosSearchLabeledData)
@interface BMAeroMLPhotosSearchSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAeroMLPhotosSearchSession)
@interface BMAeroMLPhotosSearchSessionAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAeroMLPhotosSearchSessionAsset)
@interface BMAirPlayPredictionFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAirPlayPredictionFeedback)
@interface BMAmbientMusicDetection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAmbientMusicDetection)
@interface BMAppActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppActivity)
@interface BMAppClipInFocus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppClipInFocus)
@interface BMAppContextualActions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppContextualActions)
@interface BMAppDocumentInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppDocumentInteraction)
@interface BMAppDocumentInteractionAppIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppDocumentInteractionAppIdentity)
@interface BMAppDocumentInteractionFileIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppDocumentInteractionFileIdentity)
@interface BMAppDocumentInteractionRemoteUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppDocumentInteractionRemoteUser)
@interface BMAppDocumentInteractionRemoteUserNameComponents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppDocumentInteractionRemoteUserNameComponents)
@interface BMAppEventEngagement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppEventEngagement)
@interface BMAppInFocus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppInFocus)
@interface BMAppInstall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppInstall)
@interface BMAppInstallation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppInstallation)
@interface BMAppInstallationApp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppInstallationApp)
@interface BMAppInstallationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppInstallationMetadata)
@interface BMAppIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntent)
@interface BMAppIntentInvocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocation)
@interface BMAppIntentInvocationAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationAction)
@interface BMAppIntentInvocationActionOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationActionOutput)
@interface BMAppIntentInvocationActionOutputConfirmationActionName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationActionOutputConfirmationActionName)
@interface BMAppIntentInvocationActionOutputDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationActionOutputDialog)
@interface BMAppIntentInvocationActionPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationActionPrediction)
@interface BMAppIntentInvocationDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationDisplayRepresentation)
@interface BMAppIntentInvocationImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationImage)
@interface BMAppIntentInvocationProperty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationProperty)
@interface BMAppIntentInvocationStaticDeferredLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationStaticDeferredLocalizedString)
@interface BMAppIntentInvocationValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationValue)
@interface BMAppIntentInvocationValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationValueType)
@interface BMAppIntentInvocationValueTypeArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationValueTypeArray)
@interface BMAppIntentInvocationValueTypeArrayCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationValueTypeArrayCapabilities)
@interface BMAppIntentInvocationValueTypeEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationValueTypeEntity)
@interface BMAppIntentInvocationValueTypeLinkEnumeration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppIntentInvocationValueTypeLinkEnumeration)
@interface BMAppLanguageConsumption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppLanguageConsumption)
@interface BMAppLocationActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppLocationActivity)
@interface BMAppMediaUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppMediaUsage)
@interface BMAppMenuItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppMenuItem)
@interface BMAppRelevantShortcuts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppRelevantShortcuts)
@interface BMAppWebUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppWebUsage)
@interface BMAppleIDChildSetup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppleIDChildSetup)
@interface BMAppleIntelligenceAvailability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppleIntelligenceAvailability)
@interface BMAppleIntelligenceAvailabilityUseCaseInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppleIntelligenceAvailabilityUseCaseInfo)
@interface BMAssetDeliveryDailyStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAssetDeliveryDailyStatus)
@interface BMAudioRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAudioRoute)
@interface BMAutonamingAccuracyFedStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAutonamingAccuracyFedStats)
@interface BMAutonamingInferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAutonamingInferences)
@interface BMAutonamingMessageIds : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAutonamingMessageIds)
@interface BMBlinkDurationEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBlinkDurationEntry)
@interface BMBlinkIntervalEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBlinkIntervalEntry)
@interface BMCalendarEventTitle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCalendarEventTitle)
@interface BMCameraCaptureAutoFocusROI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCameraCaptureAutoFocusROI)
@interface BMCandidate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCandidate)
@interface BMCarPlayConnected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCarPlayConnected)
@interface BMCarouselCompanion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCarouselCompanion)
@interface BMClockAlarm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMClockAlarm)
@interface BMCommAppsHoldAssistFedStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCommAppsHoldAssistFedStats)
@interface BMCommCenterEmergencyVoiceCall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCommCenterEmergencyVoiceCall)
@interface BMContextSyncAppInFocus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextSyncAppInFocus)
@interface BMContextSyncCellularAvailabilityStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextSyncCellularAvailabilityStatus)
@interface BMContextSyncDeviceActivityLevel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextSyncDeviceActivityLevel)
@interface BMContextSyncDeviceActivityLevelDeviceActivityState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextSyncDeviceActivityLevelDeviceActivityState)
@interface BMContextSyncLOI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextSyncLOI)
@interface BMContextSyncWalletTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextSyncWalletTransaction)
@interface BMContextualUnderstandingActivityInference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingActivityInference)
@interface BMContextualUnderstandingActivityInferenceInferredActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingActivityInferenceInferredActivity)
@interface BMContextualUnderstandingAmbientLight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingAmbientLight)
@interface BMContextualUnderstandingPeopleDiscovery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingPeopleDiscovery)
@interface BMContextualUnderstandingPeopleDiscoveryPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingPeopleDiscoveryPerson)
@interface BMContextualUnderstandingPhysicalSocial : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingPhysicalSocial)
@interface BMContextualUnderstandingPhysicalSocialPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingPhysicalSocialPerson)
@interface BMContextualUnderstandingSoundAnalysis : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingSoundAnalysis)
@interface BMContextualUnderstandingSoundAnalysisClassification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualUnderstandingSoundAnalysisClassification)
@interface BMCustomAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCustomAttributes)
@interface BMCustomAttributesBasicValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCustomAttributesBasicValue)
@interface BMCustomAttributesNamedValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCustomAttributesNamedValue)
@interface BMDataCollectorTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDataCollectorTelemetry)
@interface BMDataCollectorTelemetryDeviceContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDataCollectorTelemetryDeviceContext)
@interface BMDataCollectorTelemetryProcessingTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDataCollectorTelemetryProcessingTelemetry)
@interface BMDataCollectorTelemetryUploadTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDataCollectorTelemetryUploadTelemetry)
@interface BMDeviceAPSDInterfaceStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceAPSDInterfaceStatus)
@interface BMDeviceAccessoryChargingSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceAccessoryChargingSession)
@interface BMDeviceActivityPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceActivityPrediction)
@interface BMDeviceAdaptiveVolume : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceAdaptiveVolume)
@interface BMDeviceAirplaneMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceAirplaneMode)
@interface BMDeviceBacklight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBacklight)
@interface BMDeviceBatteryGauging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBatteryGauging)
@interface BMDeviceBatteryLevel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBatteryLevel)
@interface BMDeviceBatteryTemperature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBatteryTemperature)
@interface BMDeviceBluetooth : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBluetooth)
@interface BMDeviceBluetoothGATTSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBluetoothGATTSession)
@interface BMDeviceBluetoothNearbyDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBluetoothNearbyDevice)
@interface BMDeviceBluetoothPowerEnabled : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBluetoothPowerEnabled)
@interface BMDeviceBluetoothUseCase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBluetoothUseCase)
@interface BMDeviceBootSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceBootSession)
@interface BMDeviceCellularAvailabilityStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceCellularAvailabilityStatus)
@interface BMDeviceCellularDataEnabled : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceCellularDataEnabled)
@interface BMDeviceCellularQualityStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceCellularQualityStatus)
@interface BMDeviceConnectivityContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceConnectivityContext)
@interface BMDeviceDefaultPairedNearby : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceDefaultPairedNearby)
@interface BMDeviceDisplayConnected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceDisplayConnected)
@interface BMDeviceEdgeSelection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceEdgeSelection)
@interface BMDeviceExpertTroubleshooting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshooting)
@interface BMDeviceExpertTroubleshootingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshootingAction)
@interface BMDeviceExpertTroubleshootingArticle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshootingArticle)
@interface BMDeviceExpertTroubleshootingEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshootingEntity)
@interface BMDeviceExpertTroubleshootingInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshootingInteraction)
@interface BMDeviceExpertTroubleshootingSetting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshootingSetting)
@interface BMDeviceExpertTroubleshootingUserSelection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceExpertTroubleshootingUserSelection)
@interface BMDeviceInterfaceOrientation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceInterfaceOrientation)
@interface BMDeviceKeybagLocked : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceKeybagLocked)
@interface BMDeviceLowPowerMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceLowPowerMode)
@interface BMDeviceMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceMetadata)
@interface BMDeviceNFCTag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceNFCTag)
@interface BMDeviceNightShift : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceNightShift)
@interface BMDevicePluggedIn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDevicePluggedIn)
@interface BMDeviceScreenLocked : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceScreenLocked)
@interface BMDeviceSilentMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceSilentMode)
@interface BMDeviceSmartCharging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceSmartCharging)
@interface BMDeviceTLS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceTLS)
@interface BMDeviceTimeZone : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceTimeZone)
@interface BMDeviceTrueTone : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceTrueTone)
@interface BMDeviceWakeOnWiFiStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceWakeOnWiFiStatus)
@interface BMDeviceWiFi : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceWiFi)
@interface BMDeviceWiFiAvailabilityStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceWiFiAvailabilityStatus)
@interface BMDiagnosticsPanic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDiagnosticsPanic)
@interface BMDictationUserEdit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDictationUserEdit)
@interface BMDictationUserEditConfusionPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDictationUserEditConfusionPair)
@interface BMDictationUserEditRecognitionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDictationUserEditRecognitionResult)
@interface BMDictationUserEditRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDictationUserEditRequestMetadata)
@interface BMDiscoverabilitySignals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDiscoverabilitySignals)
@interface BMDiscoverabilityUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDiscoverabilityUsage)
@interface BMDisplayAlwaysOn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDisplayAlwaysOn)
@interface BMDisplayAlwaysOnBlockingPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDisplayAlwaysOnBlockingPolicy)
@interface BMDisplayAppearance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDisplayAppearance)
@interface BMEmojiEngagement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEmojiEngagement)
@interface BMEnergyMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEnergyMode)
@interface BMEvaluationCommonMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEvaluationCommonMetadata)
@interface BMEvaluationCommonMetadataQuestionAnswer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEvaluationCommonMetadataQuestionAnswer)
@interface BMFamilyAskToBuy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFamilyAskToBuy)
@interface BMFamilyScreenTimeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFamilyScreenTimeRequest)
@interface BMFeatureDouble : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeatureDouble)
@interface BMFeedbackEvaluationResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackEvaluationResponse)
@interface BMFeedbackLearningTupleInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackLearningTupleInteraction)
@interface BMFeedbackLearningTupleInteractionCandidateIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackLearningTupleInteractionCandidateIdentifier)
@interface BMFeedbackLearningTupleInteractionCandidateInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackLearningTupleInteractionCandidateInteraction)
@interface BMFeedbackLearningTupleInteractionTupleInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackLearningTupleInteractionTupleInteraction)
@interface BMFeedbackLearningUserInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackLearningUserInteraction)
@interface BMFeedbackMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackMessage)
@interface BMFeedbackTextImageToImageEvaluationData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackTextImageToImageEvaluationData)
@interface BMFeedbackTextToImageEvaluationData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackTextToImageEvaluationData)
@interface BMFeedbackTextToTextEvaluationData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFeedbackTextToTextEvaluationData)
@interface BMFindMyContactActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFindMyContactActivity)
@interface BMFindMyLocationChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFindMyLocationChange)
@interface BMFrontBoardDisplayElement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFrontBoardDisplayElement)
@interface BMFrontBoardDisplayElementDisplay : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFrontBoardDisplayElementDisplay)
@interface BMGameCenterAchievementEarned : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGameCenterAchievementEarned)
@interface BMGameCenterSuggestionFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGameCenterSuggestionFeedback)
@interface BMGameControllerConnected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGameControllerConnected)
@interface BMGazeEnrollmentSample : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGazeEnrollmentSample)
@interface BMGeneratedImageFailureReason : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGeneratedImageFailureReason)
@interface BMGeneratedImageUserInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGeneratedImageUserInteraction)
@interface BMGenerativeExperiencesFailureTracking : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGenerativeExperiencesFailureTracking)
@interface BMGenerativeExperiencesGuardrailResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGenerativeExperiencesGuardrailResult)
@interface BMGenerativeExperiencesPromptTags : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGenerativeExperiencesPromptTags)
@interface BMGenerativeExperiencesTransparencyLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGenerativeExperiencesTransparencyLog)
@interface BMHealthFocusedEvaluationMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHealthFocusedEvaluationMode)
@interface BMHealthMedicationsAddedMed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHealthMedicationsAddedMed)
@interface BMHealthWorkout : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHealthWorkout)
@interface BMHomeKitAccessoryState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitAccessoryState)
@interface BMHomeKitBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitBase)
@interface BMHomeKitClientAccessoryControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientAccessoryControl)
@interface BMHomeKitClientActionSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientActionSet)
@interface BMHomeKitClientMediaAccessoryControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientMediaAccessoryControl)
@interface BMHumanUnderstandingPersonalInference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHumanUnderstandingPersonalInference)
@interface BMHumanUnderstandingPersonalInferenceFact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHumanUnderstandingPersonalInferenceFact)
@interface BMImageContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMImageContent)
@interface BMIntelligenceEngineInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteraction)
@interface BMIntelligenceEngineInteractionAppType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionAppType)
@interface BMIntelligenceEngineInteractionCandidateID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionCandidateID)
@interface BMIntelligenceEngineInteractionCandidateInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionCandidateInteraction)
@interface BMIntelligenceEngineInteractionCandidateType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionCandidateType)
@interface BMIntelligenceEngineInteractionCustomType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionCustomType)
@interface BMIntelligenceEngineInteractionDeviceType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionDeviceType)
@interface BMIntelligenceEngineInteractionEmpty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionEmpty)
@interface BMIntelligenceEngineInteractionFileType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionFileType)
@interface BMIntelligenceEngineInteractionPersonType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionPersonType)
@interface BMIntelligenceEngineInteractionPlacemarkType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionPlacemarkType)
@interface BMIntelligenceEngineInteractionSchemaType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionSchemaType)
@interface BMIntelligenceEngineInteractionToolType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionToolType)
@interface BMIntelligenceEngineInteractionTranscriptStatementID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionTranscriptStatementID)
@interface BMIntelligenceEngineInteractionTupleInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceEngineInteractionTupleInteraction)
@interface BMIntelligenceFlowIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceFlowIdentifiers)
@interface BMIntelligenceFlowTranscriptDatastreamEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceFlowTranscriptDatastreamEvent)
@interface BMIntelligenceFlowUserAlignment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligenceFlowUserAlignment)
@interface BMIntelligencePlatformEmailMessageIds : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformEmailMessageIds)
@interface BMIntelligencePlatformEntityTaggingPersonInference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformEntityTaggingPersonInference)
@interface BMIntelligencePlatformFeatureStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStore)
@interface BMIntelligencePlatformFeatureStoreFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStoreFeature)
@interface BMIntelligencePlatformFeatureStoreFeatureIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStoreFeatureIdentifier)
@interface BMIntelligencePlatformFeatureStoreFeatureValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStoreFeatureValue)
@interface BMIntelligencePlatformFeatureStoreFeatureValueBasicValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStoreFeatureValueBasicValue)
@interface BMIntelligencePlatformFeatureStoreFeatureValueNamedValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStoreFeatureValueNamedValue)
@interface BMIntelligencePlatformFeatureStoreFeatureVector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformFeatureStoreFeatureVector)
@interface BMIntelligencePlatformMessageTerms : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformMessageTerms)
@interface BMIntelligencePlatformMessageTermsTermCount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformMessageTermsTermCount)
@interface BMIntelligencePlatformMessageTermsTermCountTerm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformMessageTermsTermCountTerm)
@interface BMIntelligencePlatformUpdated : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntelligencePlatformUpdated)
@interface BMKeyboardTokenFrequency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMKeyboardTokenFrequency)
@interface BMKeyboardTokenFrequencyTokenFrequency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMKeyboardTokenFrequencyTokenFrequency)
@interface BMLifeEventActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventActivity)
@interface BMLifeEventActivityActivitySource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventActivityActivitySource)
@interface BMLifeEventActivityMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventActivityMetadata)
@interface BMLifeEventActivityMetadataValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventActivityMetadataValue)
@interface BMLifeEventActivityMetadataValueGaming : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventActivityMetadataValueGaming)
@interface BMLifeEventActivityPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventActivityPerson)
@interface BMLifeEventIntradayActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventIntradayActivity)
@interface BMLifeEventIntradayDelete : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventIntradayDelete)
@interface BMLifeEventIntradayUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventIntradayUpdate)
@interface BMLifeEventRetrospectiveActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLifeEventRetrospectiveActivity)
@interface BMLighthouseDeviceTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseDeviceTelemetry)
@interface BMLighthouseLedgerDediscoPrivacyEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerDediscoPrivacyEvent)
@interface BMLighthouseLedgerDediscoPrivacyEventEventState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerDediscoPrivacyEventEventState)
@interface BMLighthouseLedgerLighthousePluginEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerLighthousePluginEvent)
@interface BMLighthouseLedgerLighthousePluginEventEventStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerLighthousePluginEventEventStatus)
@interface BMLighthouseLedgerMlruntimedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerMlruntimedEvent)
@interface BMLighthouseLedgerMlruntimedEventScheduleStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerMlruntimedEventScheduleStatus)
@interface BMLighthouseLedgerMlruntimedEventTaskEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerMlruntimedEventTaskEvent)
@interface BMLighthouseLedgerTrialIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerTrialIdentifiers)
@interface BMLighthouseLedgerTrialIdentifiersBMLTIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerTrialIdentifiersBMLTIdentifiers)
@interface BMLighthouseLedgerTrialIdentifiersExperimentIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerTrialIdentifiersExperimentIdentifiers)
@interface BMLighthouseLedgerTrialdEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseLedgerTrialdEvent)
@interface BMLighthouseTaskCustomEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseTaskCustomEvent)
@interface BMLighthouseTaskError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseTaskError)
@interface BMLighthouseTaskStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseTaskStatus)
@interface BMLighthouseTaskStatusPullMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseTaskStatusPullMetadata)
@interface BMLighthouseTaskStatusPushMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseTaskStatusPushMetadata)
@interface BMLighthouseTaskTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLighthouseTaskTelemetry)
@interface BMLocalAuthenticationDialogs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocalAuthenticationDialogs)
@interface BMLocalAuthenticationEvaluations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocalAuthenticationEvaluations)
@interface BMLocalAuthenticationEvaluationsMechanism : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocalAuthenticationEvaluationsMechanism)
@interface BMLocationEmergencySessionStart : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationEmergencySessionStart)
@interface BMLocationHashedCoordinates : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationHashedCoordinates)
@interface BMLocationMicroLocationVisit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationMicroLocationVisit)
@interface BMLocationMicroLocationVisitNumDevicesPerTechnology : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationMicroLocationVisitNumDevicesPerTechnology)
@interface BMLocationMicroLocationVisitProbabilityPerLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationMicroLocationVisitProbabilityPerLocation)
@interface BMLocationPointOfInterestCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationPointOfInterestCategory)
@interface BMLocationSemantic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationSemantic)
@interface BMLocationSignificantVisit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationSignificantVisit)
@interface BMLocationVisit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationVisit)
@interface BMLocationVisitLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLocationVisitLocation)
@interface BMMAAssetMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMAAssetMetadata)
@interface BMMADownloadResultEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMADownloadResultEvent)
@interface BMMASecureDetailEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMASecureDetailEvent)
@interface BMMLSEConversationUserInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEConversationUserInteraction)
@interface BMMLSEDurableFeatureStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEDurableFeatureStore)
@interface BMMLSEDurableFeatureStoreFeatureValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEDurableFeatureStoreFeatureValue)
@interface BMMLSEDurableFeatureStoreFeatureValueHistogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEDurableFeatureStoreFeatureValueHistogram)
@interface BMMLSEDurableFeatureStoreFeatureValueHistogramBucket : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEDurableFeatureStoreFeatureValueHistogramBucket)
@interface BMMLSEDurableFeatureStoreFeatureValueHistogramBucketCount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEDurableFeatureStoreFeatureValueHistogramBucketCount)
@interface BMMLSELabeledDataStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSELabeledDataStore)
@interface BMMLSELabeledDataStoreFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSELabeledDataStoreFeature)
@interface BMMLSELabeledDataStoreFeatureFeatureValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSELabeledDataStoreFeatureFeatureValue)
@interface BMMLSELabeledDataStoreFeatureFeatureValueDoubleValuedVector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSELabeledDataStoreFeatureFeatureValueDoubleValuedVector)
@interface BMMLSEPeopleSuggestionsMetricsStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEPeopleSuggestionsMetricsStore)
@interface BMMLSEShareSheetFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetFeedback)
@interface BMMLSEShareSheetFeedbackTimeout : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetFeedbackTimeout)
@interface BMMLSEShareSheetFeedbackTrialIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetFeedbackTrialIdentifier)
@interface BMMLSEShareSheetInferenceAppSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetInferenceAppSuggestions)
@interface BMMLSEShareSheetInferenceAppSuggestionsAppSuggestion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetInferenceAppSuggestionsAppSuggestion)
@interface BMMLSEShareSheetInferencePeopleSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetInferencePeopleSuggestions)
@interface BMMLSEShareSheetInferencePeopleSuggestionsPeopleSuggestion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetInferencePeopleSuggestionsPeopleSuggestion)
@interface BMMLSEShareSheetInferencePeopleSuggestionsPeopleSuggestionModelIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetInferencePeopleSuggestionsPeopleSuggestionModelIdentifier)
@interface BMMLSEShareSheetMetricsSystemResourceUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEShareSheetMetricsSystemResourceUsage)
@interface BMMLSEVirtualFeatureStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEVirtualFeatureStore)
@interface BMMLSEVirtualFeatureStoreFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEVirtualFeatureStoreFeature)
@interface BMMLSEVirtualFeatureStoreFeatureFeatureValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMLSEVirtualFeatureStoreFeatureFeatureValue)
@interface BMMailCategorization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMailCategorization)
@interface BMMailCategorizationAnalyticsRead : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMailCategorizationAnalyticsRead)
@interface BMMailCategorizationAnalyticsRecategorize : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMailCategorizationAnalyticsRecategorize)
@interface BMMailCategorizationAnalyticsReceive : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMailCategorizationAnalyticsReceive)
@interface BMMailRecategorization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMailRecategorization)
@interface BMMapsFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMapsFeedback)
@interface BMMapsNavigation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMapsNavigation)
@interface BMMapsRecentConversationsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMapsRecentConversationsIntent)
@interface BMMapsRecentConversationsIntentContactInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMapsRecentConversationsIntentContactInformation)
@interface BMMapsShareETAFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMapsShareETAFeedback)
@interface BMMediaAnalysisPerAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaAnalysisPerAsset)
@interface BMMediaAnalysisPerLibrary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaAnalysisPerLibrary)
@interface BMMediaNowPlaying : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaNowPlaying)
@interface BMMediaNowPlayingOutputDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaNowPlayingOutputDevice)
@interface BMMediaRemoteGroupSessionRecentParticipant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRemoteGroupSessionRecentParticipant)
@interface BMMediaRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRoute)
@interface BMMediaRouteOutputDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRouteOutputDevice)
@interface BMMediaRouteOutputDeviceClusterMember : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRouteOutputDeviceClusterMember)
@interface BMMediaStreamingStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaStreamingStats)
@interface BMMediaSuggesterSuggestionFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaSuggesterSuggestionFeedback)
@interface BMMediaSuggesterSuggestionFeedbackMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaSuggesterSuggestionFeedbackMediaIntent)
@interface BMMessagesCommunicationSafetyResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesCommunicationSafetyResult)
@interface BMMessagesMediaRendered : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesMediaRendered)
@interface BMMessagesMediaRenderedMediaAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesMediaRenderedMediaAttributes)
@interface BMMessagesRead : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesRead)
@interface BMMessagesSearchEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEvent)
@interface BMMessagesSearchEventDimensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventDimensionContext)
@interface BMMessagesSearchEventDisplayContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventDisplayContext)
@interface BMMessagesSearchEventDisplayEnded : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventDisplayEnded)
@interface BMMessagesSearchEventDisplayStarted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventDisplayStarted)
@interface BMMessagesSearchEventInputDetected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventInputDetected)
@interface BMMessagesSearchEventMessagesAppViewAppeared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventMessagesAppViewAppeared)
@interface BMMessagesSearchEventMessagesAppViewContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventMessagesAppViewContext)
@interface BMMessagesSearchEventMessagesAppViewDisappeared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventMessagesAppViewDisappeared)
@interface BMMessagesSearchEventPageAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventPageAttribute)
@interface BMMessagesSearchEventResultAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventResultAttribute)
@interface BMMessagesSearchEventResultReceived : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventResultReceived)
@interface BMMessagesSearchEventSearchViewAppeared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSearchViewAppeared)
@interface BMMessagesSearchEventSearchViewContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSearchViewContext)
@interface BMMessagesSearchEventSearchViewDisappeared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSearchViewDisappeared)
@interface BMMessagesSearchEventSectionAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSectionAttribute)
@interface BMMessagesSearchEventSessionIdResetContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSessionIdResetContext)
@interface BMMessagesSearchEventSessionIdResetEnded : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSessionIdResetEnded)
@interface BMMessagesSearchEventSessionIdResetStarted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventSessionIdResetStarted)
@interface BMMessagesSearchEventToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventToken)
@interface BMMessagesSearchEventUserInteractionDetected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventUserInteractionDetected)
@interface BMMessagesSearchEventVisualComponent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSearchEventVisualComponent)
@interface BMMessagesSharedWithYouFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSharedWithYouFeedback)
@interface BMMessagesSharedWithYouFeedbackRankableSocialHighlight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSharedWithYouFeedbackRankableSocialHighlight)
@interface BMMessagesSharedWithYouFeedbackRankableSocialHighlightContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSharedWithYouFeedbackRankableSocialHighlightContact)
@interface BMMessagesSharedWithYouFeedbackRankableSocialHighlightFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesSharedWithYouFeedbackRankableSocialHighlightFeature)
@interface BMMicroLocationLocalization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationLocalization)
@interface BMMicroLocationLocalizationNumDevicesPerTechnology : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationLocalizationNumDevicesPerTechnology)
@interface BMMicroLocationLocalizationProbabilityPerLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationLocalizationProbabilityPerLabel)
@interface BMMicroLocationTruthTag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationTruthTag)
@interface BMMindfulnessSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMindfulnessSession)
@interface BMMobileAssetInstrumentationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMobileAssetInstrumentationEvent)
@interface BMModelCatalogExplicitRequests : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMModelCatalogExplicitRequests)
@interface BMModelCatalogSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMModelCatalogSubscription)
@interface BMModelCatalogSubscriptionParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMModelCatalogSubscriptionParameter)
@interface BMModelCatalogSubscriptionUseCase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMModelCatalogSubscriptionUseCase)
@interface BMMomentsEngagement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagement)
@interface BMMomentsEngagementAppEntryEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementAppEntryEvent)
@interface BMMomentsEngagementAppEntryEventComposerAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementAppEntryEventComposerAsset)
@interface BMMomentsEngagementBundleSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementBundleSummary)
@interface BMMomentsEngagementBundleSummarySuggestionAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementBundleSummarySuggestionAsset)
@interface BMMomentsEngagementClientActivityEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementClientActivityEvent)
@interface BMMomentsEngagementLight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementLight)
@interface BMMomentsEngagementLightAppEntryEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementLightAppEntryEvent)
@interface BMMomentsEngagementLightBundleSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementLightBundleSummary)
@interface BMMomentsEngagementLightSuggestionEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementLightSuggestionEvent)
@interface BMMomentsEngagementLightSuggestionIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementLightSuggestionIdentifier)
@interface BMMomentsEngagementNotificationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementNotificationInfo)
@interface BMMomentsEngagementPhotosAssets : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementPhotosAssets)
@interface BMMomentsEngagementSuggestionEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementSuggestionEvent)
@interface BMMomentsEngagementSuggestionIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEngagementSuggestionIdentifier)
@interface BMMomentsEventData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventData)
@interface BMMomentsEventDataAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataAction)
@interface BMMomentsEventDataEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEvent)
@interface BMMomentsEventDataEventBundle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundle)
@interface BMMomentsEventDataEventBundleClusterMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundleClusterMetadata)
@interface BMMomentsEventDataEventBundleMetadataForRank : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundleMetadataForRank)
@interface BMMomentsEventDataEventBundleOutlierMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundleOutlierMetadata)
@interface BMMomentsEventDataEventBundlePerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundlePerson)
@interface BMMomentsEventDataEventBundlePersonPersonRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundlePersonPersonRelationship)
@interface BMMomentsEventDataEventBundlePlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundlePlace)
@interface BMMomentsEventDataEventBundleResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataEventBundleResource)
@interface BMMomentsEventDataPR : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataPR)
@interface BMMomentsEventDataPhotoMomentInference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsEventDataPhotoMomentInference)
@interface BMMomentsNotifications : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsNotifications)
@interface BMMomentsNotificationsPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMomentsNotificationsPrediction)
@interface BMMonotonicTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMonotonicTimestamp)
@interface BMMonotonicTimestampValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMonotonicTimestampValue)
@interface BMMotionActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMotionActivity)
@interface BMNanoSettingsControlCenterUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNanoSettingsControlCenterUsage)
@interface BMNotificationUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNotificationUsage)
@interface BMOSAnalyticsHighEngagementDevices : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOSAnalyticsHighEngagementDevices)
@interface BMOSAnalyticsReliability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOSAnalyticsReliability)
@interface BMOasisAnalyticsBlinkEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsBlinkEvent)
@interface BMOasisAnalyticsBlinkSample : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsBlinkSample)
@interface BMOasisAnalyticsContextSnapshotEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsContextSnapshotEvent)
@interface BMOasisAnalyticsContextSnapshotType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsContextSnapshotType)
@interface BMOasisAnalyticsDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsDeviceInfo)
@interface BMOasisAnalyticsDeviceWorn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsDeviceWorn)
@interface BMOasisAnalyticsDeviceWornEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsDeviceWornEvent)
@interface BMOasisAnalyticsDeviceWornPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsDeviceWornPayload)
@interface BMOasisAnalyticsDeviceWornType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsDeviceWornType)
@interface BMOasisAnalyticsGazeEnrollment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeEnrollment)
@interface BMOasisAnalyticsGazeEnrollmentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeEnrollmentEvent)
@interface BMOasisAnalyticsGazeEnrollmentPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeEnrollmentPayload)
@interface BMOasisAnalyticsGazeMotionClassifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeMotionClassifier)
@interface BMOasisAnalyticsGazeMotionClassifierPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeMotionClassifierPayload)
@interface BMOasisAnalyticsGazeSample : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeSample)
@interface BMOasisAnalyticsGazeTracking : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeTracking)
@interface BMOasisAnalyticsGazeTrackingEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeTrackingEvent)
@interface BMOasisAnalyticsGazeTrackingPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsGazeTrackingPayload)
@interface BMOasisAnalyticsMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsMetadata)
@interface BMOasisAnalyticsPerceptionSLAM : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsPerceptionSLAM)
@interface BMOasisAnalyticsPerceptionSLAMPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsPerceptionSLAMPayload)
@interface BMOasisAnalyticsQualityTrace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsQualityTrace)
@interface BMOasisAnalyticsRegionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsRegionInfo)
@interface BMOasisAnalyticsRelocalizationSucceededEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsRelocalizationSucceededEvent)
@interface BMOasisAnalyticsRelocalizationSucceededType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsRelocalizationSucceededType)
@interface BMOasisAnalyticsSubmapCreatedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSubmapCreatedEvent)
@interface BMOasisAnalyticsSubmapCreatedType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSubmapCreatedType)
@interface BMOasisAnalyticsSubmapLoadedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSubmapLoadedEvent)
@interface BMOasisAnalyticsSubmapLoadedType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSubmapLoadedType)
@interface BMOasisAnalyticsSubmapUpdatedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSubmapUpdatedEvent)
@interface BMOasisAnalyticsSubmapUpdatedType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSubmapUpdatedType)
@interface BMOasisAnalyticsSystemInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSystemInfo)
@interface BMOasisAnalyticsSystemInfoEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSystemInfoEvent)
@interface BMOasisAnalyticsSystemInfoPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsSystemInfoPayload)
@interface BMOasisAnalyticsTrackingLostEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsTrackingLostEvent)
@interface BMOasisAnalyticsTrackingLostType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsTrackingLostType)
@interface BMOasisAnalyticsTrackingStateEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsTrackingStateEvent)
@interface BMOasisAnalyticsTrackingStateType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsTrackingStateType)
@interface BMOasisAnalyticsUUID128 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMOasisAnalyticsUUID128)
@interface BMPECProcessed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPECProcessed)
@interface BMPasteboardChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPasteboardChange)
@interface BMPeopleSuggesterEventLevelMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPeopleSuggesterEventLevelMetrics)
@interface BMPeopleSuggesterSuggestLessFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPeopleSuggesterSuggestLessFeedback)
@interface BMPerBatchDomainSpecificAssetCounts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPerBatchDomainSpecificAssetCounts)
@interface BMPersonalizedSensingMomentsContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContext)
@interface BMPersonalizedSensingMomentsContextContextFetchDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextContextFetchDetails)
@interface BMPersonalizedSensingMomentsContextDimension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextDimension)
@interface BMPersonalizedSensingMomentsContextMomentsContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContext)
@interface BMPersonalizedSensingMomentsContextMomentsContextContactMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContextContactMetaData)
@interface BMPersonalizedSensingMomentsContextMomentsContextFetchOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContextFetchOptions)
@interface BMPersonalizedSensingMomentsContextMomentsContextLocationMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContextLocationMetaData)
@interface BMPersonalizedSensingMomentsContextMomentsContextMusicMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContextMusicMetaData)
@interface BMPersonalizedSensingMomentsContextMomentsContextString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContextString)
@interface BMPersonalizedSensingMomentsContextMomentsContextTimeMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextMomentsContextTimeMetaData)
@interface BMPersonalizedSensingMomentsContextPersonalizedContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonalizedSensingMomentsContextPersonalizedContext)
@interface BMPhotoFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotoFeatures)
@interface BMPhotosAddToMemories : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosAddToMemories)
@interface BMPhotosAutonamingSuggestionsFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosAutonamingSuggestionsFeedback)
@interface BMPhotosCuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosCuration)
@interface BMPhotosDelete : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosDelete)
@interface BMPhotosEdit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosEdit)
@interface BMPhotosEngagement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosEngagement)
@interface BMPhotosFavorite : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosFavorite)
@interface BMPhotosLive : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosLive)
@interface BMPhotosMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosMap)
@interface BMPhotosMemoriesShared : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosMemoriesShared)
@interface BMPhotosMemoriesViewed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosMemoriesViewed)
@interface BMPhotosMemoryCreation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosMemoryCreation)
@interface BMPhotosMoviePlayed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosMoviePlayed)
@interface BMPhotosNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosNotification)
@interface BMPhotosPicker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosPicker)
@interface BMPhotosSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosSearch)
@interface BMPhotosShare : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosShare)
@interface BMPhotosStyle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosStyle)
@interface BMPhotosUserAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosUserAnalytics)
@interface BMPlaceInference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPlaceInference)
@interface BMPlaceInferenceMapItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPlaceInferenceMapItem)
@interface BMPortraitEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPortraitEntity)
@interface BMPortraitTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPortraitTopic)
@interface BMPrivateCloudComputeRequestLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPrivateCloudComputeRequestLog)
@interface BMPrivateCloudComputeRequestLogAttestation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPrivateCloudComputeRequestLogAttestation)
@interface BMProactiveHarvestingContentAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingContentAttachment)
@interface BMProactiveHarvestingMail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingMail)
@interface BMProactiveHarvestingMailHeaderEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingMailHeaderEntry)
@interface BMProactiveHarvestingMessages : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingMessages)
@interface BMProactiveHarvestingNamedHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingNamedHandle)
@interface BMProactiveHarvestingNewsArticle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingNewsArticle)
@interface BMProactiveHarvestingNotes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingNotes)
@interface BMProactiveHarvestingNotificationStack : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingNotificationStack)
@interface BMProactiveHarvestingNotifications : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingNotifications)
@interface BMProactiveHarvestingPageView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingPageView)
@interface BMProactiveHarvestingParsecSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingParsecSearch)
@interface BMProactiveHarvestingParsecSearchEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingParsecSearchEntity)
@interface BMProactiveHarvestingParsecSearchEntityTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingParsecSearchEntityTopic)
@interface BMProactiveHarvestingPhotosKnowledgeGraphEnrichment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingPhotosKnowledgeGraphEnrichment)
@interface BMProactiveHarvestingPhotosKnowledgeGraphEnrichmentEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingPhotosKnowledgeGraphEnrichmentEntity)
@interface BMProactiveHarvestingPhotosKnowledgeGraphEnrichmentLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingPhotosKnowledgeGraphEnrichmentLocation)
@interface BMProactiveHarvestingPhotosKnowledgeGraphEnrichmentTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingPhotosKnowledgeGraphEnrichmentTopic)
@interface BMProactiveHarvestingPhotosView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingPhotosView)
@interface BMProactiveHarvestingQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingQuery)
@interface BMProactiveHarvestingQueryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingQueryResult)
@interface BMProactiveHarvestingReminders : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingReminders)
@interface BMProactiveHarvestingThirdPartyApp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProactiveHarvestingThirdPartyApp)
@interface BMProcessCrash : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProcessCrash)
@interface BMProcessCrashException : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProcessCrashException)
@interface BMProcessCrashTerminationReason : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProcessCrashTerminationReason)
@interface BMRemindersMiscategorizedGroceryItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMRemindersMiscategorizedGroceryItem)
@interface BMSafariAutoPlay : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariAutoPlay)
@interface BMSafariBrowsingAssistant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistant)
@interface BMSafariBrowsingAssistantBloomFilterPassed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantBloomFilterPassed)
@interface BMSafariBrowsingAssistantDimensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantDimensionContext)
@interface BMSafariBrowsingAssistantEligible : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantEligible)
@interface BMSafariBrowsingAssistantResponseData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantResponseData)
@interface BMSafariBrowsingAssistantServerRequestContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantServerRequestContext)
@interface BMSafariBrowsingAssistantServerRequestContextEnded : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantServerRequestContextEnded)
@interface BMSafariBrowsingAssistantServerRequestContextFailed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantServerRequestContextFailed)
@interface BMSafariBrowsingAssistantServerRequestContextStarted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantServerRequestContextStarted)
@interface BMSafariBrowsingAssistantTrialExperiment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantTrialExperiment)
@interface BMSafariBrowsingAssistantUserInteractionDetected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantUserInteractionDetected)
@interface BMSafariBrowsingAssistantVisualComponent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponent)
@interface BMSafariBrowsingAssistantVisualComponentAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponentAttribute)
@interface BMSafariBrowsingAssistantVisualComponentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponentData)
@interface BMSafariBrowsingAssistantVisualComponentInteractionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponentInteractionInfo)
@interface BMSafariBrowsingAssistantVisualComponentPresentationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponentPresentationContext)
@interface BMSafariBrowsingAssistantVisualComponentPresentationEnded : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponentPresentationEnded)
@interface BMSafariBrowsingAssistantVisualComponentPresentationStarted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantVisualComponentPresentationStarted)
@interface BMSafariBrowsingAssistantWebpageUrlSent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantWebpageUrlSent)
@interface BMSafariBrowsingAssistantWebpageViewStarted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariBrowsingAssistantWebpageViewStarted)
@interface BMSafariMemoryFootprint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariMemoryFootprint)
@interface BMSafariNavigations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariNavigations)
@interface BMSafariPageLoad : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariPageLoad)
@interface BMSafariWebPagePerformance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariWebPagePerformance)
@interface BMSafariWebsitesBlockingQuit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariWebsitesBlockingQuit)
@interface BMSafariWindowProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariWindowProxy)
@interface BMSageMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSageMetadata)
@interface BMSageTranscript : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSageTranscript)
@interface BMSchoolTimeSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSchoolTimeSession)
@interface BMScreenRecording : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenRecording)
@interface BMScreenSharing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenSharing)
@interface BMScreenTimeAppUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenTimeAppUsage)
@interface BMScreenTimeChildState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenTimeChildState)
@interface BMSensitiveContentAnalysisMediaAnalysis : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSensitiveContentAnalysisMediaAnalysis)
@interface BMSensitiveContentAnalysisUIInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSensitiveContentAnalysisUIInteraction)
@interface BMShareEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMShareEvent)
@interface BMSharePlayGroupActivitySession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSharePlayGroupActivitySession)
@interface BMShareSheetFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMShareSheetFeedback)
@interface BMShareSheetSuggestLessFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMShareSheetSuggestLessFeedback)
@interface BMSiriAssistantSuggestionFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeatures)
@interface BMSiriAssistantSuggestionFeaturesAppUsageFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesAppUsageFeatures)
@interface BMSiriAssistantSuggestionFeaturesAppUsageFeaturesAppUsageTimeBucket : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesAppUsageFeaturesAppUsageTimeBucket)
@interface BMSiriAssistantSuggestionFeaturesAppUsageFeaturesAppUsageTimeBucketAppUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesAppUsageFeaturesAppUsageTimeBucketAppUsage)
@interface BMSiriAssistantSuggestionFeaturesDeviceFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesDeviceFeatures)
@interface BMSiriAssistantSuggestionFeaturesEngagementLabels : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesEngagementLabels)
@interface BMSiriAssistantSuggestionFeaturesEnvironmentFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesEnvironmentFeatures)
@interface BMSiriAssistantSuggestionFeaturesEnvironmentFeaturesHomeGraphStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesEnvironmentFeaturesHomeGraphStatus)
@interface BMSiriAssistantSuggestionFeaturesSuggestionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesSuggestionDetails)
@interface BMSiriAssistantSuggestionFeaturesTemporalFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesTemporalFeatures)
@interface BMSiriAssistantSuggestionFeaturesUserSegmentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesUserSegmentation)
@interface BMSiriAssistantSuggestionFeaturesiCloudFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestionFeaturesiCloudFeatures)
@interface BMSiriAssistantSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAssistantSuggestions)
@interface BMSiriAttentionAndInvocationSampling : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAttentionAndInvocationSampling)
@interface BMSiriAudioHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriAudioHistory)
@interface BMSiriCallHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriCallHistory)
@interface BMSiriCompanionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriCompanionContext)
@interface BMSiriCompanionContextAppMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriCompanionContextAppMetadata)
@interface BMSiriContextRefreshTriggers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriContextRefreshTriggers)
@interface BMSiriDictation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriDictation)
@interface BMSiriEntityInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriEntityInfo)
@interface BMSiriEntityInfoSiriEntityHashInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriEntityInfoSiriEntityHashInfo)
@interface BMSiriEntityInfoSiriEntityHashInfoSiriPersonEntityHashInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriEntityInfoSiriEntityHashInfoSiriPersonEntityHashInfo)
@interface BMSiriExecution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriExecution)
@interface BMSiriFederated : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriFederated)
@interface BMSiriHomeHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriHomeHistory)
@interface BMSiriHomeSeed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriHomeSeed)
@interface BMSiriInferredHelpfulness : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriInferredHelpfulness)
@interface BMSiriIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriIntent)
@interface BMSiriInteractionHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriInteractionHistory)
@interface BMSiriMessageHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriMessageHistory)
@interface BMSiriMusic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriMusic)
@interface BMSiriMusicInferenceTrainingDependentSignals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriMusicInferenceTrainingDependentSignals)
@interface BMSiriMusicInferenceTrainingIndependentSignals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriMusicInferenceTrainingIndependentSignals)
@interface BMSiriOnDeviceDigestExperimentMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestExperimentMetrics)
@interface BMSiriOnDeviceDigestExperimentMetricsEventMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestExperimentMetricsEventMetadata)
@interface BMSiriOnDeviceDigestExperimentMetricsEventMetadataTimeInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestExperimentMetricsEventMetadataTimeInterval)
@interface BMSiriOnDeviceDigestExperimentMetricsExperimentDigest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestExperimentMetricsExperimentDigest)
@interface BMSiriOnDeviceDigestExperimentMetricsExperimentDigestExperimentTuples : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestExperimentMetricsExperimentDigestExperimentTuples)
@interface BMSiriOnDeviceDigestExperimentMetricsISOLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestExperimentMetricsISOLocale)
@interface BMSiriOnDeviceDigestSegmentsCohorts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestSegmentsCohorts)
@interface BMSiriOnDeviceDigestSegmentsCohortsDeviceCohorts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestSegmentsCohortsDeviceCohorts)
@interface BMSiriOnDeviceDigestSegmentsCohortsDeviceSegments : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestSegmentsCohortsDeviceSegments)
@interface BMSiriOnDeviceDigestSegmentsCohortsEventMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestSegmentsCohortsEventMetadata)
@interface BMSiriOnDeviceDigestSegmentsCohortsTimeInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestSegmentsCohortsTimeInterval)
@interface BMSiriOnDeviceDigestUsageMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestUsageMetrics)
@interface BMSiriOnDeviceDigestUsageMetricsEventMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestUsageMetricsEventMetadata)
@interface BMSiriOnDeviceDigestUsageMetricsEventMetadataTimeInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestUsageMetricsEventMetadataTimeInterval)
@interface BMSiriOnDeviceDigestUsageMetricsISOLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriOnDeviceDigestUsageMetricsISOLocale)
@interface BMSiriPostSiriEngagement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPostSiriEngagement)
@interface BMSiriPostSiriEngagementFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPostSiriEngagementFeatures)
@interface BMSiriPostSiriEngagementSignal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPostSiriEngagementSignal)
@interface BMSiriPostSiriEngagementSignalContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPostSiriEngagementSignalContent)
@interface BMSiriPostSiriEngagementSignalDeltaEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPostSiriEngagementSignalDeltaEvent)
@interface BMSiriRecognizedUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRecognizedUser)
@interface BMSiriRemembersEntities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersEntities)
@interface BMSiriRemembersEntitiesSiriRemembersEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersEntitiesSiriRemembersEntity)
@interface BMSiriRemembersField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersField)
@interface BMSiriRemembersFieldFieldValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersFieldFieldValue)
@interface BMSiriRemembersFieldFieldValueBasicValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersFieldFieldValueBasicValue)
@interface BMSiriRemembersFieldFieldValueNamedValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersFieldFieldValueNamedValue)
@interface BMSiriRemembersInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRemembersInteraction)
@interface BMSiriRequestContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestContext)
@interface BMSiriRequestContextAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestContextAddress)
@interface BMSiriRequestContextContentRestriction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestContextContentRestriction)
@interface BMSiriRequestContextMeCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestContextMeCard)
@interface BMSiriRequestContextUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestContextUser)
@interface BMSiriRequestCounts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestCounts)
@interface BMSiriRequestCountsMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestCountsMetadata)
@interface BMSiriRequestCountsStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriRequestCountsStatistics)
@interface BMSiriSELFEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSELFEvent)
@interface BMSiriSELFProcessedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSELFProcessedEvent)
@interface BMSiriSELFProcessedEventComponentIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSELFProcessedEventComponentIdentifier)
@interface BMSiriSELFProcessedEventLogicalTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSELFProcessedEventLogicalTimestamp)
@interface BMSiriScorecardMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriScorecardMetrics)
@interface BMSiriScorecardMetricsEventMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriScorecardMetricsEventMetadata)
@interface BMSiriScorecardMetricsEventMetadataTimeInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriScorecardMetricsEventMetadataTimeInterval)
@interface BMSiriScorecardMetricsISOLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriScorecardMetricsISOLocale)
@interface BMSiriSegmentsCohorts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSegmentsCohorts)
@interface BMSiriSegmentsCohortsDeviceCohorts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSegmentsCohortsDeviceCohorts)
@interface BMSiriSegmentsCohortsDeviceSegments : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSegmentsCohortsDeviceSegments)
@interface BMSiriSegmentsCohortsEventMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSegmentsCohortsEventMetadata)
@interface BMSiriSegmentsCohortsEventMetadataTimeInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSegmentsCohortsEventMetadataTimeInterval)
@interface BMSiriSelfTriggerSuppression : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSelfTriggerSuppression)
@interface BMSiriService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriService)
@interface BMSiriSpeakerIdSampling : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriSpeakerIdSampling)
@interface BMSiriTaskAggregation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriTaskAggregation)
@interface BMSiriTaskAggregationDimensions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriTaskAggregationDimensions)
@interface BMSiriTaskAggregationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriTaskAggregationMetadata)
@interface BMSiriTaskAggregationStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriTaskAggregationStatistics)
@interface BMSiriUI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUI)
@interface BMSiriUserAggregationId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserAggregationId)
@interface BMSiriUserEngagementStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserEngagementStatistics)
@interface BMSiriUserEngagementStatisticsAccumulatedAggregationStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserEngagementStatisticsAccumulatedAggregationStats)
@interface BMSiriUserEngagementStatisticsAccumulatedAggregationStatsAggregatedStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserEngagementStatisticsAccumulatedAggregationStatsAggregatedStats)
@interface BMSiriUserEngagementStatisticsUserEngagementStatsMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserEngagementStatisticsUserEngagementStatsMetadata)
@interface BMSiriUserSamplingId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserSamplingId)
@interface BMSiriUserSeed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUserSeed)
@interface BMSiriVoiceTriggerStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriVoiceTriggerStatistics)
@interface BMSleepScheduleState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSleepScheduleState)
@interface BMSleepSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSleepSession)
@interface BMSpanEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpanEvent)
@interface BMSpanEventAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpanEventAttribute)
@interface BMSpanEventSubEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpanEventSubEvent)
@interface BMSpringBoardDisplayConnected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardDisplayConnected)
@interface BMSpringBoardDominoStackRotation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardDominoStackRotation)
@interface BMSpringBoardDominoViewAppearance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardDominoViewAppearance)
@interface BMSpringBoardDominoWidget : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardDominoWidget)
@interface BMSpringBoardDominoWidgetTap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardDominoWidgetTap)
@interface BMSpringBoardMirroringMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardMirroringMode)
@interface BMSpringBoardPillLaunch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardPillLaunch)
@interface BMSpringBoardStageManagerMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSpringBoardStageManagerMode)
@interface BMSystemSettingsAppearanceSetup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSystemSettingsAppearanceSetup)
@interface BMSystemSettingsChildMultitaskingSetup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSystemSettingsChildMultitaskingSetup)
@interface BMSystemSettingsMultitasking : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSystemSettingsMultitasking)
@interface BMSystemSettingsPillOutcome : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSystemSettingsPillOutcome)
@interface BMSystemSettingsSearchTerms : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSystemSettingsSearchTerms)
@interface BMSystemSettingsSearchTermsSearchResultClickedOn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSystemSettingsSearchTermsSearchResultClickedOn)
@interface BMTextContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextContent)
@interface BMTextImageContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextImageContent)
@interface BMTextInputSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextInputSession)
@interface BMTextUnderstandingPoem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoem)
@interface BMTextUnderstandingPoemAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemAnalytics)
@interface BMTextUnderstandingPoemAnalyticsFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemAnalyticsFeatures)
@interface BMTextUnderstandingPoemBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemBuffer)
@interface BMTextUnderstandingPoemBufferExtraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemBufferExtraction)
@interface BMTextUnderstandingPoemEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemEntity)
@interface BMTextUnderstandingPoemEntityPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemEntityPerson)
@interface BMTextUnderstandingPoemEntityTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextUnderstandingPoemEntityTopic)
@interface BMTranslationLanguageCode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTranslationLanguageCode)
@interface BMTrialIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTrialIdentifier)
@interface BMTrialIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTrialIdentifiers)
@interface BMTrialNamespaceUpdates : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTrialNamespaceUpdates)
@interface BMTrialNamespaceUpdatesNamespaceNamesList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTrialNamespaceUpdatesNamespaceNamesList)
@interface BMTrustKitTKModelMessages : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTrustKitTKModelMessages)
@interface BMUAFAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAsset)
@interface BMUAFAssetMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetMetadata)
@interface BMUAFAssetSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetSet)
@interface BMUAFAssetSetStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetSetStatus)
@interface BMUAFAssetSetSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetSetSubscription)
@interface BMUAFAssetSetUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetSetUsage)
@interface BMUAFAssetSubscriberSubscriptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetSubscriberSubscriptions)
@interface BMUAFAssetUsageAlias : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAssetUsageAlias)
@interface BMUAFAvailableAssetDailyStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFAvailableAssetDailyStatus)
@interface BMUAFDeviceMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFDeviceMetadata)
@interface BMUAFISOLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFISOLocale)
@interface BMUAFMobileAssetDownloadErrorCodeFrequency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUAFMobileAssetDownloadErrorCodeFrequency)
@interface BMUniversalRecentsMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUniversalRecentsMetadata)
@interface BMUniversalRecentsMetadataTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUniversalRecentsMetadataTopic)
@interface BMUserFocusActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusActivity)
@interface BMUserFocusDoNotDisturbWhileDriving : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusDoNotDisturbWhileDriving)
@interface BMUserFocusInferredMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusInferredMode)
@interface BMUserFocusModeComputed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusModeComputed)
@interface BMUserFocusSleepMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusSleepMode)
@interface BMUserFocusStatusChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusStatusChange)
@interface BMVisualIntelligenceCameraDetectedLabels : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraDetectedLabels)
@interface BMVisualIntelligenceCameraLookupEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEvent)
@interface BMVisualIntelligenceCameraLookupEventDimensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventDimensionContext)
@interface BMVisualIntelligenceCameraLookupEventDisplayContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventDisplayContext)
@interface BMVisualIntelligenceCameraLookupEventFailureMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventFailureMetadata)
@interface BMVisualIntelligenceCameraLookupEventPillAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventPillAttribute)
@interface BMVisualIntelligenceCameraLookupEventRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventRequestMetadata)
@interface BMVisualIntelligenceCameraLookupEventResponseMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventResponseMetadata)
@interface BMVisualIntelligenceCameraLookupEventServerRequestContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventServerRequestContext)
@interface BMVisualIntelligenceCameraLookupEventUserInteractionDetected : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventUserInteractionDetected)
@interface BMVisualIntelligenceCameraLookupEventVisualComponent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventVisualComponent)
@interface BMVisualIntelligenceCameraLookupEventVisualIntelligenceContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMVisualIntelligenceCameraLookupEventVisualIntelligenceContext)
@interface BMWalletPaymentsCommerceClassicOrder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrder)
@interface BMWalletPaymentsCommerceClassicOrderAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderAddress)
@interface BMWalletPaymentsCommerceClassicOrderCustomer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderCustomer)
@interface BMWalletPaymentsCommerceClassicOrderLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderLocalizedString)
@interface BMWalletPaymentsCommerceClassicOrderLocalizedStringLocalization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderLocalizedStringLocalization)
@interface BMWalletPaymentsCommerceClassicOrderMerchant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderMerchant)
@interface BMWalletPaymentsCommerceClassicOrderPayment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderPayment)
@interface BMWalletPaymentsCommerceClassicOrderShippingFulfillment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderShippingFulfillment)
@interface BMWalletPaymentsCommerceClassicOrderShippingRecipient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderShippingRecipient)
@interface BMWalletPaymentsCommerceClassicOrderTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderTransaction)
@interface BMWalletPaymentsCommerceClassicOrderTransactionPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceClassicOrderTransactionPaymentMethod)
@interface BMWalletPaymentsCommerceExtractedOrder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceExtractedOrder)
@interface BMWalletPaymentsCommerceExtractedOrderExtractedEmail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceExtractedOrderExtractedEmail)
@interface BMWalletPaymentsCommerceExtractedOrderShippingFulfillment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceExtractedOrderShippingFulfillment)
@interface BMWalletPaymentsCommerceOrderEmail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmail)
@interface BMWalletPaymentsCommerceOrderEmailAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailAddress)
@interface BMWalletPaymentsCommerceOrderEmailCustomer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailCustomer)
@interface BMWalletPaymentsCommerceOrderEmailEmailMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailEmailMetadata)
@interface BMWalletPaymentsCommerceOrderEmailMerchant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailMerchant)
@interface BMWalletPaymentsCommerceOrderEmailPaymentInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailPaymentInformation)
@interface BMWalletPaymentsCommerceOrderEmailPaymentInformationPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailPaymentInformationPaymentMethod)
@interface BMWalletPaymentsCommerceOrderEmailShippingInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailShippingInformation)
@interface BMWalletPaymentsCommerceOrderEmailShippingRecipient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceOrderEmailShippingRecipient)
@interface BMWalletPaymentsCommercePaymentRingSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommercePaymentRingSuggestions)
@interface BMWalletPaymentsCommerceRecurringSendSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceRecurringSendSuggestions)
@interface BMWalletPaymentsCommerceSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceSearch)
@interface BMWalletPaymentsCommerceTrackedOrder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrder)
@interface BMWalletPaymentsCommerceTrackedOrderAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderAddress)
@interface BMWalletPaymentsCommerceTrackedOrderCustomer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderCustomer)
@interface BMWalletPaymentsCommerceTrackedOrderMerchant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderMerchant)
@interface BMWalletPaymentsCommerceTrackedOrderPayment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderPayment)
@interface BMWalletPaymentsCommerceTrackedOrderShippingFulfillment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderShippingFulfillment)
@interface BMWalletPaymentsCommerceTrackedOrderShippingRecipient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderShippingRecipient)
@interface BMWalletPaymentsCommerceTrackedOrderTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderTransaction)
@interface BMWalletPaymentsCommerceTrackedOrderTransactionPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTrackedOrderTransactionPaymentMethod)
@interface BMWalletPaymentsCommerceTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTransaction)
@interface BMWalletPaymentsCommerceTransactionAccount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTransactionAccount)
@interface BMWalletPaymentsCommerceTransactionMerchant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceTransactionMerchant)
@interface BMWalletPaymentsCommerceUserProofingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletPaymentsCommerceUserProofingResult)
@interface BMWalletSettledTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletSettledTransaction)
@interface BMWalletTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWalletTransaction)
@interface BMWatchNearby : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWatchNearby)
@interface BMWebAppInFocus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWebAppInFocus)
@interface BMWidgetsRefresh : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWidgetsRefresh)
@interface BMWidgetsViewed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWidgetsViewed)
@interface BMWindowManagerStageManagerToggled : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWindowManagerStageManagerToggled)
@interface BMWritingToolsComposeAndAdjust : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWritingToolsComposeAndAdjust)
@interface BMiCloudFamilyPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMiCloudFamilyPrediction)
@interface BMiCloudFamilyPredictionSuggestion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMiCloudFamilyPredictionSuggestion)
@interface BMiCloudSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMiCloudSubscription)
@interface _TtC12BiomeLibrary18_BMIPBridgeLibrary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary18_BMIPBridgeLibrary)
@interface _TtC12BiomeLibrary29_BMIPBridgeToolKitLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary29_BMIPBridgeToolKitLibraryNode)
@interface _TtC12BiomeLibrary29_BMIPBridgeZeoliteLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary29_BMIPBridgeZeoliteLibraryNode)
@interface _TtC12BiomeLibrary30_BMIPBridgeLLMCacheLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary30_BMIPBridgeLLMCacheLibraryNode)
@interface _TtC12BiomeLibrary31_BMIPBridgeShortcutsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary31_BMIPBridgeShortcutsLibraryNode)
@interface _TtC12BiomeLibrary34_BMIPBridgeModelCatalogLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary34_BMIPBridgeModelCatalogLibraryNode)
@interface _TtC12BiomeLibrary35_BMIPBridgeZeoliteLedgerLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary35_BMIPBridgeZeoliteLedgerLibraryNode)
@interface _TtC12BiomeLibrary36_BMIPBridgeOasisAnalyticsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary36_BMIPBridgeOasisAnalyticsLibraryNode)
@interface _TtC12BiomeLibrary38_BMIPBridgeAdAttributionKitLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary38_BMIPBridgeAdAttributionKitLibraryNode)
@interface _TtC12BiomeLibrary38_BMIPBridgeGenerativeModelsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary38_BMIPBridgeGenerativeModelsLibraryNode)
@interface _TtC12BiomeLibrary38_BMIPBridgeIntelligenceFlowLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary38_BMIPBridgeIntelligenceFlowLibraryNode)
@interface _TtC12BiomeLibrary39_BMIPBridgeAppleIntelligenceLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary39_BMIPBridgeAppleIntelligenceLibraryNode)
@interface _TtC12BiomeLibrary39_BMIPBridgeShortcutsUseModelLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary39_BMIPBridgeShortcutsUseModelLibraryNode)
@interface _TtC12BiomeLibrary39_BMIPBridgeTextUnderstandingLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary39_BMIPBridgeTextUnderstandingLibraryNode)
@interface _TtC12BiomeLibrary41_BMIPBridgeOasisAnalyticsHandsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary41_BMIPBridgeOasisAnalyticsHandsLibraryNode)
@interface _TtC12BiomeLibrary43_BMIPBridgeGenerativeExperiencesLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary43_BMIPBridgeGenerativeExperiencesLibraryNode)
@interface _TtC12BiomeLibrary45_BMIPBridgeTextUnderstandingOutputLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary45_BMIPBridgeTextUnderstandingOutputLibraryNode)
@interface _TtC12BiomeLibrary46_BMIPBridgeSensitiveContentAnalysisLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary46_BMIPBridgeSensitiveContentAnalysisLibraryNode)
@interface _TtC12BiomeLibrary47_BMIPBridgeModelCatalogSubscriptionsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary47_BMIPBridgeModelCatalogSubscriptionsLibraryNode)
@interface _TtC12BiomeLibrary48_BMIPBridgeAppleIntelligenceReportingLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary48_BMIPBridgeAppleIntelligenceReportingLibraryNode)
@interface _TtC12BiomeLibrary48_BMIPBridgeTextUnderstandingDeletionsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary48_BMIPBridgeTextUnderstandingDeletionsLibraryNode)
@interface _TtC12BiomeLibrary52_BMIPBridgeGenerativeExperiencesProactiveLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary52_BMIPBridgeGenerativeExperiencesProactiveLibraryNode)
@interface _TtC12BiomeLibrary57_BMIPBridgeAdAttributionKitAggregatedReportingLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary57_BMIPBridgeAdAttributionKitAggregatedReportingLibraryNode)
@interface _TtC12BiomeLibrary57_BMIPBridgeGenerativeModelsGenerativeFunctionsLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary57_BMIPBridgeGenerativeModelsGenerativeFunctionsLibraryNode)
@interface _TtC12BiomeLibrary58_BMIPBridgeAppleIntelligenceReportingInvocationLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary58_BMIPBridgeAppleIntelligenceReportingInvocationLibraryNode)
@interface _TtC12BiomeLibrary64_BMIPBridgeAppleIntelligenceReportingAssetDeliveryLogLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeLibrary64_BMIPBridgeAppleIntelligenceReportingAssetDeliveryLogLibraryNode)
