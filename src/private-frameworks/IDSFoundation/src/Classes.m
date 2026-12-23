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
	id _shouldAcceptIncomingMKMOverQR;
	id _shouldEnable0RTT;
	id _shouldFallbackToTCPFirst;
	id _shouldOverrideServerTestOptionTLEDisabled;
	id _shouldProcessBasebandNotification;
	id _shouldReportAcceptDelay;
	id _shouldUsePathMTUDiscovery;
	id _skeData;
	id _skeStartTime;
	id _skeToRemoteComplete;
	id _startPort;
	id _startTimeToStunReqID;
	id _state;
	id _supportChannelData;
	id _targetedAllocations;
	id _tcpLink;
	id _tcpSSLLink;
	id _timeBase;
	id _tokenToCandidatePairs;
	id _tokenToReallocBlocks;
	id _tokenToStunCheckPairs;
	id _tokenToStunReqID;
	id _totalBytesReceived;
	id _totalBytesSent;
	id _totalPacketsReceived;
	id _totalPacketsSent;
	id _transactionIDToRequestMetadata;
	id _transportScoreCards;
	id _udpLink;
	id _udpLinkv6;
	id _unallocbindRequestToReason;
	id _unusedLinkIDs;
	id _uplinkNackDisabled;
	id _useLinkEngine;
	id _useLinkSelection;
	id _useSecureControlMessage;
	id _usedLinks;
	id _usedLocalConnectionIDs;
}
@end
STUBGEN_CLASS_IMPL(IDSGlobalLink)
@interface IDSGlobalLinkBlocks : NSObject {
	id _qraAWDBlock;
	id _qraCONBlock;
	id _qraDISBlock;
	id _qraREQBlock;
}
@end
STUBGEN_CLASS_IMPL(IDSGlobalLinkBlocks)
@interface IDSGlobalLinkMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGlobalLinkMessage)
@interface IDSGlobalLinkRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGlobalLinkRequestMetadata)
@interface IDSGlobalLinkSession : NSObject {
	id _serverAddress;
	id _serverAddressV6;
	id _sessionConvergenceBlock;
	id _sessionConvergenceTimer;
	id _sessionGoAwayBlock;
	id _sessionGoAwayTimer;
	id _sessionToken;
}
@end
STUBGEN_CLASS_IMPL(IDSGlobalLinkSession)
@interface IDSGroupEncryptionKeyManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupEncryptionKeyManager)
@interface IDSGroupEncryptionKeyMaterial : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupEncryptionKeyMaterial)
@interface IDSGroupSessionActiveParticipant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionActiveParticipant)
@interface IDSGroupSessionConnectionParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionConnectionParameters)
@interface IDSGroupSessionParticipantUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionParticipantUpdate)
@interface IDSHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSHandle)
@interface IDSHandleListUpdatedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSHandleListUpdatedMetric)
@interface IDSIDInfoOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIDInfoOptions)
@interface IDSIDInfoResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIDInfoResult)
@interface IDSIDKTData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIDKTData)
@interface IDSIncomingBatchMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIncomingBatchMessage)
@interface IDSIncomingBatchMessageContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIncomingBatchMessageContext)
@interface IDSIncomingMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIncomingMessage)
@interface IDSIncomingNiceMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIncomingNiceMessage)
@interface IDSInterfaceAddress : NSObject {
	id _AWDL;
	id _Cellular;
	id _address;
	id _clat46;
	id _companionLink;
	id _constrained;
	id _delegatedIndex;
	id _delegatedName;
	id _destination;
	id _expensive;
	id _external;
	id _index;
	id _name;
	id _netmask;
	id _temporary;
	id _wired;
}
@end
STUBGEN_CLASS_IMPL(IDSInterfaceAddress)
@interface IDSJSONOperationPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSJSONOperationPublisher)
@interface IDSKTOptInOutRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTOptInOutRequest)
@interface IDSKTOptInOutStatusData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTOptInOutStatusData)
@interface IDSKTOptInResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTOptInResult)
@interface IDSKTRegistrationData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTRegistrationData)
@interface IDSKTRegistrationStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTRegistrationStatus)
@interface IDSKTRegistrationStatusProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTRegistrationStatusProvider)
@interface IDSKTVerificationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTVerificationResult)
@interface IDSKeyTransparencyTrustedDeviceEnrollmentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKeyTransparencyTrustedDeviceEnrollmentMetric)
@interface IDSKeyTransparencyTrustedDeviceVerificationMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKeyTransparencyTrustedDeviceVerificationMetric)
@interface IDSLegacyDeviceMessageProtectionCypher : NSObject {
	id _publicIdentity;
}
@end
STUBGEN_CLASS_IMPL(IDSLegacyDeviceMessageProtectionCypher)
@interface IDSLinkSelectionStrategy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinkSelectionStrategy)
@interface IDSLinkSelectorPrimarySecondary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinkSelectorPrimarySecondary)
@interface IDSLinksQualityMeasurer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinksQualityMeasurer)
@interface IDSLinksQualityMeasurerDelta : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinksQualityMeasurerDelta)
@interface IDSLinksQualityMeasurerSyncToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinksQualityMeasurerSyncToken)
@interface IDSLinksQualityReportDeltaObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinksQualityReportDeltaObject)
@interface IDSLinksQualityReportSyncTokenObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLinksQualityReportSyncTokenObject)
@interface IDSLocalDeliveryMessageDeliveredMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalDeliveryMessageDeliveredMetric)
@interface IDSLocalDeliveryMessageReceivedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalDeliveryMessageReceivedMetric)
@interface IDSLocalDeliveryMessageSentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalDeliveryMessageSentMetric)
@interface IDSLocalDeliverySocketClosedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalDeliverySocketClosedMetric)
@interface IDSLocalDeliverySocketOpenedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalDeliverySocketOpenedMetric)
@interface IDSLocalMessageDeliveryConnectionResetMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalMessageDeliveryConnectionResetMetric)
@interface IDSLocalMessageDeliveryServiceNotCompatibleMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalMessageDeliveryServiceNotCompatibleMetric)
@interface IDSLocalMessageRTTMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalMessageRTTMetric)
@interface IDSLocalMessageSentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalMessageSentMetric)
@interface IDSLocalMessageTimedOutMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalMessageTimedOutMetric)
@interface IDSLogFormatter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLogFormatter)
@interface IDSLogOperationPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLogOperationPublisher)
@interface IDSMMCSAccessRequestMessage : NSObject {
	id _downloadAuths;
	id _downloadingDeviceID;
	id _downloadingDeviceToken;
	id _senderID;
	id _sessionToken;
}
@end
STUBGEN_CLASS_IMPL(IDSMMCSAccessRequestMessage)
@interface IDSMMCSDownloadAuth : NSObject {
	id _dictionaryRepresentation;
}
@end
STUBGEN_CLASS_IMPL(IDSMMCSDownloadAuth)
@interface IDSMPConversationGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPConversationGroup)
@interface IDSMPConversationGroupSponsorPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPConversationGroupSponsorPair)
@interface IDSMPConversationKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPConversationKey)
@interface IDSMPDecryptionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPDecryptionResult)
@interface IDSMPFullAccountIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullAccountIdentity)
@interface IDSMPFullAccountIdentityCluster : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullAccountIdentityCluster)
@interface IDSMPFullDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullDeviceIdentity)
@interface IDSMPFullDeviceIdentityContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullDeviceIdentityContainer)
@interface IDSMPFullLegacyIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullLegacyIdentity)
@interface IDSMPFullServiceIdentityAdmin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullServiceIdentityAdmin)
@interface IDSMPFullServiceIdentitySigning : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPFullServiceIdentitySigning)
@interface IDSMPIdentity : NSObject {
	id _backingValue;
}
@end
STUBGEN_CLASS_IMPL(IDSMPIdentity)
@interface IDSMPPublicAccountIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicAccountIdentity)
@interface IDSMPPublicAccountIdentityCluster : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicAccountIdentityCluster)
@interface IDSMPPublicDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicDeviceIdentity)
@interface IDSMPPublicDeviceIdentityContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicDeviceIdentityContainer)
@interface IDSMPPublicLegacyIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicLegacyIdentity)
@interface IDSMPPublicServiceIdentityAdmin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicServiceIdentityAdmin)
@interface IDSMPPublicServiceIdentitySigning : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMPPublicServiceIdentitySigning)
@interface IDSMagnetCorruptionMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMagnetCorruptionMetric)
@interface IDSMagnetDataCorruptionRecoveryTimeInMsMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMagnetDataCorruptionRecoveryTimeInMsMetric)
@interface IDSMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMessage)
@interface IDSMessageContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMessageContext)
@interface IDSMessageSendEnforcementMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMessageSendEnforcementMetric)
@interface IDSMessageSendMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMessageSendMetric)
@interface IDSMessageSendResponseMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMessageSendResponseMetric)
@interface IDSMessageToDelete : NSObject {
	id _alternateGUID;
	id _dataProtectionClass;
	id _guid;
}
@end
STUBGEN_CLASS_IMPL(IDSMessageToDelete)
@interface IDSMessagingCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSMessagingCapabilities)
@interface IDSMissingMessageMetric : NSObject {
	id _additionalInfo;
	id _guid;
	id _reason;
	id _service;
}
@end
STUBGEN_CLASS_IMPL(IDSMissingMessageMetric)
@interface IDSNAT64PrefixWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNAT64PrefixWrapper)
@interface IDSNGMFullDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNGMFullDeviceIdentity)
@interface IDSNGMKeyRollingTicket : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNGMKeyRollingTicket)
@interface IDSNGMMessageHasher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNGMMessageHasher)
@interface IDSNGMProtocolVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNGMProtocolVersion)
@interface IDSNGMPublicDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNGMPublicDeviceIdentity)
@interface IDSNWConnectionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNWConnectionInfo)
@interface IDSNWLink : NSObject {
	id _cellInterfaceName;
	id _cellularListener;
	id _cellularPort;
	id _cellularPortList;
	id _clientUUID;
	id _connectedToQR;
	id _disableP2P;
	id _interfaceIndexToNAT64LocalAddress;
	id _isDefaultPairedDevice;
	id _isInvalidated;
	id _listener;
	id _lock;
	id _nwtid;
	id _port;
	id _portToExtraListener;
	id _queuedPeelOffs;
	id _recentQRServerList;
	id _rootConnections;
	id _shouldFailConnectionsRandomly;
	id _tokenToChildConnectionEvaluator;
	id _tokenToNWLinkConnection;
	id _tokenToPendingTCPNWLinkConnection;
	id _tokenToPendingUDPNWLinkConnection;
	id _transactionIDMismatchReported;
	id _useDefaultInterfaceOnly;
	id _wantsCellular;
	id _wantsWiFi;
	id _wifiAssistEnabled;
}
@end
STUBGEN_CLASS_IMPL(IDSNWLink)
@interface IDSNWPathUtils : NSObject {
	id _sessionIDToSlicingBitMask;
	id _sessionIDToSlicingPathEvaluator;
}
@end
STUBGEN_CLASS_IMPL(IDSNWPathUtils)
@interface IDSNWQPodParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNWQPodParameters)
@interface IDSNonFTGL : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNonFTGL)
@interface IDSNoteMessageReceivedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSNoteMessageReceivedMetric)
@interface IDSOTRSessionNegotiationMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOTRSessionNegotiationMetric)
@interface IDSObjCPacketLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSObjCPacketLog)
@interface IDSObjCPacketLogManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSObjCPacketLogManager)
@interface IDSObjCPacketLogReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSObjCPacketLogReader)
@interface IDSObjCPacketLogWriter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSObjCPacketLogWriter)
@interface IDSOffGridEntryMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridEntryMetric)
@interface IDSOffTheGridModeMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffTheGridModeMetric)
@interface IDSOpportunisticData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOpportunisticData)
@interface IDSOpportunisticOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOpportunisticOptions)
@interface IDSPNRMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPNRMetric)
@interface IDSPacketDeduplicator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPacketDeduplicator)
@interface IDSPayloadInspector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPayloadInspector)
@interface IDSPayloadVerificationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPayloadVerificationContext)
@interface IDSPayloadVerificationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPayloadVerificationResult)
@interface IDSPendingOfflineMessageResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPendingOfflineMessageResponse)
@interface IDSPhoneNumberCredential : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneNumberCredential)
@interface IDSPhoneNumberFetchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneNumberFetchResult)
@interface IDSPinnedIdentities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPinnedIdentities)
@interface IDSPinnedIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPinnedIdentity)
@interface IDSPinnedIdentityMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPinnedIdentityMetadata)
@interface IDSPopupPrompt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPopupPrompt)
@interface IDSProtobuf : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSProtobuf)
@interface IDSPseudonym : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPseudonym)
@interface IDSPseudonymProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPseudonymProperties)
@interface IDSPseudonymRequestProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPseudonymRequestProperties)
@interface IDSPublicAccountIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPublicAccountIdentity)
@interface IDSPublicDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPublicDeviceIdentity)
@interface IDSPushHandler : NSObject {
	id _cachedPushToken;
	id _handlerMap;
	id _ncHandler;
	id _nonWakingTopicsCache;
	id _opportunisticTopicsCache;
	id _recursiveLock;
	id _shouldWaitToSetTopics;
	id _wakingTopicsCache;
}
@end
STUBGEN_CLASS_IMPL(IDSPushHandler)
@interface IDSPushToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPushToken)
@interface IDSQRAllocationMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRAllocationMetric)
@interface IDSQRH3ChannelConfigChannelConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRH3ChannelConfigChannelConfig)
@interface IDSQRH3ChannelConfigRequest : NSObject {
	id _configCounter;
	id _overrideIdleTimeoutSeconds;
}
@end
STUBGEN_CLASS_IMPL(IDSQRH3ChannelConfigRequest)
@interface IDSQRH3ChannelConfigResponse : NSObject {
	id _effectiveConfigCounter;
	id _effectiveIdleTimeoutSeconds;
}
@end
STUBGEN_CLASS_IMPL(IDSQRH3ChannelConfigResponse)
@interface IDSQRParticipantStreams : NSObject {
	id _anyParticipant;
	id _anyStream;
	id _participantID;
	id _streamArray;
}
@end
STUBGEN_CLASS_IMPL(IDSQRParticipantStreams)
@interface IDSQRProtoAllocBindAllocBind : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoAllocBindAllocBind)
@interface IDSQRProtoAllocBindJoinInfo : NSObject {
	id _clientContextBlob;
	id _has;
	id _participantId;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoAllocBindJoinInfo)
