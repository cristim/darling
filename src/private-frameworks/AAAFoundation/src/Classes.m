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

@interface AAAFollowUpAnalyticsInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAAFollowUpAnalyticsInfo)
@interface AAFAnalyticsEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFAnalyticsEvent)
@interface AAFAnalyticsReporter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFAnalyticsReporter)
@interface AAFAnalyticsTransportCA : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFAnalyticsTransportCA)
@interface AAFAnalyticsTransportInProcessRTC : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFAnalyticsTransportInProcessRTC)
@interface AAFAnalyticsTransportRTC : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFAnalyticsTransportRTC)
@interface AAFCertificateTrustValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFCertificateTrustValidator)
@interface AAFDefaultSerializer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFDefaultSerializer)
@interface AAFDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFDeviceInfo)
@interface AAFFuture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFFuture)
@interface AAFImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFImage)
@interface AAFJsonSerializer : AAFDefaultSerializer {
}
@end
STUBGEN_CLASS_IMPL(AAFJsonSerializer)
@interface AAFKeybagLockAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFKeybagLockAssertion)
@interface AAFKeychainItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFKeychainItem)
@interface AAFKeychainItemDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFKeychainItemDescriptor)
@interface AAFKeychainManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFKeychainManager)
@interface AAFPlistSerializer : AAFDefaultSerializer {
}
@end
STUBGEN_CLASS_IMPL(AAFPlistSerializer)
@interface AAFPrivacySensitiveDictionaryLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFPrivacySensitiveDictionaryLog)
@interface AAFPromise : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFPromise)
@interface AAFResponseBodyRedactor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFResponseBodyRedactor)
@interface AAFSerialization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFSerialization)
@interface AAFService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFService)
@interface AAFTapToRadarHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFTapToRadarHelper)
@interface AAFTapToRadarRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFTapToRadarRequest)
@interface AAFXPCSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFXPCSession)
@interface AAFXPCSessionConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AAFXPCSessionConfig)
@interface AFUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AFUtilities)
