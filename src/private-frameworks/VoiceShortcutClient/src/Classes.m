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