@interface IDSQRProtoAllocBindRequest : NSObject {
	id _accessToken;
	id _allWildcardSubscription;
	id _callModeInfo;
	id _capabilities;
	id _channelBindingInfo;
	id _clientContextBlob;
	id _clientHwVersion;
	id _clientOsVersion;
	id _fastPluginRequests;
	id _has;
	id _materials;
	id _maxConcurrentStreams;
	id _maxEmbeddedStatsResponseDelay;
	id _publishedStreamIds;
	id _quicConnectionInfos;
	id _randomSalt;
	id _reason;
	id _serverBlob;
	id _serviceId;
	id _sessionExperiments;
	id _staleLinks;
	id _stateFlags;
	id _subscribedStreams;
	id _testOption;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoAllocBindRequest)
@interface IDSQRProtoAllocBindResponse : NSObject {
	id _ackedStaleLinkIds;
	id _activeExperiments;
	id _channelId;
	id _channelSettings;
	id _clientAddress;
	id _generationCounter;
	id _has;
	id _isNewlyJoined;
	id _joinedParticipants;
	id _leftParticipants;
	id _lightweightParticipantIdLists;
	id _linkId;
	id _materials;
	id _participantType;
	id _peerPublishedStreams;
	id _peerSubscribedStreamIds;
	id _quicConnectionInfos;
	id _reportingDataBlob;
	id _sessionStateCounter;
	id _software;
	id _updatedParticipants;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoAllocBindResponse)
