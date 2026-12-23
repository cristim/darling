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

@interface APSAccessCheck : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSAccessCheck)
@interface APSAppTokenInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSAppTokenInfo)
@interface APSChannelSubscriptionFailure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSChannelSubscriptionFailure)
@interface APSConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSConnection)
@interface APSDNSRequest : NSObject {
	id _environment;
	id _flags;
	id _hostname;
	id _requestStartTime;
	id _responseBlock;
	id _timeout;
}
@end
STUBGEN_CLASS_IMPL(APSDNSRequest)
@interface APSDNSResponse : NSObject {
	id _hostname;
	id _ipv4Address;
	id _ipv6Address;
}
@end
STUBGEN_CLASS_IMPL(APSDNSResponse)
@interface APSIncomingMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSIncomingMessage)
@interface APSLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSLog)
@interface APSMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSMessage)
@interface APSOutgoingMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSOutgoingMessage)
@interface APSSignDataWithIdentityRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSSignDataWithIdentityRequest)
@interface APSSignDataWithIdentityResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSSignDataWithIdentityResponse)
@interface APSURLToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSURLToken)
@interface APSURLTokenInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(APSURLTokenInfo)
