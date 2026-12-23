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

@interface CollationCore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CollationCore)
@interface CollationElement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CollationElement)
@interface CryptexTSS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CryptexTSS)
@interface OS_cryptex_base : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_base)
@interface OS_cryptex_core : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_core)
@interface OS_cryptex_core_cx1_properties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_core_cx1_properties)
@interface OS_cryptex_host : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_host)
@interface OS_cryptex_magister : OS_cryptex_base {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_magister)
@interface OS_cryptex_scrivener : OS_cryptex_base {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_scrivener)
@interface OS_cryptex_signature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_cryptex_signature)
@interface OS_session_core : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_session_core)
