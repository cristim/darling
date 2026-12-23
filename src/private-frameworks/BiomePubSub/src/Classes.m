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
@interface BPSPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSPublisher)
@interface BMBookmarkWrapper : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkWrapper)
@interface BMBookmarkablePublisher : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BMBookmarkablePublisher)
@interface BPSSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSubscription)
@interface BMBookmarkableSubscription : BPSSubscription {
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
@interface BPSBookmarkableEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSBookmarkableEnumerator)
@interface BPSBookmarkableArrayEnumerator : BPSBookmarkableEnumerator {
}
@end
STUBGEN_CLASS_IMPL(BPSBookmarkableArrayEnumerator)
@interface BPSBuffer : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSBuffer)
@interface BPSBufferInner : BMBookmarkableSubscription {
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(BPSBufferInner)
@interface BPSCollect : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSCollect)
@interface BPSCombineLatest : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSCombineLatest)
@interface BPSCompletion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCompletion)
@interface BPSCorrelate : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelate)
@interface BPSCorrelateHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelateHandler)
@interface BPSCorrelateOrderedMerge : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelateOrderedMerge)
@interface BPSCorrelationProducer : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(BPSCorrelationProducer)
@interface BPSWindow : BPSSubscription {
}
@end
STUBGEN_CLASS_IMPL(BPSWindow)
@interface BPSCountWindow : BPSWindow {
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
@interface BPSWindowState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSWindowState)
@interface BPSCountWindowState : BPSWindowState {
}
@end
STUBGEN_CLASS_IMPL(BPSCountWindowState)
@interface BPSDebounce : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSDebounce)
@interface BPSDirectAssocationCorrelateHandler : BPSCorrelateHandler {
}
@end
STUBGEN_CLASS_IMPL(BPSDirectAssocationCorrelateHandler)
@interface BPSDrivableSink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSDrivableSink)
@interface BPSEmpty : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(BPSEmpty)
@interface BPSFilter : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSFilter)
@interface BPSFilterProducer : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(BPSFilterProducer)
@interface BPSFlatMap : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSFlatMap)
@interface BPSFuture : BPSPublisher {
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
@interface BPSHandleEvents : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSHandleEvents)
@interface BPSHistogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSHistogram)
@interface BPSLast : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSLast)
@interface BPSMap : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSMap)
@interface BPSMerge : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSMerge)
@interface BPSMergeMany : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSMergeMany)
@interface BPSMulticast : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSMulticast)
@interface BPSMulticastDownstream : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSMulticastDownstream)
@interface BPSOrderedMerge : BMBookmarkablePublisher {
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
@interface BPSPassThroughSubject : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSPassThroughSubject)
@interface BPSReduce : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSReduce)
@interface BPSReduceProducer : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(BPSReduceProducer)
@interface BPSRemoveDuplicates : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSRemoveDuplicates)
@interface BPSScan : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSScan)
@interface BPSSequence : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSSequence)
@interface BPSSessionWindow : BPSWindow {
}
@end
STUBGEN_CLASS_IMPL(BPSSessionWindow)
@interface BPSSessionWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSessionWindowAssigner)
@interface BPSSessionWindowState : BPSWindowState {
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
@interface BPSSubscriptionStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSSubscriptionStatus)
@interface BPSThrottle : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSThrottle)
@interface BPSTimeWindowMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSTimeWindowMetadata)
@interface BPSTimeWindowProducer : BPSWindow {
}
@end
STUBGEN_CLASS_IMPL(BPSTimeWindowProducer)
@interface BPSTimeWindowState : BPSWindowState {
}
@end
STUBGEN_CLASS_IMPL(BPSTimeWindowState)
@interface BPSTimer : BPSPublisher {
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
@interface BPSWindower : BMBookmarkablePublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSWindower)
@interface BPSWindowerInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BPSWindowerInput)
@interface BPSZip : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSZip)
@interface BPSZipMany : BPSPublisher {
}
@end
STUBGEN_CLASS_IMPL(BPSZipMany)
@interface _BPSAbstractCombineLatest : BMBookmarkableSubscription {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCombineLatest)
@interface _BPSAbstractCombineLatestSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCombineLatestSide)
@interface _BPSAbstractCorrelateOrderedMerge : BMBookmarkableSubscription {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCorrelateOrderedMerge)
@interface _BPSAbstractCorrelateOrderedMergeSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractCorrelateOrderedMergeSide)
@interface _BPSAbstractOrderedMerge : BMBookmarkableSubscription {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractOrderedMerge)
@interface _BPSAbstractOrderedMergeSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractOrderedMergeSide)
@interface _BPSAbstractZip : BPSSubscription {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractZip)
@interface _BPSAbstractZipSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSAbstractZipSide)
@interface _BPSBookmarkedInner : BMBookmarkableSubscription {
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSBookmarkedInner)
@interface _BPSCollectInner : BPSReduceProducer {
}
@end
STUBGEN_CLASS_IMPL(_BPSCollectInner)
@interface _BPSCombineLatest2Inner : _BPSAbstractCombineLatest {
}
@end
STUBGEN_CLASS_IMPL(_BPSCombineLatest2Inner)
@interface _BPSCorrelateInner : BPSCorrelationProducer {
}
@end
STUBGEN_CLASS_IMPL(_BPSCorrelateInner)
@interface _BPSCorrelateOrderedMergeManyInner : _BPSAbstractCorrelateOrderedMerge {
}
@end
STUBGEN_CLASS_IMPL(_BPSCorrelateOrderedMergeManyInner)
@interface _BPSDebounceInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSDebounceInner)
@interface _BPSFilterInner : BPSFilterProducer {
}
@end
STUBGEN_CLASS_IMPL(_BPSFilterInner)
@interface _BPSFlatMapOuter : BMBookmarkableSubscription {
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
@interface _BPSHandleEventsInner : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(_BPSHandleEventsInner)
@interface _BPSInnerConduit : BMBookmarkableSubscription {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSInnerConduit)
@interface _BPSInnerFutureConduit : BPSSubscription {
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
@interface _BPSMerged : BMBookmarkableSubscription {
	id _downstreamLock;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_BPSMerged)
@interface _BPSMergedSide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSMergedSide)
@interface _BPSMulticastInner : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(_BPSMulticastInner)
@interface _BPSOrderedMergeManyInner : _BPSAbstractOrderedMerge {
}
@end
STUBGEN_CLASS_IMPL(_BPSOrderedMergeManyInner)
@interface _BPSReduceInner : BPSReduceProducer {
}
@end
STUBGEN_CLASS_IMPL(_BPSReduceInner)
@interface _BPSRemoveDuplicatesInner : BPSFilterProducer {
}
@end
STUBGEN_CLASS_IMPL(_BPSRemoveDuplicatesInner)
@interface _BPSScanInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSScanInner)
@interface _BPSSequenceInner : BMBookmarkableSubscription {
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
@interface _BPSWindowerInner : BMBookmarkableSubscription {
}
@end
STUBGEN_CLASS_IMPL(_BPSWindowerInner)
@interface _BPSWindowerSide : BPSSubscription {
}
@end
STUBGEN_CLASS_IMPL(_BPSWindowerSide)
@interface _BPSZip2Inner : _BPSAbstractZip {
}
@end
STUBGEN_CLASS_IMPL(_BPSZip2Inner)
@interface _BPSZipManyInner : _BPSAbstractZip {
}
@end
STUBGEN_CLASS_IMPL(_BPSZipManyInner)
