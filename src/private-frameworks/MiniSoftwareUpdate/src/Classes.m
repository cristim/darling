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

@interface MSUCatalog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUCatalog)
@interface MSUContentLocatorPackageSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUContentLocatorPackageSource)
@interface MSUDataDownloader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUDataDownloader)
@interface MSUNSURLConnectionDataDownloader : MSUDataDownloader {
}
@end
STUBGEN_CLASS_IMPL(MSUNSURLConnectionDataDownloader)
@interface MSUNSURLSessionDataDownloader : MSUDataDownloader {
}
@end
STUBGEN_CLASS_IMPL(MSUNSURLSessionDataDownloader)
@interface MSUPackage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUPackage)
@interface MSUPackageReference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUPackageReference)
@interface MSUProduct : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUProduct)
@interface MSUProductManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MSUProductManager)
