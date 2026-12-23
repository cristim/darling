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
