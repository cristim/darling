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

@interface _DASActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivity)
@interface _DASActivityDependency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivityDependency)
@interface _DASActivityGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivityGroup)
@interface _DASActivityProgressWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivityProgressWrapper)
@interface _DASActivityRateLimit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivityRateLimit)
@interface _DASActivityRateLimitConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivityRateLimitConfiguration)
@interface _DASActivityResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASActivityResult)
@interface _DASBMHistogramBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASBMHistogramBuilder)
@interface _DASBMMinimumSpanConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASBMMinimumSpanConfiguration)
@interface _DASConfigurationLimiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASConfigurationLimiter)
@interface _DASContinuedProcessingWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASContinuedProcessingWrapper)
@interface _DASExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASExtension)
@interface _DASExtensionRemoteContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASExtensionRemoteContext)
@interface _DASFastPass : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASFastPass)
@interface _DASFileProtection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASFileProtection)
@interface _DASHistogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASHistogram)
@interface _DASInternalPolicyEvaluationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASInternalPolicyEvaluationMetadata)
@interface _DASLimiterResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASLimiterResponse)
@interface _DASLimitsUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASLimitsUtilities)
@interface _DASPlistParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASPlistParser)
@interface _DASPredictionTimeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASPredictionTimeline)
@interface _DASPriorityQueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASPriorityQueue)
@interface _DASScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASScheduler)
@interface _DASStrings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASStrings)
@interface _DASSubmissionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASSubmissionManager)
@interface _DASSubmissionRateLimiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASSubmissionRateLimiter)
@interface _DASSystemContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASSystemContext)
@interface _DASWidgetBudgetParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetBudgetParameters)
@interface _DASWidgetBudget : _DASWidgetBudgetParameters {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetBudget)
@interface _DASWidgetBudgetMigrationHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetBudgetMigrationHelper)
@interface _DASWidgetInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetInfo)
@interface _DASWidgetRefresh : _DASWidgetInfo {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetRefresh)
@interface _DASWidgetRefreshParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetRefreshParameters)
@interface _DASWidgetRefreshScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetRefreshScheduler)
@interface _DASWidgetView : _DASWidgetInfo {
}
@end
STUBGEN_CLASS_IMPL(_DASWidgetView)
@interface _DASWigetBudgetDecrementRequestResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DASWigetBudgetDecrementRequestResult)
@interface _OSPrewarmScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_OSPrewarmScheduler)
