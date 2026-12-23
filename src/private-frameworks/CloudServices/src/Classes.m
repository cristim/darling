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

@interface AppleIDPasswordMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AppleIDPasswordMetadata)
@interface CSCertOperations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSCertOperations)
@interface CSDateUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSDateUtilities)
@interface CSFDERecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSFDERecord)
@interface CSFDERecordFDEClientMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSFDERecordFDEClientMetadata)
@interface CSFDERecordFDEClientMetadataFDEKeyRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSFDERecordFDEClientMetadataFDEKeyRegistry)
@interface CSFDERecordFDEClientMetadataFDEKeyRegistryFDEEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSFDERecordFDEClientMetadataFDEKeyRegistryFDEEntry)
@interface CSFDERecordFDEClientMetadataFDEiCloudDataProtection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSFDERecordFDEClientMetadataFDEiCloudDataProtection)
@interface CSSESWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSSESWrapper)
@interface CSStingrayAccountStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayAccountStatus)
@interface CSStingrayRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayRecord)
@interface CSStingrayRecordClientMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayRecordClientMetadata)
@interface CSStingrayRecordClientMetadataICloudDataProtection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayRecordClientMetadataICloudDataProtection)
@interface CSStingrayRecordClientMetadataKeyRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayRecordClientMetadataKeyRegistry)
@interface CSStingrayRecordClientMetadataKeyRegistryEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayRecordClientMetadataKeyRegistryEntry)
@interface CSStingrayRecordClientMetadataStableMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CSStingrayRecordClientMetadataStableMetadata)
@interface CloudServicesAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudServicesAnalytics)
@interface CloudServicesError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CloudServicesError)
@interface SecureBackup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SecureBackup)
@interface SecureBackupBeginPasscodeRequestResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SecureBackupBeginPasscodeRequestResults)
@interface SecureBackupEscrowReason : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SecureBackupEscrowReason)
@interface SecureBackupTermsInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SecureBackupTermsInfo)