@interface IDSQRProtoAllocBindStaleLink : NSObject {
	id _clientAddress;
	id _has;
	id _linkId;
	id _serverAddress;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoAllocBindStaleLink)
@interface IDSQRProtoAllocBindTestOption : NSObject {
	id _experimentOverrides;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoAllocBindTestOption)
@interface IDSQRProtoCallModeUpdateCallModeUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoCallModeUpdateCallModeUpdate)
@interface IDSQRProtoCallModeUpdateInfo : NSObject {
	id _facetimeMode;
	id _modeGenCounter;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoCallModeUpdateInfo)
@interface IDSQRProtoCallModeUpdateRequest : NSObject {
	id _callModeInfo;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoCallModeUpdateRequest)
@interface IDSQRProtoCallModeUpdateResponse : NSObject {
	id _callModeInfo;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoCallModeUpdateResponse)
@interface IDSQRProtoChannelExperiment : NSObject {
	id _boolValue;
	id _experimentId;
	id _experimentName;
	id _has;
	id _int32Value;
	id _stringValue;
	id _testValue;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoChannelExperiment)
@interface IDSQRProtoDiagnosticDiagnostic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoDiagnosticDiagnostic)
@interface IDSQRProtoDiagnosticIndication : NSObject {
	id _failureSubtype;
	id _failureSubtypeContext;
	id _has;
	id _packetsRecordDuration;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoDiagnosticIndication)
@interface IDSQRProtoErrorIndication : NSObject {
	id _channelId;
	id _clientAddress;
	id _errorCode;
	id _errorReason;
	id _has;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoErrorIndication)
@interface IDSQRProtoExperimentOverride : NSObject {
	id _experimentId;
	id _experimentName;
	id _has;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoExperimentOverride)
@interface IDSQRProtoGetMaterialGetMaterial : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoGetMaterialGetMaterial)
@interface IDSQRProtoGetMaterialRequest : NSObject {
	id _materialOwners;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoGetMaterialRequest)
@interface IDSQRProtoGetMaterialResponse : NSObject {
	id _materials;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoGetMaterialResponse)
@interface IDSQRProtoGoAwayGoAway : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoGoAwayGoAway)
@interface IDSQRProtoGoAwayIndication : NSObject {
	id _has;
	id _reasonCode;
	id _reasonString;
	id _serverBlob;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoGoAwayIndication)
@interface IDSQRProtoH3EndToEndChannelRegisterAckE2EChannelRegisterAck : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterAckE2EChannelRegisterAck)
@interface IDSQRProtoH3EndToEndChannelRegisterAckRequest : NSObject {
	id _accept;
	id _e2eChannelUuid;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterAckRequest)
@interface IDSQRProtoH3EndToEndChannelRegisterAckResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterAckResponse)
@interface IDSQRProtoH3EndToEndChannelRegisterE2EChannelInfo : NSObject {
	id _quicClientConnectionId;
	id _quicClientLinkId;
	id _quicServerConnectionId;
	id _quicServerLinkId;
	id _serverGeneratedConnectionIds;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterE2EChannelInfo)
