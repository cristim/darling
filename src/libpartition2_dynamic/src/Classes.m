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

@interface LPMedia : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LPMedia)
@interface LPAPFSContainer : LPMedia {
}
@end
STUBGEN_CLASS_IMPL(LPAPFSContainer)
@interface LPAPFSPhysicalStore : LPMedia {
}
@end
STUBGEN_CLASS_IMPL(LPAPFSPhysicalStore)
@interface LPAPFSVolume : LPMedia {
}
@end
STUBGEN_CLASS_IMPL(LPAPFSVolume)
@interface LPPartitionMedia : LPMedia {
}
@end
STUBGEN_CLASS_IMPL(LPPartitionMedia)
@interface LPStaticAPFSContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LPStaticAPFSContainer)
@interface LPStaticAPFSPhysicalStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LPStaticAPFSPhysicalStore)
@interface LPStaticAPFSVolume : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LPStaticAPFSVolume)
@interface LPStaticMedia : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LPStaticMedia)
@interface LPStaticPartitionMedia : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LPStaticPartitionMedia)
