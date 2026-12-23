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

@interface AWDLServiceDiscoveryConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AWDLServiceDiscoveryConfiguration)
@interface AWDLServiceDiscoveryManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AWDLServiceDiscoveryManager)
@interface AWDLTrafficRegistrationConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AWDLTrafficRegistrationConfiguration)
@interface WiFiAwareDataSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDataSession)
@interface WiFiAwareDataSessionIssueReport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDataSessionIssueReport)
@interface WiFiAwareDataSessionStatisticsHistogramBin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDataSessionStatisticsHistogramBin)
@interface WiFiAwareDataSessionStatisticsReport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDataSessionStatisticsReport)
@interface WiFiAwareDatapathConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDatapathConfiguration)
@interface WiFiAwareDatapathPerformanceReport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDatapathPerformanceReport)
@interface WiFiAwareDeviceCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDeviceCapabilities)
@interface WiFiAwareDevicesStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDevicesStore)
@interface WiFiAwareDiscoveryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareDiscoveryResult)
@interface WiFiAwareFastDiscoveryConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareFastDiscoveryConfiguration)
@interface WiFiAwareInternetSharingConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareInternetSharingConfiguration)
@interface WiFiAwareMulticastConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareMulticastConfiguration)
@interface WiFiAwarePairedDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePairedDeviceInfo)
@interface WiFiAwarePairingConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePairingConfiguration)
@interface WiFiAwarePairingInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePairingInfo)
@interface WiFiAwarePairingMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePairingMetadata)
@interface WiFiAwarePublishConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublishConfiguration)
@interface WiFiAwarePublishDatapathConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublishDatapathConfiguration)
@interface WiFiAwarePublishDatapathSecurityConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublishDatapathSecurityConfiguration)
@interface WiFiAwarePublishDatapathServiceSpecificInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublishDatapathServiceSpecificInfo)
@interface WiFiAwarePublishServiceSpecificInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublishServiceSpecificInfo)
@interface WiFiAwarePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublisher)
@interface WiFiAwarePublisherDataSessionHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwarePublisherDataSessionHandle)
@interface WiFiAwareSubscribeConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareSubscribeConfiguration)
@interface WiFiAwareSubscriber : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiAwareSubscriber)
@interface WiFiChannel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiChannel)
@interface WiFiMACAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiMACAddress)
@interface WiFiP2PAWDLState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PAWDLState)
@interface WiFiP2PAWDLStateMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PAWDLStateMonitor)
@interface WiFiP2PAWDLStateMonitorConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PAWDLStateMonitorConfiguration)
@interface WiFiP2PDNSServiceDiscoveryManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PDNSServiceDiscoveryManager)
@interface WiFiP2PSPITransactionRequestor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PSPITransactionRequestor)
@interface WiFiP2PTrafficRegistrationReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PTrafficRegistrationReservation)
@interface WiFiP2PUIAgent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PUIAgent)
@interface WiFiP2PXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiP2PXPCConnection)
@interface WiFiRemoteClientCountryCodeMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WiFiRemoteClientCountryCodeMonitor)
