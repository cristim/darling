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

@interface CCContentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContentRecord)
@interface CCDaemon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDaemon)
@interface CCDataResourceReadAccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDataResourceReadAccess)
@interface CCDataResourceWriteAccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDataResourceWriteAccess)
@interface CCDatabaseCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseCommand)
@interface CCDatabaseCommandBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseCommandBuilder)
@interface CCDatabaseConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseConnection)
@interface CCDatabaseDelete : CCDatabaseCommand {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseDelete)
@interface CCDatabaseDeleteBuilder : CCDatabaseCommandBuilder {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseDeleteBuilder)
@interface CCDatabaseDeviceMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseDeviceMapping)
