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

@interface IDSAPSUserPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAPSUserPayload)
@interface IDSAWDLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAWDLogger)
@interface IDSAWDLogging : NSObject {
	id _AWDServerConnection;
	id _queue;
}
@end
STUBGEN_CLASS_IMPL(IDSAWDLogging)
@interface IDSAccountIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAccountIdentity)
@interface IDSAuthenticationCertificate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAuthenticationCertificate)
@interface IDSAuthenticationCertificateSignature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAuthenticationCertificateSignature)
@interface IDSAutoBugCapture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAutoBugCapture)
@interface IDSBaseMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBaseMessage)
@interface IDSBaseMessageSigningData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBaseMessageSigningData)
@interface IDSBaseSocketPairConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBaseSocketPairConnection)
@interface IDSBassHarborCheckInMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBassHarborCheckInMetric)
@interface IDSBatchMessageProcessedContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBatchMessageProcessedContext)
@interface IDSBlastDoorConnectionHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBlastDoorConnectionHelper)
@interface IDSBlastDoorMessageContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBlastDoorMessageContext)
@interface IDSCAOperationPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCAOperationPublisher)
@interface IDSCTAdapter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCTAdapter)
@interface IDSCTPNR : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCTPNR)
@interface IDSCTPNRInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCTPNRInfo)
@interface IDSCTPNRValidationMechanism : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCTPNRValidationMechanism)
@interface IDSCacheClearRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCacheClearRequest)
@interface IDSCacheClearRequestContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCacheClearRequestContext)
@interface IDSCachedQueryCompletionMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCachedQueryCompletionMetric)
@interface IDSCancelMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCancelMessage)
@interface IDSCapsuleParser : NSObject {
	id _currentCapsuleHeaderLength;
	id _currentCapsuleLength;
	id _currentCapsuleType;
	id _headerBuffer;
	id _headerBufferSize;
	id _pendingData;
	id _pendingError;
	id _processingReadCall;
	id _queue;
	id _state;
	id _waitingBodySize;
}
@end
STUBGEN_CLASS_IMPL(IDSCapsuleParser)
@interface IDSCellularLinkMonitor : NSObject {
	id _cellularDataInterfaceName;
	id _cellularLinkDelegates;
	id _cellularMTU;
	id _dataIndicator;
	id _dataSoMaskBits;
	id _dataUsable;
	id _notificationRegInfo;
	id _radioAccessTechnology;
	id _remoteDeviceVersion;
}
@end
STUBGEN_CLASS_IMPL(IDSCellularLinkMonitor)
@interface IDSCertifiedDeliveryContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCertifiedDeliveryContext)
@interface IDSCertifiedDeliveryReceiptMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCertifiedDeliveryReceiptMessage)
@interface IDSCertifiedDeliveryReplayKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCertifiedDeliveryReplayKey)
@interface IDSClientProcessReceivedMessageMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSClientProcessReceivedMessageMetric)
@interface IDSCloudKitContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitContainer)
@interface IDSCloudKitGroupServer : NSObject {
	id _database;
	id _queue;
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitGroupServer)
@interface IDSCloudKitKeyElectionStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitKeyElectionStore)
@interface IDSCloudKitKeyElectionStoreItem : NSObject {
	id _groupID;
	id _groupName;
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitKeyElectionStoreItem)
@interface IDSCloudKitKeyValueStore : NSObject {
	id _container;
	id _queue;
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitKeyValueStore)
@interface IDSCloudKitTransportLog : NSObject {
	id _database;
	id _queue;
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitTransportLog)
@interface IDSCloudKitTransportLogChangeToken : NSObject {
	id _ckToken;
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitTransportLogChangeToken)
@interface IDSCloudKitTransportLogMessage : NSObject {
	id _deviceID;
	id _encryptionType;
	id _payload;
	id _secondaryID;
}
@end
STUBGEN_CLASS_IMPL(IDSCloudKitTransportLogMessage)
@interface IDSCloudMessagingLinkReEstablishedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCloudMessagingLinkReEstablishedMetric)
@interface IDSCommandNiceGroupSessionRTCMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCommandNiceGroupSessionRTCMetric)
@interface IDSConversationGroupCypher : NSObject {
	id _conversationGroup;
	id _deviceIdentity;
	id _participants;
}
@end
STUBGEN_CLASS_IMPL(IDSConversationGroupCypher)
@interface IDSCoreAnalyticsLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCoreAnalyticsLogger)
@interface IDSCurrentServerTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCurrentServerTime)
@interface IDSDailyAccountAddedNotificationsMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDailyAccountAddedNotificationsMetric)
@interface IDSDataChannelLinkEngineHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDataChannelLinkEngineHandle)
@interface IDSDelegateInfo : NSObject {
	id _queue;
}
@end
STUBGEN_CLASS_IMPL(IDSDelegateInfo)
@interface IDSDeliveryContext : NSObject {
	id _currentAverageRTT;
	id _deliveryError;
	id _deviceID;
	id _displayURIs;
	id _endpointState;
	id _failureReason;
	id _idsResponseCode;
	id _isDeviceBlackedOut;
	id _lastCall;
	id _lastCourierAck;
	id _localMessageState;
	id _responseCode;
	id _responseCommand;
	id _responseError;
	id _responseTimeStamp;
	id _responseToken;
	id _wpConnectionErrorCode;
	id _wpConnectionErrorDomain;
	id _wpConnectionErrorUserInfo;
}
@end
STUBGEN_CLASS_IMPL(IDSDeliveryContext)
@interface IDSDeliveryControllerTimeMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDeliveryControllerTimeMetric)
@interface IDSDependencyProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDependencyProvider)
@interface IDSDestination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDestination)
@interface IDSDestinationEngram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDestinationEngram)
@interface IDSDestinationPushToken : NSObject {
	id _alias;
	id _pushToken;
}
@end
STUBGEN_CLASS_IMPL(IDSDestinationPushToken)
@interface IDSDeviceConnectionDurationEventMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDeviceConnectionDurationEventMetric)
@interface IDSDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDeviceIdentity)
@interface IDSDuplicatedMessageMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDuplicatedMessageMetric)
@interface IDSEndpoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEndpoint)
@interface IDSEndpointCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEndpointCapabilities)
@interface IDSEndpointTransparency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEndpointTransparency)
@interface IDSEndpointTransparencyState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEndpointTransparencyState)
@interface IDSEndpointURIProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEndpointURIProperties)
@interface IDSEngramKeyFetchMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEngramKeyFetchMetric)
@interface IDSEventTracingOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEventTracingOperation)
@interface IDSFTGL : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFTGL)
@interface IDSFamilyDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFamilyDevice)
@interface IDSFamilyEndpointData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFamilyEndpointData)
@interface IDSFamilyMember : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFamilyMember)
@interface IDSFileOperationPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFileOperationPublisher)
@interface IDSFoundationLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFoundationLog)
@interface IDSGFTGL : NSObject {
	id _allowE2E;
	id _keyMaterialData;
	id _keyMaterialDataCounter;
	id _keyMaterialSentHandler;
	id _lastP2PPacketReceivedTime;
	id _lastQRPacketReceivedTime;
	id _reliableUnicastServerMaterialToProtoMessageTransactionID;
	id _remoteCandidatePairs;
	id _virtualCandidatePairs;
}
@end
STUBGEN_CLASS_IMPL(IDSGFTGL)
@interface IDSGFTMetricsAnonymizer : NSObject {
	id _assignedIDs;
	id _nextAnonymizedID;
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsAnonymizer)
@interface IDSGFTMetricsCollector : NSObject {
	id _annotatorsByEventType;
	id _lastMembershipChange;
	id _lock;
	id _nextUniqueID;
	id _pushTokensByMKIs;
	id _referencePointsByType;
	id _unknownMKMFlushLock;
	id _unknownMKMReceiptTimes;
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsCollector)
@interface IDSGFTMetricsJoinCycle : NSObject {
	id _remoteActiveTime;
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsJoinCycle)
@interface IDSGFTMetricsLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsLink)
@interface IDSGFTMetricsLocalJoin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsLocalJoin)
@interface IDSGFTMetricsMKI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsMKI)
@interface IDSGFTMetricsMTUChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsMTUChange)
@interface IDSGFTMetricsMembershipChange : NSObject {
	id _referenceTime;
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsMembershipChange)
@interface IDSGFTMetricsParticipantUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsParticipantUpdate)
@interface IDSGFTMetricsReferencePoint : NSObject {
	id _anonymizer;
	id _attributes;
	id _lock;
	id _template;
	id _times;
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsReferencePoint)
@interface IDSGFTMetricsReferencePointEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsReferencePointEvent)
@interface IDSGFTMetricsRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGFTMetricsRequest)
@interface IDSGLLinkEngine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGLLinkEngine)
@interface IDSGLP2PLinkEngineHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGLP2PLinkEngineHandle)
@interface IDSGLUsedLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGLUsedLink)
@interface IDSGameCenterData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGameCenterData)
@interface IDSGlobalLink : NSObject {
	id _H2FallbackEnabled;
	id _QRIPv6Enabled;
	id _QRServerDataBlob;
	id _QUICForQREnabled;
	id _acceptDelayU32;
	id _acceptedRelaySessionID;
	id _activeProbingLinkIDs;
	id _activityTimer;
	id _allocateTimeReportBlocks;
	id _allocationsToTransportScoreCards;
	id _allocbindEndTime;
	id _allocbindStartTime;
	id _allowConcurrentQRSetup;
	id _allowOnlyOneQR;
	id _allowP2P;
	id _allowTLEOverCellular;
	id _allowTLEOverVRLinks;
	id _alternateDelegate;
	id _areGLExperimentsLockedIn;
	id _avcDataBlob;
	id _basebandPacketChannelNumber;
	id _basebandPacketLinkID;
	id _callModeUpdateGenerationCounter;
	id _calleeAcceptTime;
	id _candidatePairs;
	id _cbuuid;
	id _cellInterfaceName;
	id _cellularSlicingFlags;
	id _channelConfigGenerationCounter;
	id _channelNumberList;
	id _channelToCandidatePairs;
	id _clientType;
	id _clientUUID;
	id _clientUniquePID;
	id _connectReadyHandler;
	id _connectedLinkIDs;
	id _connectingCandidatePairSessionInfo;
	id _controlMessageKey;
	id _conversationShouldUseP2PTLEAccordingToServer;
	id _defaultLinkSelector;
	id _delayFirstConnectionData;
	id _delayQUICDisconnectionAfterInfo;
	id _delaySessionConnected;
	id _delayedCellInterfaces;
	id _delayedConnData;
	id _delegate;
	id _deviceUniqueID;
	id _disableDirectDatapath;
	id _disablePureLinkFeature;
	id _disallowCellular;
	id _disallowWiFi;
	id _disconnectCompletionHandler;
	id _disconnectTimer;
	id _enableSKE;
	id _firstClientPacketTime;
	id _firstDataReceivedTime;
	id _forceIPv6;
	id _forceP2PTLE;
	id _forceTCPFallbackOnCell;
	id _forceTCPFallbackOnWiFi;
	id _forceTLE;
	id _ftPowerOptimizationEnabled;
	id _ftPowerOptimizationForceEnabled;
	id _glComputedSessionExperiments;
	id _groupID;
	id _hasPendingAllocation;
	id _hasPendingSelfAllocation;
	id _hasSetServerDesiredMaterials;
	id _hasStarted;
	id _hasUseLinkEngineBeenProgramaticallyOverriden;
	id _headerOverhead;
	id _idsContextBlob;
	id _idsSessionID;
	id _interfaceAddressArray;
	id _inviteRecvTime;
	id _inviteSentTime;
	id _ipDiscoveryDisabled;
	id _isAutoDisconnectSupportedForGFTService;
	id _isGeckoEnabled;
	id _isInitiator;
	id _isLightweightParticipant;
	id _isLinkSelectionStrategyLockedIn;
	id _isPartialTLEUPlusOneEnabled;
	id _isReliableUnicastClient;
	id _isReliableUnicastSession;
	id _isSecondOrLaterParticipant;
	id _isSessionAcceptedWithNoCandidatePair;
	id _isShortMKIEnabled;
	id _isTLEEnabled;
	id _isUPlusOneSession;
	id _islocalCellAttributeInexpensive;
	id _linkConnectTime;
	id _linkIDCounter;
	id _linkIDForPlugin;
	id _linkIDToHBCounter;
	id _linkIDToReorderedPackets;
	id _linkIDToRequestTimeStampAndRTT;
	id _linkIDToStatsData;
	id _linkSelectionStrategy;
	id _localCandidateList;
	id _localConnDataCounter;
	id _localRelayInterfaceCounter;
	id _localRemoteRelayLinkIDToVirtualCandidatePairs;
	id _maxLinkID;
	id _metricsCollector;
	id _nat64PrefixCache;
	id _natMappingTimeout;
	id _networkAddressChangeTimer;
	id _nextP2PNegotiationAttempt;
	id _nextPacketDeduplicationID;
	id _nominateCount;
	id _nonAcceptedQRSessions;
	id _nwLink;
	id _p2pNegotiatorProvider;
	id _packetDeduplicator;
	id _pendingCommandConnectionDataBlock;
	id _pendingCommandRelayInterfaceInfoBlock;
	id _pluginControlDisconnectRecentTransactionIDs;
	id _pluginNameToPluginOptionsDict;
	id _pluginParticipantIDs;
	id _portRange;
	id _preferCellularForCallSetup;
	id _previousBytesReceived;
	id _previousBytesSent;
	id _previousPacketsReceived;
	id _previousPacketsSent;
	id _previousReportTime;
	id _probingTimeout;
	id _putMaterialReqTxIdToCompletionBlock;
	id _qrChannelExperiments;
	id _qrExperiments;
	id _qrSessionExperiments;
	id _qraBlocks;
	id _quicMaterialExchangeProvider;
	id _reallocChannelList;
	id _reallocNewCandidatePairToOldCandidatePair;
	id _receivedAllocbindResponse;
	id _receivedRemoteDeviceVersion;
	id _recordExpensiveQualityMetrics;
	id _recvRemoteSKEData;
	id _reduceCellularUsage;
	id _reduceRelayLinkCreation;
	id _remoteCandidateList;
	id _remoteCapabilityFlag;
	id _remoteConnDataCounter;
	id _remoteDeviceVersion;
	id _remoteGlobalLinkVersion;
	id _remoteJoinedUPlusOneTime;
	id _remoteRelayInterfaceCounter;
	id _reportClientPacketTime;
	id _reportDataReceivedTime;
	id _reportP2PSession;
	id _retryCountPerLinkType;
	id _selfAllocateRequestIDs;
	id _sendInfoList;
	id _serverTestOptionTLEDisabled;
	id _serviceIdentifier;
	id _sessionsByID;
	id _sharedSessionHasJoined;
	id _sharedSessionJoined;
