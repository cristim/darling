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

@interface DummyHandlerProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DummyHandlerProvider)
@interface INAccountTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAccountTypeResolutionResult)
@interface INActivateCarSignalIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INActivateCarSignalIntent)
@interface INActivateCarSignalIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INActivateCarSignalIntentResponse)
@interface INActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INActivity)
@interface INAddCallParticipantIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddCallParticipantIntent)
@interface INAddCallParticipantIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddCallParticipantIntentResponse)
@interface INAddCallParticipantParticipantResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddCallParticipantParticipantResolutionResult)
@interface INAddMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddMediaIntent)
@interface INAddMediaIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddMediaIntentResponse)
@interface INAddMediaMediaDestinationResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddMediaMediaDestinationResolutionResult)
@interface INAddMediaMediaItemResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddMediaMediaItemResolutionResult)
@interface INAddTasksContactEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddTasksContactEventTriggerResolutionResult)
@interface INAddTasksIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddTasksIntent)
@interface INAddTasksIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddTasksIntentResponse)
@interface INAddTasksTargetTaskListMemberResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddTasksTargetTaskListMemberResolutionResult)
@interface INAddTasksTargetTaskListResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddTasksTargetTaskListResolutionResult)
@interface INAddTasksTemporalEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAddTasksTemporalEventTriggerResolutionResult)
@interface INAirline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAirline)
@interface INAirport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAirport)
@interface INAirportGate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAirportGate)
@interface INAlarm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAlarm)
@interface INAlarmRepeatScheduleOptionsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAlarmRepeatScheduleOptionsResolutionResult)
@interface INAlarmResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAlarmResolutionResult)
@interface INAlarmSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAlarmSearch)
@interface INAlarmSearchTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAlarmSearchTypeResolutionResult)
@interface INAnnouncement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAnnouncement)
@interface INAnnouncementRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAnnouncementRecord)
@interface INAnnouncementResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAnnouncementResolutionResult)
@interface INAnswerCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAnswerCallIntent)
@interface INAnswerCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAnswerCallIntentResponse)
@interface INAppDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppDescriptor)
@interface INAppIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIdentifier)
@interface INAppIdentifierResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIdentifierResolutionResult)
@interface INAppInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppInfo)
@interface INAppIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIntent)
@interface INAppIntentAppleEventHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIntentAppleEventHandler)
@interface INAppIntentDeliverer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIntentDeliverer)
@interface INAppIntentDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIntentDescriptor)
@interface INAppIntentDispatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppIntentDispatcher)
@interface INAppResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppResolver)
@interface INAppResolverOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppResolverOptions)
@interface INAppendToNoteIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppendToNoteIntent)
@interface INAppendToNoteIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INAppendToNoteIntentResponse)
@interface INArchivedObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INArchivedObject)
@interface INBalanceAmount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBalanceAmount)
@interface INBalanceTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBalanceTypeResolutionResult)
@interface INBillDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBillDetails)
@interface INBillPayee : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBillPayee)
@interface INBillPayeeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBillPayeeResolutionResult)
@interface INBillTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBillTypeResolutionResult)
@interface INBinarySettingValueResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBinarySettingValueResolutionResult)
@interface INBoatReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBoatReservation)
@interface INBoatTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBoatTrip)
@interface INBookRestaurantReservationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBookRestaurantReservationIntent)
@interface INBookRestaurantReservationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBookRestaurantReservationIntentResponse)
@interface INBooleanResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBooleanResolutionResult)
@interface INBoundedSettingValueResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBoundedSettingValueResolutionResult)
@interface INBundleAccessGrant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBundleAccessGrant)
@interface INBundleAccessManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBundleAccessManager)
@interface INBusReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBusReservation)
@interface INBusTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INBusTrip)
@interface INCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCache)
@interface INCalendarEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCalendarEvent)
@interface INCalendarEventResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCalendarEventResolutionResult)
@interface INCallCapabilityResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallCapabilityResolutionResult)
@interface INCallDestinationTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallDestinationTypeResolutionResult)
@interface INCallGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallGroup)
@interface INCallGroupConversation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallGroupConversation)
@interface INCallGroupConversationFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallGroupConversationFilter)
@interface INCallGroupConversationResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallGroupConversationResolutionResult)
@interface INCallInvite : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallInvite)
@interface INCallRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallRecord)
@interface INCallRecordFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallRecordFilter)
@interface INCallRecordResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallRecordResolutionResult)
@interface INCallRecordTypeOptionsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallRecordTypeOptionsResolutionResult)
@interface INCallRecordTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCallRecordTypeResolutionResult)
@interface INCancelRideIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCancelRideIntent)
@interface INCancelRideIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCancelRideIntentResponse)
@interface INCancelWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCancelWorkoutIntent)
@interface INCancelWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCancelWorkoutIntentResponse)
@interface INCar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCar)
@interface INCarAirCirculationModeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarAirCirculationModeResolutionResult)
@interface INCarAudioSourceResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarAudioSourceResolutionResult)
@interface INCarChargingConnectorPower : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarChargingConnectorPower)
@interface INCarDefrosterResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarDefrosterResolutionResult)
@interface INCarHeadUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarHeadUnit)
@interface INCarSeatResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarSeatResolutionResult)
@interface INCarSignalOptionsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCarSignalOptionsResolutionResult)
@interface INChangeAlarmStatusAlarmResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INChangeAlarmStatusAlarmResolutionResult)
@interface INChangeAlarmStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INChangeAlarmStatusIntent)
@interface INChangeAlarmStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INChangeAlarmStatusIntentResponse)
@interface INChangeAlarmStatusOperationResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INChangeAlarmStatusOperationResolutionResult)
@interface INCodable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodable)
@interface INCodableAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableAttribute)
@interface INCodableAttributeDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableAttributeDialog)
@interface INCodableAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableAttributeMetadata)
@interface INCodableAttributePromptDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableAttributePromptDialog)
@interface INCodableAttributeRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableAttributeRelationship)
@interface INCodableAttributeUnsupportedReason : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableAttributeUnsupportedReason)
@interface INCodableBooleanAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableBooleanAttributeMetadata)
@interface INCodableCurrencyAmountAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableCurrencyAmountAttributeMetadata)
@interface INCodableCustomObjectAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableCustomObjectAttribute)
@interface INCodableDateComponentsAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableDateComponentsAttributeMetadata)
@interface INCodableDecimalAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableDecimalAttributeMetadata)
@interface INCodableDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableDescription)
@interface INCodableEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableEnum)
@interface INCodableEnumAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableEnumAttribute)
@interface INCodableEnumAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableEnumAttributeMetadata)
@interface INCodableEnumValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableEnumValue)
@interface INCodableEnumValueSynonym : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableEnumValueSynonym)
@interface INCodableFileAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableFileAttributeMetadata)
@interface INCodableIntegerAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableIntegerAttributeMetadata)
@interface INCodableLocalizationTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableLocalizationTable)
@interface INCodableMeasurementAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableMeasurementAttributeMetadata)
@interface INCodableNumberAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableNumberAttributeMetadata)
@interface INCodableObjectAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableObjectAttribute)
@interface INCodablePersonAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodablePersonAttributeMetadata)
@interface INCodablePlacemarkAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodablePlacemarkAttributeMetadata)
@interface INCodableScalarAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableScalarAttribute)
@interface INCodableStringAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableStringAttributeMetadata)
@interface INCodableTimeIntervalAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableTimeIntervalAttributeMetadata)
@interface INCodableURLAttributeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCodableURLAttributeMetadata)
@interface INCompressFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCompressFileIntent)
@interface INCompressFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCompressFileIntentResponse)
@interface INConfigurableDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INConfigurableDescriptor)
@interface INConfigureHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INConfigureHomeIntent)
@interface INConfigureHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INConfigureHomeIntentResponse)
@interface INConfirmIntentForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INConfirmIntentForwardingAction)
@interface INConfirmIntentForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INConfirmIntentForwardingActionResponse)
@interface INConnectedCall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INConnectedCall)
@interface INContactCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INContactCard)
@interface INContactEventTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INContactEventTrigger)
@interface INContactEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INContactEventTriggerResolutionResult)
@interface INContactRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INContactRelationship)
@interface INControlDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INControlDescriptor)
@interface INControlHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INControlHomeIntent)
@interface INControlHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INControlHomeIntentResponse)
@interface INCopyFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCopyFileIntent)
@interface INCopyFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCopyFileIntentResponse)
@interface INCreateAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateAlarmIntent)
@interface INCreateAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateAlarmIntentResponse)
@interface INCreateEventIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateEventIntent)
@interface INCreateEventIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateEventIntentResponse)
@interface INCreateFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateFileIntent)
@interface INCreateFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateFileIntentResponse)
@interface INCreateNoteIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateNoteIntent)
@interface INCreateNoteIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateNoteIntentResponse)
@interface INCreateTaskListIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateTaskListIntent)
@interface INCreateTaskListIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateTaskListIntentResponse)
@interface INCreateTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateTimerIntent)
@interface INCreateTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateTimerIntentResponse)
@interface INCreateTimerLabelResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCreateTimerLabelResolutionResult)
@interface INCurrencyAmount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCurrencyAmount)
@interface INCurrencyAmountResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCurrencyAmountResolutionResult)
@interface INCustomObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INCustomObject)
@interface INDailyRoutineRelevanceProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDailyRoutineRelevanceProvider)
@interface INDateComponentsRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDateComponentsRange)
@interface INDateComponentsRangeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDateComponentsRangeResolutionResult)
@interface INDateComponentsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDateComponentsResolutionResult)
@interface INDateRelevanceProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDateRelevanceProvider)
@interface INDateSearchTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDateSearchTypeResolutionResult)
@interface INDefaultCardTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDefaultCardTemplate)
@interface INDeferredLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeferredLocalizedString)
@interface INDeleteAlarmAlarmResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteAlarmAlarmResolutionResult)
@interface INDeleteAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteAlarmIntent)
@interface INDeleteAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteAlarmIntentResponse)
@interface INDeleteEventIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteEventIntent)
@interface INDeleteEventIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteEventIntentResponse)
@interface INDeleteFilePermanentlyIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteFilePermanentlyIntent)
@interface INDeleteFilePermanentlyIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteFilePermanentlyIntentResponse)
@interface INDeleteHealthSampleIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteHealthSampleIntent)
@interface INDeleteHealthSampleIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteHealthSampleIntentResponse)
@interface INDeleteParkingLocationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteParkingLocationIntent)
@interface INDeleteParkingLocationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteParkingLocationIntentResponse)
@interface INDeleteTasksIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteTasksIntent)
@interface INDeleteTasksIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteTasksIntentResponse)
@interface INDeleteTasksTaskListResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteTasksTaskListResolutionResult)
@interface INDeleteTasksTaskResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteTasksTaskResolutionResult)
@interface INDeleteTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteTimerIntent)
@interface INDeleteTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeleteTimerIntentResponse)
@interface INDeviceDetail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeviceDetail)
@interface INDeviceDetailResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDeviceDetailResolutionResult)
@interface INDoubleResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INDoubleResolutionResult)
@interface INEditMessageIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEditMessageIntent)
@interface INEditMessageIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEditMessageIntentResponse)
@interface INEndWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEndWorkoutIntent)
@interface INEndWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEndWorkoutIntentResponse)
@interface INEnergyResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEnergyResolutionResult)
@interface INEnumResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEnumResolutionResult)
@interface INEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEvent)
@interface INEventAttributeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEventAttributeResolutionResult)
@interface INEventParticipant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEventParticipant)
@interface INEventParticipantResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INEventParticipantResolutionResult)
@interface INExecutionFrameworkMapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExecutionFrameworkMapper)
@interface INExecutionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExecutionInfo)
@interface INExecutionInfoResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExecutionInfoResolver)
@interface INExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExtension)
@interface INExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExtensionContext)
@interface INExtensionContextHost : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExtensionContextHost)
@interface INExtensionContextSlotResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INExtensionContextSlotResolutionResult)
@interface INFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFile)
@interface INFileEntityTypeOptionsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFileEntityTypeOptionsResolutionResult)
@interface INFileProperty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFileProperty)
@interface INFileResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFileResolutionResult)
@interface INFindDeviceAndPlaySoundDeviceResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFindDeviceAndPlaySoundDeviceResolutionResult)
@interface INFindDeviceAndPlaySoundIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFindDeviceAndPlaySoundIntent)
@interface INFindDeviceAndPlaySoundIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFindDeviceAndPlaySoundIntentResponse)
@interface INFindEventsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFindEventsIntent)
@interface INFindEventsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFindEventsIntentResponse)
@interface INFlight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFlight)
@interface INFlightReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFlightReservation)
@interface INFocusStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFocusStatus)
@interface INFocusStatusCenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INFocusStatusCenter)
@interface INGeographicalFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGeographicalFeature)
@interface INGetAvailableRestaurantReservationBookingDefaultsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetAvailableRestaurantReservationBookingDefaultsIntent)
@interface INGetAvailableRestaurantReservationBookingDefaultsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetAvailableRestaurantReservationBookingDefaultsIntentResponse)
@interface INGetAvailableRestaurantReservationBookingsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetAvailableRestaurantReservationBookingsIntent)
@interface INGetAvailableRestaurantReservationBookingsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetAvailableRestaurantReservationBookingsIntentResponse)
@interface INGetCarLockStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetCarLockStatusIntent)
@interface INGetCarLockStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetCarLockStatusIntentResponse)
@interface INGetCarPowerLevelStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetCarPowerLevelStatusIntent)
@interface INGetCarPowerLevelStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetCarPowerLevelStatusIntentResponse)
@interface INGetFileInformationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetFileInformationIntent)
@interface INGetFileInformationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetFileInformationIntentResponse)
@interface INGetIntentParameterDefaultValueForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetIntentParameterDefaultValueForwardingAction)
@interface INGetIntentParameterDefaultValueForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetIntentParameterDefaultValueForwardingActionResponse)
@interface INGetIntentParameterOptionsForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetIntentParameterOptionsForwardingAction)
@interface INGetIntentParameterOptionsForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetIntentParameterOptionsForwardingActionResponse)
@interface INGetOnScreenContentForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetOnScreenContentForwardingAction)
@interface INGetOnScreenContentForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetOnScreenContentForwardingActionResponse)
@interface INGetReservationDetailsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetReservationDetailsIntent)
@interface INGetReservationDetailsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetReservationDetailsIntentResponse)
@interface INGetRestaurantGuestIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetRestaurantGuestIntent)
@interface INGetRestaurantGuestIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetRestaurantGuestIntentResponse)
@interface INGetRideStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetRideStatusIntent)
@interface INGetRideStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetRideStatusIntentResponse)
@interface INGetSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetSettingIntent)
@interface INGetSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetSettingIntentResponse)
@interface INGetSettingResponseData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetSettingResponseData)
@interface INGetUserCurrentRestaurantReservationBookingsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetUserCurrentRestaurantReservationBookingsIntent)
@interface INGetUserCurrentRestaurantReservationBookingsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetUserCurrentRestaurantReservationBookingsIntentResponse)
@interface INGetVisualCodeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetVisualCodeIntent)
@interface INGetVisualCodeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INGetVisualCodeIntentResponse)
@interface INHandleIntentForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHandleIntentForwardingAction)
@interface INHandleIntentForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHandleIntentForwardingActionResponse)
@interface INHangUpCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHangUpCallIntent)
@interface INHangUpCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHangUpCallIntentResponse)
@interface INHealthUnitResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHealthUnitResolutionResult)
@interface INHelperServiceAccessSpecifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHelperServiceAccessSpecifier)
@interface INHomeAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeAction)
@interface INHomeAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeAttribute)
@interface INHomeAttributeRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeAttributeRange)
@interface INHomeAttributeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeAttributeValue)
@interface INHomeAutomationEntityProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeAutomationEntityProvider)
@interface INHomeAutomationFromEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeAutomationFromEntity)
@interface INHomeContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeContent)
@interface INHomeEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeEntity)
@interface INHomeEntityResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeEntityResponse)
@interface INHomeFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeFilter)
@interface INHomeFilterResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeFilterResolutionResult)
@interface INHomeUserTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeUserTask)
@interface INHomeUserTaskResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeUserTaskResolutionResult)
@interface INHomeUserTaskResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INHomeUserTaskResponse)
@interface INIdentifyIncomingCallerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIdentifyIncomingCallerIntent)
@interface INIdentifyIncomingCallerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIdentifyIncomingCallerIntentResponse)
@interface INImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImage)
@interface INImageBundle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImageBundle)
@interface INImageFilePersistence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImageFilePersistence)
@interface INImageNoteContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImageNoteContent)
@interface INImageProxyInjectionOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImageProxyInjectionOperation)
@interface INImageServiceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImageServiceConnection)
@interface INImageServiceRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INImageServiceRegistry)
@interface INIntegerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntegerResolutionResult)
@interface INIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntent)
@interface INIntentActivitySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentActivitySlotValueTransformer)
@interface INIntentAirlineSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAirlineSlotValueTransformer)
@interface INIntentAirportGateSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAirportGateSlotValueTransformer)
@interface INIntentAirportSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAirportSlotValueTransformer)
@interface INIntentAlarmSearchSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAlarmSearchSlotValueTransformer)
@interface INIntentAlarmSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAlarmSlotValueTransformer)
@interface INIntentAnnouncementRecordSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAnnouncementRecordSlotValueTransformer)
@interface INIntentAnnouncementSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAnnouncementSlotValueTransformer)
@interface INIntentAppIdentifierSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentAppIdentifierSlotValueTransformer)
@interface INIntentArchivedObjectSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentArchivedObjectSlotValueTransformer)
@interface INIntentBalanceAmountSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBalanceAmountSlotValueTransformer)
@interface INIntentBillDetailsSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBillDetailsSlotValueTransformer)
@interface INIntentBillPayeeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBillPayeeSlotValueTransformer)
@interface INIntentBoatReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBoatReservationSlotValueTransformer)
@interface INIntentBoatTripSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBoatTripSlotValueTransformer)
@interface INIntentBooleanSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBooleanSlotValueTransformer)
@interface INIntentBusReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBusReservationSlotValueTransformer)
@interface INIntentBusTripSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentBusTripSlotValueTransformer)
@interface INIntentCalendarEventSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCalendarEventSlotValueTransformer)
@interface INIntentCallGroupConversationFilterSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCallGroupConversationFilterSlotValueTransformer)
@interface INIntentCallGroupConversationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCallGroupConversationSlotValueTransformer)
@interface INIntentCallGroupSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCallGroupSlotValueTransformer)
@interface INIntentCallInviteSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCallInviteSlotValueTransformer)
@interface INIntentCallRecordFilterSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCallRecordFilterSlotValueTransformer)
@interface INIntentCallRecordSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCallRecordSlotValueTransformer)
@interface INIntentCarChargingConnectorPowerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCarChargingConnectorPowerSlotValueTransformer)
@interface INIntentCarHeadUnitSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCarHeadUnitSlotValueTransformer)
@interface INIntentCarSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCarSlotValueTransformer)
@interface INIntentCodableDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCodableDescription)
@interface INIntentCodablePhrase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCodablePhrase)
@interface INIntentConnectedCallSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentConnectedCallSlotValueTransformer)
@interface INIntentContactCardSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentContactCardSlotValueTransformer)
@interface INIntentContactEventTriggerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentContactEventTriggerSlotValueTransformer)
@interface INIntentContactRelationshipSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentContactRelationshipSlotValueTransformer)
@interface INIntentCurrencyAmountSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentCurrencyAmountSlotValueTransformer)
@interface INIntentDateComponentsRangeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDateComponentsRangeSlotValueTransformer)
@interface INIntentDateComponentsSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDateComponentsSlotValueTransformer)
@interface INIntentDateSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDateSlotValueTransformer)
@interface INIntentDecimalNumberSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDecimalNumberSlotValueTransformer)
@interface INIntentDeliverer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDeliverer)
@interface INIntentDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDescription)
@interface INIntentDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDescriptor)
@interface INIntentDeviceDetailSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDeviceDetailSlotValueTransformer)
@interface INIntentDialingContactSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDialingContactSlotValueTransformer)
@interface INIntentDictionarySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDictionarySlotValueTransformer)
@interface INIntentDistanceSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDistanceSlotValueTransformer)
@interface INIntentDonationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDonationMetadata)
@interface INIntentDoubleSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentDoubleSlotValueTransformer)
@interface INIntentEnergySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentEnergySlotValueTransformer)
@interface INIntentEventParticipantSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentEventParticipantSlotValueTransformer)
@interface INIntentEventSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentEventSlotValueTransformer)
@interface INIntentExecutionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentExecutionInfo)
@interface INIntentExecutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentExecutionResult)
@interface INIntentExecutionResultResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentExecutionResultResolutionResult)
@interface INIntentFilePropertySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentFilePropertySlotValueTransformer)
@interface INIntentFileSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentFileSlotValueTransformer)
@interface INIntentFlightReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentFlightReservationSlotValueTransformer)
@interface INIntentFlightSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentFlightSlotValueTransformer)
@interface INIntentFocusStatusSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentFocusStatusSlotValueTransformer)
@interface INIntentForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentForwardingAction)
@interface INIntentForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentForwardingActionResponse)
@interface INIntentGEOLatLngSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentGEOLatLngSlotValueTransformer)
@interface INIntentGeographicalFeatureSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentGeographicalFeatureSlotValueTransformer)
@interface INIntentGetSettingResponseDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentGetSettingResponseDataSlotValueTransformer)
@interface INIntentHomeActionSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeActionSlotValueTransformer)
@interface INIntentHomeAttributeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeAttributeSlotValueTransformer)
@interface INIntentHomeAttributeValueSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeAttributeValueSlotValueTransformer)
@interface INIntentHomeAutomationEntityProviderSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeAutomationEntityProviderSlotValueTransformer)
@interface INIntentHomeAutomationFromEntitySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeAutomationFromEntitySlotValueTransformer)
@interface INIntentHomeContentSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeContentSlotValueTransformer)
@interface INIntentHomeEntityResponseSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeEntityResponseSlotValueTransformer)
@interface INIntentHomeEntitySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeEntitySlotValueTransformer)
@interface INIntentHomeFilterSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeFilterSlotValueTransformer)
@interface INIntentHomeUserTaskResponseSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeUserTaskResponseSlotValueTransformer)
@interface INIntentHomeUserTaskSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentHomeUserTaskSlotValueTransformer)
@interface INIntentImageSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentImageSlotValueTransformer)
@interface INIntentIntegerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentIntegerSlotValueTransformer)
@interface INIntentIntentExecutionResultSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentIntentExecutionResultSlotValueTransformer)
@interface INIntentIntentSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentIntentSlotValueTransformer)
@interface INIntentJSONDictionarySlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentJSONDictionarySlotValueTransformer)
@interface INIntentKeyParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentKeyParameter)
@interface INIntentLocationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentLocationSlotValueTransformer)
@interface INIntentLodgingReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentLodgingReservationSlotValueTransformer)
@interface INIntentLongSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentLongSlotValueTransformer)
@interface INIntentMassSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMassSlotValueTransformer)
@interface INIntentMediaDestinationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMediaDestinationSlotValueTransformer)
@interface INIntentMediaItemGroupSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMediaItemGroupSlotValueTransformer)
@interface INIntentMediaItemSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMediaItemSlotValueTransformer)
@interface INIntentMediaSearchSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMediaSearchSlotValueTransformer)
@interface INIntentMediaSubItemSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMediaSubItemSlotValueTransformer)
@interface INIntentMessageAttachmentSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMessageAttachmentSlotValueTransformer)
@interface INIntentMessageLinkMetadataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMessageLinkMetadataSlotValueTransformer)
@interface INIntentMessageReactionSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMessageReactionSlotValueTransformer)
@interface INIntentMessageSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentMessageSlotValueTransformer)
@interface INIntentModifyNicknameSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentModifyNicknameSlotValueTransformer)
@interface INIntentModifyRelationshipSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentModifyRelationshipSlotValueTransformer)
@interface INIntentNoteContentSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentNoteContentSlotValueTransformer)
@interface INIntentNoteSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentNoteSlotValueTransformer)
@interface INIntentNullSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentNullSlotValueTransformer)
@interface INIntentNumericSettingValueSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentNumericSettingValueSlotValueTransformer)
@interface INIntentObjectSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentObjectSlotValueTransformer)
@interface INIntentPaymentAccountSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPaymentAccountSlotValueTransformer)
@interface INIntentPaymentAmountSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPaymentAmountSlotValueTransformer)
@interface INIntentPaymentMethodSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPaymentMethodSlotValueTransformer)
@interface INIntentPaymentRecordSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPaymentRecordSlotValueTransformer)
@interface INIntentPersonSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPersonSlotValueTransformer)
@interface INIntentPlaceSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPlaceSlotValueTransformer)
@interface INIntentPlacemarkSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPlacemarkSlotValueTransformer)
@interface INIntentPowerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPowerSlotValueTransformer)
@interface INIntentPrivateAddMediaIntentDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPrivateAddMediaIntentDataSlotValueTransformer)
@interface INIntentPrivateMediaIntentDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPrivateMediaIntentDataSlotValueTransformer)
@interface INIntentPrivateMediaItemValueDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPrivateMediaItemValueDataSlotValueTransformer)
@interface INIntentPrivatePlayMediaIntentDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPrivatePlayMediaIntentDataSlotValueTransformer)
@interface INIntentPrivateSearchForMediaIntentDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPrivateSearchForMediaIntentDataSlotValueTransformer)
@interface INIntentPrivateUpdateMediaAffinityIntentDataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentPrivateUpdateMediaAffinityIntentDataSlotValueTransformer)
@interface INIntentRentalCarReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentRentalCarReservationSlotValueTransformer)
@interface INIntentRentalCarSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentRentalCarSlotValueTransformer)
@interface INIntentReservationActionSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentReservationActionSlotValueTransformer)
@interface INIntentReservationWrapperSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentReservationWrapperSlotValueTransformer)
@interface INIntentResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentResolutionResult)
@interface INIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentResponse)
@interface INIntentResponseCodableCode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentResponseCodableCode)
@interface INIntentResponseCodableDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentResponseCodableDescription)
@interface INIntentResponseDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentResponseDescription)
@interface INIntentRestaurantReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentRestaurantReservationSlotValueTransformer)
@interface INIntentRideOptionSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentRideOptionSlotValueTransformer)
@interface INIntentRideStatusSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentRideStatusSlotValueTransformer)
@interface INIntentSeatSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSeatSlotValueTransformer)
@interface INIntentSettingDeviceSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSettingDeviceSlotValueTransformer)
@interface INIntentSettingMetadataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSettingMetadataSlotValueTransformer)
@interface INIntentShareDestinationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentShareDestinationSlotValueTransformer)
@interface INIntentShortcutOverviewSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentShortcutOverviewSlotValueTransformer)
@interface INIntentSleepAlarmAttributeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSleepAlarmAttributeSlotValueTransformer)
@interface INIntentSlotDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSlotDescription)
@interface INIntentSpatialEventTriggerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSpatialEventTriggerSlotValueTransformer)
@interface INIntentSpeakableStringSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSpeakableStringSlotValueTransformer)
@interface INIntentSpeakerIDInfoSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSpeakerIDInfoSlotValueTransformer)
@interface INIntentSpeedSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSpeedSlotValueTransformer)
@interface INIntentStartCallRequestMetadataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentStartCallRequestMetadataSlotValueTransformer)
@interface INIntentStickerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentStickerSlotValueTransformer)
@interface INIntentStringSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentStringSlotValueTransformer)
@interface INIntentSupportedTrafficIncidentTypeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentSupportedTrafficIncidentTypeSlotValueTransformer)
@interface INIntentTaskListSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTaskListSlotValueTransformer)
@interface INIntentTaskSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTaskSlotValueTransformer)
@interface INIntentTemperatureSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTemperatureSlotValueTransformer)
@interface INIntentTemporalEventTriggerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTemporalEventTriggerSlotValueTransformer)
@interface INIntentTest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTest)
@interface INIntentTestResolvedParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTestResolvedParameter)
@interface INIntentTestResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTestResult)
@interface INIntentTicketedEventReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTicketedEventReservationSlotValueTransformer)
@interface INIntentTicketedEventSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTicketedEventSlotValueTransformer)
@interface INIntentTimerSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTimerSlotValueTransformer)
@interface INIntentTrainReservationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTrainReservationSlotValueTransformer)
@interface INIntentTrainTripSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentTrainTripSlotValueTransformer)
@interface INIntentURLSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentURLSlotValueTransformer)
@interface INIntentUUIDSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentUUIDSlotValueTransformer)
@interface INIntentUtilsExportHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentUtilsExportHelper)
@interface INIntentVocabularyKnowledge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentVocabularyKnowledge)
@interface INIntentVoiceCommandDeviceInformationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentVoiceCommandDeviceInformationSlotValueTransformer)
@interface INIntentVoiceCommandStepInfoSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentVoiceCommandStepInfoSlotValueTransformer)
@interface INIntentVolumeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentVolumeSlotValueTransformer)
@interface INIntentWellnessMetadataPairSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWellnessMetadataPairSlotValueTransformer)
@interface INIntentWellnessObjectResultValueSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWellnessObjectResultValueSlotValueTransformer)
@interface INIntentWellnessUnitTypeSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWellnessUnitTypeSlotValueTransformer)
@interface INIntentWellnessValueSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWellnessValueSlotValueTransformer)
@interface INIntentWholeHouseAudioMetadataSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWholeHouseAudioMetadataSlotValueTransformer)
@interface INIntentWorkoutAssociatedItemSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWorkoutAssociatedItemSlotValueTransformer)
@interface INIntentWorkoutCustomizationSlotValueTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INIntentWorkoutCustomizationSlotValueTransformer)
@interface INInteraction : NSObject {
	id _intent;
	id _intentResponse;
}
@end
STUBGEN_CLASS_IMPL(INInteraction)
@interface INItemProviderRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INItemProviderRequestMetadata)
@interface INJSONDecoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INJSONDecoder)
@interface INJSONEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INJSONEncoder)
@interface INJSONEncoderConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INJSONEncoderConfiguration)
@interface INJoinCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INJoinCallIntent)
@interface INJoinCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INJoinCallIntentResponse)
@interface INKeyImageExtraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INKeyImageExtraction)
@interface INLengthResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INLengthResolutionResult)
@interface INListCarsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INListCarsIntent)
@interface INListCarsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INListCarsIntentResponse)
@interface INListRideOptionsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INListRideOptionsIntent)
@interface INListRideOptionsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INListRideOptionsIntentResponse)
@interface INListShortcutsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INListShortcutsIntent)
@interface INListShortcutsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INListShortcutsIntentResponse)
@interface INLocationRelevanceProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INLocationRelevanceProvider)
@interface INLocationSearchTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INLocationSearchTypeResolutionResult)
@interface INLodgingReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INLodgingReservation)
@interface INMassResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMassResolutionResult)
@interface INMediaAffinityTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaAffinityTypeResolutionResult)
@interface INMediaDestination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaDestination)
@interface INMediaDestinationResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaDestinationResolutionResult)
@interface INMediaItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaItem)
@interface INMediaItemResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaItemResolutionResult)
@interface INMediaSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaSearch)
@interface INMediaSubItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaSubItem)
@interface INMediaUserContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMediaUserContext)
@interface INMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMessage)
@interface INMessageAttributeOptionsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMessageAttributeOptionsResolutionResult)
@interface INMessageAttributeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMessageAttributeResolutionResult)
@interface INMessageEffectTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMessageEffectTypeResolutionResult)
@interface INMessageLinkMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMessageLinkMetadata)
@interface INMessageReaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMessageReaction)
@interface INModifyNickname : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INModifyNickname)
@interface INModifyNicknameResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INModifyNicknameResolutionResult)
@interface INModifyRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INModifyRelationship)
@interface INModifyRelationshipResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INModifyRelationshipResolutionResult)
@interface INMoveFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMoveFileIntent)
@interface INMoveFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INMoveFileIntentResponse)
@interface INNote : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNote)
@interface INNoteContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNoteContent)
@interface INNoteContentResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNoteContentResolutionResult)
@interface INNoteContentTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNoteContentTypeResolutionResult)
@interface INNoteResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNoteResolutionResult)
@interface INNotebookItemTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNotebookItemTypeResolutionResult)
@interface INNumberResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNumberResolutionResult)
@interface INNumericSettingValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNumericSettingValue)
@interface INNumericSettingValueResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INNumericSettingValueResolutionResult)
@interface INObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INObject)
@interface INObjectCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INObjectCollection)
@interface INObjectResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INObjectResolutionResult)
@interface INObjectSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INObjectSection)
@interface INOpenFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INOpenFileIntent)
@interface INOpenFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INOpenFileIntentResponse)
@interface INOpenSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INOpenSettingIntent)
@interface INOpenSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INOpenSettingIntentResponse)
@interface INOutgoingMessageTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INOutgoingMessageTypeResolutionResult)
@interface INParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INParameter)
@interface INParameterCombination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INParameterCombination)
@interface INParameterContexts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INParameterContexts)
@interface INParameterImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INParameterImage)
@interface INPauseTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPauseTimerIntent)
@interface INPauseTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPauseTimerIntentResponse)
@interface INPauseWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPauseWorkoutIntent)
@interface INPauseWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPauseWorkoutIntentResponse)
@interface INPayBillIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPayBillIntent)
@interface INPayBillIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPayBillIntentResponse)
@interface INPaymentAccount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentAccount)
@interface INPaymentAccountResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentAccountResolutionResult)
@interface INPaymentAmount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentAmount)
@interface INPaymentAmountResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentAmountResolutionResult)
@interface INPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentMethod)
@interface INPaymentMethodResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentMethodResolutionResult)
@interface INPaymentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentRecord)
@interface INPaymentStatusResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPaymentStatusResolutionResult)
@interface INPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPerson)
@interface INPersonHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPersonHandle)
@interface INPersonResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPersonResolutionResult)
@interface INPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlace)
@interface INPlacemarkResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlacemarkResolutionResult)
@interface INPlayAnnouncementSoundIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayAnnouncementSoundIntent)
@interface INPlayAnnouncementSoundIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayAnnouncementSoundIntentResponse)
@interface INPlayAudioMessageIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayAudioMessageIntent)
@interface INPlayAudioMessageIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayAudioMessageIntentResponse)
@interface INPlayMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayMediaIntent)
@interface INPlayMediaIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayMediaIntentResponse)
@interface INPlayMediaMediaItemResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayMediaMediaItemResolutionResult)
@interface INPlayMediaPlaybackSpeedResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayMediaPlaybackSpeedResolutionResult)
@interface INPlayMessageSoundIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayMessageSoundIntent)
@interface INPlayMessageSoundIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayMessageSoundIntentResponse)
@interface INPlayVoicemailIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayVoicemailIntent)
@interface INPlayVoicemailIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlayVoicemailIntentResponse)
@interface INPlaybackQueueLocationResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlaybackQueueLocationResolutionResult)
@interface INPlaybackRepeatModeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPlaybackRepeatModeResolutionResult)
@interface INPortableImageLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPortableImageLoader)
@interface INPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPreferences)
@interface INPreferredCallProviderResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPreferredCallProviderResolutionResult)
@interface INPriceRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPriceRange)
@interface INPrivateAddMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPrivateAddMediaIntentData)
@interface INPrivateMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPrivateMediaIntentData)
@interface INPrivateMediaItemValueData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPrivateMediaItemValueData)
@interface INPrivatePlayMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPrivatePlayMediaIntentData)
@interface INPrivateSearchForMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPrivateSearchForMediaIntentData)
@interface INPrivateUpdateMediaAffinityIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INPrivateUpdateMediaAffinityIntentData)
@interface INQueryHealthSampleIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INQueryHealthSampleIntent)
@interface INQueryHealthSampleIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INQueryHealthSampleIntentResponse)
@interface INQueryHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INQueryHomeIntent)
@interface INQueryHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INQueryHomeIntentResponse)
@interface INRadioTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRadioTypeResolutionResult)
@interface INReadAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReadAnnouncementIntent)
@interface INReadAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReadAnnouncementIntentResponse)
@interface INRecurrenceRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRecurrenceRule)
@interface INRelativeReferenceResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRelativeReferenceResolutionResult)
@interface INRelativeSettingResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRelativeSettingResolutionResult)
@interface INRelevanceProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRelevanceProvider)
@interface INRelevantShortcut : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRelevantShortcut)
@interface INRelevantShortcutStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRelevantShortcutStore)
@interface INRemoteImageProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRemoteImageProxy)
@interface INRentalCar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRentalCar)
@interface INRentalCarReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRentalCarReservation)
@interface INReportIncidentIncidentTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReportIncidentIncidentTypeResolutionResult)
@interface INReportIncidentIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReportIncidentIntent)
@interface INReportIncidentIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReportIncidentIntentResponse)
@interface INRequestPaymentCurrencyAmountResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRequestPaymentCurrencyAmountResolutionResult)
@interface INRequestPaymentIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRequestPaymentIntent)
@interface INRequestPaymentIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRequestPaymentIntentResponse)
@interface INRequestPaymentPayerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRequestPaymentPayerResolutionResult)
@interface INRequestRideIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRequestRideIntent)
@interface INRequestRideIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRequestRideIntentResponse)
@interface INReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReservation)
@interface INReservationAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INReservationAction)
@interface INResetTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResetTimerIntent)
@interface INResetTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResetTimerIntentResponse)
@interface INResolveIntentParametersForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResolveIntentParametersForwardingAction)
@interface INResolveIntentParametersForwardingActionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResolveIntentParametersForwardingActionResponse)
@interface INResolveObjectReferenceIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResolveObjectReferenceIntent)
@interface INResolveObjectReferenceIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResolveObjectReferenceIntentResponse)
@interface INRestaurant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurant)
@interface INRestaurantGuest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantGuest)
@interface INRestaurantGuestDisplayPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantGuestDisplayPreferences)
@interface INRestaurantGuestResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantGuestResolutionResult)
@interface INRestaurantOffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantOffer)
@interface INRestaurantReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantReservation)
@interface INRestaurantReservationBooking : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantReservationBooking)
@interface INRestaurantReservationUserBooking : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantReservationUserBooking)
@interface INRestaurantResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRestaurantResolutionResult)
@interface INResumeTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResumeTimerIntent)
@interface INResumeTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResumeTimerIntentResponse)
@interface INResumeWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResumeWorkoutIntent)
@interface INResumeWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INResumeWorkoutIntentResponse)
@interface INRetrieveParkingLocationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRetrieveParkingLocationIntent)
@interface INRetrieveParkingLocationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRetrieveParkingLocationIntentResponse)
@interface INRideCompletionStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRideCompletionStatus)
@interface INRideDriver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRideDriver)
@interface INRideFareLineItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRideFareLineItem)
@interface INRideOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRideOption)
@interface INRidePartySizeOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRidePartySizeOption)
@interface INRideStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRideStatus)
@interface INRideVehicle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRideVehicle)
@interface INRootCodableDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRootCodableDescription)
@interface INRunVoiceCommandIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRunVoiceCommandIntent)
@interface INRunVoiceCommandIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRunVoiceCommandIntentResponse)
@interface INRunWorkflowIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRunWorkflowIntent)
@interface INRunWorkflowIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRunWorkflowIntentResponse)
@interface INRunWorkflowWorkflowResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INRunWorkflowWorkflowResolutionResult)
@interface INSaveHealthSampleIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveHealthSampleIntent)
@interface INSaveHealthSampleIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveHealthSampleIntentResponse)
@interface INSaveHealthSampleRecordDateResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveHealthSampleRecordDateResolutionResult)
@interface INSaveParkingLocationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveParkingLocationIntent)
@interface INSaveParkingLocationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveParkingLocationIntentResponse)
@interface INSaveProfileInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveProfileInCarIntent)
@interface INSaveProfileInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSaveProfileInCarIntentResponse)
@interface INScanVisualCodeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INScanVisualCodeIntent)
@interface INScanVisualCodeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INScanVisualCodeIntentResponse)
@interface INSchema : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSchema)
@interface INScoredPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INScoredPerson)
@interface INSearchAlarmAlarmResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchAlarmAlarmResolutionResult)
@interface INSearchAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchAlarmIntent)
@interface INSearchAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchAlarmIntentResponse)
@interface INSearchCallHistoryIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchCallHistoryIntent)
@interface INSearchCallHistoryIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchCallHistoryIntentResponse)
@interface INSearchForAccountsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForAccountsIntent)
@interface INSearchForAccountsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForAccountsIntentResponse)
@interface INSearchForBillsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForBillsIntent)
@interface INSearchForBillsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForBillsIntentResponse)
@interface INSearchForContactIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForContactIntent)
@interface INSearchForContactIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForContactIntentResponse)
@interface INSearchForFilesIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForFilesIntent)
@interface INSearchForFilesIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForFilesIntentResponse)
@interface INSearchForMeCardIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMeCardIntent)
@interface INSearchForMeCardIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMeCardIntentResponse)
@interface INSearchForMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMediaIntent)
@interface INSearchForMediaIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMediaIntentResponse)
@interface INSearchForMediaMediaItemResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMediaMediaItemResolutionResult)
@interface INSearchForMessagesIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMessagesIntent)
@interface INSearchForMessagesIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForMessagesIntentResponse)
@interface INSearchForNotebookItemsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForNotebookItemsIntent)
@interface INSearchForNotebookItemsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForNotebookItemsIntentResponse)
@interface INSearchForPhotosIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForPhotosIntent)
@interface INSearchForPhotosIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForPhotosIntentResponse)
@interface INSearchForTimersIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForTimersIntent)
@interface INSearchForTimersIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSearchForTimersIntentResponse)
@interface INSeat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSeat)
@interface INSendAnnouncementAnnouncementResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendAnnouncementAnnouncementResolutionResult)
@interface INSendAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendAnnouncementIntent)
@interface INSendAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendAnnouncementIntentResponse)
@interface INSendAnnouncementRecipientResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendAnnouncementRecipientResolutionResult)
@interface INSendMessageAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendMessageAttachment)
@interface INSendMessageIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendMessageIntent)
@interface INSendMessageIntentDonationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendMessageIntentDonationMetadata)
@interface INSendMessageIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendMessageIntentResponse)
@interface INSendMessageRecipientResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendMessageRecipientResolutionResult)
@interface INSendPaymentCurrencyAmountResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendPaymentCurrencyAmountResolutionResult)
@interface INSendPaymentIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendPaymentIntent)
@interface INSendPaymentIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendPaymentIntentResponse)
@interface INSendPaymentPayeeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendPaymentPayeeResolutionResult)
@interface INSendRideFeedbackIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendRideFeedbackIntent)
@interface INSendRideFeedbackIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSendRideFeedbackIntentResponse)
@interface INSerializedCacheItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSerializedCacheItem)
@interface INService_Subsystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INService_Subsystem)
@interface INSetAudioSourceInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetAudioSourceInCarIntent)
@interface INSetAudioSourceInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetAudioSourceInCarIntentResponse)
@interface INSetBinarySettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetBinarySettingIntent)
@interface INSetBinarySettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetBinarySettingIntentResponse)
@interface INSetCarLockStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetCarLockStatusIntent)
@interface INSetCarLockStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetCarLockStatusIntentResponse)
@interface INSetClimateSettingsInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetClimateSettingsInCarIntent)
@interface INSetClimateSettingsInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetClimateSettingsInCarIntentResponse)
@interface INSetDefrosterSettingsInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetDefrosterSettingsInCarIntent)
@interface INSetDefrosterSettingsInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetDefrosterSettingsInCarIntentResponse)
@interface INSetLabeledSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetLabeledSettingIntent)
@interface INSetLabeledSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetLabeledSettingIntentResponse)
@interface INSetMessageAttributeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetMessageAttributeIntent)
@interface INSetMessageAttributeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetMessageAttributeIntentResponse)
@interface INSetNicknameIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetNicknameIntent)
@interface INSetNicknameIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetNicknameIntentResponse)
@interface INSetNumericSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetNumericSettingIntent)
@interface INSetNumericSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetNumericSettingIntentResponse)
@interface INSetProfileInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetProfileInCarIntent)
@interface INSetProfileInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetProfileInCarIntentResponse)
@interface INSetRadioStationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetRadioStationIntent)
@interface INSetRadioStationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetRadioStationIntentResponse)
@interface INSetRelationshipIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetRelationshipIntent)
@interface INSetRelationshipIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetRelationshipIntentResponse)
@interface INSetSeatSettingsInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetSeatSettingsInCarIntent)
@interface INSetSeatSettingsInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetSeatSettingsInCarIntentResponse)
@interface INSetTaskAttributeContactEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTaskAttributeContactEventTriggerResolutionResult)
@interface INSetTaskAttributeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTaskAttributeIntent)
@interface INSetTaskAttributeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTaskAttributeIntentResponse)
@interface INSetTaskAttributeTemporalEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTaskAttributeTemporalEventTriggerResolutionResult)
@interface INSetTemporalSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTemporalSettingIntent)
@interface INSetTemporalSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTemporalSettingIntentResponse)
@interface INSetTimerAttributeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTimerAttributeIntent)
@interface INSetTimerAttributeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTimerAttributeIntentResponse)
@interface INSetTimerAttributeTargetTimerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSetTimerAttributeTargetTimerResolutionResult)
@interface INSettingActionResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSettingActionResolutionResult)
@interface INSettingDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSettingDevice)
@interface INSettingMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSettingMetadata)
@interface INSettingMetadataResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSettingMetadataResolutionResult)
@interface INShareDestination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareDestination)
@interface INShareETAIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareETAIntent)
@interface INShareETAIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareETAIntentResponse)
@interface INShareETARecipientResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareETARecipientResolutionResult)
@interface INShareFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareFileIntent)
@interface INShareFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareFileIntentResponse)
@interface INShareFocusStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareFocusStatusIntent)
@interface INShareFocusStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShareFocusStatusIntentResponse)
@interface INShortcut : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShortcut)
@interface INShortcutOverview : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShortcutOverview)
@interface INShowHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShowHomeIntent)
@interface INShowHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShowHomeIntentResponse)
@interface INShowPersonInteractionsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INShowPersonInteractionsIntent)
@interface INSkipAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSkipAnnouncementIntent)
@interface INSkipAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSkipAnnouncementIntentResponse)
@interface INSleepAlarmAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSleepAlarmAttribute)
@interface INSnoozeAlarmAlarmResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSnoozeAlarmAlarmResolutionResult)
@interface INSnoozeAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSnoozeAlarmIntent)
@interface INSnoozeAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSnoozeAlarmIntentResponse)
@interface INSnoozeTasksIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSnoozeTasksIntent)
@interface INSnoozeTasksIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSnoozeTasksIntentResponse)
@interface INSnoozeTasksTaskResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSnoozeTasksTaskResolutionResult)
@interface INSpatialEventTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSpatialEventTrigger)
@interface INSpatialEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSpatialEventTriggerResolutionResult)
@interface INSpeakableString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSpeakableString)
@interface INSpeakableStringResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSpeakableStringResolutionResult)
@interface INSpeakerIDInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSpeakerIDInfo)
@interface INSpeedResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSpeedResolutionResult)
@interface INStartAudioCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartAudioCallIntent)
@interface INStartAudioCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartAudioCallIntentResponse)
@interface INStartCallCallCapabilityResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallCallCapabilityResolutionResult)
@interface INStartCallCallRecordToCallBackResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallCallRecordToCallBackResolutionResult)
@interface INStartCallContactResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallContactResolutionResult)
@interface INStartCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallIntent)
@interface INStartCallIntentDonationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallIntentDonationMetadata)
@interface INStartCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallIntentResponse)
@interface INStartCallPreferredCallProviderResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallPreferredCallProviderResolutionResult)
@interface INStartCallRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartCallRequestMetadata)
@interface INStartPhotoPlaybackIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartPhotoPlaybackIntent)
@interface INStartPhotoPlaybackIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartPhotoPlaybackIntentResponse)
@interface INStartSendingUpdatesForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartSendingUpdatesForwardingAction)
@interface INStartVideoCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartVideoCallIntent)
@interface INStartVideoCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartVideoCallIntentResponse)
@interface INStartWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartWorkoutIntent)
@interface INStartWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStartWorkoutIntentResponse)
@interface INSticker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSticker)
@interface INStopAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStopAnnouncementIntent)
@interface INStopAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStopAnnouncementIntentResponse)
@interface INStopSendingUpdatesForwardingAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStopSendingUpdatesForwardingAction)
@interface INStopShareETAIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStopShareETAIntent)
@interface INStopShareETAIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStopShareETAIntentResponse)
@interface INStopShareETARecipientResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStopShareETARecipientResolutionResult)
@interface INStringLocalizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStringLocalizer)
@interface INStringResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INStringResolutionResult)
@interface INSupportedTrafficIncidentType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSupportedTrafficIncidentType)
@interface INSupportedTrafficIncidentTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSupportedTrafficIncidentTypeResolutionResult)
@interface INSystemAppMapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSystemAppMapper)
@interface INSystemAppMatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INSystemAppMatch)
@interface INTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTask)
@interface INTaskList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTaskList)
@interface INTaskListResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTaskListResolutionResult)
@interface INTaskPriorityResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTaskPriorityResolutionResult)
@interface INTaskReferenceResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTaskReferenceResolutionResult)
@interface INTaskResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTaskResolutionResult)
@interface INTaskStatusResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTaskStatusResolutionResult)
@interface INTemperatureResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTemperatureResolutionResult)
@interface INTemporalEventTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTemporalEventTrigger)
@interface INTemporalEventTriggerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTemporalEventTriggerResolutionResult)
@interface INTemporalEventTriggerTypeOptionsResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTemporalEventTriggerTypeOptionsResolutionResult)
@interface INTermsAndConditions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTermsAndConditions)
@interface INTextNoteContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTextNoteContent)
@interface INTicketedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTicketedEvent)
@interface INTicketedEventReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTicketedEventReservation)
@interface INTimeIntervalResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTimeIntervalResolutionResult)
@interface INTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTimer)
@interface INTimerResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTimerResolutionResult)
@interface INTimerStateResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTimerStateResolutionResult)
@interface INTimerTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTimerTypeResolutionResult)
@interface INTrainReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTrainReservation)
@interface INTrainTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTrainTrip)
@interface INTransferMoneyIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTransferMoneyIntent)
@interface INTransferMoneyIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTransferMoneyIntentResponse)
@interface INTypeCodableDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INTypeCodableDescription)
@interface INURLResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INURLResolutionResult)
@interface INUncompressFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUncompressFileIntent)
@interface INUncompressFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUncompressFileIntentResponse)
@interface INUnsendMessagesIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUnsendMessagesIntent)
@interface INUnsendMessagesIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUnsendMessagesIntentResponse)
@interface INUpdateAlarmAlarmResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateAlarmAlarmResolutionResult)
@interface INUpdateAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateAlarmIntent)
@interface INUpdateAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateAlarmIntentResponse)
@interface INUpdateAlarmOperationResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateAlarmOperationResolutionResult)
@interface INUpdateEventIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateEventIntent)
@interface INUpdateEventIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateEventIntentResponse)
@interface INUpdateMediaAffinityIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateMediaAffinityIntent)
@interface INUpdateMediaAffinityIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateMediaAffinityIntentResponse)
@interface INUpdateMediaAffinityMediaItemResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUpdateMediaAffinityMediaItemResolutionResult)
@interface INUserActivityDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUserActivityDescriptor)
@interface INUserActivityExecutionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUserActivityExecutionInfo)
@interface INUserContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUserContext)
@interface INUserContextStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INUserContextStore)
@interface INVisualCodeTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVisualCodeTypeResolutionResult)
@interface INVocabulary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVocabulary)
@interface INVocabularyUpdater : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVocabularyUpdater)
@interface INVoiceCommandDeviceInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVoiceCommandDeviceInformation)
@interface INVoiceCommandStepInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVoiceCommandStepInfo)
@interface INVoiceShortcut : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVoiceShortcut)
@interface INVoiceShortcutCenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVoiceShortcutCenter)
@interface INVolumeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INVolumeResolutionResult)
@interface INWatchdogTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWatchdogTimer)
@interface INWellnessMetadataPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWellnessMetadataPair)
@interface INWellnessMetadataPairResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWellnessMetadataPairResolutionResult)
@interface INWellnessObjectResultValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWellnessObjectResultValue)
@interface INWellnessObjectTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWellnessObjectTypeResolutionResult)
@interface INWellnessQueryResultTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWellnessQueryResultTypeResolutionResult)
@interface INWellnessQuestionTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWellnessQuestionTypeResolutionResult)
@interface INWholeHouseAudioMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWholeHouseAudioMetadata)
@interface INWidgetDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWidgetDescriptor)
@interface INWidgetDescriptorManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWidgetDescriptorManager)
@interface INWidgetExtensionProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWidgetExtensionProvider)
@interface INWidgetPlistRepresentableEncodingParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWidgetPlistRepresentableEncodingParameters)
@interface INWorkoutAssociatedItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWorkoutAssociatedItem)
@interface INWorkoutCustomization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWorkoutCustomization)
@interface INWorkoutGoalUnitTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWorkoutGoalUnitTypeResolutionResult)
@interface INWorkoutLocationTypeResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(INWorkoutLocationTypeResolutionResult)
@interface _INAggregator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INAggregator)
@interface _INExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INExtension)
@interface _INExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INExtensionContext)
@interface _INPBActivateCarSignalIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBActivateCarSignalIntent)
@interface _INPBActivateCarSignalIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBActivateCarSignalIntentResponse)
@interface _INPBActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBActivity)
@interface _INPBActivityList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBActivityList)
@interface _INPBAddCallParticipantIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAddCallParticipantIntent)
@interface _INPBAddCallParticipantIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAddCallParticipantIntentResponse)
@interface _INPBAddMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAddMediaIntent)
@interface _INPBAddMediaIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAddMediaIntentResponse)
@interface _INPBAddTasksIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAddTasksIntent)
@interface _INPBAddTasksIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAddTasksIntentResponse)
@interface _INPBAirline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAirline)
@interface _INPBAirport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAirport)
@interface _INPBAirportGate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAirportGate)
@interface _INPBAlarm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAlarm)
@interface _INPBAlarmSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAlarmSearch)
@interface _INPBAnnouncement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAnnouncement)
@interface _INPBAnnouncementRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAnnouncementRecord)
@interface _INPBAnswerCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAnswerCallIntent)
@interface _INPBAnswerCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAnswerCallIntentResponse)
@interface _INPBAppBuild : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppBuild)
@interface _INPBAppBundleInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppBundleInfo)
@interface _INPBAppId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppId)
@interface _INPBAppIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppIdentifier)
@interface _INPBAppNames : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppNames)
@interface _INPBAppendToNoteIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppendToNoteIntent)
@interface _INPBAppendToNoteIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBAppendToNoteIntentResponse)
@interface _INPBArchivedObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBArchivedObject)
@interface _INPBBalanceAmountValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBalanceAmountValue)
@interface _INPBBillDetailsValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBillDetailsValue)
@interface _INPBBillPayeeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBillPayeeValue)
@interface _INPBBoatReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBoatReservation)
@interface _INPBBoatTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBoatTrip)
@interface _INPBBool : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBool)
@interface _INPBBoolValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBoolValue)
@interface _INPBBuildId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBuildId)
@interface _INPBBusReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBusReservation)
@interface _INPBBusTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBBusTrip)
@interface _INPBCalendarEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCalendarEvent)
@interface _INPBCallGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallGroup)
@interface _INPBCallGroupConversation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallGroupConversation)
@interface _INPBCallGroupConversationFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallGroupConversationFilter)
@interface _INPBCallInvite : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallInvite)
@interface _INPBCallMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallMetrics)
@interface _INPBCallMetricsValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallMetricsValue)
@interface _INPBCallRecordFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallRecordFilter)
@interface _INPBCallRecordValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCallRecordValue)
@interface _INPBCancelWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCancelWorkoutIntent)
@interface _INPBCancelWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCancelWorkoutIntentResponse)
@interface _INPBCar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCar)
@interface _INPBCarChargingConnectorPower : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCarChargingConnectorPower)
@interface _INPBCarHeadUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCarHeadUnit)
@interface _INPBChangeAlarmStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBChangeAlarmStatusIntent)
@interface _INPBChangeAlarmStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBChangeAlarmStatusIntentResponse)
@interface _INPBColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBColor)
@interface _INPBCompressFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCompressFileIntent)
@interface _INPBCompressFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCompressFileIntentResponse)
@interface _INPBCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCondition)
@interface _INPBConfidenceScore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBConfidenceScore)
@interface _INPBConfidenceScoreComponent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBConfidenceScoreComponent)
@interface _INPBConfigureHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBConfigureHomeIntent)
@interface _INPBConfigureHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBConfigureHomeIntentResponse)
@interface _INPBConflictingParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBConflictingParameter)
@interface _INPBConnectedCall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBConnectedCall)
@interface _INPBContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContact)
@interface _INPBContactCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContactCard)
@interface _INPBContactEventTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContactEventTrigger)
@interface _INPBContactHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContactHandle)
@interface _INPBContactList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContactList)
@interface _INPBContactRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContactRelationship)
@interface _INPBContactValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBContactValue)
@interface _INPBControlHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBControlHomeIntent)
@interface _INPBControlHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBControlHomeIntentResponse)
@interface _INPBCopyFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCopyFileIntent)
@interface _INPBCopyFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCopyFileIntentResponse)
@interface _INPBCreateAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateAlarmIntent)
@interface _INPBCreateAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateAlarmIntentResponse)
@interface _INPBCreateEventIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateEventIntent)
@interface _INPBCreateEventIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateEventIntentResponse)
@interface _INPBCreateFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateFileIntent)
@interface _INPBCreateFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateFileIntentResponse)
@interface _INPBCreateNoteIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateNoteIntent)
@interface _INPBCreateNoteIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateNoteIntentResponse)
@interface _INPBCreateTaskListIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateTaskListIntent)
@interface _INPBCreateTaskListIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateTaskListIntentResponse)
@interface _INPBCreateTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateTimerIntent)
@interface _INPBCreateTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCreateTimerIntentResponse)
@interface _INPBCurrencyAmount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCurrencyAmount)
@interface _INPBCurrencyAmountValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCurrencyAmountValue)
@interface _INPBCustomObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBCustomObject)
@interface _INPBDataString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDataString)
@interface _INPBDataStringList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDataStringList)
@interface _INPBDataValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDataValue)
@interface _INPBDateTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDateTime)
@interface _INPBDateTimeRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDateTimeRange)
@interface _INPBDateTimeRangeList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDateTimeRangeList)
@interface _INPBDateTimeRangeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDateTimeRangeValue)
@interface _INPBDecimalNumberValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDecimalNumberValue)
@interface _INPBDeleteAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteAlarmIntent)
@interface _INPBDeleteAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteAlarmIntentResponse)
@interface _INPBDeleteEventIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteEventIntent)
@interface _INPBDeleteEventIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteEventIntentResponse)
@interface _INPBDeleteFilePermanentlyIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteFilePermanentlyIntent)
@interface _INPBDeleteFilePermanentlyIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteFilePermanentlyIntentResponse)
@interface _INPBDeleteHealthSampleIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteHealthSampleIntent)
@interface _INPBDeleteHealthSampleIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteHealthSampleIntentResponse)
@interface _INPBDeleteParkingLocationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteParkingLocationIntent)
@interface _INPBDeleteParkingLocationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteParkingLocationIntentResponse)
@interface _INPBDeleteTasksIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteTasksIntent)
@interface _INPBDeleteTasksIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteTasksIntentResponse)
@interface _INPBDeleteTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteTimerIntent)
@interface _INPBDeleteTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeleteTimerIntentResponse)
@interface _INPBDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDevice)
@interface _INPBDeviceDetail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDeviceDetail)
@interface _INPBDialingContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDialingContact)
@interface _INPBDialingContactValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDialingContactValue)
@interface _INPBDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDictionary)
@interface _INPBDistance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDistance)
@interface _INPBDistanceList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDistanceList)
@interface _INPBDistanceValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDistanceValue)
@interface _INPBDouble : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDouble)
@interface _INPBDoubleList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDoubleList)
@interface _INPBDoubleValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDoubleValue)
@interface _INPBDuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBDuration)
@interface _INPBEditMessageIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEditMessageIntent)
@interface _INPBEditMessageIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEditMessageIntentResponse)
@interface _INPBEmpty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEmpty)
@interface _INPBEndWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEndWorkoutIntent)
@interface _INPBEndWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEndWorkoutIntentResponse)
@interface _INPBEnergy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEnergy)
@interface _INPBEnergyValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEnergyValue)
@interface _INPBEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEvent)
@interface _INPBEventList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEventList)
@interface _INPBEventParticipant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBEventParticipant)
@interface _INPBFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFile)
@interface _INPBFileDataAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFileDataAttachment)
@interface _INPBFileProperty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFileProperty)
@interface _INPBFilePropertyValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFilePropertyValue)
@interface _INPBFinancialAccountValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFinancialAccountValue)
@interface _INPBFindDeviceAndPlaySoundIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFindDeviceAndPlaySoundIntent)
@interface _INPBFindDeviceAndPlaySoundIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFindDeviceAndPlaySoundIntentResponse)
@interface _INPBFindEventsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFindEventsIntent)
@interface _INPBFindEventsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFindEventsIntentResponse)
@interface _INPBFlight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFlight)
@interface _INPBFlightReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFlightReservation)
@interface _INPBFocusStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBFocusStatus)
@interface _INPBGenericIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGenericIntent)
@interface _INPBGenericIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGenericIntentResponse)
@interface _INPBGeographicalFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGeographicalFeature)
@interface _INPBGeographicalFeatureList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGeographicalFeatureList)
@interface _INPBGetCarLockStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetCarLockStatusIntent)
@interface _INPBGetCarLockStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetCarLockStatusIntentResponse)
@interface _INPBGetCarPowerLevelStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetCarPowerLevelStatusIntent)
@interface _INPBGetCarPowerLevelStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetCarPowerLevelStatusIntentResponse)
@interface _INPBGetFileInformationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetFileInformationIntent)
@interface _INPBGetFileInformationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetFileInformationIntentResponse)
@interface _INPBGetReservationDetailsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetReservationDetailsIntent)
@interface _INPBGetReservationDetailsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetReservationDetailsIntentResponse)
@interface _INPBGetRideStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetRideStatusIntent)
@interface _INPBGetRideStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetRideStatusIntentResponse)
@interface _INPBGetSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetSettingIntent)
@interface _INPBGetSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetSettingIntentResponse)
@interface _INPBGetSettingResponseData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetSettingResponseData)
@interface _INPBGetVisualCodeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetVisualCodeIntent)
@interface _INPBGetVisualCodeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBGetVisualCodeIntentResponse)
@interface _INPBHangUpCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHangUpCallIntent)
@interface _INPBHangUpCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHangUpCallIntentResponse)
@interface _INPBHomeAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeAttribute)
@interface _INPBHomeAttributeRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeAttributeRange)
@interface _INPBHomeAttributeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeAttributeValue)
@interface _INPBHomeAutomationEntityProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeAutomationEntityProvider)
@interface _INPBHomeAutomationFromEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeAutomationFromEntity)
@interface _INPBHomeContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeContent)
@interface _INPBHomeEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeEntity)
@interface _INPBHomeEntityResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeEntityResponse)
@interface _INPBHomeFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeFilter)
@interface _INPBHomeUserTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeUserTask)
@interface _INPBHomeUserTaskResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBHomeUserTaskResponse)
@interface _INPBIdentifyIncomingCallerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIdentifyIncomingCallerIntent)
@interface _INPBIdentifyIncomingCallerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIdentifyIncomingCallerIntentResponse)
@interface _INPBImageNoteContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBImageNoteContent)
@interface _INPBImageValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBImageValue)
@interface _INPBInteger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBInteger)
@interface _INPBIntegerList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntegerList)
@interface _INPBIntegerValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntegerValue)
@interface _INPBIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntent)
@interface _INPBIntentExecutionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentExecutionRequest)
@interface _INPBIntentExecutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentExecutionResult)
@interface _INPBIntentMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentMetadata)
@interface _INPBIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentResponse)
@interface _INPBIntentResponsePayloadFailure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentResponsePayloadFailure)
@interface _INPBIntentResponsePayloadSuccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentResponsePayloadSuccess)
@interface _INPBIntentSlotResolutionMulticardinalResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSlotResolutionMulticardinalResult)
@interface _INPBIntentSlotResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSlotResolutionResult)
@interface _INPBIntentSlotValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSlotValue)
@interface _INPBIntentSlotVocabularyConcept : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSlotVocabularyConcept)
@interface _INPBIntentSlotVocabularyPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSlotVocabularyPolicy)
@interface _INPBIntentSlotVocabularyValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSlotVocabularyValue)
@interface _INPBIntentSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentSupport)
@interface _INPBIntentType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentType)
@interface _INPBIntentTypePhrases : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentTypePhrases)
@interface _INPBIntentVocabulary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBIntentVocabulary)
@interface _INPBJSONDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBJSONDictionary)
@interface _INPBJoinCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBJoinCallIntent)
@interface _INPBJoinCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBJoinCallIntentResponse)
@interface _INPBLanguageTag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLanguageTag)
@interface _INPBListCarsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBListCarsIntent)
@interface _INPBListCarsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBListCarsIntentResponse)
@interface _INPBListRideOptionsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBListRideOptionsIntent)
@interface _INPBListRideOptionsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBListRideOptionsIntentResponse)
@interface _INPBListShortcutsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBListShortcutsIntent)
@interface _INPBListShortcutsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBListShortcutsIntentResponse)
@interface _INPBLocalDate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLocalDate)
@interface _INPBLocalTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLocalTime)
@interface _INPBLocalizedProject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLocalizedProject)
@interface _INPBLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLocation)
@interface _INPBLocationList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLocationList)
@interface _INPBLocationValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLocationValue)
@interface _INPBLodgingReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLodgingReservation)
@interface _INPBLong : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLong)
@interface _INPBLongList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLongList)
@interface _INPBLongValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBLongValue)
@interface _INPBMass : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMass)
@interface _INPBMassValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMassValue)
@interface _INPBMediaDestination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMediaDestination)
@interface _INPBMediaItemGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMediaItemGroup)
@interface _INPBMediaItemValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMediaItemValue)
@interface _INPBMediaSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMediaSearch)
@interface _INPBMediaSubItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMediaSubItem)
@interface _INPBMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMessage)
@interface _INPBMessageLinkMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMessageLinkMetadata)
@interface _INPBMessageReaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMessageReaction)
@interface _INPBModifyNickname : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBModifyNickname)
@interface _INPBModifyRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBModifyRelationship)
@interface _INPBMoveFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMoveFileIntent)
@interface _INPBMoveFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBMoveFileIntentResponse)
@interface _INPBNote : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBNote)
@interface _INPBNoteContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBNoteContent)
@interface _INPBNumericSettingValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBNumericSettingValue)
@interface _INPBOpenFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBOpenFileIntent)
@interface _INPBOpenFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBOpenFileIntentResponse)
@interface _INPBOpenSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBOpenSettingIntent)
@interface _INPBOpenSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBOpenSettingIntentResponse)
@interface _INPBPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPair)
@interface _INPBPauseTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPauseTimerIntent)
@interface _INPBPauseTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPauseTimerIntentResponse)
@interface _INPBPauseWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPauseWorkoutIntent)
@interface _INPBPauseWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPauseWorkoutIntentResponse)
@interface _INPBPayBillIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayBillIntent)
@interface _INPBPayBillIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayBillIntentResponse)
@interface _INPBPayloadConfirmation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayloadConfirmation)
@interface _INPBPayloadNeedsDisambiguation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayloadNeedsDisambiguation)
@interface _INPBPayloadNeedsExecuteIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayloadNeedsExecuteIntent)
@interface _INPBPayloadNeedsValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayloadNeedsValue)
@interface _INPBPayloadSuccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayloadSuccess)
@interface _INPBPayloadUnsupported : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPayloadUnsupported)
@interface _INPBPaymentAmountValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPaymentAmountValue)
@interface _INPBPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPaymentMethod)
@interface _INPBPaymentMethodList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPaymentMethodList)
@interface _INPBPaymentMethodValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPaymentMethodValue)
@interface _INPBPaymentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPaymentRecord)
@interface _INPBPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlace)
@interface _INPBPlaceList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlaceList)
@interface _INPBPlatformSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlatformSupport)
@interface _INPBPlayAnnouncementSoundIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayAnnouncementSoundIntent)
@interface _INPBPlayAnnouncementSoundIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayAnnouncementSoundIntentResponse)
@interface _INPBPlayAudioMessageIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayAudioMessageIntent)
@interface _INPBPlayAudioMessageIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayAudioMessageIntentResponse)
@interface _INPBPlayMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayMediaIntent)
@interface _INPBPlayMediaIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayMediaIntentResponse)
@interface _INPBPlayMessageSoundIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayMessageSoundIntent)
@interface _INPBPlayMessageSoundIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayMessageSoundIntentResponse)
@interface _INPBPlayVoicemailIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayVoicemailIntent)
@interface _INPBPlayVoicemailIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPlayVoicemailIntentResponse)
@interface _INPBPower : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPower)
@interface _INPBPowerValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPowerValue)
@interface _INPBPriceRangeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPriceRangeValue)
@interface _INPBPrivateAddMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPrivateAddMediaIntentData)
@interface _INPBPrivateMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPrivateMediaIntentData)
@interface _INPBPrivateMediaItemValueData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPrivateMediaItemValueData)
@interface _INPBPrivatePlayMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPrivatePlayMediaIntentData)
@interface _INPBPrivateSearchForMediaIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPrivateSearchForMediaIntentData)
@interface _INPBPrivateUpdateMediaAffinityIntentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBPrivateUpdateMediaAffinityIntentData)
@interface _INPBProperty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBProperty)
@interface _INPBQueryHealthSampleIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBQueryHealthSampleIntent)
@interface _INPBQueryHealthSampleIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBQueryHealthSampleIntentResponse)
@interface _INPBQueryHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBQueryHomeIntent)
@interface _INPBQueryHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBQueryHomeIntentResponse)
@interface _INPBRangeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRangeValue)
@interface _INPBReadAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReadAnnouncementIntent)
@interface _INPBReadAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReadAnnouncementIntentResponse)
@interface _INPBRecurrenceValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRecurrenceValue)
@interface _INPBRefinementItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRefinementItem)
@interface _INPBRentalCar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRentalCar)
@interface _INPBRentalCarReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRentalCarReservation)
@interface _INPBReportIncidentIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReportIncidentIntent)
@interface _INPBReportIncidentIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReportIncidentIntentResponse)
@interface _INPBRequestPaymentIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRequestPaymentIntent)
@interface _INPBRequestPaymentIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRequestPaymentIntentResponse)
@interface _INPBRequestRideIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRequestRideIntent)
@interface _INPBRequestRideIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRequestRideIntentResponse)
@interface _INPBReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReservation)
@interface _INPBReservationAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReservationAction)
@interface _INPBReservationWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBReservationWrapper)
@interface _INPBResetTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResetTimerIntent)
@interface _INPBResetTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResetTimerIntentResponse)
@interface _INPBResolveObjectReferenceIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResolveObjectReferenceIntent)
@interface _INPBResolveObjectReferenceIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResolveObjectReferenceIntentResponse)
@interface _INPBResolveObjectReferenceResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResolveObjectReferenceResponse)
@interface _INPBRestaurantReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRestaurantReservation)
@interface _INPBResumeTimerIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResumeTimerIntent)
@interface _INPBResumeTimerIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResumeTimerIntentResponse)
@interface _INPBResumeWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResumeWorkoutIntent)
@interface _INPBResumeWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBResumeWorkoutIntentResponse)
@interface _INPBRetrieveParkingLocationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRetrieveParkingLocationIntent)
@interface _INPBRetrieveParkingLocationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRetrieveParkingLocationIntentResponse)
@interface _INPBRideCompletionStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRideCompletionStatus)
@interface _INPBRideDriver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRideDriver)
@interface _INPBRideFareLineItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRideFareLineItem)
@interface _INPBRideOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRideOption)
@interface _INPBRidePartySizeOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRidePartySizeOption)
@interface _INPBRideStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRideStatus)
@interface _INPBRideVehicle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRideVehicle)
@interface _INPBRunVoiceCommandIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRunVoiceCommandIntent)
@interface _INPBRunVoiceCommandIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRunVoiceCommandIntentResponse)
@interface _INPBRunWorkflowIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRunWorkflowIntent)
@interface _INPBRunWorkflowIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBRunWorkflowIntentResponse)
@interface _INPBSaveHealthSampleIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSaveHealthSampleIntent)
@interface _INPBSaveHealthSampleIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSaveHealthSampleIntentResponse)
@interface _INPBSaveParkingLocationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSaveParkingLocationIntent)
@interface _INPBSaveParkingLocationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSaveParkingLocationIntentResponse)
@interface _INPBSaveProfileInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSaveProfileInCarIntent)
@interface _INPBSaveProfileInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSaveProfileInCarIntentResponse)
@interface _INPBScanVisualCodeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBScanVisualCodeIntent)
@interface _INPBScanVisualCodeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBScanVisualCodeIntentResponse)
@interface _INPBScoredValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBScoredValue)
@interface _INPBSearchAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchAlarmIntent)
@interface _INPBSearchAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchAlarmIntentResponse)
@interface _INPBSearchCallHistoryIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchCallHistoryIntent)
@interface _INPBSearchCallHistoryIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchCallHistoryIntentResponse)
@interface _INPBSearchForAccountsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForAccountsIntent)
@interface _INPBSearchForAccountsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForAccountsIntentResponse)
@interface _INPBSearchForBillsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForBillsIntent)
@interface _INPBSearchForBillsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForBillsIntentResponse)
@interface _INPBSearchForContactIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForContactIntent)
@interface _INPBSearchForContactIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForContactIntentResponse)
@interface _INPBSearchForFilesIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForFilesIntent)
@interface _INPBSearchForFilesIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForFilesIntentResponse)
@interface _INPBSearchForMeCardIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForMeCardIntent)
@interface _INPBSearchForMeCardIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForMeCardIntentResponse)
@interface _INPBSearchForMediaIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForMediaIntent)
@interface _INPBSearchForMediaIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForMediaIntentResponse)
@interface _INPBSearchForMessagesIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForMessagesIntent)
@interface _INPBSearchForMessagesIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForMessagesIntentResponse)
@interface _INPBSearchForNotebookItemsIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForNotebookItemsIntent)
@interface _INPBSearchForNotebookItemsIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForNotebookItemsIntentResponse)
@interface _INPBSearchForPhotosIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForPhotosIntent)
@interface _INPBSearchForPhotosIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForPhotosIntentResponse)
@interface _INPBSearchForTimersIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForTimersIntent)
@interface _INPBSearchForTimersIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSearchForTimersIntentResponse)
@interface _INPBSeat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSeat)
@interface _INPBSelectionItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSelectionItem)
@interface _INPBSendAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendAnnouncementIntent)
@interface _INPBSendAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendAnnouncementIntentResponse)
@interface _INPBSendMessageAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendMessageAttachment)
@interface _INPBSendMessageIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendMessageIntent)
@interface _INPBSendMessageIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendMessageIntentResponse)
@interface _INPBSendPaymentIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendPaymentIntent)
@interface _INPBSendPaymentIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSendPaymentIntentResponse)
@interface _INPBSetAudioSourceInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetAudioSourceInCarIntent)
@interface _INPBSetAudioSourceInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetAudioSourceInCarIntentResponse)
@interface _INPBSetBinarySettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetBinarySettingIntent)
@interface _INPBSetBinarySettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetBinarySettingIntentResponse)
@interface _INPBSetCarLockStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetCarLockStatusIntent)
@interface _INPBSetCarLockStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetCarLockStatusIntentResponse)
@interface _INPBSetClimateSettingsInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetClimateSettingsInCarIntent)
@interface _INPBSetClimateSettingsInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetClimateSettingsInCarIntentResponse)
@interface _INPBSetDefrosterSettingsInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetDefrosterSettingsInCarIntent)
@interface _INPBSetDefrosterSettingsInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetDefrosterSettingsInCarIntentResponse)
@interface _INPBSetLabeledSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetLabeledSettingIntent)
@interface _INPBSetLabeledSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetLabeledSettingIntentResponse)
@interface _INPBSetMessageAttributeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetMessageAttributeIntent)
@interface _INPBSetMessageAttributeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetMessageAttributeIntentResponse)
@interface _INPBSetNicknameIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetNicknameIntent)
@interface _INPBSetNicknameIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetNicknameIntentResponse)
@interface _INPBSetNumericSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetNumericSettingIntent)
@interface _INPBSetNumericSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetNumericSettingIntentResponse)
@interface _INPBSetProfileInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetProfileInCarIntent)
@interface _INPBSetProfileInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetProfileInCarIntentResponse)
@interface _INPBSetRadioStationIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetRadioStationIntent)
@interface _INPBSetRadioStationIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetRadioStationIntentResponse)
@interface _INPBSetRelationshipIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetRelationshipIntent)
@interface _INPBSetRelationshipIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetRelationshipIntentResponse)
@interface _INPBSetSeatSettingsInCarIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetSeatSettingsInCarIntent)
@interface _INPBSetSeatSettingsInCarIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetSeatSettingsInCarIntentResponse)
@interface _INPBSetTaskAttributeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetTaskAttributeIntent)
@interface _INPBSetTaskAttributeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetTaskAttributeIntentResponse)
@interface _INPBSetTemporalSettingIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetTemporalSettingIntent)
@interface _INPBSetTemporalSettingIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetTemporalSettingIntentResponse)
@interface _INPBSetTimerAttributeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetTimerAttributeIntent)
@interface _INPBSetTimerAttributeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSetTimerAttributeIntentResponse)
@interface _INPBSettingMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSettingMetadata)
@interface _INPBShareDestination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareDestination)
@interface _INPBShareETAIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareETAIntent)
@interface _INPBShareETAIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareETAIntentResponse)
@interface _INPBShareFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareFileIntent)
@interface _INPBShareFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareFileIntentResponse)
@interface _INPBShareFocusStatusIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareFocusStatusIntent)
@interface _INPBShareFocusStatusIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShareFocusStatusIntentResponse)
@interface _INPBShortcutOverview : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShortcutOverview)
@interface _INPBShowHomeIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShowHomeIntent)
@interface _INPBShowHomeIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBShowHomeIntentResponse)
@interface _INPBSkipAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSkipAnnouncementIntent)
@interface _INPBSkipAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSkipAnnouncementIntentResponse)
@interface _INPBSleepAlarmAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSleepAlarmAttribute)
@interface _INPBSnoozeAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSnoozeAlarmIntent)
@interface _INPBSnoozeAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSnoozeAlarmIntentResponse)
@interface _INPBSnoozeTasksIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSnoozeTasksIntent)
@interface _INPBSnoozeTasksIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSnoozeTasksIntentResponse)
@interface _INPBSpatialEventTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSpatialEventTrigger)
@interface _INPBSpeakerIDInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSpeakerIDInfo)
@interface _INPBSpeed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSpeed)
@interface _INPBSpeedValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSpeedValue)
@interface _INPBStartAudioCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartAudioCallIntent)
@interface _INPBStartAudioCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartAudioCallIntentResponse)
@interface _INPBStartCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartCallIntent)
@interface _INPBStartCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartCallIntentResponse)
@interface _INPBStartCallRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartCallRequestMetadata)
@interface _INPBStartPhotoPlaybackIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartPhotoPlaybackIntent)
@interface _INPBStartPhotoPlaybackIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartPhotoPlaybackIntentResponse)
@interface _INPBStartVideoCallIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartVideoCallIntent)
@interface _INPBStartVideoCallIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartVideoCallIntentResponse)
@interface _INPBStartWorkoutIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartWorkoutIntent)
@interface _INPBStartWorkoutIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStartWorkoutIntentResponse)
@interface _INPBSticker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSticker)
@interface _INPBStopAnnouncementIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStopAnnouncementIntent)
@interface _INPBStopAnnouncementIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStopAnnouncementIntentResponse)
@interface _INPBStopShareETAIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStopShareETAIntent)
@interface _INPBStopShareETAIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStopShareETAIntentResponse)
@interface _INPBString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBString)
@interface _INPBStringList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStringList)
@interface _INPBStringValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBStringValue)
@interface _INPBSupportedTrafficIncidentType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBSupportedTrafficIncidentType)
@interface _INPBTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTask)
@interface _INPBTaskList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTaskList)
@interface _INPBTemperature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTemperature)
@interface _INPBTemperatureList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTemperatureList)
@interface _INPBTemperatureValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTemperatureValue)
@interface _INPBTemporalEventTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTemporalEventTrigger)
@interface _INPBTextNoteContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTextNoteContent)
@interface _INPBTicketedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTicketedEvent)
@interface _INPBTicketedEventReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTicketedEventReservation)
@interface _INPBTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTimer)
@interface _INPBTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTimestamp)
@interface _INPBTrainReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTrainReservation)
@interface _INPBTrainTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTrainTrip)
@interface _INPBTransferMoneyIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTransferMoneyIntent)
@interface _INPBTransferMoneyIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBTransferMoneyIntentResponse)
@interface _INPBURLValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBURLValue)
@interface _INPBUUIDValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUUIDValue)
@interface _INPBUncompressFileIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUncompressFileIntent)
@interface _INPBUncompressFileIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUncompressFileIntentResponse)
@interface _INPBUnsendMessagesIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUnsendMessagesIntent)
@interface _INPBUnsendMessagesIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUnsendMessagesIntentResponse)
@interface _INPBUpdateAlarmIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUpdateAlarmIntent)
@interface _INPBUpdateAlarmIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUpdateAlarmIntentResponse)
@interface _INPBUpdateEventIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUpdateEventIntent)
@interface _INPBUpdateEventIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUpdateEventIntentResponse)
@interface _INPBUpdateMediaAffinityIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUpdateMediaAffinityIntent)
@interface _INPBUpdateMediaAffinityIntentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUpdateMediaAffinityIntentResponse)
@interface _INPBUserActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBUserActivity)
@interface _INPBValueMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBValueMetadata)
@interface _INPBVoiceCommandDeviceInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBVoiceCommandDeviceInformation)
@interface _INPBVoiceCommandStepInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBVoiceCommandStepInfo)
@interface _INPBVolume : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBVolume)
@interface _INPBVolumeValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBVolumeValue)
@interface _INPBWellnessMetadataPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWellnessMetadataPair)
@interface _INPBWellnessMetadataValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWellnessMetadataValue)
@interface _INPBWellnessObjectResultValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWellnessObjectResultValue)
@interface _INPBWellnessUnitType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWellnessUnitType)
@interface _INPBWellnessValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWellnessValue)
@interface _INPBWholeHouseAudioMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWholeHouseAudioMetadata)
@interface _INPBWorkoutAssociatedItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWorkoutAssociatedItem)
@interface _INPBWorkoutCustomization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INPBWorkoutCustomization)
@interface _INSiriAuthorizationManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INSiriAuthorizationManager)
@interface _INSyncTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INSyncTransaction)
@interface _INVocabulary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabulary)
@interface _INVocabularyConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabularyConnection)
@interface _INVocabularyGenerationDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabularyGenerationDiff)
@interface _INVocabularyGenerationDocument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabularyGenerationDocument)
@interface _INVocabularyItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabularyItem)
@interface _INVocabularyStoreManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabularyStoreManager)
@interface _INVocabularyValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_INVocabularyValidator)
