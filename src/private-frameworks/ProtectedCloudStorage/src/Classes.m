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

@interface AAFAnalyticsEventPCS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFAnalyticsEventPCS)
@interface MnemonicRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MnemonicRepresentation)
@interface PCSAccountManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSAccountManager)
@interface PCSAccountsModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSAccountsModel)
@interface PCSAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSAnalytics)
@interface PCSAnalyticsReporterRTC : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSAnalyticsReporterRTC)
@interface PCSCKKS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKS)
@interface PCSCKKSOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSOperation)
@interface PCSCKKSCreateIdentityOperation : PCSCKKSOperation {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSCreateIdentityOperation)
@interface PCSCKKSEnsurePCSFieldsOperation : PCSCKKSOperation {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSEnsurePCSFieldsOperation)
@interface PCSCKKSFetchCurrentOperation : PCSCKKSOperation {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSFetchCurrentOperation)
@interface PCSCKKSItemModifyContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSItemModifyContext)
@interface PCSCKKSPerServiceContext : NSObject {
	id _rollAttributes;
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSPerServiceContext)
@interface PCSCKKSSyncViewOperation : PCSCKKSOperation {
}
@end
STUBGEN_CLASS_IMPL(PCSCKKSSyncViewOperation)
@interface PCSCurrentIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSCurrentIdentity)
@interface PCSKeybagKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSKeybagKey)
@interface PCSMTT : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSMTT)
@interface PCSMTTPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSMTTPoint)
@interface PCSMobileBackup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSMobileBackup)
@interface PCSShareProtectionObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSShareProtectionObject)
@interface PCSUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PCSUtilities)
@interface UserRegistryDB : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UserRegistryDB)
@interface UserRegistryStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UserRegistryStats)
