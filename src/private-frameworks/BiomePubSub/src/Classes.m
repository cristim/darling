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
@end
STUBGEN_CLASS_IMPL(BPSDrivableSink)
@interface BPSEmpty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSEmpty)
@interface BPSFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSFilter)
@interface BPSFilterProducer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSFilterProducer)
@interface BPSFlatMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSFlatMap)
@interface BPSFuture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSFuture)
@interface BPSFutureResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSFutureResult)
@interface BPSGroupedPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSGroupedPublisher)
@interface BPSHandleEvents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSHandleEvents)
@interface BPSHistogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSHistogram)
@interface BPSLast : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSLast)
@interface BPSMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSMap)
@interface BPSMerge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSMerge)
@interface BPSMergeMany : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSMergeMany)
@interface BPSMulticast : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSMulticast)
@interface BPSMulticastDownstream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSMulticastDownstream)
@interface BPSOrderedMerge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSOrderedMerge)
@interface BPSOrderedMergeUpstreamState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSOrderedMergeUpstreamState)
@interface BPSPBApproxPercentileDigest : NSObject {
	id _bufferMultiplier;
	id _centroidCount;
	id _centroidMeans;
	id _centroidWeights;
	id _has;
	id _max;
	id _min;
}
@end
STUBGEN_CLASS_IMPL(BPSPBApproxPercentileDigest)
@interface BPSPartialCompletion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSPartialCompletion)
@interface BPSPassThroughSubject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSPassThroughSubject)
@interface BPSPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSPublisher)
@interface BPSReduce : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSReduce)
@interface BPSReduceProducer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSReduceProducer)
@interface BPSRemoveDuplicates : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSRemoveDuplicates)
@interface BPSScan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSScan)
@interface BPSSequence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSequence)
@interface BPSSessionWindow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSessionWindow)
@interface BPSSessionWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSessionWindowAssigner)
@interface BPSSessionWindowState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSessionWindowState)
@interface BPSSink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSink)
@interface BPSSlidingWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSlidingWindowAssigner)
@interface BPSSubscriberList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSubscriberList)
@interface BPSSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSubscription)
@interface BPSSubscriptionStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSubscriptionStatus)
@interface BPSThrottle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSThrottle)
@interface BPSTimeWindowMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTimeWindowMetadata)
@interface BPSTimeWindowProducer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTimeWindowProducer)
@interface BPSTimeWindowState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTimeWindowState)
@interface BPSTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTimer)
@interface BPSTumblingWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTumblingWindowAssigner)
@interface BPSTuple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTuple)
@interface BPSWindow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSWindow)
@interface BPSWindowState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSWindowState)
@interface BPSWindower : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSWindower)
@interface BPSWindowerInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSWindowerInput)
@interface BPSZip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSZip)
@interface BPSZipMany : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSZipMany)
@interface _BPSAbstractCombineLatest : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCombineLatest)
@interface _BPSAbstractCombineLatestSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCombineLatestSide)
@interface _BPSAbstractCorrelateOrderedMerge : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCorrelateOrderedMerge)
@interface _BPSAbstractCorrelateOrderedMergeSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCorrelateOrderedMergeSide)
@interface _BPSAbstractOrderedMerge : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractOrderedMerge)
@interface _BPSAbstractOrderedMergeSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractOrderedMergeSide)
@interface _BPSAbstractZip : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractZip)
@interface _BPSAbstractZipSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractZipSide)
@interface _BPSBookmarkedInner : NSObject {
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSBookmarkedInner)
@interface _BPSCollectInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSCollectInner)
@interface _BPSCombineLatest2Inner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSCombineLatest2Inner)
@interface _BPSCorrelateInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSCorrelateInner)
@interface _BPSCorrelateOrderedMergeManyInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSCorrelateOrderedMergeManyInner)
@interface _BPSDebounceInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSDebounceInner)
@interface _BPSFilterInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSFilterInner)
@interface _BPSFlatMapOuter : NSObject {
	id _downstreamLock;
	id _lock;
	id _outerLock;
}
@end
STUBGEN_CLASS_IMPL(_BPSFlatMapOuter)
@interface _BPSFlatMapSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSFlatMapSide)
@interface _BPSHandleEventsInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSHandleEventsInner)
@interface _BPSInnerConduit : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSInnerConduit)
@interface _BPSInnerFutureConduit : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSInnerFutureConduit)
@interface _BPSLastInnser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSLastInnser)
@interface _BPSMapInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSMapInner)
@interface _BPSMerged : NSObject {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSMerged)
@interface _BPSMergedSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSMergedSide)
@interface _BPSMulticastInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSMulticastInner)
@interface _BPSOrderedMergeManyInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSOrderedMergeManyInner)
@interface _BPSReduceInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSReduceInner)
@interface _BPSRemoveDuplicatesInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSRemoveDuplicatesInner)
@interface _BPSScanInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSScanInner)
@interface _BPSSequenceInner : NSObject {
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSSequenceInner)
@interface _BPSThrottleInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSThrottleInner)
@interface _BPSTimerInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSTimerInner)
@interface _BPSWindowerInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSWindowerInner)
@interface _BPSWindowerSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSWindowerSide)
@interface _BPSZip2Inner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSZip2Inner)
@interface _BPSZipManyInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSZipManyInner)
