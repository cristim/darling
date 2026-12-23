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

@interface BatchMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BatchMetadata)
@interface FLAutoBugCapture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLAutoBugCapture)
@interface FLAutoBugHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLAutoBugHelper)
@interface FLContainerStorePathManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLContainerStorePathManager)
@interface FLDPGBatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLDPGBatch)
@interface FLDPGBatchFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLDPGBatchFactory)
@interface FLLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLLogger)
@interface FLLoggingContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLLoggingContext)
@interface FLSQLiteDatabaseConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLSQLiteDatabaseConnection)
@interface FLSQLitePersistence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLSQLitePersistence)
@interface FLWriteTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FLWriteTransaction)
@interface FeedbackLoggerFBFClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FeedbackLoggerFBFClient)
@interface UploadRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UploadRecord)
