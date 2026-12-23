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

@interface IDDiagnosticsConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDDiagnosticsConnection)
@interface IDDiagnosticsGPUGatherStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDDiagnosticsGPUGatherStatistics)
@interface IDDiagnosticsManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDDiagnosticsManager)
@interface IDDiagnosticsServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDDiagnosticsServer)
@interface IDDiagnosticsStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDDiagnosticsStore)
@interface IDDiagnosticsTransport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IDDiagnosticsTransport)