@interface IDSQRProtoH3EndToEndChannelRegisterE2EChannelRegister : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterE2EChannelRegister)
@interface IDSQRProtoH3EndToEndChannelRegisterIndication : NSObject {
	id _channelInfo;
	id _e2eChannelUuid;
	id _txnId;
	id _virtualQuicClientConnectionId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterIndication)
@interface IDSQRProtoH3EndToEndChannelRegisterRequest : NSObject {
	id _channelInfo;
	id _e2eChannelUuid;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterRequest)
@interface IDSQRProtoH3EndToEndChannelRegisterResponse : NSObject {
	id _channelInfo;
	id _virtualQuicServerConnectionId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelRegisterResponse)
@interface IDSQRProtoH3EndToEndChannelUnRegisterE2EChannelUnRegister : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelUnRegisterE2EChannelUnRegister)
@interface IDSQRProtoH3EndToEndChannelUnRegisterIndication : NSObject {
	id _e2eChannelUuid;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelUnRegisterIndication)
@interface IDSQRProtoH3EndToEndChannelUnRegisterRequest : NSObject {
	id _e2eChannelUuid;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelUnRegisterRequest)
@interface IDSQRProtoH3EndToEndChannelUnRegisterResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3EndToEndChannelUnRegisterResponse)
@interface IDSQRProtoH3Message : NSObject {
	id _allocbindRequest;
	id _allocbindResponse;
	id _callmodeupdateRequest;
	id _callmodeupdateResponse;
	id _channelconfigRequest;
	id _channelconfigResponse;
	id _diagnosticIndication;
	id _errorIndication;
	id _getmaterialRequest;
	id _getmaterialResponse;
	id _goawayIndication;
	id _has;
	id _infoRequest;
	id _infoResponse;
	id _innerMessage;
	id _participantupdateIndication;
	id _participantupdateRequest;
	id _participantupdateResponse;
	id _plugincontrolIndication;
	id _plugincontrolRequest;
	id _plugincontrolResponse;
	id _putmaterialIndication;
	id _putmaterialRequest;
	id _putmaterialResponse;
	id _reallocateIndication;
	id _registerAckRequest;
	id _registerAckResponse;
	id _registerIndication;
	id _registerRequest;
	id _registerResponse;
	id _sessioninfoIndication;
	id _sessioninfoRequest;
	id _sessioninfoResponse;
	id _statsRequest;
	id _statsResponse;
	id _testRequest;
	id _testResponse;
	id _unallocbindRequest;
	id _unallocbindResponse;
	id _unregisterIndication;
	id _unregisterRequest;
	id _unregisterResponse;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoH3Message)
@interface IDSQRProtoInfoInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoInfoInfo)
@interface IDSQRProtoInfoRequest : NSObject {
	id _accessToken;
	id _infoFlags;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoInfoRequest)
@interface IDSQRProtoInfoResponse : NSObject {
	id _activeLightweightParticipants;
	id _activeParticipants;
	id _activeVirtualParticipants;
	id _clientAddress;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoInfoResponse)
@interface IDSQRProtoMaterial : NSObject {
	id _materialInfos;
	id _ownerParticipantId;
	id _receiverParticipantId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoMaterial)
@interface IDSQRProtoMaterialInfo : NSObject {
	id _has;
	id _materialContent;
	id _materialId;
	id _materialType;
	id _shortMaterialIdLength;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoMaterialInfo)
@interface IDSQRProtoMaterialOwner : NSObject {
	id _materialTypes;
	id _participantId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoMaterialOwner)
@interface IDSQRProtoMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoMessage)
@interface IDSQRProtoParticipantStatusMapEntry : NSObject {
	id _has;
	id _participantIds;
	id _participantStatus;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoParticipantStatusMapEntry)
@interface IDSQRProtoParticipantUpdateIndication : NSObject {
	id _has;
	id _operationFlags;
	id _participantIdLists;
	id _sessionStateCounter;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoParticipantUpdateIndication)
@interface IDSQRProtoParticipantUpdateParticipantModeInfo : NSObject {
	id _clientContextBlob;
	id _has;
	id _mode;
	id _participantId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoParticipantUpdateParticipantModeInfo)
@interface IDSQRProtoParticipantUpdateParticipantUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoParticipantUpdateParticipantUpdate)
@interface IDSQRProtoParticipantUpdateRequest : NSObject {
	id _clientContextBlob;
	id _has;
	id _operationFlags;
	id _participantIdLists;
	id _sessionStateCounter;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoParticipantUpdateRequest)
@interface IDSQRProtoParticipantUpdateResponse : NSObject {
	id _has;
	id _operationFlags;
	id _participantIdLists;
	id _sessionStateCounter;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoParticipantUpdateResponse)
@interface IDSQRProtoPeerPublishedStream : NSObject {
	id _has;
	id _peerParticipantId;
	id _peerStreamIds;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPeerPublishedStream)
@interface IDSQRProtoPluginControlIndication : NSObject {
	id _has;
	id _pluginOperation;
	id _pluginParticipantId;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPluginControlIndication)
@interface IDSQRProtoPluginControlPluginControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPluginControlPluginControl)
@interface IDSQRProtoPluginControlRequest : NSObject {
	id _has;
	id _pluginClientRawPublicKey;
	id _pluginName;
	id _pluginOperation;
	id _pluginStreamId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPluginControlRequest)
@interface IDSQRProtoPluginControlResponse : NSObject {
	id _has;
	id _pluginParticipantId;
	id _pluginServerCertHostname;
	id _pluginServerCertOid;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPluginControlResponse)
@interface IDSQRProtoPropertyOverride : NSObject {
	id _boolValue;
	id _has;
	id _propertyName;
	id _propertyValue;
	id _stringValue;
	id _uint32Value;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPropertyOverride)
@interface IDSQRProtoPutMaterialErrorIndication : NSObject {
	id _materialOwner;
	id _receiverParticipantId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPutMaterialErrorIndication)
@interface IDSQRProtoPutMaterialIndication : NSObject {
	id _has;
	id _materials;
	id _missingMaterial;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPutMaterialIndication)
@interface IDSQRProtoPutMaterialMaterials : NSObject {
	id _materials;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPutMaterialMaterials)
@interface IDSQRProtoPutMaterialPutMaterial : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPutMaterialPutMaterial)
@interface IDSQRProtoPutMaterialRequest : NSObject {
	id _materials;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPutMaterialRequest)
@interface IDSQRProtoPutMaterialResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoPutMaterialResponse)
@interface IDSQRProtoQuicConnectionInfo : NSObject {
	id _quicConnectionId;
	id _quicConnectionType;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoQuicConnectionInfo)
@interface IDSQRProtoReallocateIndication : NSObject {
	id _clientAddress;
	id _has;
	id _reallocateToken;
	id _reason;
	id _serverAddress;
	id _serverBlob;
	id _serverIpAddressV4;
	id _serverIpAddressV6;
	id _sessionId;
	id _txnId;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoReallocateIndication)
@interface IDSQRProtoReallocateReallocate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoReallocateReallocate)
@interface IDSQRProtoSessionExperiment : NSObject {
	id _boolValue;
	id _experimentName;
	id _has;
	id _int32Value;
	id _stringValue;
	id _testValue;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSessionExperiment)
@interface IDSQRProtoSessionInfoIndication : NSObject {
	id _generationCounter;
	id _has;
	id _joinedParticipants;
	id _leftParticipants;
	id _lightweightParticipantIdLists;
	id _peerPublishedStreams;
	id _peerSubscribedStreamIds;
	id _txnId;
	id _updatedParticipants;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSessionInfoIndication)
@interface IDSQRProtoSessionInfoRequest : NSObject {
	id _allWildcardSubscription;
	id _commandFlags;
	id _generationCounter;
	id _has;
	id _linkId;
	id _maxConcurrentStreams;
	id _publishedStreamIds;
	id _requestId;
	id _subscribedStreams;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSessionInfoRequest)
@interface IDSQRProtoSessionInfoResponse : NSObject {
	id _commandFlags;
	id _generationCounter;
	id _has;
	id _joinedParticipants;
	id _leftParticipants;
	id _lightweightParticipantIdLists;
	id _peerPublishedStreams;
	id _peerSubscribedStreamIds;
	id _updatedParticipants;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSessionInfoResponse)
@interface IDSQRProtoSessionInfoSessionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSessionInfoSessionInfo)
@interface IDSQRProtoSessionParameters : NSObject {
	id _has;
	id _participantCapabilities;
	id _qrAccessToken;
	id _serviceId;
	id _softwareVersion;
	id _webParticipantCapabilities;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSessionParameters)
@interface IDSQRProtoStatsRequest : NSObject {
	id _clientLatencyMs;
	id _clientTimestampNtp;
	id _has;
	id _p2pConnection;
	id _receivedPackets;
	id _sentPackets;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoStatsRequest)
@interface IDSQRProtoStatsResponse : NSObject {
	id _clientTimestampNtp;
	id _has;
	id _receivedPackets;
	id _sentPackets;
	id _serverTimestampMs;
	id _uplinkBandwidth;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoStatsResponse)
@interface IDSQRProtoStatsStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoStatsStats)
@interface IDSQRProtoSubscribedStream : NSObject {
	id _has;
	id _isSeamlessTransition;
	id _peerParticipantId;
	id _peerStreamIds;
	id _wildcardSubscription;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoSubscribedStream)
@interface IDSQRProtoTestRequest : NSObject {
	id _has;
	id _requestedErrorCode;
	id _requestedMessageType;
	id _subOperation;
	id _testOptionFlags;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoTestRequest)
@interface IDSQRProtoTestResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoTestResponse)
@interface IDSQRProtoTestTest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoTestTest)
@interface IDSQRProtoUnAllocBindLeaveInfo : NSObject {
	id _clientContextBlob;
	id _has;
	id _participantId;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoUnAllocBindLeaveInfo)
@interface IDSQRProtoUnAllocBindRequest : NSObject {
	id _clientContextBlob;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoUnAllocBindRequest)
