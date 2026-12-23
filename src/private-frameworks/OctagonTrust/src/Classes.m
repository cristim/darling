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

@interface OTAccountSettings : NSObject {
	id _walrus;
	id _webAccess;
}
@end
STUBGEN_CLASS_IMPL(OTAccountSettings)
@interface OTCDPRecoveryInformation : NSObject {
	id _containsIcdpData;
	id _has;
	id _nonViableRepair;
	id _recoveryKey;
	id _recoverySecret;
	id _silentRecoveryAttempt;
	id _useCachedSecret;
	id _usePreviouslyCachedRecoveryKey;
	id _usesMultipleIcsc;
}
@end
STUBGEN_CLASS_IMPL(OTCDPRecoveryInformation)
@interface OTCurrentSecureElementIdentities : NSObject {
	id _localPeerIdentity;
	id _pendingLocalPeerIdentity;
	id _trustedPeerSecureElementIdentities;
}
@end
STUBGEN_CLASS_IMPL(OTCurrentSecureElementIdentities)
@interface OTCustodianRecoveryKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OTCustodianRecoveryKey)
@interface OTEscrowAuthenticationInformation : NSObject {
	id _authenticationAppleid;
	id _authenticationAuthToken;
	id _authenticationDsid;
	id _authenticationEscrowproxyUrl;
	id _authenticationIcloudEnvironment;
	id _authenticationPassword;
	id _fmipRecovery;
	id _fmipUuid;
	id _has;
	id _idmsRecovery;
}
@end
STUBGEN_CLASS_IMPL(OTEscrowAuthenticationInformation)
@interface OTEscrowCheckCallResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OTEscrowCheckCallResult)
@interface OTEscrowMoveRequestContext : NSObject {
	id _currentFederation;
	id _escrowRecordLabel;
	id _intendedFederation;
}
@end
STUBGEN_CLASS_IMPL(OTEscrowMoveRequestContext)
@interface OTEscrowRecord : NSObject {
	id _coolOffEnd;
	id _creationDate;
	id _escrowInformationMetadata;
	id _expectedFederationId;
	id _federationId;
	id _has;
	id _label;
	id _recordId;
	id _recordStatus;
	id _recordViability;
	id _recoveryStatus;
	id _remainingAttempts;
	id _serialNumber;
	id _silentAttemptAllowed;
	id _viabilityStatus;
}
@end
STUBGEN_CLASS_IMPL(OTEscrowRecord)
@interface OTEscrowRecordMetadata : NSObject {
	id _backupKeybagDigest;
	id _bottleId;
	id _bottleValidity;
	id _build;
	id _clientMetadata;
	id _escrowedSpki;
	id _has;
	id _passcodeGeneration;
	id _peerInfo;
	id _secureBackupTimestamp;
	id _secureBackupUsesMultipleIcscs;
	id _serial;
}
@end
STUBGEN_CLASS_IMPL(OTEscrowRecordMetadata)
@interface OTEscrowRecordMetadataClientMetadata : NSObject {
	id _deviceColor;
	id _deviceEnclosureColor;
	id _deviceMid;
	id _deviceModel;
	id _deviceModelClass;
	id _deviceModelVersion;
	id _deviceName;
	id _devicePlatform;
	id _has;
	id _secureBackupMetadataTimestamp;
	id _secureBackupNumericPassphraseLength;
	id _secureBackupUsesComplexPassphrase;
	id _secureBackupUsesNumericPassphrase;
}
@end
STUBGEN_CLASS_IMPL(OTEscrowRecordMetadataClientMetadata)
@interface OTEscrowRecordMetadataPasscodeGeneration : NSObject {
	id _has;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(OTEscrowRecordMetadataPasscodeGeneration)
@interface OTEscrowTranslation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OTEscrowTranslation)
@interface OTICDPRecordContext : NSObject {
	id _authInfo;
	id _cdpInfo;
}
@end
STUBGEN_CLASS_IMPL(OTICDPRecordContext)
@interface OTICDPRecordSilentContext : NSObject {
	id _authInfo;
	id _cdpInfo;
}
@end
STUBGEN_CLASS_IMPL(OTICDPRecordSilentContext)
@interface OTInheritanceKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OTInheritanceKey)
@interface OTSecureElementPeerIdentity : NSObject {
	id _peerData;
	id _peerIdentifier;
}
@end
STUBGEN_CLASS_IMPL(OTSecureElementPeerIdentity)
@interface OTWalrus : NSObject {
	id _enabled;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(OTWalrus)
@interface OTWebAccess : NSObject {
	id _enabled;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(OTWebAccess)
