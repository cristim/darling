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

@interface LNAutoShortcutParameterPhraseGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAutoShortcutParameterPhraseGroup)
@interface VCAccessSpecifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCAccessSpecifier)
@interface VCActionDonationFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCActionDonationFetcher)
@interface VCConfiguredSleepWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCConfiguredSleepWorkflow)
@interface VCInteractionDonation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCInteractionDonation)
@interface VCInteractionDonationFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCInteractionDonationFetcher)
@interface VCSleepAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCSleepAction)
@interface VCSleepDonationAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCSleepDonationAction)
@interface VCSleepOpenAppAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCSleepOpenAppAction)
@interface VCSleepWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCSleepWorkflow)
@interface VCUserActivityDonation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCUserActivityDonation)
@interface VCUserActivityDonationFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCUserActivityDonationFetcher)
@interface VCVoiceShortcut : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCVoiceShortcut)
@interface VCVoiceShortcutClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCVoiceShortcutClient)
@interface VCWidgetWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VCWidgetWorkflow)
@interface WFAccessibilityWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAccessibilityWorkflow)
@interface WFAccessibilityWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAccessibilityWorkflowRunnerClient)
@interface WFActionExtensionWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFActionExtensionWorkflowRunnerClient)
@interface WFAddToMediaLibraryContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAddToMediaLibraryContextualAction)
@interface WFAllActionOutputsRunResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAllActionOutputsRunResult)
@interface WFAnyPropertyListObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAnyPropertyListObject)
@interface WFAnyToolKitVariableContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAnyToolKitVariableContent)
@interface WFAppIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppIcon)
@interface WFAppIconLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppIconLoader)
@interface WFAppIntentArchiver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppIntentArchiver)
@interface WFAppIntentBasedTopHitContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppIntentBasedTopHitContextualAction)
@interface WFAppIntentsMetadataProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppIntentsMetadataProvider)
@interface WFAppProtectionDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppProtectionDialogRequest)
@interface WFAppProtectionDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppProtectionDialogResponse)
@interface WFAppShortcutColorFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppShortcutColorFetcher)
@interface WFAppShortcutColors : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppShortcutColors)
@interface WFAppShortcutNamedQueryInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppShortcutNamedQueryInfo)
@interface WFAppShortcutsDenyList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppShortcutsDenyList)
@interface WFAppleEventWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAppleEventWorkflowRunnerClient)
@interface WFAskParameterDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAskParameterDialogRequest)
@interface WFAskParameterDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAskParameterDialogResponse)
@interface WFAutoShortcutContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAutoShortcutContextualAction)
@interface WFAutoShortcutEntityInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFAutoShortcutEntityInfo)
@interface WFBitmapContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFBitmapContext)
@interface WFChooseFromListDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFChooseFromListDialogRequest)
@interface WFChooseFromListDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFChooseFromListDialogResponse)
@interface WFChronoControlDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFChronoControlDialogRequest)
@interface WFColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFColor)
@interface WFConcreteRunnableEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConcreteRunnableEntry)
@interface WFConfiguratorRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguratorRunRequest)
@interface WFConfiguratorRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguratorRunnerClient)
@interface WFConfiguredActionButtonContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredActionButtonContextualAction)
@interface WFConfiguredActionButtonIntentAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredActionButtonIntentAction)
@interface WFConfiguredActionButtonNothingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredActionButtonNothingAction)
@interface WFConfiguredActionButtonWorkflowAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredActionButtonWorkflowAction)
@interface WFConfiguredStaccatoAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredStaccatoAction)
@interface WFConfiguredStaccatoIntentAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredStaccatoIntentAction)
@interface WFConfiguredStaccatoNothingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredStaccatoNothingAction)
@interface WFConfiguredStaccatoTopHitAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredStaccatoTopHitAction)
@interface WFConfiguredStaccatoWorkflowAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredStaccatoWorkflowAction)
@interface WFConfiguredSystemAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredSystemAction)
@interface WFConfiguredSystemContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredSystemContextualAction)
@interface WFConfiguredSystemControlAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredSystemControlAction)
@interface WFConfiguredSystemIntentAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredSystemIntentAction)
@interface WFConfiguredSystemNothingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredSystemNothingAction)
@interface WFConfiguredSystemWorkflowAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfiguredSystemWorkflowAction)
@interface WFConfirmInteractionDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfirmInteractionDialogRequest)
@interface WFConfirmInteractionDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFConfirmInteractionDialogResponse)
@interface WFContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualAction)
@interface WFContextualActionCalendarEventDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionCalendarEventDescriptor)
@interface WFContextualActionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionContext)
@interface WFContextualActionEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionEvent)
@interface WFContextualActionFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionFile)
@interface WFContextualActionFilteringBehavior : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionFilteringBehavior)
@interface WFContextualActionIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionIcon)
@interface WFContextualActionMediaItemDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionMediaItemDescriptor)
@interface WFContextualActionParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionParameter)
@interface WFContextualActionRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionRunDescriptor)
@interface WFContextualActionRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionRunRequest)
@interface WFContextualActionRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualActionRunnerClient)
@interface WFContextualCallDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualCallDescriptor)
@interface WFContextualMediaDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualMediaDescriptor)
@interface WFContextualWorkflowDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFContextualWorkflowDescriptor)
@interface WFCoreDataChangeNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFCoreDataChangeNotification)
@interface WFDatabaseObjectDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDatabaseObjectDescriptor)
@interface WFDatabaseResultState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDatabaseResultState)
@interface WFDatePickerConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDatePickerConfiguration)
@interface WFDebouncer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDebouncer)
@interface WFDebouncerPokeReason : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDebouncerPokeReason)
@interface WFDeferredLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDeferredLocalizedString)
@interface WFDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDevice)
@interface WFDialogAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDialogAttribution)
@interface WFDialogButton : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDialogButton)
@interface WFDialogListItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDialogListItem)
@interface WFDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDialogRequest)
@interface WFDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDialogResponse)
@interface WFDialogResponseContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDialogResponseContext)
@interface WFDisambiguationCollectionFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDisambiguationCollectionFilter)
@interface WFDispatchSourceTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDispatchSourceTimer)
@interface WFDropletRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFDropletRunRequest)
@interface WFEncodedTypedValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFEncodedTypedValue)
@interface WFExecutableAppShortcut : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFExecutableAppShortcut)
@interface WFExecutableAppShortcutIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFExecutableAppShortcutIdentifier)
@interface WFExternalUIPresenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFExternalUIPresenter)
@interface WFExternalUIPresenterXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFExternalUIPresenterXPCConnection)
@interface WFFaceTimeContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFaceTimeContextualAction)
@interface WFFileType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFileType)
@interface WFFinderConvertImageContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFinderConvertImageContextualAction)
@interface WFFinderImageResizeDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFinderImageResizeDescriptor)
@interface WFFolderQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFolderQuery)
@interface WFFollowUpActionExecutionDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFollowUpActionExecutionDialogRequest)
@interface WFFollowUpActionExecutionDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFFollowUpActionExecutionDialogResponse)
@interface WFGetDirectionsContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFGetDirectionsContextualAction)
@interface WFGradient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFGradient)
@interface WFHandleInteractionDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFHandleInteractionDialogRequest)
@interface WFHandleInteractionDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFHandleInteractionDialogResponse)
@interface WFINShortcutContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFINShortcutContextualAction)
@interface WFINShortcutRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFINShortcutRunDescriptor)
@interface WFIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFIcon)
@interface WFIconBackground : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFIconBackground)
@interface WFIconColorBackground : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFIconColorBackground)
@interface WFIconGradientBackground : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFIconGradientBackground)
@interface WFImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFImage)
@interface WFImageIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFImageIcon)
@interface WFImageSymbolConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFImageSymbolConfiguration)
@interface WFInputDateDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFInputDateDialogRequest)
@interface WFInputDateDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFInputDateDialogResponse)
@interface WFInputTextDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFInputTextDialogRequest)
@interface WFInputTextDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFInputTextDialogResponse)
@interface WFItemProviderEntityRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFItemProviderEntityRequestMetadata)
@interface WFItemProviderRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFItemProviderRequestMetadata)
@interface WFLinkActionConfirmationAlertSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkActionConfirmationAlertSession)
@interface WFLinkActionRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkActionRunDescriptor)
@interface WFLinkActionWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkActionWorkflowRunnerClient)
@interface WFLinkChoiceDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkChoiceDialogRequest)
@interface WFLinkChoiceDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkChoiceDialogResponse)
@interface WFLinkConfirmationDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkConfirmationDialogRequest)
@interface WFLinkConfirmationDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkConfirmationDialogResponse)
@interface WFLinkContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkContextualAction)
@interface WFLinkSnippetDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkSnippetDialogRequest)
@interface WFLinkSnippetDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLinkSnippetDialogResponse)
@interface WFListDisplayConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFListDisplayConfiguration)
@interface WFLocalizationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFLocalizationContext)
@interface WFMeasurementUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFMeasurementUnit)
@interface WFMenuBarWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFMenuBarWorkflowRunnerClient)
@interface WFMicaWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFMicaWorkflowRunnerClient)
@interface WFNextStaccatoActionStreamObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFNextStaccatoActionStreamObserver)
@interface WFObservableArrayResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFObservableArrayResult)
@interface WFObservableObjectResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFObservableObjectResult)
@interface WFObservableResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFObservableResult)
@interface WFOnScreenContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOnScreenContent)
@interface WFOnScreenContentExtractor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOnScreenContentExtractor)
@interface WFOnScreenContentNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOnScreenContentNode)
@interface WFOnScreenContentService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOnScreenContentService)
@interface WFOnScreenContentServiceOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOnScreenContentServiceOptions)
@interface WFOpenURLContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOpenURLContextualAction)
@interface WFOutOfProcessWorkflowController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOutOfProcessWorkflowController)
@interface WFOutOfProcessWorkflowControllerXPCProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFOutOfProcessWorkflowControllerXPCProxy)
@interface WFParameterKeyValuePair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFParameterKeyValuePair)
@interface WFParentDirectoryUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFParentDirectoryUtilities)
@interface WFPausedShortcutData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFPausedShortcutData)
@interface WFPencilSqueezeWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFPencilSqueezeWorkflowRunnerClient)
@interface WFPerformQueryDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFPerformQueryDialogRequest)
@interface WFPerformQueryDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFPerformQueryDialogResponse)
@interface WFPlayMusicContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFPlayMusicContextualAction)
@interface WFPlayPodcastEpisodeContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFPlayPodcastEpisodeContextualAction)
@interface WFRemoteImageDrawingContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFRemoteImageDrawingContext)
@interface WFRequestRideContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFRequestRideContextualAction)
@interface WFResultQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFResultQuery)
@interface WFReverseContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFReverseContextualAction)
@interface WFRunShortcutContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFRunShortcutContextualAction)
@interface WFRunnerConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFRunnerConnection)
@interface WFRunnerPrewarmManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFRunnerPrewarmManager)
@interface WFSageRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSageRunDescriptor)
@interface WFSageWorkflowRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSageWorkflowRunRequest)
@interface WFSageWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSageWorkflowRunnerClient)
@interface WFSandboxExtensionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSandboxExtensionManager)
@interface WFSensitiveSmartPromptIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSensitiveSmartPromptIntent)
@interface WFSensitiveSmartPromptIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSensitiveSmartPromptIntentResponse)
@interface WFServicesRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFServicesRunnerClient)
@interface WFServicesWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFServicesWorkflow)
@interface WFServicesWorkflowRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFServicesWorkflowRunRequest)
@interface WFShareSheetWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFShareSheetWorkflow)
@interface WFShojiSystemActionsRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFShojiSystemActionsRunnerClient)
@interface WFShortcutRunnerSandboxExtensionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFShortcutRunnerSandboxExtensionManager)
@interface WFShortcutRunnerSandboxExtensionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFShortcutRunnerSandboxExtensionRequest)
@interface WFShowAlertDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFShowAlertDialogRequest)
@interface WFShowSecureConfirmationDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFShowSecureConfirmationDialogRequest)
@interface WFSingleConnectionXPCListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSingleConnectionXPCListener)
@interface WFSiriActionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriActionRequest)
@interface WFSiriActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriActionResponse)
@interface WFSiriAppProtectionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriAppProtectionRequest)
@interface WFSiriAppProtectionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriAppProtectionResponse)
@interface WFSiriDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriDialogRequest)
@interface WFSiriDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriDialogResponse)
@interface WFSiriExecutionMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriExecutionMetrics)
@interface WFSiriInteractionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriInteractionResponse)
@interface WFSiriKitIntentRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriKitIntentRequest)
@interface WFSiriKitIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriKitIntentResponse)
@interface WFSiriLinkRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriLinkRequest)
@interface WFSiriLinkResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriLinkResponse)
@interface WFSiriLocationAuthorizationRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriLocationAuthorizationRequest)
@interface WFSiriLocationAuthorizationResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriLocationAuthorizationResponse)
@interface WFSiriOpenAppRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriOpenAppRequest)
@interface WFSiriOpenAppResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriOpenAppResponse)
@interface WFSiriOpenInteractionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriOpenInteractionRequest)
@interface WFSiriOpenURLRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriOpenURLRequest)
@interface WFSiriOpenURLResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriOpenURLResponse)
@interface WFSiriPunchOutRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriPunchOutRequest)
@interface WFSiriPunchOutResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriPunchOutResponse)
@interface WFSiriSpeakTextRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriSpeakTextRequest)
@interface WFSiriSpeakTextResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriSpeakTextResponse)
@interface WFSiriUIPresenterLocalConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriUIPresenterLocalConnection)
@interface WFSiriUserActivityRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriUserActivityRequest)
@interface WFSiriUserActivityResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriUserActivityResponse)
@interface WFSiriWorkflowRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriWorkflowRunRequest)
@interface WFSiriWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriWorkflowRunnerClient)
@interface WFSiriWorkflowRunnerClientOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSiriWorkflowRunnerClientOptions)
@interface WFSleepWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSleepWorkflowRunnerClient)
@interface WFSmartPromptButton : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSmartPromptButton)
@interface WFSmartPromptButtonResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSmartPromptButtonResolutionResult)
@interface WFSmartPromptIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSmartPromptIntent)
@interface WFSmartPromptIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSmartPromptIntentResponse)
@interface WFSpotlightResultWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSpotlightResultWorkflowRunnerClient)
@interface WFSpringBoardWebClipMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSpringBoardWebClipMetadata)
@interface WFSpringBoardWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSpringBoardWorkflowRunnerClient)
@interface WFStaccatoActionTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStaccatoActionTemplate)
@interface WFStaccatoActionTemplateParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStaccatoActionTemplateParameter)
@interface WFStaccatoActionTemplateParameterValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStaccatoActionTemplateParameterValue)
@interface WFStaccatoActionTemplateParameterValueSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStaccatoActionTemplateParameterValueSection)
@interface WFStaccatoWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStaccatoWorkflowRunnerClient)
@interface WFStartPhoneCallContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStartPhoneCallContextualAction)
@interface WFStateMachine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStateMachine)
@interface WFStateMachineTransitionEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStateMachineTransitionEvent)
@interface WFStepwiseExecutionResultMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStepwiseExecutionResultMetadata)
@interface WFStingWorkflow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStingWorkflow)
@interface WFStingWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFStingWorkflowRunnerClient)
@interface WFSuggestionsWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSuggestionsWorkflowRunnerClient)
@interface WFSymbolIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSymbolIcon)
@interface WFSystemActionRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSystemActionRunnerClient)
@interface WFSystemContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSystemContextualAction)
@interface WFSystemSurfaceWorkflowStatusRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFSystemSurfaceWorkflowStatusRegistry)
@interface WFTTSPause : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFTTSPause)
@interface WFTTSSpokenVariant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFTTSSpokenVariant)
@interface WFTTSString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFTTSString)
@interface WFTakeScreenshotContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFTakeScreenshotContextualAction)
@interface WFTextFieldConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFTextFieldConfiguration)
@interface WFToggleAccessibilityContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToggleAccessibilityContextualAction)
@interface WFToggleAlarmContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToggleAlarmContextualAction)
@interface WFToggleFocusModeContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToggleFocusModeContextualAction)
@interface WFToggleFocusModeContextualActionFocusMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToggleFocusModeContextualActionFocusMode)
@interface WFToggleSettingContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToggleSettingContextualAction)
@interface WFToolKitIndexingRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToolKitIndexingRequest)
@interface WFToolKitParameterDialogRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToolKitParameterDialogRequest)
@interface WFToolKitParameterDialogResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToolKitParameterDialogResponse)
@interface WFToolKitTypedValueContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFToolKitTypedValueContent)
@interface WFTopHitItemContextualAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFTopHitItemContextualAction)
@interface WFType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFType)
@interface WFVoiceShortcutCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFVoiceShortcutCache)
@interface WFWallpaperConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWallpaperConfiguration)
@interface WFWidgetWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWidgetWorkflowRunnerClient)
@interface WFWorkflowCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowCollection)
@interface WFWorkflowContextualActionOutputRunResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowContextualActionOutputRunResult)
@interface WFWorkflowDataRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowDataRunDescriptor)
@interface WFWorkflowDatabaseRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowDatabaseRunDescriptor)
@interface WFWorkflowDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowDescriptor)
@interface WFWorkflowGlyphIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowGlyphIcon)
@interface WFWorkflowIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowIcon)
@interface WFWorkflowIconDrawer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowIconDrawer)
@interface WFWorkflowIconDrawerContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowIconDrawerContext)
@interface WFWorkflowOutputRunResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowOutputRunResult)
@interface WFWorkflowQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowQuery)
@interface WFWorkflowRunDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowRunDescriptor)
@interface WFWorkflowRunRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowRunRequest)
@interface WFWorkflowRunResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowRunResult)
@interface WFWorkflowRunViewSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowRunViewSource)
@interface WFWorkflowRunnerClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowRunnerClient)
@interface WFWorkflowRunningContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WFWorkflowRunningContext)
@interface _TtC19VoiceShortcutClient15WFDiskSanitizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC19VoiceShortcutClient15WFDiskSanitizer)
@interface _TtC19VoiceShortcutClient27ProgressKeyValueObservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC19VoiceShortcutClient27ProgressKeyValueObservation)
