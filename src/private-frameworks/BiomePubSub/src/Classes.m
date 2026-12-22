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

@interface BMBookmarkClasses : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkClasses)
@interface BMBookmarkNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkNode)
@interface BMBookmarkWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkWrapper)
@interface BMBookmarkablePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkablePublisher)
@interface BMBookmarkableSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkableSubscription)
@interface BPSAggregations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSAggregations)
@interface BPSAggregator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSAggregator)
@interface BPSApproxPercentileDigest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSApproxPercentileDigest)
@interface BPSApproxPercentileDigestCentroid : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSApproxPercentileDigestCentroid)
@interface BPSApproximateDistinctCount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSApproximateDistinctCount)
@interface BPSBookmarkableArrayEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSBookmarkableArrayEnumerator)
@interface BPSBookmarkableEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSBookmarkableEnumerator)
@interface BPSBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSBuffer)
@interface BPSBufferInner : NSObject {
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(BPSBufferInner)
@interface BPSCollect : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCollect)
@interface BPSCombineLatest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCombineLatest)
@interface BPSCompletion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCompletion)
@interface BPSCorrelate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelate)
@interface BPSCorrelateHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelateHandler)
@interface BPSCorrelateOrderedMerge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelateOrderedMerge)
@interface BPSCorrelationProducer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelationProducer)
@interface BPSCountWindow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCountWindow)
@interface BPSCountWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCountWindowAssigner)
@interface BPSCountWindowMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCountWindowMetadata)
@interface BPSCountWindowState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCountWindowState)
@interface BPSDebounce : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSDebounce)
@interface BPSDirectAssocationCorrelateHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSDirectAssocationCorrelateHandler)
@interface BPSDrivableSink : NSObject {
}
