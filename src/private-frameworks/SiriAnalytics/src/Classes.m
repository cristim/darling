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

@interface SiriAnalyticsClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsClient)
@interface AssistantSiriAnalytics : SiriAnalyticsClient {
}
@end
STUBGEN_CLASS_IMPL(AssistantSiriAnalytics)
@interface AssistantSiriAnalyticsClockWatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AssistantSiriAnalyticsClockWatcher)
@interface AssistantSiriAnalyticsService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AssistantSiriAnalyticsService)
@interface SiriAnalyticsClientMessageStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsClientMessageStream)
@interface SiriAnalyticsClientRuntimeConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsClientRuntimeConnection)
@interface SiriAnalyticsClockInactivityScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsClockInactivityScheduler)
@interface SiriAnalyticsDataCollectionPolicyClockObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsDataCollectionPolicyClockObserver)
@interface SiriAnalyticsDataVault : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsDataVault)
@interface SiriAnalyticsDebounce : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsDebounce)
@interface SiriAnalyticsLogicalClock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLogicalClock)
@interface SiriAnalyticsDerivativeClock : SiriAnalyticsLogicalClock {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsDerivativeClock)
@interface SiriAnalyticsDirectUploadTopic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsDirectUploadTopic)
@interface SiriAnalyticsError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsError)
@interface SiriAnalyticsFBFStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsFBFStorage)
@interface SiriAnalyticsInternalTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsInternalTelemetry)
@interface SiriAnalyticsLargeMessageStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLargeMessageStorage)
@interface SiriAnalyticsLargeMessageUploadProcessingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLargeMessageUploadProcessingResult)
@interface SiriAnalyticsLargeMessageUploadProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLargeMessageUploadProcessor)
@interface SiriAnalyticsLogicalClockStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLogicalClockStatistics)
@interface SiriAnalyticsLogicalClockSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLogicalClockSummary)
@interface SiriAnalyticsLogicalClocksProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLogicalClocksProvider)
@interface SiriAnalyticsLogicalClocksXPCHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLogicalClocksXPCHandler)
@interface SiriAnalyticsLogicalTimeStamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsLogicalTimeStamp)
@interface SiriAnalyticsMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMessage)
@interface SiriAnalyticsMessageProcessingStrategy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMessageProcessingStrategy)
@interface SiriAnalyticsMessageResolutionPipeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMessageResolutionPipeline)
@interface SiriAnalyticsMessageStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMessageStore)
@interface SiriAnalyticsMessageTopics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMessageTopics)
@interface SiriAnalyticsMetastore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMetastore)
@interface SiriAnalyticsMetastoreStreams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsMetastoreStreams)
@interface SiriAnalyticsOffDeviceTopics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsOffDeviceTopics)
@interface SiriAnalyticsOffDeviceTopicsShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsOffDeviceTopicsShim)
@interface SiriAnalyticsPersistentStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsPersistentStorage)
@interface SiriAnalyticsPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsPreferences)
@interface SiriAnalyticsPreprocessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsPreprocessor)
@interface SiriAnalyticsPrivateLearningStorageProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsPrivateLearningStorageProvider)
@interface SiriAnalyticsRawUnifiedStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsRawUnifiedStream)
@interface SiriAnalyticsRemoteService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsRemoteService)
@interface SiriAnalyticsRootClock : SiriAnalyticsLogicalClock {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsRootClock)
@interface SiriAnalyticsRuntimeConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsRuntimeConfiguration)
@interface SiriAnalyticsSensitiveConditionsLedger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsSensitiveConditionsLedger)
@interface SiriAnalyticsSensitiveConditionsObservers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsSensitiveConditionsObservers)
@interface SiriAnalyticsTag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsTag)
@interface SiriAnalyticsTagShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsTagShim)
@interface SiriAnalyticsTaggingXPCHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsTaggingXPCHandler)
@interface SiriAnalyticsTailToOSLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsTailToOSLog)
@interface SiriAnalyticsTimeAnnotatedMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsTimeAnnotatedMessage)
@interface SiriAnalyticsTimePeriodBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsTimePeriodBuffer)
@interface SiriAnalyticsUnifiedBiomeStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsUnifiedBiomeStream)
@interface SiriAnalyticsUnifiedMessageStreamHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsUnifiedMessageStreamHelper)
@interface SiriAnalyticsUserHistoryPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsUserHistoryPolicy)
@interface SiriAnalyticsWhiteRose : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsWhiteRose)
@interface SiriAnalyticsXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCConnection)
@interface SiriAnalyticsXPCConnectionEntitlements : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCConnectionEntitlements)
@interface SiriAnalyticsXPCConnectionHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCConnectionHandler)
@interface SiriAnalyticsXPCLargeMessageEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCLargeMessageEnvelope)
@interface SiriAnalyticsXPCMessageEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCMessageEnvelope)
@interface SiriAnalyticsXPCOrderedMessageEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCOrderedMessageEnvelope)
@interface SiriAnalyticsXPCServiceListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SiriAnalyticsXPCServiceListener)
@interface _TtC13SiriAnalytics13StagingReport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13SiriAnalytics13StagingReport)
@interface _TtC13SiriAnalytics16RawUnifiedStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13SiriAnalytics16RawUnifiedStream)
@interface _TtC13SiriAnalytics23BiomeSELFStreamProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13SiriAnalytics23BiomeSELFStreamProvider)
@interface _TtC13SiriAnalytics23RawUnifiedStreamMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13SiriAnalytics23RawUnifiedStreamMessage)
@interface _TtC13SiriAnalytics27SiriAnalyticsMessageStaging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13SiriAnalytics27SiriAnalyticsMessageStaging)
@interface _TtC13SiriAnalytics32SiriAnalyticsFirstUnlockObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC13SiriAnalytics32SiriAnalyticsFirstUnlockObserver)
