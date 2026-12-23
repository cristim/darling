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

@interface CKContextClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextClient)
@interface CKContextCompleter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextCompleter)
@interface CKContextCountedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextCountedString)
@interface CKContextFingerprint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextFingerprint)
@interface CKContextFingerprintMinHash : CKContextFingerprint {
}
@end
STUBGEN_CLASS_IMPL(CKContextFingerprintMinHash)
@interface CKContextGlobals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextGlobals)
@interface CKContextRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextRequest)
@interface CKContextResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextResponse)
@interface CKContextResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextResult)
@interface CKContextSemaphore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextSemaphore)
@interface CKContextXPCClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CKContextXPCClient)
