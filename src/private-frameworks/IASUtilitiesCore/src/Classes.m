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

@interface IASAuthenticationAgentController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASAuthenticationAgentController)
@interface IASAuthenticationManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASAuthenticationManager)
@interface IASInputStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASInputStream)
@interface IASBZIP2InputStream : IASInputStream {
}
@end
STUBGEN_CLASS_IMPL(IASBZIP2InputStream)
@interface IASOutputStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASOutputStream)
@interface IASBZIP2OutputStream : IASOutputStream {
}
@end
STUBGEN_CLASS_IMPL(IASBZIP2OutputStream)
@interface IASBootTimeInstallClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASBootTimeInstallClient)
@interface IASBootTimeInstallManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASBootTimeInstallManager)
@interface IASBootTimeInstallableItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASBootTimeInstallableItem)
@interface IASChunklist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASChunklist)
@interface IASCredentialManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASCredentialManager)
@interface IASFilesystemUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASFilesystemUtils)
@interface IASLZMAInputStream : IASInputStream {
}
@end
STUBGEN_CLASS_IMPL(IASLZMAInputStream)
@interface IASLZMAOutputStream : IASOutputStream {
}
@end
STUBGEN_CLASS_IMPL(IASLZMAOutputStream)
@interface IASMutableChunklist : IASChunklist {
}
@end
STUBGEN_CLASS_IMPL(IASMutableChunklist)
@interface IASNVRAM : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASNVRAM)
@interface IASParallelCompressionInputStream : IASInputStream {
}
@end
STUBGEN_CLASS_IMPL(IASParallelCompressionInputStream)
@interface IASParallelCompressionOutputStream : IASOutputStream {
}
@end
STUBGEN_CLASS_IMPL(IASParallelCompressionOutputStream)
@interface IASSizeLimitedInputStream : IASInputStream {
}
@end
STUBGEN_CLASS_IMPL(IASSizeLimitedInputStream)
@interface IASStreamError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASStreamError)
@interface IASStreamFIFOQueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASStreamFIFOQueue)
@interface IASThreadSafeEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IASThreadSafeEvent)
@interface IASZLIBInputStream : IASInputStream {
}
@end
STUBGEN_CLASS_IMPL(IASZLIBInputStream)
@interface IASZLIBOutputStream : IASOutputStream {
}
@end
STUBGEN_CLASS_IMPL(IASZLIBOutputStream)
