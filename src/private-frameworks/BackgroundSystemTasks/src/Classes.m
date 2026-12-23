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

@interface BGFastPassSystemTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGFastPassSystemTask)
@interface BGFastPassSystemTaskRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGFastPassSystemTaskRequest)
@interface BGNonRepeatingSystemTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGNonRepeatingSystemTask)
@interface BGNonRepeatingSystemTaskRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGNonRepeatingSystemTaskRequest)
@interface BGRepeatingSystemTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGRepeatingSystemTask)
@interface BGRepeatingSystemTaskRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGRepeatingSystemTaskRequest)
@interface BGSystemTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTask)
@interface BGSystemTaskCheckpoints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskCheckpoints)
@interface BGSystemTaskCompletionDependency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskCompletionDependency)
@interface BGSystemTaskPerformanceMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskPerformanceMetadata)
@interface BGSystemTaskProgressMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskProgressMetrics)
@interface BGSystemTaskRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskRequest)
@interface BGSystemTaskResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskResult)
@interface BGSystemTaskResultDependency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskResultDependency)
@interface BGSystemTaskScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskScheduler)
@interface BGSystemTaskStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskStatus)
@interface BGSystemTaskThroughputMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskThroughputMetrics)
@interface BGSystemTaskWorkload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BGSystemTaskWorkload)
