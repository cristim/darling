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

@interface UMMobileKeyBag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMMobileKeyBag)
@interface UMUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUser)
@interface UMMutableUser : UMUser {
}
@end
STUBGEN_CLASS_IMPL(UMMutableUser)
@interface UMTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMTask)
@interface UMUserManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUserManager)
@interface UMUserMutablePersona : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUserMutablePersona)
@interface UMUserPersona : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUserPersona)
@interface UMUserPersonaAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUserPersonaAttributes)
@interface UMUserPersonaContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUserPersonaContext)
@interface UMUserSwitchBlockingTask : UMTask {
}
@end
STUBGEN_CLASS_IMPL(UMUserSwitchBlockingTask)
@interface UMUserSwitchContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UMUserSwitchContext)
@interface UMUserSyncTask : UMTask {
}
@end
STUBGEN_CLASS_IMPL(UMUserSyncTask)
