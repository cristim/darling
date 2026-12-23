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

@interface IDSAccount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAccount)
@interface IDSAccountController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAccountController)
@interface IDSActivityInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSActivityInfo)
@interface IDSActivityMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSActivityMonitor)
@interface IDSActivityUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSActivityUpdate)
@interface IDSAuthenticationSigningResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSAuthenticationSigningResult)
@interface IDSBAASigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBAASigner)
@interface IDSBAASignerContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBAASignerContext)
@interface IDSBAASigningResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBAASigningResult)
@interface IDSBatchIDQueryController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSBatchIDQueryController)
@interface IDSCarrierToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCarrierToken)
@interface IDSCarrierTokenRequestParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSCarrierTokenRequestParameters)
@interface IDSConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSConnection)
@interface IDSContinuity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSContinuity)
@interface IDSDaemonController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDaemonController)
@interface IDSDaemonListener : NSObject {
	id _accountToActiveDeviceUniqueID;
	id _accountToDevices;
	id _connectionComplete;
	id _deviceIdentifier;
	id _directMessagingMetadata;
	id _handlers;
	id _hidingDisconnect;
	id _internalQueueController;
	id _ivarQueue;
	id _latestPrivateLoggingSalt;
	id _maxIMLPayloadSize;
	id _postedSetupComplete;
	id _protocol;
	id _serviceToActiveDeviceUniqueID;
	id _serviceToFamilyDevices;
	id _serviceToFamilyInfo;
	id _serviceToLinkedDevices;
	id _serviceToMaxMessageSize;
	id _serviceToPendingInvitations;
	id _serviceToReceivedInvitations;
	id _serviceToRestrictionReason;
	id _setupComplete;
	id _setupInfoComplete;
	id _topicToAccountDictionaries;
	id _topicToEnabledAccounts;
}
@end
STUBGEN_CLASS_IMPL(IDSDaemonListener)
@interface IDSDataChannelLinkContext : NSObject {
	id _internal;
}
@end
STUBGEN_CLASS_IMPL(IDSDataChannelLinkContext)
@interface IDSDataChannelsDirectConnections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDataChannelsDirectConnections)
@interface IDSDatagramChannel : NSObject {
	id _internal;
	id _statsTimer;
}
@end
STUBGEN_CLASS_IMPL(IDSDatagramChannel)
@interface IDSDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDevice)
@interface IDSDeviceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDeviceConnection)
@interface IDSDictionaryInvitationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSDictionaryInvitationContext)
@interface IDSEventReportingManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSEventReportingManager)
@interface IDSFamilyService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFamilyService)
@interface IDSFeatureToggleRetrievalOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFeatureToggleRetrievalOptions)
@interface IDSFeatureToggleRetrievalResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFeatureToggleRetrievalResult)
@interface IDSFeatureToggleUpdateOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFeatureToggleUpdateOptions)
@interface IDSFeatureToggleUpdateResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFeatureToggleUpdateResult)
@interface IDSFeatureToggler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFeatureToggler)
@interface IDSFirewall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFirewall)
@interface IDSFirewallEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSFirewallEntry)
@interface IDSGroupSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSession)
@interface IDSGroupSessionBroadcastParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionBroadcastParameter)
@interface IDSGroupSessionDataCryptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionDataCryptor)
@interface IDSGroupSessionKeyValueDelivery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionKeyValueDelivery)
@interface IDSGroupSessionUnicastConnector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionUnicastConnector)
@interface IDSGroupSessionUnicastParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSGroupSessionUnicastParameter)
@interface IDSIDQueryController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSIDQueryController)
@interface IDSInvitation : NSObject {
	id _context;
	id _selfHandle;
	id _senderMergeID;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(IDSInvitation)
@interface IDSInvitationManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSInvitationManager)
@interface IDSKTState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTState)
@interface IDSKTVerificationInfoProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKTVerificationInfoProvider)
@interface IDSKeyTransparencyManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSKeyTransparencyManager)
@interface IDSLocalPairingAddPairedDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalPairingAddPairedDeviceInfo)
@interface IDSLocalPairingIdentityDataErrorPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalPairingIdentityDataErrorPair)
@interface IDSLocalPairingLocalDeviceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalPairingLocalDeviceRecord)
@interface IDSLocalPairingPairedDeviceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalPairingPairedDeviceRecord)
@interface IDSLocalPairingRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLocalPairingRecord)
@interface IDSLogging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSLogging)
@interface IDSOffGridConnectionMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridConnectionMonitor)
@interface IDSOffGridContactInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridContactInfo)
@interface IDSOffGridDeliveryHandlesDonationOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridDeliveryHandlesDonationOptions)
@interface IDSOffGridDeliveryOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridDeliveryOptions)
@interface IDSOffGridDeliveryQueryOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridDeliveryQueryOptions)
@interface IDSOffGridDeliveryQueryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridDeliveryQueryResult)
@interface IDSOffGridEncryptedMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridEncryptedMessage)
@interface IDSOffGridEncryptionProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridEncryptionProperties)
@interface IDSOffGridMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridMessage)
@interface IDSOffGridMessageContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridMessageContext)
@interface IDSOffGridMessenger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridMessenger)
@interface IDSOffGridModeContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridModeContext)
@interface IDSOffGridModeOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridModeOptions)
@interface IDSOffGridServerMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridServerMessage)
@interface IDSOffGridServiceUpdateMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridServiceUpdateMessage)
@interface IDSOffGridState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridState)
@interface IDSOffGridStateManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridStateManager)
@interface IDSOffGridSummaryMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSOffGridSummaryMessage)
@interface IDSPairedDeviceManager : NSObject {
	id _allowedTrafficClassifiers;
	id _deleteCompletion;
	id _deliveryStatsCompletion;
	id _localCompletion;
	id _pairedCompletion;
	id _xpcDaemonController;
}
@end
STUBGEN_CLASS_IMPL(IDSPairedDeviceManager)
@interface IDSParakeetMessagingController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSParakeetMessagingController)
@interface IDSPhoneCertificateVendor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneCertificateVendor)
@interface IDSPhoneNumberCredentialVendor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneNumberCredentialVendor)
@interface IDSPhoneSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneSubscription)
@interface IDSPhoneSubscriptionSelector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneSubscriptionSelector)
@interface IDSPhoneTemporaryAliasDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPhoneTemporaryAliasDescription)
@interface IDSPinnedIdentityManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSPinnedIdentityManager)
@interface IDSQuickRelayFixedTokenAllocator : NSObject {
	id _appleID;
	id _relayCombinedSoftwareID;
	id _relayIP;
	id _relayPort;
	id _relaySessionID;
	id _relaySessionKey;
	id _relaySessionToken;
}
@end
STUBGEN_CLASS_IMPL(IDSQuickRelayFixedTokenAllocator)
@interface IDSRealTimeEncryptionProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRealTimeEncryptionProxy)
@interface IDSReceivedInvitation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSReceivedInvitation)
@interface IDSRegistrationStateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSRegistrationStateRequest)
@interface IDSReportClientEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSReportClientEvent)
@interface IDSSentInvitation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSentInvitation)
@interface IDSServerMessagingController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerMessagingController)
@interface IDSServerMessagingIncomingContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerMessagingIncomingContext)
@interface IDSServerMessagingMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerMessagingMessage)
@interface IDSServerMessagingOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerMessagingOptions)
@interface IDSServerMessagingOutgoingContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServerMessagingOutgoingContext)
@interface IDSService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSService)
@interface IDSServiceAvailabilityController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServiceAvailabilityController)
@interface IDSServicePseudonymChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSServicePseudonymChange)
@interface IDSSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSession)
@interface IDSSignInController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSignInController)
@interface IDSSignInServiceUserInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSignInServiceUserInfo)
@interface IDSSignInServiceUserStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSSignInServiceUserStatus)
@interface IDSTransactionLogDataMessage : NSObject {
	id _dataValue;
}
@end
STUBGEN_CLASS_IMPL(IDSTransactionLogDataMessage)
@interface IDSTransactionLogDictionaryMessage : NSObject {
	id _dictionaryValue;
}
@end
STUBGEN_CLASS_IMPL(IDSTransactionLogDictionaryMessage)
@interface IDSTransactionLogMessage : NSObject {
	id _accountUniqueID;
	id _fromID;
	id _loginID;
	id _serviceName;
}
@end
STUBGEN_CLASS_IMPL(IDSTransactionLogMessage)
@interface IDSTransactionLogSyncTask : NSObject {
	id _batchProcessingBlock;
	id _knownRecordIDsFromList;
}
@end
STUBGEN_CLASS_IMPL(IDSTransactionLogSyncTask)
@interface IDSTransactionLogTask : NSObject {
	id _completionBlock;
}
@end
STUBGEN_CLASS_IMPL(IDSTransactionLogTask)
@interface IDSTransportLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSTransportLog)
@interface IDSXPCActivityMonitorInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCActivityMonitorInterface)
@interface IDSXPCBAASignerInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCBAASignerInterface)
@interface IDSXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCConnection)
@interface IDSXPCConnectionRemoteObjectPromise : NSObject {
	id _interface;
	id _pendingInvocations;
	id _queue;
	id _target;
}
@end
STUBGEN_CLASS_IMPL(IDSXPCConnectionRemoteObjectPromise)
@interface IDSXPCDaemonClientInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCDaemonClientInterface)
@interface IDSXPCDaemonController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCDaemonController)
@interface IDSXPCDaemonInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCDaemonInterface)
@interface IDSXPCDiagnosticHandlingInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCDiagnosticHandlingInterface)
@interface IDSXPCEventReportingInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCEventReportingInterface)
@interface IDSXPCFeatureTogglerInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCFeatureTogglerInterface)
@interface IDSXPCFirewallInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCFirewallInterface)
@interface IDSXPCGroupSessionKeyValueDeliveryInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCGroupSessionKeyValueDeliveryInterface)
@interface IDSXPCGroupSessionKeyValueDeliveryProviderInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCGroupSessionKeyValueDeliveryProviderInterface)
@interface IDSXPCInternalTestingInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCInternalTestingInterface)
@interface IDSXPCKeyTransparencyInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCKeyTransparencyInterface)
@interface IDSXPCOffGridMessengerInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCOffGridMessengerInterface)
@interface IDSXPCOffGridStateManagerInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCOffGridStateManagerInterface)
@interface IDSXPCOpportunisticInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCOpportunisticInterface)
@interface IDSXPCPairedDeviceManagerInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCPairedDeviceManagerInterface)
@interface IDSXPCPairingInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCPairingInterface)
@interface IDSXPCPhoneNumberCredentialVendorInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCPhoneNumberCredentialVendorInterface)
@interface IDSXPCPinnedIdentityInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCPinnedIdentityInterface)
@interface IDSXPCRegistrationInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCRegistrationInterface)
@interface IDSXPCReunionSyncInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCReunionSyncInterface)
@interface IDSXPCServerMessagingInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDSXPCServerMessagingInterface)
@interface _IDSActivityMonitorXPCConnector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_IDSActivityMonitorXPCConnector)
@interface _IDSDataChannelLinkConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_IDSDataChannelLinkConnection)
@interface _IDSDataChannelLinkConnections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_IDSDataChannelLinkConnections)
@interface _IDSPasswordManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_IDSPasswordManager)
@interface _IDSXPCCheckinManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_IDSXPCCheckinManager)
