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

@interface DNDAccountFeatureSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAccountFeatureSupport)
@interface DNDAppAction : NSObject {
	id _bundleIdentifier;
	id _enabled;
	id _encodedAction;
	id _identifier;
	id _rawAction;
}
@end
STUBGEN_CLASS_IMPL(DNDAppAction)
@interface DNDAppActionsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppActionsBox)
@interface DNDAppConfigurationService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppConfigurationService)
@interface DNDAppConfigurationTargetContentIdentifierPrefixesBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppConfigurationTargetContentIdentifierPrefixesBox)
@interface DNDAppInfo : NSObject {
	id _applicationIdentifier;
	id _cachedIconURL;
	id _displayName;
	id _source;
	id _storeIconURL;
}
@end
STUBGEN_CLASS_IMPL(DNDAppInfo)
@interface DNDAppInfoService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAppInfoService)
@interface DNDApplicationConfiguration : NSObject {
	id _allowedThreads;
	id _deniedThreads;
	id _minimumBreakthroughUrgency;
}
@end
STUBGEN_CLASS_IMPL(DNDApplicationConfiguration)
@interface DNDApplicationIdentifier : NSObject {
	id _bundleID;
	id _platform;
}
@end
STUBGEN_CLASS_IMPL(DNDApplicationIdentifier)
@interface DNDAuxiliaryStateService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAuxiliaryStateService)
@interface DNDAvailabilityService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDAvailabilityService)
@interface DNDBehaviorSettings : NSObject {
	id _interruptionBehaviorSetting;
}
@end
STUBGEN_CLASS_IMPL(DNDBehaviorSettings)
@interface DNDBypassSettings : NSObject {
	id _immediateBypassCNGroupIdentifier;
	id _immediateBypassEventSourceType;
	id _repeatEventSourceBehaviorEnabledSetting;
}
@end
STUBGEN_CLASS_IMPL(DNDBypassSettings)
@interface DNDClientEventBehavior : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDClientEventBehavior)
@interface DNDClientEventDetails : NSObject {
	id _behavior;
	id _body;
	id _bundleIdentifier;
	id _filterCriteria;
	id _forwardingBehavior;
	id _identifier;
	id _notifyAnyway;
	id _platform;
	id _sender;
	id _shouldAdjustEventBehaviorForMirroring;
	id _subtitle;
	id _threadIdentifier;
	id _title;
	id _type;
	id _urgency;
}
@end
STUBGEN_CLASS_IMPL(DNDClientEventDetails)
@interface DNDConfiguration : NSObject {
	id _allowIntelligentManagement;
	id _allowedApplicationIdentifiers;
	id _allowedWebApplicationIdentifiers;
	id _applicationConfigurationType;
	id _compatibilityVersion;
	id _deniedApplicationIdentifiers;
	id _deniedWebApplicationIdentifiers;
	id _hideApplicationBadges;
	id _minimumBreakthroughUrgency;
	id _senderConfiguration;
	id _senderConfigurationType;
	id _suppressionMode;
	id _suppressionType;
}
@end
STUBGEN_CLASS_IMPL(DNDConfiguration)
@interface DNDContact : NSObject {
	id _contactIdentifier;
	id _emailAddresses;
	id _firstName;
	id _lastName;
	id _middleName;
	id _nickName;
	id _organizationName;
	id _phoneNumbers;
}
@end
STUBGEN_CLASS_IMPL(DNDContact)
@interface DNDContactHandle : NSObject {
	id _contactIdentifier;
	id _normalizedValue;
	id _type;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(DNDContactHandle)
@interface DNDDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDDevice)
@interface DNDDiffBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDDiffBuilder)
@interface DNDEventBehaviorResolutionService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDEventBehaviorResolutionService)
@interface DNDGlobalConfigurationService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDGlobalConfigurationService)
@interface DNDHearingTestService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDHearingTestService)
@interface DNDMeDeviceService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMeDeviceService)
@interface DNDMeDeviceState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMeDeviceState)
@interface DNDMode : NSObject {
	id _identifier;
	id _name;
	id _symbolDescriptor;
	id _symbolImageName;
	id _tintColorName;
}
@end
STUBGEN_CLASS_IMPL(DNDMode)
@interface DNDModeAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertion)
@interface DNDModeAssertionCalendarEventLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionCalendarEventLifetime)
@interface DNDModeAssertionCurrentLocationLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionCurrentLocationLifetime)
@interface DNDModeAssertionDateIntervalLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionDateIntervalLifetime)
@interface DNDModeAssertionDetails : NSObject {
	id _identifier;
	id _lifetime;
	id _modeConfigurationModifiedDate;
	id _modeIdentifier;
	id _reason;
	id _userVisibleEndDate;
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionDetails)
@interface DNDModeAssertionExplicitRegionLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionExplicitRegionLifetime)
@interface DNDModeAssertionInvalidation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionInvalidation)
@interface DNDModeAssertionInvalidationDetails : NSObject {
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionInvalidationDetails)
@interface DNDModeAssertionLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionLifetime)
@interface DNDModeAssertionScheduleLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionScheduleLifetime)
@interface DNDModeAssertionService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionService)
@interface DNDModeAssertionSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionSource)
@interface DNDModeAssertionUserRequestedLifetime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeAssertionUserRequestedLifetime)
@interface DNDModeConfiguration : NSObject {
	id _automaticallyGenerated;
	id _compatibilityVersion;
	id _configuration;
	id _created;
	id _dimsLockScreen;
	id _hasSecureData;
	id _impactsAvailability;
	id _lastModified;
	id _lastModifiedByDeviceID;
	id _lastModifiedByVersion;
	id _mode;
	id _triggers;
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfiguration)
@interface DNDModeConfigurationAppForegroundTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationAppForegroundTrigger)
@interface DNDModeConfigurationDrivingTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationDrivingTrigger)
@interface DNDModeConfigurationGameControllerTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationGameControllerTrigger)
@interface DNDModeConfigurationLocationTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationLocationTrigger)
@interface DNDModeConfigurationMindfulnessTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationMindfulnessTrigger)
@interface DNDModeConfigurationScheduleTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationScheduleTrigger)
@interface DNDModeConfigurationScreenActivityTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationScreenActivityTrigger)
@interface DNDModeConfigurationService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationService)
@interface DNDModeConfigurationSleepingTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationSleepingTrigger)
@interface DNDModeConfigurationSmartTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationSmartTrigger)
@interface DNDModeConfigurationTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationTrigger)
@interface DNDModeConfigurationWorkoutTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeConfigurationWorkoutTrigger)
@interface DNDModeSelectionService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDModeSelectionService)
@interface DNDModeSymbolDescriptor : NSObject {
	id _imageName;
	id _tintColorNames;
	id _tintStyle;
}
@end
STUBGEN_CLASS_IMPL(DNDModeSymbolDescriptor)
@interface DNDMutableAppAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableAppAction)
@interface DNDMutableAppInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableAppInfo)
@interface DNDMutableApplicationConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableApplicationConfiguration)
@interface DNDMutableBehaviorSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableBehaviorSettings)
@interface DNDMutableBypassSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableBypassSettings)
@interface DNDMutableClientEventDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableClientEventDetails)
@interface DNDMutableConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableConfiguration)
@interface DNDMutableContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableContact)
@interface DNDMutableContactHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableContactHandle)
@interface DNDMutableMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableMode)
@interface DNDMutableModeAssertionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableModeAssertionDetails)
@interface DNDMutableModeAssertionInvalidationDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableModeAssertionInvalidationDetails)
@interface DNDMutableModeConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableModeConfiguration)
@interface DNDMutableModeSymbolDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableModeSymbolDescriptor)
@interface DNDMutableScheduleSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableScheduleSettings)
@interface DNDMutableScheduleTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableScheduleTime)
@interface DNDMutableScheduleTimePeriod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableScheduleTimePeriod)
@interface DNDMutableSenderConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableSenderConfiguration)
@interface DNDMutableSystemAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDMutableSystemAction)
@interface DNDNotificationFilterPredicateValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDNotificationFilterPredicateValidator)
@interface DNDRemoteAppConfigurationServiceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDRemoteAppConfigurationServiceConnection)
@interface DNDRemoteAvailabilityServiceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDRemoteAvailabilityServiceConnection)
@interface DNDRemoteServiceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDRemoteServiceConnection)
@interface DNDRequestDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDRequestDetails)
@interface DNDScheduleSettings : NSObject {
	id _bedtimeBehaviorEnabledSetting;
	id _scheduleEnabledSetting;
	id _timePeriod;
}
@end
STUBGEN_CLASS_IMPL(DNDScheduleSettings)
@interface DNDScheduleTime : NSObject {
	id _hour;
	id _minute;
}
@end
STUBGEN_CLASS_IMPL(DNDScheduleTime)
@interface DNDScheduleTimePeriod : NSObject {
	id _endTime;
	id _startTime;
	id _weekdays;
}
@end
STUBGEN_CLASS_IMPL(DNDScheduleTimePeriod)
@interface DNDSenderConfiguration : NSObject {
	id _allowedContactGroups;
	id _allowedContactTypes;
	id _allowedContacts;
	id _deniedContactGroups;
	id _deniedContactTypes;
	id _deniedContacts;
	id _phoneCallBypassSettings;
}
@end
STUBGEN_CLASS_IMPL(DNDSenderConfiguration)
@interface DNDSettingsService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDSettingsService)
@interface DNDState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDState)
@interface DNDStateModeAssertionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDStateModeAssertionMetadata)
@interface DNDStateService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDStateService)
@interface DNDStateUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDStateUpdate)
@interface DNDSystemAction : NSObject {
	id _action;
	id _enabled;
	id _reverseAction;
}
@end
STUBGEN_CLASS_IMPL(DNDSystemAction)
@interface DNDWebApplicationIdentifier : NSObject {
	id _givenName;
	id _webIdentifier;
}
@end
STUBGEN_CLASS_IMPL(DNDWebApplicationIdentifier)
@interface DNDXPCEventObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DNDXPCEventObserver)