@interface IDSQRProtoUnAllocBindResponse : NSObject {
	id _reportingDataBlob;
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoUnAllocBindResponse)
@interface IDSQRProtoUnAllocBindUnAllocBind : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQRProtoUnAllocBindUnAllocBind)
@interface IDSQUICConnectionIDs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQUICConnectionIDs)
@interface IDSQualifiedContactsMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQualifiedContactsMetric)
@interface IDSQueryCacheClearMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQueryCacheClearMetric)
@interface IDSQueryCompletionMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQueryCompletionMetric)
@interface IDSQueryForceQueryDebouncedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQueryForceQueryDebouncedMetric)
@interface IDSQueryKeyTransparencyContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQueryKeyTransparencyContext)
@interface IDSQueryRateLimitedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQueryRateLimitedMetric)
@interface IDSQuickRelayMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSQuickRelayMetric)
@interface IDSQuickRelaySessionInfo : NSObject {
	id _allParticipantIDs;
	id _allocateRequestID;
	id _allocateTime;
	id _allocateType;
	id _avcDataBlob;
	id _callType;
	id _defaultDeviceLocalCBUUID;
	id _defaultDeviceRemoteCBUUID;
	id _ftPowerOptimizationEnabled;
	id _generationCounter;
	id _groupID;
	id _h2FallbackDisabled;
	id _handOffOverQREnabled;
	id _highPriorityServerAddress;
	id _highPriorityServerAddressIPv6;
	id _idsSessionID;
	id _ipDiscoveryDisabled;
	id _ipPreference;
	id _isInitiator;
	id _isInternal;
	id _isPseudoParticipant;
	id _linkProtocol;
	id _linkScore;
	id _linkSuggestion;
	id _maxConcurrentStreams;
	id _participantID;
	id _protocolVersion;
	id _pskH3Settings;
	id _pskTransportParameters;
	id _publishedStreams;
	id _qrSessionExperiments;
	id _relayServerProviderType;
	id _relaySessionID;
	id _relaySessionKey;
	id _relaySessionToken;
	id _reportingDataBlob;
	id _serverAddress;
	id _serverAddressIPv6;
	id _sessionIsNonUserParticipantInitiated;
	id _softwareData;
	id _stableGroupID;
	id _subscribedStreams;
	id _transportLayerEncryptionDisabled;
	id _uplinkNackDisabled;
}
@end
STUBGEN_CLASS_IMPL(IDSQuickRelaySessionInfo)
@interface IDSRTCLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRTCLogger)
@interface IDSRateLimiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRateLimiter)
@interface IDSRegisteredDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegisteredDevice)
@interface IDSRegistrationAccountStatusMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationAccountStatusMetric)
@interface IDSRegistrationAuthenticateMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationAuthenticateMetric)
@interface IDSRegistrationAuthenticationParametersReceivedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationAuthenticationParametersReceivedMetric)
@interface IDSRegistrationBAAMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationBAAMetric)
@interface IDSRegistrationCertificate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationCertificate)
@interface IDSRegistrationCompletedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationCompletedMetric)
@interface IDSRegistrationControlChosenMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationControlChosenMetric)
@interface IDSRegistrationDailyPNRStatusMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationDailyPNRStatusMetric)
@interface IDSRegistrationEventTracing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationEventTracing)
@interface IDSRegistrationEventTracingAuthenticationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationEventTracingAuthenticationEvent)
@interface IDSRegistrationEventTracingConstructKTClientDataEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationEventTracingConstructKTClientDataEvent)
@interface IDSRegistrationEventTracingPNREvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationEventTracingPNREvent)
@interface IDSRegistrationEventTracingRegistrationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationEventTracingRegistrationEvent)
@interface IDSRegistrationEventTracingSMSValidationEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationEventTracingSMSValidationEvent)
@interface IDSRegistrationKeychainReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationKeychainReader)
@interface IDSRegistrationOperationGetDependentRegistrationsMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationOperationGetDependentRegistrationsMetric)
@interface IDSRegistrationOperationGetHandlesMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationOperationGetHandlesMetric)
@interface IDSRegistrationOperationRegisterMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationOperationRegisterMetric)
@interface IDSRegistrationPhoneNumberReceivedSMSMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationPhoneNumberReceivedSMSMetric)
@interface IDSRegistrationPhoneNumberValidationFinishedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationPhoneNumberValidationFinishedMetric)
@interface IDSRegistrationProfileHandleOperationLinkHandlesMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationProfileHandleOperationLinkHandlesMetric)
@interface IDSRegistrationProfileHandleOperationValidateHandleMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationProfileHandleOperationValidateHandleMetric)
@interface IDSRegistrationProfileOperationAuthenticateMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationProfileOperationAuthenticateMetric)
@interface IDSRegistrationProfileOperationUnlinkHandles : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationProfileOperationUnlinkHandles)
@interface IDSRegistrationProfileOperationValidateInvitationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationProfileOperationValidateInvitationContext)
@interface IDSRegistrationRenewCredentialsCompletedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationRenewCredentialsCompletedMetric)
@interface IDSRelayLinkProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRelayLinkProvider)
@interface IDSRemoteCredential : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRemoteCredential)
@interface IDSRemoteURLConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRemoteURLConnection)
@interface IDSSOSLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSOSLogger)
@interface IDSSOSMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSOSMetric)
@interface IDSSemiActiveLinkQualityMonitorHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSemiActiveLinkQualityMonitorHandle)
@interface IDSSendParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSendParameters)
@interface IDSSendReason : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSendReason)
@interface IDSSendReasonContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSendReasonContainer)
@interface IDSServerBag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBag)
@interface IDSServerBagCacheLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagCacheLoader)
@interface IDSServerBagConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagConfig)
@interface IDSServerBagInProcessContentProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagInProcessContentProvider)
@interface IDSServerBagLoadedContents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagLoadedContents)
@interface IDSServerBagNetworkLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagNetworkLoader)
@interface IDSServerBagRawContents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagRawContents)
@interface IDSServerBagValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerBagValidator)
@interface IDSServerStorageFetchContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerStorageFetchContext)
@interface IDSServerStorageStateMachineCompletedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerStorageStateMachineCompletedMetric)
@interface IDSServiceDelegateProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServiceDelegateProperties)
@interface IDSServiceMetricContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServiceMetricContext)
@interface IDSServiceProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServiceProperties)
@interface IDSSessionAcceptReceivedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionAcceptReceivedMetric)
@interface IDSSessionAcceptSentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionAcceptSentMetric)
@interface IDSSessionCancelSentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionCancelSentMetric)
@interface IDSSessionCanceledMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionCanceledMetric)
@interface IDSSessionCompleted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionCompleted)
@interface IDSSessionConnectedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionConnectedMetric)
@interface IDSSessionDeclineReceivedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionDeclineReceivedMetric)
@interface IDSSessionDeclineSentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionDeclineSentMetric)
@interface IDSSessionEndedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionEndedMetric)
@interface IDSSessionInfoMetadataSerializer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionInfoMetadataSerializer)
@interface IDSSessionInvitationReceivedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionInvitationReceivedMetric)
@interface IDSSessionInvitationSentMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionInvitationSentMetric)
@interface IDSSessionReinitiateConnectedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionReinitiateConnectedMetric)
@interface IDSSessionReinitiateRequestedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionReinitiateRequestedMetric)
@interface IDSSessionReinitiateStartedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionReinitiateStartedMetric)
@interface IDSSessionStartedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSessionStartedMetric)
@interface IDSSigningKeyDiversifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSigningKeyDiversifier)
@interface IDSSigningOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSigningOptions)
@interface IDSSimulatorProxyGroupSessionConnectionParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSimulatorProxyGroupSessionConnectionParameters)
@interface IDSSockAddrWrapper : NSObject {
	id _sa;
}
@end
STUBGEN_CLASS_IMPL(IDSSockAddrWrapper)
@interface IDSSocketPairAcceptChat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairAcceptChat)
@interface IDSSocketPairAckMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairAckMessage)
@interface IDSSocketPairAppAckMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairAppAckMessage)
@interface IDSSocketPairAttachmentMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairAttachmentMessage)
@interface IDSSocketPairDataMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairDataMessage)
@interface IDSSocketPairDeleteSyncMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairDeleteSyncMessage)
@interface IDSSocketPairDeliveredQuietlyMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairDeliveredQuietlyMessage)
@interface IDSSocketPairDeliveryReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairDeliveryReceipt)
@interface IDSSocketPairDictionaryMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairDictionaryMessage)
@interface IDSSocketPairEditMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairEditMessage)
@interface IDSSocketPairEncryptedMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairEncryptedMessage)
@interface IDSSocketPairErrorMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairErrorMessage)
@interface IDSSocketPairExpiredAckMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairExpiredAckMessage)
@interface IDSSocketPairFragmentedMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairFragmentedMessage)
@interface IDSSocketPairGenericCommandMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairGenericCommandMessage)
@interface IDSSocketPairGenericGroupMessageCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairGenericGroupMessageCommand)
@interface IDSSocketPairHandshake : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairHandshake)
@interface IDSSocketPairJunkChat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairJunkChat)
@interface IDSSocketPairKeepAliveMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairKeepAliveMessage)
@interface IDSSocketPairLocationShareOfferCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairLocationShareOfferCommand)
@interface IDSSocketPairMarkAsReviewed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairMarkAsReviewed)
@interface IDSSocketPairMarkAsUnreadMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairMarkAsUnreadMessage)
@interface IDSSocketPairMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairMessage)
@interface IDSSocketPairNotifyRecipientMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairNotifyRecipientMessage)
@interface IDSSocketPairOTREncryptedMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairOTREncryptedMessage)
@interface IDSSocketPairOTRMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairOTRMessage)
@interface IDSSocketPairPlayedReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairPlayedReceipt)
@interface IDSSocketPairPriorityMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairPriorityMessage)
@interface IDSSocketPairProtobufMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairProtobufMessage)
@interface IDSSocketPairProxyIncomingNiceMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairProxyIncomingNiceMessage)
@interface IDSSocketPairProxyOutgoingNiceMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairProxyOutgoingNiceMessage)
@interface IDSSocketPairReadReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairReadReceipt)
@interface IDSSocketPairRecoverJunkMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairRecoverJunkMessage)
@interface IDSSocketPairRecoverSyncMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairRecoverSyncMessage)
@interface IDSSocketPairReflectedDeliveryReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairReflectedDeliveryReceipt)
@interface IDSSocketPairResourceTransferMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairResourceTransferMessage)
@interface IDSSocketPairResourceTransferReceiver : NSObject {
	id _compressed;
	id _done;
	id _expectsPeerResponse;
	id _expiryDate;
	id _fileDescriptor;
	id _isResuming;
	id _messageUUID;
	id _metadata;
	id _peerResponseIdentifier;
	id _resourcePath;
	id _resumeResourceTransfers;
	id _sequenceNumber;
	id _streamID;
	id _totalBytesExpected;
	id _totalBytesReceived;
	id _wantsAppAck;
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairResourceTransferReceiver)
@interface IDSSocketPairResourceTransferSender : NSObject {
	id _compressPayload;
	id _compressed;
	id _didWakeHint;
	id _done;
	id _expectsPeerResponse;
	id _expiryDate;
	id _fileDescriptor;
	id _maxChunkSize;
	id _messageUUID;
	id _metadata;
	id _nextByte;
	id _peerResponseIdentifier;
	id _resourceAttributes;
	id _resourcePath;
	id _resumeResourceTransfers;
	id _sentFirstMessage;
	id _sequenceNumber;
	id _streamID;
	id _totalBytes;
	id _wantsAppAck;
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairResourceTransferSender)
@interface IDSSocketPairRetractMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairRetractMessage)
@interface IDSSocketPairSMSDeliveryReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSDeliveryReceipt)
@interface IDSSocketPairSMSDownloadOutgoing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSDownloadOutgoing)
@interface IDSSocketPairSMSFailure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSFailure)
@interface IDSSocketPairSMSFilteringSettingsMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSFilteringSettingsMessage)
@interface IDSSocketPairSMSOutgoing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSOutgoing)
@interface IDSSocketPairSMSReadReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSReadReceipt)
@interface IDSSocketPairSMSTextDownloadMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSTextDownloadMessage)
@interface IDSSocketPairSMSTextMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSMSTextMessage)
@interface IDSSocketPairSavedReceipt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSavedReceipt)
@interface IDSSocketPairScheduledMessageUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairScheduledMessageUpdate)
@interface IDSSocketPairServiceMapMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairServiceMapMessage)
@interface IDSSocketPairSessionAcceptMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionAcceptMessage)
@interface IDSSocketPairSessionCancelMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionCancelMessage)
@interface IDSSocketPairSessionDeclineMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionDeclineMessage)
@interface IDSSocketPairSessionEndMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionEndMessage)
@interface IDSSocketPairSessionInvitationMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionInvitationMessage)
@interface IDSSocketPairSessionMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionMessage)
@interface IDSSocketPairSessionReinitiateMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSessionReinitiateMessage)
@interface IDSSocketPairSyndicationAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairSyndicationAction)
@interface IDSSocketPairTextMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairTextMessage)
@interface IDSSocketPairTranscriptBackground : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSocketPairTranscriptBackground)
@interface IDSStallDetector : NSObject {
	id _byteMovementDelayThreshold;
	id _bytesHistory;
	id _bytesTimestamps;
	id _consumeDelayThreshold;
	id _lock;
	id _stallDetectedBlock;
	id _stallWarningBlock;
	id _verboseLogging;
}
@end
STUBGEN_CLASS_IMPL(IDSStallDetector)
@interface IDSStunCandidate : NSObject {
	id _active;
	id _address;
	id _allocbindDataBlob;
	id _extIPDetectionStartTime;
	id _external;
	id _index;
	id _mtu;
	id _prefix;
	id _priority;
	id _radioAccessTechnology;
	id _transport;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(IDSStunCandidate)
@interface IDSStunCandidatePair : NSObject {
	id _URIToParticipantIDs;
	id _allocateTime;
	id _allocateType;
	id _appName;
	id _callType;
	id _capabilityFlags;
	id _channelNumber;
	id _decKey;
	id _defaultLocalDeviceCBUUID;
	id _defaultRemoteDeviceCBUUID;
	id _delegate;
	id _delegatedLinkID;
	id _enableSKE;
	id _encKey;
	id _groupID;
	id _hbCounter;
	id _hbStartTime;
	id _hbStarted;
	id _hbhDecKey;
	id _hbhEncKey;
	id _hbhSalt;
	id _hmacKey;
	id _isAcceptedRelaySession;
	id _isActive;
	id _isDisconnecting;
	id _isInitiator;
	id _isNominated;
	id _isPseudoParticipant;
	id _lastIncomingPacketTime;
	id _lastOutgoingPacketTime;
	id _lastStatsReport;
	id _linkID;
	id _linkUUID;
	id _local;
	id _noSessionStateTimer;
	id _participantID;
	id _participantIDMap;
	id _pendingNoSessionStateAllocbind;
	id _pendingProtoRequests;
	id _pendingRealloc;
	id _pendingStunRequests;
	id _pluginNameToStunReqID;
	id _probingTimer;
	id _protocolVersion;
	id _pskH3Settings;
	id _pskTransportParameters;
	id _reallocTimer;
	id _recvConnectedAck;
	id _recvDisconnected;
	id _recvDisconnectedAck;
	id _recvSKEData;
	id _relayLinkID;
	id _relayProviderType;
	id _relayRemote;
	id _relaySessionInfo;
	id _relaySessionKey;
	id _relaySessionToken;
	id _remote;
	id _remoteRelayLinkID;
	id _repliedStunRequests;
	id _requestIDToQueryLinkIDs;
	id _requestIDToSessionInfoReqType;
	id _requestIDToStatsIDs;
	id _selfAllocateStartTime;
	id _sentSKEData;
	id _serverIsDegraded;
	id _serverLatency;
	id _sessionConnectedTimeoutBlock;
	id _sessionConnectedTimer;
	id _sessionConvergenceBlock;
	id _sessionConvergenceTimer;
	id _sessionGoAwayBlock;
	id _sessionGoAwayTimer;
	id _sessionID;
	id _sessionInfoDict;
	id _sessionInfoReqCount;
	id _sessionIsNonUserParticipantInitiated;
	id _skeData;
	id _softwareData;
	id _state;
	id _stateFlags;
	id _statsIntervalInSeconds;
	id _stunSentBytesToRequestID;
	id _testOptions;
	id _testRequestedErrorCode;
	id _testRequestedMessageType;
	id _testStartTime;
	id _testSubOperation;
	id _totalPacketsReceivedOnLink;
	id _totalPacketsSentOnLink;
	id _transactionIDToIdentifier;
	id _triggeredCheckTime;
}
@end
STUBGEN_CLASS_IMPL(IDSStunCandidatePair)
@interface IDSStunConnectionDataController : NSObject {
	id _tokenToConnectionData;
	id _tokenToDeliveryStatus;
}
@end
STUBGEN_CLASS_IMPL(IDSStunConnectionDataController)
@interface IDSStunMessage : NSObject {
	id _cryptorRef;
}
@end
STUBGEN_CLASS_IMPL(IDSStunMessage)
@interface IDSStunRelayInterfaceInfoController : NSObject {
	id _tokenToRelayInterfaceInfoDeliveryStatus;
}
@end
STUBGEN_CLASS_IMPL(IDSStunRelayInterfaceInfoController)
@interface IDSSysdiagnoseLogCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSysdiagnoseLogCollector)
@interface IDSTCPLink : NSObject {
	id _addressFamily;
	id _alternateDelegate;
	id _cbuuid;
	id _cellularInterfaceIndices;
	id _conns;
	id _counters;
	id _delegate;
	id _deviceUniqueID;
	id _getPacketLength;
	id _isSSL;
	id _previousCounters;
	id _previousReportTime;
	id _state;
	id _wifiAssistEnabled;
}
@end
STUBGEN_CLASS_IMPL(IDSTCPLink)
@interface IDSTapToRadar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSTapToRadar)
@interface IDSTapToRadarContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSTapToRadarContext)
@interface IDSTapToRadarRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSTapToRadarRequest)
@interface IDSTestableLinkWithScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSTestableLinkWithScheduler)
@interface IDSToolKTSelfVerificationHealableErrors : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSToolKTSelfVerificationHealableErrors)
@interface IDSToolObjCRequestHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSToolObjCRequestHandler)
@interface IDSToolSwiftBridge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSToolSwiftBridge)
@interface IDSTransactionQueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSTransactionQueue)
@interface IDSTransportScoreCard : NSObject {
	id alreadySelected;
	id interfaceIndex;
	id isIPv6;
	id score;
	id stunTransport;
	id transportInterface;
}
@end
STUBGEN_CLASS_IMPL(IDSTransportScoreCard)
@interface IDSUDPLink : NSObject {
	id _addressFamily;
	id _allowsLinkLocal;
	id _alternateDelegate;
	id _cbuuid;
	id _cellularInterfaceIndices;
	id _cellularPort;
	id _cellularSocket;
	id _delegate;
	id _destinationAddress;
	id _destinationAddressToDeviceIDMap;
	id _deviceUniqueID;
	id _hasFixedDestination;
	id _hasTemporaryError;
	id _isInvalidated;
	id _lastDestinationReceived;
	id _lastDestinationSent;
	id _localAddress;
	id _needToConnect;
	id _port;
	id _previousBytesReceived;
	id _previousBytesSent;
	id _previousPacketsReceived;
	id _previousPacketsSent;
	id _previousReportTime;
	id _skipTransportThread;
	id _socket;
	id _state;
	id _totalBytesReceived;
	id _totalBytesSent;
	id _totalPacketsReceived;
	id _totalPacketsSent;
	id _useDefaultInterfaceOnly;
	id _wantsAWDL;
	id _wantsCellular;
	id _wantsWiFi;
	id _wifiAssistEnabled;
}
@end
STUBGEN_CLASS_IMPL(IDSUDPLink)
@interface IDSURI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSURI)
@interface IDSWRMLinkRecommendationMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWRMLinkRecommendationMetric)
@interface IDSWeakGLLinkConnector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWeakGLLinkConnector)
@interface IDSWiFiSetupAttemptMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWiFiSetupAttemptMetric)
@interface IDSWiProxConnectionFailedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWiProxConnectionFailedMetric)
@interface IDSWiProxConnectionSuccessMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWiProxConnectionSuccessMetric)
@interface IDSWiProxDidConnectToPeerMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWiProxDidConnectToPeerMetric)
@interface IDSWiProxDidDisconnectFromPeerMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWiProxDidDisconnectFromPeerMetric)
@interface IDSWiProxDidSendDataMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSWiProxDidSendDataMetric)
@interface NWLinkConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(NWLinkConnection)
@interface PDSRegistrationAbandonedMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PDSRegistrationAbandonedMetric)
@interface _TtC13IDSFoundation17EventTracingField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13IDSFoundation17EventTracingField)
@interface _TtC13IDSFoundation24_IDSLinksQualityMeasurer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13IDSFoundation24_IDSLinksQualityMeasurer)
@interface _TtC13IDSFoundation29_IDSLinksQualityMeasurerDelta : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13IDSFoundation29_IDSLinksQualityMeasurerDelta)
@interface _TtC13IDSFoundation33_IDSLinksQualityMeasurerSyncToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13IDSFoundation33_IDSLinksQualityMeasurerSyncToken)
