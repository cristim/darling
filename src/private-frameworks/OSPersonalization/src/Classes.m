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

@interface OSPBuildIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPBuildIdentity)
@interface OSPOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPOperation)
@interface OSPConfigureRequestOperation : OSPOperation {
}
@end
STUBGEN_CLASS_IMPL(OSPConfigureRequestOperation)
@interface OSPDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPDevice)
@interface OSPError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPError)
@interface OSPGlobalSigningController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPGlobalSigningController)
@interface OSPIONode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPIONode)
@interface OSPInstallSignedManifestsOperation : OSPOperation {
}
@end
STUBGEN_CLASS_IMPL(OSPInstallSignedManifestsOperation)
@interface OSPManifestFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPManifestFile)
@interface OSPNVRAM : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPNVRAM)
@interface OSPOperationController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPOperationController)
@interface OSPPersonalizationOperation : OSPOperation {
}
@end
STUBGEN_CLASS_IMPL(OSPPersonalizationOperation)
@interface OSPRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPRequest)
@interface OSPSecureBootBundle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPSecureBootBundle)
@interface OSPSplunkEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPSplunkEvent)
@interface OSPTDMDisk : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPTDMDisk)
@interface OSPTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPTelemetry)
@interface OSPThinRestoreBundleOperation : OSPOperation {
}
@end
STUBGEN_CLASS_IMPL(OSPThinRestoreBundleOperation)
@interface OSPUpdatePrebootOperation : OSPOperation {
}
@end
STUBGEN_CLASS_IMPL(OSPUpdatePrebootOperation)
@interface OSPUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPUtilities)
@interface OSPVolume : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPVolume)
@interface OSPVolumeAnalyzer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPVolumeAnalyzer)
@interface OSPersonalizationController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPersonalizationController)
@interface OSPersonalizationDeviceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OSPersonalizationDeviceIdentity)
