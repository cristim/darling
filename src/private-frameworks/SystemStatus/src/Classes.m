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

@interface STActivityAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STActivityAttribution)
@interface STStatusDomain : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomain)
@interface STUserInteractionReportingStatusDomain : STStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STUserInteractionReportingStatusDomain)
@interface STAirPlayStatusDomain : STUserInteractionReportingStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STAirPlayStatusDomain)
@interface STAirPlayStatusDomainData : NSObject {
	id _airPlayState;
	id _bundleIdentifier;
}
@end
STUBGEN_CLASS_IMPL(STAirPlayStatusDomainData)
@interface STAirPlayStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STAirPlayStatusDomainDataDiff)
@interface STStatusDomainPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainPublisher)
@interface STUserInteractionHandlingStatusDomainPublisher : STStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STUserInteractionHandlingStatusDomainPublisher)
@interface STAirPlayStatusDomainPublisher : STUserInteractionHandlingStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STAirPlayStatusDomainPublisher)
@interface STAirPlayStatusDomainUserInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STAirPlayStatusDomainUserInteraction)
@interface STAttributedEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STAttributedEntity)
@interface STBundleRecord_Base : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBundleRecord_Base)
@interface STBackgroundActivitiesBundleRecord : STBundleRecord_Base {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesBundleRecord)
@interface STBackgroundActivitiesStatusDomain : STUserInteractionReportingStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomain)
@interface STBackgroundActivitiesStatusDomainBackgroundActivityAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomainBackgroundActivityAttribution)
@interface STBackgroundActivitiesStatusDomainData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomainData)
@interface STBackgroundActivitiesStatusDomainDataChangeContext : NSObject {
	id _userInitiated;
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomainDataChangeContext)
@interface STBackgroundActivitiesStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomainDataDiff)
@interface STBackgroundActivitiesStatusDomainPublisher : STUserInteractionHandlingStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomainPublisher)
@interface STBackgroundActivitiesStatusDomainUserInteraction : STBackgroundActivitiesStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivitiesStatusDomainUserInteraction)
@interface STBackgroundActivityManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivityManager)
@interface STBackgroundActivityVisualDescriptor : NSObject {
	id _backgroundColorRepresentation;
	id _crossfadableActivities;
	id _fontSizeAdjustment;
	id _imageName;
	id _packageName;
	id _preferredContinuousAnimationName;
	id _preferredVisualEffectName;
	id _prefersToKeepContentVisible;
	id _prefersToSuppressDefaultUserInteractionHandler;
	id _systemImageName;
	id _textLabel;
	id _verticalOffsetInPixels;
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivityVisualDescriptor)
@interface STBackgroundActivityVisualDescriptorColorRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBackgroundActivityVisualDescriptorColorRepresentation)
@interface STBatteryStatusDomain : STStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STBatteryStatusDomain)
@interface STBatteryStatusDomainData : NSObject {
	id _batterySaverModeActive;
	id _chargingDescription;
	id _chargingDescriptionType;
	id _chargingState;
	id _percentCharge;
}
@end
STUBGEN_CLASS_IMPL(STBatteryStatusDomainData)
@interface STBatteryStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBatteryStatusDomainDataDiff)
@interface STBatteryStatusDomainPublisher : STStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STBatteryStatusDomainPublisher)
@interface STBundleManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STBundleManager)
@interface STCallingStatusDomain : STUserInteractionReportingStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STCallingStatusDomain)
@interface STCallingStatusDomainCallDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STCallingStatusDomainCallDescriptor)
@interface STCallingStatusDomainData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STCallingStatusDomainData)
@interface STCallingStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STCallingStatusDomainDataDiff)
@interface STCallingStatusDomainPublisher : STUserInteractionHandlingStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STCallingStatusDomainPublisher)
@interface STCallingStatusDomainUserInteraction : STCallingStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STCallingStatusDomainUserInteraction)
@interface STDataAccessAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDataAccessAttribution)
@interface STDataAccessStatusDomain : STStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STDataAccessStatusDomain)
@interface STDataAccessStatusDomainData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDataAccessStatusDomainData)
@interface STDataAccessStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDataAccessStatusDomainDataDiff)
@interface STDataAccessStatusDomainPublisher : STStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STDataAccessStatusDomainPublisher)
@interface STDictionaryData : NSObject {
	id _objectsAndKeys;
}
@end
STUBGEN_CLASS_IMPL(STDictionaryData)
@interface STDictionaryDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDictionaryDataDiff)
@interface STDynamicActivityAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicActivityAttribution)
@interface STDynamicActivityAttributionListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicActivityAttributionListener)
@interface STDynamicActivityAttributionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicActivityAttributionManager)
@interface STDynamicActivityAttributionMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicActivityAttributionMonitor)
@interface STDynamicActivityAttributionPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicActivityAttributionPublisher)
@interface STDynamicActivityAttributionXPCClientHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicActivityAttributionXPCClientHandle)
@interface STDynamicAttributionXPCServerHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STDynamicAttributionXPCServerHandle)
@interface STExecutableIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STExecutableIdentity)
@interface STFocusStatusDomain : STUserInteractionReportingStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STFocusStatusDomain)
@interface STFocusStatusDomainData : NSObject {
	id _modeIdentifier;
	id _modeName;
	id _modeSymbol;
}
@end
STUBGEN_CLASS_IMPL(STFocusStatusDomainData)
@interface STFocusStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STFocusStatusDomainDataDiff)
@interface STFocusStatusDomainPublisher : STUserInteractionHandlingStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STFocusStatusDomainPublisher)
@interface STFocusStatusDomainUserInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STFocusStatusDomainUserInteraction)
@interface STListData : NSObject {
	id _objects;
}
@end
STUBGEN_CLASS_IMPL(STListData)
@interface STListDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STListDataDiff)
@interface STLocalDynamicActivityAttributionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STLocalDynamicActivityAttributionManager)
@interface STLocationStatusDomain : STUserInteractionReportingStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomain)
@interface STLocationStatusDomainData : NSObject {
	id _activeDisplayModes;
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomainData)
@interface STLocationStatusDomainDataChangeContext : NSObject {
	id _userInitiated;
	id _wantsProminentIndication;
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomainDataChangeContext)
@interface STLocationStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomainDataDiff)
@interface STLocationStatusDomainLocationAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomainLocationAttribution)
@interface STLocationStatusDomainPublisher : STUserInteractionHandlingStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomainPublisher)
@interface STLocationStatusDomainUserInteraction : STLocationStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STLocationStatusDomainUserInteraction)
@interface STMediaStatusDomain : STStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomain)
@interface STMediaStatusDomainCameraCaptureAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainCameraCaptureAttribution)
@interface STMediaStatusDomainCameraDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainCameraDescriptor)
@interface STMediaStatusDomainData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainData)
@interface STMediaStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainDataDiff)
@interface STMediaStatusDomainMicrophoneRecordingAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainMicrophoneRecordingAttribution)
@interface STMediaStatusDomainPublisher : STStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainPublisher)
@interface STMediaStatusDomainScreenCaptureAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STMediaStatusDomainScreenCaptureAttribution)
@interface STMutableAirPlayStatusDomainData : STAirPlayStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableAirPlayStatusDomainData)
@interface STMutableBackgroundActivitiesStatusDomainData : STBackgroundActivitiesStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableBackgroundActivitiesStatusDomainData)
@interface STMutableBackgroundActivitiesStatusDomainDataChangeContext : STBackgroundActivitiesStatusDomainDataChangeContext {
}
@end
STUBGEN_CLASS_IMPL(STMutableBackgroundActivitiesStatusDomainDataChangeContext)
@interface STMutableBackgroundActivityVisualDescriptor : STBackgroundActivityVisualDescriptor {
}
@end
STUBGEN_CLASS_IMPL(STMutableBackgroundActivityVisualDescriptor)
@interface STMutableBatteryStatusDomainData : STBatteryStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableBatteryStatusDomainData)
@interface STMutableCallingStatusDomainData : STCallingStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableCallingStatusDomainData)
@interface STMutableDataAccessStatusDomainData : STDataAccessStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableDataAccessStatusDomainData)
@interface STMutableDictionaryData : STDictionaryData {
}
@end
STUBGEN_CLASS_IMPL(STMutableDictionaryData)
@interface STMutableFocusStatusDomainData : STFocusStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableFocusStatusDomainData)
@interface STMutableListData : STListData {
}
@end
STUBGEN_CLASS_IMPL(STMutableListData)
@interface STMutableLocationStatusDomainData : STLocationStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableLocationStatusDomainData)
@interface STMutableLocationStatusDomainDataChangeContext : STLocationStatusDomainDataChangeContext {
}
@end
STUBGEN_CLASS_IMPL(STMutableLocationStatusDomainDataChangeContext)
@interface STMutableMediaStatusDomainData : STMediaStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableMediaStatusDomainData)
@interface STPlaygroundsStatusDomainData : NSObject {
	id _playgroundsActive;
}
@end
STUBGEN_CLASS_IMPL(STPlaygroundsStatusDomainData)
@interface STMutablePlaygroundsStatusDomainData : STPlaygroundsStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutablePlaygroundsStatusDomainData)
@interface STStatusDomainDataChangeContext : NSObject {
	id _userInitiated;
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainDataChangeContext)
@interface STMutableStatusDomainDataChangeContext : STStatusDomainDataChangeContext {
}
@end
STUBGEN_CLASS_IMPL(STMutableStatusDomainDataChangeContext)
@interface STVoiceControlStatusDomainData : NSObject {
	id _listeningState;
	id _voiceControlActive;
}
@end
STUBGEN_CLASS_IMPL(STVoiceControlStatusDomainData)
@interface STMutableVoiceControlStatusDomainData : STVoiceControlStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableVoiceControlStatusDomainData)
@interface STWifiStatusDomainData : NSObject {
	id _associatedToIOSHotspot;
	id _signalStrengthBars;
	id _wifiActive;
}
@end
STUBGEN_CLASS_IMPL(STWifiStatusDomainData)
@interface STMutableWifiStatusDomainData : STWifiStatusDomainData {
}
@end
STUBGEN_CLASS_IMPL(STMutableWifiStatusDomainData)
@interface STPlaygroundsStatusDomain : STUserInteractionReportingStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STPlaygroundsStatusDomain)
@interface STPlaygroundsStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STPlaygroundsStatusDomainDataDiff)
@interface STPlaygroundsStatusDomainPublisher : STUserInteractionHandlingStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STPlaygroundsStatusDomainPublisher)
@interface STPlaygroundsStatusDomainUserInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STPlaygroundsStatusDomainUserInteraction)
@interface STServerLaunchMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STServerLaunchMonitor)
@interface STStatusDomainDataChangeLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainDataChangeLog)
@interface STStatusDomainDataChangeRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainDataChangeRecord)
@interface STStatusDomainDataChangeRecordDataEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainDataChangeRecordDataEntry)
@interface STStatusDomainDataChangeRecordDiffEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainDataChangeRecordDiffEntry)
@interface STStatusDomainPublisherXPCServerHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainPublisherXPCServerHandle)
@interface STStatusDomainXPCServerHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STStatusDomainXPCServerHandle)
@interface STSystemStatusDefaults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STSystemStatusDefaults)
@interface STToolSupportServerDataFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STToolSupportServerDataFetcher)
@interface STUserIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STUserIdentity)
@interface STVoiceControlStatusDomain : STStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STVoiceControlStatusDomain)
@interface STVoiceControlStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STVoiceControlStatusDomainDataDiff)
@interface STVoiceControlStatusDomainPublisher : STStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STVoiceControlStatusDomainPublisher)
@interface STWifiStatusDomain : STStatusDomain {
}
@end
STUBGEN_CLASS_IMPL(STWifiStatusDomain)
@interface STWifiStatusDomainDataDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(STWifiStatusDomainDataDiff)
@interface STWifiStatusDomainPublisher : STStatusDomainPublisher {
}
@end
STUBGEN_CLASS_IMPL(STWifiStatusDomainPublisher)
