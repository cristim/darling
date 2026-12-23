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

@interface FTDeviceSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTDeviceSupport)
@interface FTEntitlementSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTEntitlementSupport)
@interface FTIDSMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTIDSMessage)
@interface FTMessageDelivery : NSObject {
	id _retries;
}
@end
STUBGEN_CLASS_IMPL(FTMessageDelivery)
@interface FTMessageDelivery_APS : FTMessageDelivery {
}
@end
STUBGEN_CLASS_IMPL(FTMessageDelivery_APS)
@interface FTMessageDelivery_DualMode : NSObject {
	id _apsDelivery;
	id _dualModeQueue;
	id _httpDelivery;
	id _userAgentString;
}
@end
STUBGEN_CLASS_IMPL(FTMessageDelivery_DualMode)
@interface FTMessageDelivery_HTTP : FTMessageDelivery {
}
@end
STUBGEN_CLASS_IMPL(FTMessageDelivery_HTTP)
@interface FTMessageQueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTMessageQueue)
@interface FTNetworkSupport : NSObject {
	id _criticalReliabilityEnabledState;
	id _enableCriticalReliability;
}
@end
STUBGEN_CLASS_IMPL(FTNetworkSupport)
@interface FTPasswordManager : NSObject {
	id _accountStore;
	id _runningQueries;
	id _userNotificationCenter;
}
@end
STUBGEN_CLASS_IMPL(FTPasswordManager)
@interface FTProtobufMessage : FTIDSMessage {
}
@end
STUBGEN_CLASS_IMPL(FTProtobufMessage)
@interface FTRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTRegion)
@interface FTRegionSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTRegionSupport)
@interface FTSelectedPNRSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTSelectedPNRSubscription)
@interface FTServerBag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTServerBag)
@interface FTServiceStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTServiceStatus)
@interface FTShareChannelMessage : FTIDSMessage {
}
@end
STUBGEN_CLASS_IMPL(FTShareChannelMessage)
@interface FTURLRequestMessage : FTIDSMessage {
}
@end
STUBGEN_CLASS_IMPL(FTURLRequestMessage)
@interface FTUserConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTUserConfiguration)
@interface FTiMessageStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FTiMessageStatus)
@interface IDSWebTunnelRequestMessage : FTIDSMessage {
	id _disableIDSTranslation;
	id _maximumResponseSize;
	id _messageHeaders;
	id _messageRequestBodyData;
	id _messageRequestBodyDictionary;
	id _messageRequestUUID;
	id _messageURL;
	id _responseBodyData;
	id _responseBodyDictionary;
	id _responseCode;
	id _responseHeaders;
	id _responseStatus;
	id _userAgentOverride;
}
@end
STUBGEN_CLASS_IMPL(IDSWebTunnelRequestMessage)
