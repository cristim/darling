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

@interface BMEventBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEventBase)
@interface BMAlarmEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMAlarmEvent)
@interface BMAlarmEvent_v2 : BMAlarmEvent {
}
@end
STUBGEN_CLASS_IMPL(BMAlarmEvent_v2)
@interface BMAlarmStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAlarmStream)
@interface BMAlternateTestEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMAlternateTestEvent)
@interface BMAppClipLaunchEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMAppClipLaunchEvent)
@interface BMAppClipLaunchSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppClipLaunchSource)
@interface BMAppClipLaunchStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppClipLaunchStream)
@interface BMAppLaunchEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMAppLaunchEvent)
@interface BMAppLaunchEvent_v11 : BMAppLaunchEvent {
}
@end
STUBGEN_CLASS_IMPL(BMAppLaunchEvent_v11)
@interface BMAppLaunchStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAppLaunchStream)
@interface BMAskToBuyEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMAskToBuyEvent)
@interface BMAskToBuyStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAskToBuyStream)
@interface BMBacklightEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMBacklightEvent)
@interface BMBacklightStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBacklightStream)
@interface BMBiomeScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBiomeScheduler)
@interface BMBiomeSinkScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBiomeSinkScheduler)
@interface BMCarPlayEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMCarPlayEvent)
@interface BMCarPlayStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCarPlayStream)
@interface BMCommunicationSafetyResultEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCommunicationSafetyResultEvent)
@interface BMCommunicationSafetyResultEvent_v2 : BMCommunicationSafetyResultEvent {
}
@end
STUBGEN_CLASS_IMPL(BMCommunicationSafetyResultEvent_v2)
@interface BMCommunicationSafetyResultStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCommunicationSafetyResultStream)
@interface BMCommunicationSafetyResultWithoutImageStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCommunicationSafetyResultWithoutImageStream)
@interface BMComputePublisherClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputePublisherClient)
@interface BMComputePublisherClientDomainConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputePublisherClientDomainConfiguration)
@interface BMComputePublisherServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputePublisherServer)
@interface BMComputePublisherStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputePublisherStorage)
@interface BMComputeSourceClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputeSourceClient)
@interface BMComputeSourceServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputeSourceServer)
@interface BMComputeSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputeSubscription)
@interface BMComputeSubscriptionMarkerManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputeSubscriptionMarkerManager)
@interface BMComputeSubscriptionSubstreamManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputeSubscriptionSubstreamManager)
@interface BMComputeTombstonePropagator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMComputeTombstonePropagator)
@interface BMContentAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContentAttachment)
@interface BMSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSource)
@interface BMStoreSource : BMSource {
	id _writer;
}
@end
STUBGEN_CLASS_IMPL(BMStoreSource)
@interface BMContentSource : BMStoreSource {
}
@end
STUBGEN_CLASS_IMPL(BMContentSource)
@interface BMContentStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContentStream)
@interface BMContextualActionContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualActionContent)
@interface BMContextualActionEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMContextualActionEvent)
@interface BMContextualActionParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualActionParameter)
@interface BMContextualActionsStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMContextualActionsStream)
@interface BMCoreDuetDiscoverabilitySignalsSource : BMSource {
}
@end
STUBGEN_CLASS_IMPL(BMCoreDuetDiscoverabilitySignalsSource)
@interface BMCoreDuetMediaUsageSource : BMSource {
}
@end
STUBGEN_CLASS_IMPL(BMCoreDuetMediaUsageSource)
@interface BMCoreDuetMediaUsageStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCoreDuetMediaUsageStore)
@interface BMCoreDuetStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCoreDuetStream)
@interface BMDKEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDKEvent)
@interface BMDKEventCodec : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDKEventCodec)
@interface BMDKEventStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDKEventStream)
@interface BMDSLStreamPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLStreamPublisher)
@interface BMDaemon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDaemon)
@interface BMDatabasesAccessDaemonDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDatabasesAccessDaemonDelegate)
@interface BMDeviceMetadataEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceMetadataEvent)
@interface BMDeviceMetadataEvent_v1 : BMDeviceMetadataEvent {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceMetadataEvent_v1)
@interface BMDeviceMetadataStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceMetadataStream)
@interface BMDiscoverabilitySignalEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDiscoverabilitySignalEvent)
@interface BMDiscoverabilitySignalStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDiscoverabilitySignalStream)
@interface BMDoNotDisturbWhileDrivingEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMDoNotDisturbWhileDrivingEvent)
@interface BMDoNotDisturbWhileDrivingStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDoNotDisturbWhileDrivingStream)
@interface BMEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEntity)
@interface BMEntityRelationshipEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEntityRelationshipEvent)
@interface BMEntityRelationshipEventUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEntityRelationshipEventUtilities)
@interface BMEntityRelationshipStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEntityRelationshipStream)
@interface BMEventAppAssociatingImplementor : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMEventAppAssociatingImplementor)
@interface BMEventBinarySteppingImplementor : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMEventBinarySteppingImplementor)
@interface BMEventContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMEventContext)
@interface BMEventSession : NSObject {
	id _events;
}
@end
STUBGEN_CLASS_IMPL(BMEventSession)
@interface BMEventTimeElapsingImplementor : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMEventTimeElapsingImplementor)
@interface BMFindMyLocationChangeEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMFindMyLocationChangeEvent)
@interface BMFindMyLocationChangeEvent_v1 : BMFindMyLocationChangeEvent {
}
@end
STUBGEN_CLASS_IMPL(BMFindMyLocationChangeEvent_v1)
@interface BMFindMyLocationChangeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFindMyLocationChangeStream)
@interface BMGameControllerEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMGameControllerEvent)
@interface BMGameControllerStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGameControllerStream)
@interface BMGroupActivitySessionEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMGroupActivitySessionEvent)
@interface BMGroupActivitySessionStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMGroupActivitySessionStream)
@interface BMHealthKitWorkoutEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMHealthKitWorkoutEvent)
@interface BMHealthKitWorkoutEvent_v1 : BMHealthKitWorkoutEvent {
}
@end
STUBGEN_CLASS_IMPL(BMHealthKitWorkoutEvent_v1)
@interface BMHealthKitWorkoutStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHealthKitWorkoutStream)
@interface BMHomeKitClientAccessoryControlEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientAccessoryControlEvent)
@interface BMHomeKitClientAccessoryControlEvent_v1 : BMHomeKitClientAccessoryControlEvent {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientAccessoryControlEvent_v1)
@interface BMHomeKitClientAccessoryControlStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientAccessoryControlStream)
@interface BMHomeKitClientActionSetEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientActionSetEvent)
@interface BMHomeKitClientActionSetStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientActionSetStream)
@interface BMHomeKitClientBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientBase)
@interface BMHomeKitClientMediaAccessoryControlEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientMediaAccessoryControlEvent)
@interface BMHomeKitClientMediaAccessoryControlEvent_v1 : BMHomeKitClientMediaAccessoryControlEvent {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientMediaAccessoryControlEvent_v1)
@interface BMHomeKitClientMediaAccessoryControlStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMHomeKitClientMediaAccessoryControlStream)
@interface BMIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIndex)
@interface BMIndexField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIndexField)
@interface BMIndexRow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIndexRow)
@interface BMIndexRowEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIndexRowEnumerator)
@interface BMIndexSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIndexSearch)
@interface BMInferredModeEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMInferredModeEvent)
@interface BMInferredModeEvent_v2 : BMInferredModeEvent {
}
@end
STUBGEN_CLASS_IMPL(BMInferredModeEvent_v2)
@interface BMInferredModeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMInferredModeStream)
@interface BMIntentEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMIntentEvent)
@interface BMIntentEvent_v12 : BMIntentEvent {
}
@end
STUBGEN_CLASS_IMPL(BMIntentEvent_v12)
@interface BMIntentStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIntentStream)
@interface BMKnowledgeContextMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMKnowledgeContextMapping)
@interface BMKnowledgeContextPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMKnowledgeContextPublisher)
@interface BMLibraryStreamsPruner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMLibraryStreamsPruner)
@interface BMMailContentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMailContentEvent)
@interface BMMailContentStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMMailContentStream)
@interface BMMediaReaction : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMMediaReaction)
@interface BMMediaReactionStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaReactionStream)
@interface BMMediaRendered : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRendered)
@interface BMMediaRenderedMediaAttributes : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRenderedMediaAttributes)
@interface BMMediaRenderedStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaRenderedStream)
@interface BMMediaUsageEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMMediaUsageEvent)
@interface BMMediaUsageStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMediaUsageStream)
@interface BMMessagesContentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesContentEvent)
@interface BMMessagesContentStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMMessagesContentStream)
@interface BMMicroLocationNumDevicesPerTechnology : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationNumDevicesPerTechnology)
@interface BMMicroLocationProbabilityPerLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationProbabilityPerLabel)
@interface BMMicroLocationRestrictedLocalizationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationRestrictedLocalizationEvent)
@interface BMMicroLocationRestrictedLocalizationStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationRestrictedLocalizationStream)
@interface BMMicroLocationTruthTagEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationTruthTagEvent)
@interface BMMicroLocationTruthTagStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMicroLocationTruthTagStream)
@interface BMMindfulnessSessionEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMMindfulnessSessionEvent)
@interface BMMindfulnessSessionEvent_v1 : BMMindfulnessSessionEvent {
}
@end
STUBGEN_CLASS_IMPL(BMMindfulnessSessionEvent_v1)
@interface BMMindfulnessSessionStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMindfulnessSessionStream)
@interface BMNameComponents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNameComponents)
@interface BMNamedHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNamedHandle)
@interface BMNewsArticleViewEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNewsArticleViewEvent)
@interface BMNewsArticleViewStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMNewsArticleViewStream)
@interface BMNotesContentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNotesContentEvent)
@interface BMNotesContentStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMNotesContentStream)
@interface BMNotificationEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMNotificationEvent)
@interface BMNotificationStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNotificationStream)
@interface BMNowPlayingEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMNowPlayingEvent)
@interface BMNowPlayingOutputDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNowPlayingOutputDevice)
@interface BMNowPlayingStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMNowPlayingStream)
@interface BMPBAccessoryState : NSObject {
	id _dataValue;
	id _has;
	id _mediaPropertyType;
	id _numValue;
	id _stringValue;
	id _valueType;
}
@end
STUBGEN_CLASS_IMPL(BMPBAccessoryState)
@interface BMPBAlarmEvent : NSObject {
	id _alarmID;
	id _eventType;
	id _has;
	id _isSleepAlarm;
	id _lastEventType;
}
@end
STUBGEN_CLASS_IMPL(BMPBAlarmEvent)
@interface BMPBAppClipLaunchEvent : NSObject {
	id _appBundleID;
	id _clipBundleID;
	id _fullURL;
	id _launchReason;
	id _referrerBundleID;
	id _referrerURL;
	id _uRLHash;
	id _webAppBundleID;
}
@end
STUBGEN_CLASS_IMPL(BMPBAppClipLaunchEvent)
@interface BMPBAppLaunchEvent : NSObject {
	id _absoluteTimestamp;
	id _bundleID;
	id _duration;
	id _exactVersionString;
	id _extensionHostID;
	id _has;
	id _launchReason;
	id _launchType;
	id _parentBundleID;
	id _shortVersionString;
	id _starting;
}
@end
STUBGEN_CLASS_IMPL(BMPBAppLaunchEvent)
@interface BMPBAskToBuyEvent : NSObject {
	id _actionUserID;
	id _ageRating;
	id _eventTime;
	id _has;
	id _isActionUserDevice;
	id _itemDescription;
	id _itemLocalizedPrice;
	id _itemTitle;
	id _productType;
	id _requestID;
	id _starRating;
	id _status;
	id _storeLink;
	id _thumbnailPath;
	id _userID;
}
@end
STUBGEN_CLASS_IMPL(BMPBAskToBuyEvent)
@interface BMPBAttributeEntry : NSObject {
	id _key;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(BMPBAttributeEntry)
@interface BMPBBacklightEvent : NSObject {
	id _absoluteTimestamp;
	id _backlightLevel;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(BMPBBacklightEvent)
@interface BMPBCarPlayEvent : NSObject {
	id _has;
	id _isStart;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(BMPBCarPlayEvent)
@interface BMPBCommunicationSafetyResultEvent : NSObject {
	id _absoluteTimestamp;
	id _childId;
	id _communicationSafetyResultContentType;
	id _communicationSafetyResultEventDirection;
	id _communicationSafetyResultEventType;
	id _contactHandles;
	id _contentId;
	id _contentURL;
	id _conversationId;
	id _conversationURL;
	id _deviceId;
	id _has;
	id _imageData;
	id _senderHandle;
	id _sourceBundleId;
}
@end
STUBGEN_CLASS_IMPL(BMPBCommunicationSafetyResultEvent)
@interface BMPBContentAttachment : NSObject {
	id _filename;
	id _path;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(BMPBContentAttachment)
@interface BMPBContextualActionEvent : NSObject {
	id _actionName;
	id _appName;
	id _contents;
	id _identifier;
	id _parameters;
}
@end
STUBGEN_CLASS_IMPL(BMPBContextualActionEvent)
@interface BMPBDKEvent : NSObject {
	id _dkEvent;
}
@end
STUBGEN_CLASS_IMPL(BMPBDKEvent)
@interface BMPBDeviceMetadataEvent : NSObject {
	id _build;
	id _has;
	id _name;
	id _platform;
	id _rapidSecurityResponsePreReboot;
	id _supplementalBuild;
}
@end
STUBGEN_CLASS_IMPL(BMPBDeviceMetadataEvent)
@interface BMPBDoNotDisturbWhileDrivingEvent : NSObject {
	id _has;
	id _isStart;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(BMPBDoNotDisturbWhileDrivingEvent)
@interface BMPBEntity : NSObject {
	id _entityType;
	id _has;
	id _personEntity;
	id _topicEntity;
}
@end
STUBGEN_CLASS_IMPL(BMPBEntity)
@interface BMPBEntityRelationshipEvent : NSObject {
	id _attributes;
	id _clientId;
	id _relationship;
	id _sourceEntity;
	id _sourceId;
	id _targetEntity;
}
@end
STUBGEN_CLASS_IMPL(BMPBEntityRelationshipEvent)
@interface BMPBFindMyLocationChangeEvent : NSObject {
	id _activityState;
	id _has;
	id _idsHandle;
	id _latitude;
	id _locationChangeType;
	id _longitude;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(BMPBFindMyLocationChangeEvent)
@interface BMPBGameControllerEvent : NSObject {
	id _has;
	id _isControllerConnected;
	id _numberOfControllersConnected;
}
@end
STUBGEN_CLASS_IMPL(BMPBGameControllerEvent)
@interface BMPBGroupActivitySessionEvent : NSObject {
	id _activityId;
	id _activitySessionId;
	id _experienceType;
	id _has;
	id _isActive;
	id _memberHandles;
	id _messagesChatGuid;
	id _participantHandles;
	id _sourceBundleId;
}
@end
STUBGEN_CLASS_IMPL(BMPBGroupActivitySessionEvent)
@interface BMPBHealthKitWorkoutEvent : NSObject {
	id _activityType;
	id _activityUUID;
	id _eventType;
	id _has;
	id _isFirstPartyDonation;
	id _isIndoor;
	id _isUpdate;
}
@end
STUBGEN_CLASS_IMPL(BMPBHealthKitWorkoutEvent)
@interface BMPBHomeKitClientAccessoryControlEvent : NSObject {
	id _accessoryName;
	id _accessoryState;
	id _accessoryUniqueIdentifier;
	id _base;
	id _characteristicType;
	id _homeName;
	id _roomName;
	id _roomUniqueIdentifier;
	id _serviceGroupName;
	id _serviceGroupUniqueIdentifier;
	id _serviceName;
	id _serviceType;
	id _serviceUniqueIdentifier;
	id _zoneNames;
	id _zoneUniqueIdentifiers;
}
@end
STUBGEN_CLASS_IMPL(BMPBHomeKitClientAccessoryControlEvent)
@interface BMPBHomeKitClientActionSetEvent : NSObject {
	id _actionSetName;
	id _actionSetType;
	id _actionSetUniqueIdentifier;
	id _associatedAccessoryUniqueIdentifiers;
	id _base;
	id _homeName;
}
@end
STUBGEN_CLASS_IMPL(BMPBHomeKitClientActionSetEvent)
@interface BMPBHomeKitClientBase : NSObject {
	id _absoluteTimestamp;
	id _clientName;
	id _duration;
	id _eventCorrelationIdentifier;
	id _has;
	id _homeOccupancy;
	id _homeUniqueIdentifier;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(BMPBHomeKitClientBase)
@interface BMPBHomeKitClientMediaAccessoryControlEvent : NSObject {
	id _accessoryMediaRouteIdentifier;
	id _accessoryName;
	id _accessoryStates;
	id _accessoryUniqueIdentifier;
	id _base;
	id _homeName;
	id _roomName;
	id _roomUniqueIdentifier;
	id _zoneNames;
	id _zoneUniqueIdentifiers;
}
@end
STUBGEN_CLASS_IMPL(BMPBHomeKitClientMediaAccessoryControlEvent)
@interface BMPBInferredModeEvent : NSObject {
	id _absoluteTimestamp;
	id _confidenceScore;
	id _has;
	id _isAutomationEnabled;
	id _isStart;
	id _modeIdentifier;
	id _modeType;
	id _origin;
	id _originAnchorType;
	id _originBundleId;
	id _serializedTriggers;
	id _shouldSuggestTriggers;
	id _uiLocation;
	id _userModeName;
	id _uuid;
}
@end
STUBGEN_CLASS_IMPL(BMPBInferredModeEvent)
@interface BMPBIntentEvent : NSObject {
	id _absoluteTimestamp;
	id _bundleID;
	id _donatedBySiri;
	id _groupIdentifier;
	id _has;
	id _intentClass;
	id _intentHandlingStatus;
	id _intentType;
	id _intentVerb;
	id _interaction;
	id _interactionDirection;
	id _itemID;
	id _sourceId;
}
@end
STUBGEN_CLASS_IMPL(BMPBIntentEvent)
@interface BMPBMailContentEvent : NSObject {
	id _absoluteTimestamp;
	id _accountHandles;
	id _accountIdentifier;
	id _accountType;
	id _attachments;
	id _bcc;
	id _bccHandles;
	id _cc;
	id _ccHandles;
	id _contentProtection;
	id _conversationId;
	id _dateReceived;
	id _domainId;
	id _from;
	id _fromHandle;
	id _has;
	id _headers;
	id _htmlContent;
	id _htmlContentData;
	id _isFlagged;
	id _isFromMe;
	id _isFullyDownloaded;
	id _isJunk;
	id _isNew;
	id _isRead;
	id _isTwoFactorCode;
	id _isVIP;
	id _listId;
	id _mailCategories;
	id _mailboxIdentifiers;
	id _messageIdentifier;
	id _personaId;
	id _replyTo;
	id _securityMethod;
	id _subject;
	id _textContent;
	id _to;
	id _toHandles;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBMailContentEvent)
@interface BMPBMailContentEventFilteringSubset : NSObject {
	id _domainId;
	id _personaId;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBMailContentEventFilteringSubset)
@interface BMPBMailContentHeaderEntry : NSObject {
	id _key;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(BMPBMailContentHeaderEntry)
@interface BMPBMessagesContentEvent : NSObject {
	id _absoluteTimestamp;
	id _accountHandles;
	id _accountIdentifier;
	id _accountType;
	id _attachment;
	id _attachmentURL;
	id _author;
	id _content;
	id _contentProtection;
	id _conversationId;
	id _conversationUUID;
	id _domainId;
	id _fromHandle;
	id _has;
	id _isBusinessChat;
	id _isFromMe;
	id _isGroupThread;
	id _isJunk;
	id _isKnownSender;
	id _isNew;
	id _isPinned;
	id _isRead;
	id _isTwoFactorCode;
	id _messageEffect;
	id _messageType;
	id _messagesService;
	id _personaId;
	id _recipients;
	id _suggestedNickname;
	id _suggestedPhotoPath;
	id _tapbackAssociatedMessageID;
	id _tapbackType;
	id _toHandles;
	id _uniqueId;
	id _url;
}
@end
STUBGEN_CLASS_IMPL(BMPBMessagesContentEvent)
@interface BMPBMicroLocationRestrictedLocalizationEvent : NSObject {
	id _absoluteTimeStamp;
	id _clientBundleId;
	id _has;
	id _maxProbability;
	id _maxProbabilityLabel;
	id _numDevicesVectors;
	id _probabilityVectors;
}
@end
STUBGEN_CLASS_IMPL(BMPBMicroLocationRestrictedLocalizationEvent)
@interface BMPBMicroLocationTruthTagEvent : NSObject {
	id _absoluteTimestamp;
	id _clientBundleId;
	id _has;
	id _recordingRequestIdentifier;
	id _truthTagIdentifier;
}
@end
STUBGEN_CLASS_IMPL(BMPBMicroLocationTruthTagEvent)
@interface BMPBMindfulnessSessionEvent : NSObject {
	id _has;
	id _sessionType;
	id _stateType;
}
@end
STUBGEN_CLASS_IMPL(BMPBMindfulnessSessionEvent)
@interface BMPBNameComponents : NSObject {
	id _familyName;
	id _givenName;
	id _middleName;
	id _namePrefix;
	id _nameSuffix;
	id _nickname;
	id _previousFamilyName;
}
@end
STUBGEN_CLASS_IMPL(BMPBNameComponents)
@interface BMPBNamedHandle : NSObject {
	id _contactIdentifier;
	id _handle;
	id _handleType;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(BMPBNamedHandle)
@interface BMPBNewsArticleViewEvent : NSObject {
	id _absoluteTimestamp;
	id _content;
	id _contentProtection;
	id _domainId;
	id _has;
	id _personaId;
	id _publication;
	id _summary;
	id _title;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBNewsArticleViewEvent)
@interface BMPBNotesContentEvent : NSObject {
	id _absoluteTimestamp;
	id _content;
	id _contentProtection;
	id _domainId;
	id _has;
	id _personaId;
	id _title;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBNotesContentEvent)
@interface BMPBNotificationEvent : NSObject {
	id _absoluteTimestamp;
	id _badge;
	id _body;
	id _bundleID;
	id _categoryID;
	id _contactIDs;
	id _deviceID;
	id _has;
	id _isGroupMessage;
	id _notificationID;
	id _sectionID;
	id _subtitle;
	id _threadID;
	id _title;
	id _uniqueID;
	id _usageType;
}
@end
STUBGEN_CLASS_IMPL(BMPBNotificationEvent)
@interface BMPBNowPlayingEvent : NSObject {
	id _absoluteTimestamp;
	id _album;
	id _artist;
	id _bundleId;
	id _duration;
	id _elapsed;
	id _genre;
	id _groupIdentifier;
	id _has;
	id _iTunesAlbumIdentifier;
	id _iTunesArtistIdentifier;
	id _iTunesStoreIdentifier;
	id _iTunesSubscriptionIdentifier;
	id _isAirPlayVideo;
	id _isRemoteControl;
	id _itemMediaSubtype;
	id _itemMediaType;
	id _mediaType;
	id _outputDevices;
	id _playbackState;
	id _title;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBNowPlayingEvent)
@interface BMPBNowPlayingOutputDevice : NSObject {
	id _has;
	id _outputDeviceId;
	id _outputDeviceSubType;
	id _outputDeviceType;
}
@end
STUBGEN_CLASS_IMPL(BMPBNowPlayingOutputDevice)
@interface BMPBNumDevicesPerTechnology : NSObject {
	id _has;
	id _number;
	id _technologyString;
}
@end
STUBGEN_CLASS_IMPL(BMPBNumDevicesPerTechnology)
@interface BMPBPOICategoryEvent : NSObject {
	id _has;
	id _poiCategory;
	id _rank;
	id _timeIntervalSince1970;
}
@end
STUBGEN_CLASS_IMPL(BMPBPOICategoryEvent)
@interface BMPBParsecSearchEngagementEvent : NSObject {
	id _absoluteTimestamp;
	id _completedQuery;
	id _contentProtection;
	id _domainId;
	id _entities;
	id _has;
	id _personaId;
	id _resultId;
	id _uniqueId;
	id _userInput;
}
@end
STUBGEN_CLASS_IMPL(BMPBParsecSearchEngagementEvent)
@interface BMPBParsecSearchEntity : NSObject {
	id _category;
	id _has;
	id _name;
	id _probabilityScore;
	id _topics;
}
@end
STUBGEN_CLASS_IMPL(BMPBParsecSearchEntity)
@interface BMPBParsecSearchTopic : NSObject {
	id _has;
	id _identifier;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(BMPBParsecSearchTopic)
@interface BMPBPersonEntity : NSObject {
	id _addresses;
	id _attributes;
	id _contactId;
	id _customId;
	id _emailAddresses;
	id _names;
	id _phoneNumbers;
	id _socialMediaHandles;
}
@end
STUBGEN_CLASS_IMPL(BMPBPersonEntity)
@interface BMPBPersonName : NSObject {
	id _name;
	id _nameComponents;
}
@end
STUBGEN_CLASS_IMPL(BMPBPersonName)
@interface BMPBPhotosKnowledgeGraphEnrichmentEntity : NSObject {
	id _category;
	id _has;
	id _language;
	id _name;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(BMPBPhotosKnowledgeGraphEnrichmentEntity)
@interface BMPBPhotosKnowledgeGraphEnrichmentEvent : NSObject {
	id _absoluteTimestamp;
	id _contentProtection;
	id _entities;
	id _has;
	id _locations;
	id _personaId;
	id _topics;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBPhotosKnowledgeGraphEnrichmentEvent)
@interface BMPBPhotosKnowledgeGraphEnrichmentLocation : NSObject {
	id _city;
	id _country;
	id _encodedLocation;
	id _state;
	id _street;
}
@end
STUBGEN_CLASS_IMPL(BMPBPhotosKnowledgeGraphEnrichmentLocation)
@interface BMPBPhotosKnowledgeGraphEnrichmentTopic : NSObject {
	id _has;
	id _identifier;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(BMPBPhotosKnowledgeGraphEnrichmentTopic)
@interface BMPBPhotosPhotoViewEvent : NSObject {
	id _absoluteTimestamp;
	id _contentProtection;
	id _has;
	id _locations;
	id _personaId;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBPhotosPhotoViewEvent)
@interface BMPBProbabilityPerLabel : NSObject {
	id _has;
	id _label;
	id _probability;
}
@end
STUBGEN_CLASS_IMPL(BMPBProbabilityPerLabel)
@interface BMPBRankableSocialHighlight : NSObject {
	id _applicationIdentifiers;
	id _attributionIdentifier;
	id _batchIdentifier;
	id _calculatedFeatures;
	id _clientIdentifier;
	id _clientVariant;
	id _contentCreationSecondsSinceReferenceDate;
	id _displayName;
	id _domainIdentifier;
	id _groupPhotoPathDigest;
	id _has;
	id _highlightIdentifier;
	id _highlightType;
	id _isConversationAutoDonating;
	id _isPrimary;
	id _originatingDeviceId;
	id _rank;
	id _rankingSecondsSinceReferenceDate;
	id _resolvedUrl;
	id _resourceUrl;
	id _score;
	id _sender;
	id _sourceBundleId;
	id _syndicationSecondsSinceReferenceDate;
}
@end
STUBGEN_CLASS_IMPL(BMPBRankableSocialHighlight)
@interface BMPBReadMessageEvent : NSObject {
	id _has;
	id _idsHandle;
	id _markedUnread;
}
@end
STUBGEN_CLASS_IMPL(BMPBReadMessageEvent)
@interface BMPBRemindersContentEvent : NSObject {
	id _absoluteTimestamp;
	id _completionDateTimestamp;
	id _contentProtection;
	id _domainId;
	id _dueDateTimestamp;
	id _has;
	id _isAllDay;
	id _notes;
	id _personaId;
	id _priority;
	id _title;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBRemindersContentEvent)
@interface BMPBSafariPageViewEvent : NSObject {
	id _absoluteTimestamp;
	id _content;
	id _contentIsReaderText;
	id _contentProtection;
	id _domainId;
	id _has;
	id _personaId;
	id _title;
	id _uniqueId;
	id _url;
}
@end
STUBGEN_CLASS_IMPL(BMPBSafariPageViewEvent)
@interface BMPBSchoolTimeEvent : NSObject {
	id _has;
	id _reason;
	id _starting;
}
@end
STUBGEN_CLASS_IMPL(BMPBSchoolTimeEvent)
@interface BMPBScreenRecordingEvent : NSObject {
	id _has;
	id _isStart;
}
@end
STUBGEN_CLASS_IMPL(BMPBScreenRecordingEvent)
@interface BMPBScreenSharingEvent : NSObject {
	id _has;
	id _isStart;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(BMPBScreenSharingEvent)
@interface BMPBScreenTimeRequestEvent : NSObject {
	id _approvalTime;
	id _bundleID;
	id _eventTime;
	id _has;
	id _isActionUserDevice;
	id _kind;
	id _requestID;
	id _requesterDSID;
	id _responderDSID;
	id _status;
	id _websitePath;
}
@end
STUBGEN_CLASS_IMPL(BMPBScreenTimeRequestEvent)
@interface BMPBSemanticLocationEvent : NSObject {
	id _has;
	id _loiIdentifier;
	id _placeType;
	id _starting;
	id _userSpecificPlaceType;
}
@end
STUBGEN_CLASS_IMPL(BMPBSemanticLocationEvent)
@interface BMPBSiriDictationEvent : NSObject {
	id _absoluteTimestamp;
	id _correctedText;
	id _has;
	id _recognizedText;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriDictationEvent)
@interface BMPBSiriExecutionEvent : NSObject {
	id _absoluteTimestamp;
	id _appBundleId;
	id _has;
	id _intentName;
	id _interactionId;
	id _slotValue;
	id _statusReason;
	id _taskId;
	id _taskStep;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriExecutionEvent)
@interface BMPBSiriInferredHelpfulnessEvent : NSObject {
	id _absoluteTimestamp;
	id _has;
	id _inferredHelpfulnessScore;
	id _modelID;
	id _restatementScore;
	id _turnID;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriInferredHelpfulnessEvent)
@interface BMPBSiriIntentEvent : NSObject {
	id _eventData;
	id _eventType;
	id _intentId;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriIntentEvent)
@interface BMPBSiriPrivateLearningSELFEvent : NSObject {
	id _absoluteTimestamp;
	id _eventData;
	id _has;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriPrivateLearningSELFEvent)
@interface BMPBSiriQueryEvent : NSObject {
	id _absoluteTimestamp;
	id _contentProtection;
	id _has;
	id _personaId;
	id _query;
	id _results;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriQueryEvent)
@interface BMPBSiriQueryResult : NSObject {
	id _confidence;
	id _domain;
	id _has;
	id _qid;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriQueryResult)
@interface BMPBSiriUIEvent : NSObject {
	id _absoluteTimestamp;
	id _dismissalReason;
	id _has;
	id _sessionID;
	id _starting;
	id _uuid;
	id _viewMode;
}
@end
STUBGEN_CLASS_IMPL(BMPBSiriUIEvent)
@interface BMPBSleepModeEvent : NSObject {
	id _expectedEndDate;
	id _has;
	id _sleepModeChangeReason;
	id _sleepModeState;
}
@end
STUBGEN_CLASS_IMPL(BMPBSleepModeEvent)
@interface BMPBSocialHighlightContact : NSObject {
	id _handle;
	id _has;
	id _isMe;
	id _isSignificant;
}
@end
STUBGEN_CLASS_IMPL(BMPBSocialHighlightContact)
@interface BMPBSocialHighlightFeature : NSObject {
	id _has;
	id _name;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(BMPBSocialHighlightFeature)
@interface BMPBSocialHighlightFeedbackEvent : NSObject {
	id _clientIdentifier;
	id _clientVariant;
	id _feedbackCreationSecondsSinceReferenceDate;
	id _feedbackType;
	id _has;
	id _highlight;
}
@end
STUBGEN_CLASS_IMPL(BMPBSocialHighlightFeedbackEvent)
@interface BMPBSocialMediaHandle : NSObject {
	id _bundleId;
	id _handle;
}
@end
STUBGEN_CLASS_IMPL(BMPBSocialMediaHandle)
@interface BMPBSoundDetectionEvent : NSObject {
	id _absoluteTimestamp;
	id _has;
	id _name;
	id _soundDetectionType;
}
@end
STUBGEN_CLASS_IMPL(BMPBSoundDetectionEvent)
@interface BMPBTextInputSessionEvent : NSObject {
	id _bundleID;
	id _duration;
	id _has;
	id _sessionID;
	id _sessionType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(BMPBTextInputSessionEvent)
@interface BMPBThirdPartyAppContentEvent : NSObject {
	id _absoluteTimestamp;
	id _bundleId;
	id _comment;
	id _content;
	id _contentProtection;
	id _desc;
	id _domainId;
	id _has;
	id _personaId;
	id _title;
	id _uniqueId;
}
@end
STUBGEN_CLASS_IMPL(BMPBThirdPartyAppContentEvent)
@interface BMPBTopicEntity : NSObject {
	id _attributes;
	id _displayName;
	id _topicId;
}
@end
STUBGEN_CLASS_IMPL(BMPBTopicEntity)
@interface BMPBUserActivityMetadataEvent : NSObject {
	id _absoluteTimestamp;
	id _activityType;
	id _associatedBundleId;
	id _associatedURLString;
	id _has;
	id _hasAssociatedImageRepresentation;
	id _modeIdentifier;
	id _title;
	id _topics;
	id _userActivityData;
	id _uuid;
}
@end
STUBGEN_CLASS_IMPL(BMPBUserActivityMetadataEvent)
@interface BMPBUserActivityMetadataTopic : NSObject {
	id _title;
	id _topicIdentifier;
}
@end
STUBGEN_CLASS_IMPL(BMPBUserActivityMetadataTopic)
@interface BMPBUserFocusActivityEvent : NSObject {
	id _clientID;
	id _has;
	id _isStart;
	id _mode;
}
@end
STUBGEN_CLASS_IMPL(BMPBUserFocusActivityEvent)
@interface BMPBUserFocusComputedModeEvent : NSObject {
	id _has;
	id _mode;
	id _modeSemanticType;
	id _modeUpdateReason;
	id _modeUpdateSource;
	id _semanticModeIdentifier;
	id _starting;
}
@end
STUBGEN_CLASS_IMPL(BMPBUserFocusComputedModeEvent)
@interface BMPBUserProofingEvent : NSObject {
	id _absoluteTimestamp;
	id _age;
	id _deviceLanguage;
	id _ethnicity;
	id _gender;
	id _gestureAssessment;
	id _has;
	id _issuer;
	id _livenessAssessment;
	id _proofingDecision;
	id _skinTone;
}
@end
STUBGEN_CLASS_IMPL(BMPBUserProofingEvent)
@interface BMPBUserStatusChangeEvent : NSObject {
	id _idsHandle;
	id _idsHandles;
	id _statusChangeType;
}
@end
STUBGEN_CLASS_IMPL(BMPBUserStatusChangeEvent)
@interface BMPBWorkoutEvent : NSObject {
	id _has;
	id _starting;
}
@end
STUBGEN_CLASS_IMPL(BMPBWorkoutEvent)
@interface BMPOICategoryEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMPOICategoryEvent)
@interface BMPOICategoryStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPOICategoryStream)
@interface BMPairedEventSession : BMEventSession {
}
@end
STUBGEN_CLASS_IMPL(BMPairedEventSession)
@interface BMParsecSearchEngagementEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMParsecSearchEngagementEvent)
@interface BMParsecSearchEngagementStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMParsecSearchEngagementStream)
@interface BMParsecSearchEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMParsecSearchEntity)
@interface BMParsecSearchTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMParsecSearchTopic)
@interface BMPendingWrite : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPendingWrite)
@interface BMPersonEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonEntity)
@interface BMPersonName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonName)
@interface BMPhotosKnowledgeGraphEnrichmentEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosKnowledgeGraphEnrichmentEntity)
@interface BMPhotosKnowledgeGraphEnrichmentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosKnowledgeGraphEnrichmentEvent)
@interface BMPhotosKnowledgeGraphEnrichmentLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosKnowledgeGraphEnrichmentLocation)
@interface BMPhotosKnowledgeGraphEnrichmentStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosKnowledgeGraphEnrichmentStream)
@interface BMPhotosKnowledgeGraphEnrichmentTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosKnowledgeGraphEnrichmentTopic)
@interface BMPhotosPhotoViewEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosPhotoViewEvent)
@interface BMPhotosPhotoViewStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMPhotosPhotoViewStream)
@interface BMPostSiriEngagementEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMPostSiriEngagementEvent)
@interface BMPostSiriEngagementEventSignal : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMPostSiriEngagementEventSignal)
@interface BMPostSiriEngagementEventSignalContent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMPostSiriEngagementEventSignalContent)
@interface BMPostSiriEngagementEventSignalDeltaEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMPostSiriEngagementEventSignalDeltaEvent)
@interface BMPostSiriEngagementStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPostSiriEngagementStream)
@interface BMPropertyDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPropertyDefinition)
@interface BMProtoField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMProtoField)
@interface BMPruner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPruner)
@interface BMPublisherOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPublisherOptions)
@interface BMPublisherVirtualTableCursor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPublisherVirtualTableCursor)
@interface BMPublishers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPublishers)
@interface BMRankableSocialHighlight : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMRankableSocialHighlight)
@interface BMReadMessageEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMReadMessageEvent)
@interface BMReadMessageStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMReadMessageStream)
@interface BMRemindersContentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMRemindersContentEvent)
@interface BMRemindersContentStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMRemindersContentStream)
@interface BMRestrictedStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMRestrictedStream)
@interface BMSQLColumn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSQLColumn)
@interface BMSQLColumnAccessSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSQLColumnAccessSet)
@interface BMSQLDatabase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSQLDatabase)
@interface BMSQLEventMetadataColumn : BMSQLColumn {
}
@end
STUBGEN_CLASS_IMPL(BMSQLEventMetadataColumn)
@interface BMSQLJSONColumn : BMSQLColumn {
}
@end
STUBGEN_CLASS_IMPL(BMSQLJSONColumn)
@interface BMSQLProtoColumn : BMSQLColumn {
}
@end
STUBGEN_CLASS_IMPL(BMSQLProtoColumn)
@interface BMSQLProtoUDFs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSQLProtoUDFs)
@interface BMSQLResultSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSQLResultSet)
@interface BMSQLSchema : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSQLSchema)
@interface BMSafariPageViewEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSafariPageViewEvent)
@interface BMSafariPageViewStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMSafariPageViewStream)
@interface BMSchoolTimeEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSchoolTimeEvent)
@interface BMSchoolTimeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSchoolTimeStream)
@interface BMScreenRecordingEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMScreenRecordingEvent)
@interface BMScreenRecordingStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenRecordingStream)
@interface BMScreenSharingEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMScreenSharingEvent)
@interface BMScreenSharingEvent_v2 : BMScreenSharingEvent {
}
@end
STUBGEN_CLASS_IMPL(BMScreenSharingEvent_v2)
@interface BMScreenSharingStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenSharingStream)
@interface BMScreenTimeRequestEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMScreenTimeRequestEvent)
@interface BMScreenTimeRequestStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMScreenTimeRequestStream)
@interface BMSemanticLocationEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSemanticLocationEvent)
@interface BMSemanticLocationEvent_v1 : BMSemanticLocationEvent {
}
@end
STUBGEN_CLASS_IMPL(BMSemanticLocationEvent_v1)
@interface BMSemanticLocationStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSemanticLocationStream)
@interface BMSharedPublishers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSharedPublishers)
@interface BMSimpleKeyValueStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSimpleKeyValueStorage)
@interface BMSiriDictationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriDictationEvent)
@interface BMSiriDictationStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriDictationStream)
@interface BMSiriExecutionEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSiriExecutionEvent)
@interface BMSiriExecutionEvent_v3 : BMSiriExecutionEvent {
}
@end
STUBGEN_CLASS_IMPL(BMSiriExecutionEvent_v3)
@interface BMSiriExecutionStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriExecutionStream)
@interface BMSiriInferredHelpfulnessEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriInferredHelpfulnessEvent)
@interface BMSiriInferredHelpfulnessStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriInferredHelpfulnessStream)
@interface BMSiriIntentEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSiriIntentEvent)
@interface BMSiriIntentEventsStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriIntentEventsStream)
@interface BMSiriPrivateLearningSELFEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPrivateLearningSELFEvent)
@interface BMSiriPrivateLearningSELFEventStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriPrivateLearningSELFEventStream)
@interface BMSiriQueryEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriQueryEvent)
@interface BMSiriQueryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriQueryResult)
@interface BMSiriQueryStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMSiriQueryStream)
@interface BMSiriUIEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUIEvent)
@interface BMSiriUIStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSiriUIStream)
@interface BMSleepModeEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSleepModeEvent)
@interface BMSleepModeEvent_v3 : BMSleepModeEvent {
}
@end
STUBGEN_CLASS_IMPL(BMSleepModeEvent_v3)
@interface BMSleepModeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSleepModeStream)
@interface BMSocialHighlightContact : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSocialHighlightContact)
@interface BMSocialHighlightFeedbackEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSocialHighlightFeedbackEvent)
@interface BMSocialHighlightFeedbackEvent_v4 : BMSocialHighlightFeedbackEvent {
}
@end
STUBGEN_CLASS_IMPL(BMSocialHighlightFeedbackEvent_v4)
@interface BMSocialHighlightFeedbackStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSocialHighlightFeedbackStream)
@interface BMSocialMediaHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSocialMediaHandle)
@interface BMSoundDetectionEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMSoundDetectionEvent)
@interface BMSoundDetectionStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSoundDetectionStream)
@interface BMStorePublisherManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStorePublisherManager)
@interface BMStorePublisherManagerProtectedState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStorePublisherManagerProtectedState)
@interface BMStoreStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreStream)
@interface BMStoreStreamPruningBridge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreStreamPruningBridge)
@interface BMStoreValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreValidator)
@interface BMStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStream)
@interface BMStreamBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamBase)
@interface BMStreamBuiltinPruningTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamBuiltinPruningTrigger)
@interface BMStreamConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamConfiguration)
@interface BMStreamInternalMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamInternalMetadata)
@interface BMStreamSyncPlatformPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamSyncPlatformPolicy)
@interface BMStreamSyncPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamSyncPolicy)
@interface BMStreamVirtualTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamVirtualTable)
@interface BMStreams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreams)
@interface BMTestEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMTestEvent)
@interface BMTestStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTestStream)
@interface BMTextInputSessionEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMTextInputSessionEvent)
@interface BMTextInputSessionEvent_v1 : BMTextInputSessionEvent {
}
@end
STUBGEN_CLASS_IMPL(BMTextInputSessionEvent_v1)
@interface BMTextInputSessionStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTextInputSessionStream)
@interface BMThirdPartyAppContentEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMThirdPartyAppContentEvent)
@interface BMThirdPartyAppContentStream : BMContentStream {
}
@end
STUBGEN_CLASS_IMPL(BMThirdPartyAppContentStream)
@interface BMTopicEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTopicEntity)
@interface BMUserActivityMetadataEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserActivityMetadataEvent)
@interface BMUserActivityMetadataStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserActivityMetadataStream)
@interface BMUserActivityMetadataTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserActivityMetadataTopic)
@interface BMUserFocusActivityEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusActivityEvent)
@interface BMUserFocusActivityStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusActivityStream)
@interface BMUserFocusComputedModeEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusComputedModeEvent)
@interface BMUserFocusComputedModeEvent_v2 : BMUserFocusComputedModeEvent {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusComputedModeEvent_v2)
@interface BMUserFocusComputedModeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserFocusComputedModeStream)
@interface BMUserProofingEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserProofingEvent)
@interface BMUserProofingStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserProofingStream)
@interface BMUserStatusChangeEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMUserStatusChangeEvent)
@interface BMUserStatusChangeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMUserStatusChangeStream)
@interface BMWorkoutEvent : BMEventBase {
}
@end
STUBGEN_CLASS_IMPL(BMWorkoutEvent)
@interface BPSBiomeStorePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSBiomeStorePublisher)
@interface BPSKnowledgeStorePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSKnowledgeStorePublisher)
@interface _BMBiomeXPCSchedulerInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMBiomeXPCSchedulerInner)
@interface _BMCancellableClientSubscriber : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMCancellableClientSubscriber)
@interface _BMCommunicationSafetyResultWithoutImageEvent : BMCommunicationSafetyResultEvent {
}
@end
STUBGEN_CLASS_IMPL(_BMCommunicationSafetyResultWithoutImageEvent)
@interface _BMCommunicationSafetyResultWithoutImageEvent_v2 : BMCommunicationSafetyResultEvent_v2 {
}
@end
STUBGEN_CLASS_IMPL(_BMCommunicationSafetyResultWithoutImageEvent_v2)
@interface _BMDKEventCodec_BMPBDKEvent : BMDKEventCodec {
}
@end
STUBGEN_CLASS_IMPL(_BMDKEventCodec_BMPBDKEvent)
@interface _BMDKEventCodec_DKPREvent : BMDKEventCodec {
}
@end
STUBGEN_CLASS_IMPL(_BMDKEventCodec_DKPREvent)
@interface _BMLibraryNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMLibraryNode)
@interface _BMLibraryAndInternalLibraryNode : _BMLibraryNode {
}
@end
STUBGEN_CLASS_IMPL(_BMLibraryAndInternalLibraryNode)
@interface _BPSInnerBiomeSubscription : NSObject {
	id _enumerator;
}
@end
STUBGEN_CLASS_IMPL(_BPSInnerBiomeSubscription)
@interface _BPSInnerKnowledgeSubscription : NSObject {
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSInnerKnowledgeSubscription)
@interface _TtC12BiomeStreams21BMDatabaseInitializer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeStreams21BMDatabaseInitializer)
@interface _TtC12BiomeStreams23BMPoirotSchematizerShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12BiomeStreams23BMPoirotSchematizerShim)
