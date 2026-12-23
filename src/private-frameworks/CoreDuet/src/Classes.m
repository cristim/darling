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

@interface CDMonitorManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CDMonitorManager)
@interface CloudFamilyAnalysisPETCloudFamilyAnalysisEvent : NSObject {
	id _batch;
	id _collectionId;
	id _contactEvents;
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(CloudFamilyAnalysisPETCloudFamilyAnalysisEvent)
@interface CloudFamilyAnalysisPETContactEvent : NSObject {
	id _callAvgDur;
	id _callBirthday;
	id _callDayRatio;
	id _callDurEveFri;
	id _callDurEveSat;
	id _callDurEveSun;
	id _callDurEveWeekday;
	id _callDurMorningFri;
	id _callDurMorningSat;
	id _callDurMorningSun;
	id _callDurMorningWeekday;
	id _callDurNightFri;
	id _callDurNightSat;
	id _callDurNightSun;
	id _callDurNightWeekday;
	id _callDurNoonFri;
	id _callDurNoonSat;
	id _callDurNoonSun;
	id _callDurNoonWeekday;
	id _callEveFri;
	id _callEveSat;
	id _callEveSun;
	id _callEveWeekday;
	id _callLongEveFri;
	id _callLongEveSat;
	id _callLongEveSun;
	id _callLongEveWeekday;
	id _callLongMorningFri;
	id _callLongMorningSat;
	id _callLongMorningSun;
	id _callLongMorningWeekday;
	id _callLongNightFri;
	id _callLongNightSat;
	id _callLongNightSun;
	id _callLongNightWeekday;
	id _callLongNoonFri;
	id _callLongNoonSat;
	id _callLongNoonSun;
	id _callLongNoonWeekday;
	id _callLongRatio;
	id _callMaxDur;
	id _callMorningFri;
	id _callMorningSat;
	id _callMorningSun;
	id _callMorningWeekday;
	id _callNightFri;
	id _callNightSat;
	id _callNightSun;
	id _callNightWeekday;
	id _callNoonFri;
	id _callNoonSat;
	id _callNoonSun;
	id _callNoonWeekday;
	id _callOutgoingRatio;
	id _callSixWeeks;
	id _callTotal;
	id _callTotalDur;
	id _callTwelveWeeks;
	id _callTwoWeeks;
	id _contactEmergency;
	id _contactEmergencyFamily;
	id _contactFamilyName;
	id _contactFamilyRelation;
	id _contactFavorite;
	id _contactInAirDrop;
	id _contactInAirDropAtHome;
	id _contactInFMFFavorite;
	id _contactInFMFFollowingMe;
	id _contactInFMFSharingWithMe;
	id _contactInHome;
	id _contactInPhotos;
	id _contactParent;
	id _contactRelation;
	id _firstPartyMsgDayRatio;
	id _firstPartyMsgEveFri;
	id _firstPartyMsgEveSat;
	id _firstPartyMsgEveSun;
	id _firstPartyMsgEveWeekday;
	id _firstPartyMsgMorningFri;
	id _firstPartyMsgMorningSat;
	id _firstPartyMsgMorningSun;
	id _firstPartyMsgMorningWeekday;
	id _firstPartyMsgNightFri;
	id _firstPartyMsgNightSat;
	id _firstPartyMsgNightSun;
	id _firstPartyMsgNightWeekday;
	id _firstPartyMsgNoonFri;
	id _firstPartyMsgNoonSat;
	id _firstPartyMsgNoonSun;
	id _firstPartyMsgNoonWeekday;
	id _firstPartyMsgOutgoingRatio;
	id _firstPartyMsgSixWeeks;
	id _firstPartyMsgTotal;
	id _firstPartyMsgTwoWeeks;
	id _has;
	id _thirdPartyMsgDayRatio;
	id _thirdPartyMsgEveFri;
	id _thirdPartyMsgEveSat;
	id _thirdPartyMsgEveSun;
	id _thirdPartyMsgEveWeekday;
	id _thirdPartyMsgMorningFri;
	id _thirdPartyMsgMorningSat;
	id _thirdPartyMsgMorningSun;
	id _thirdPartyMsgMorningWeekday;
	id _thirdPartyMsgNightFri;
	id _thirdPartyMsgNightSat;
	id _thirdPartyMsgNightSun;
	id _thirdPartyMsgNightWeekday;
	id _thirdPartyMsgNoonFri;
	id _thirdPartyMsgNoonSat;
	id _thirdPartyMsgNoonSun;
	id _thirdPartyMsgNoonWeekday;
	id _thirdPartyMsgTotal;
	id _thirdPartyMsgTwoWeeks;
}
@end
STUBGEN_CLASS_IMPL(CloudFamilyAnalysisPETContactEvent)
@interface CloudFamilyAnalysisPETContactEvents : NSObject {
	id _contactEvents;
}
@end
STUBGEN_CLASS_IMPL(CloudFamilyAnalysisPETContactEvents)
@interface FTCPPETInteraction : NSObject {
	id _duration;
	id _isInbound;
	id _mechanism;
	id _participants;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(FTCPPETInteraction)
@interface FTCPPETInteractionLogEvent : NSObject {
	id _hashedUserId;
	id _interactions;
	id _snapshotTimestamp;
}
@end
STUBGEN_CLASS_IMPL(FTCPPETInteractionLogEvent)
@interface FTCPPETParticipant : NSObject {
	id _hashedId;
	id _isContact;
}
@end
STUBGEN_CLASS_IMPL(FTCPPETParticipant)
@interface InteractionAnalysisPETInteractionEvent : NSObject {
	id _associatedMemberIDs;
	id _bundleID;
	id _direction;
	id _eventMechanism;
	id _interactionID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(InteractionAnalysisPETInteractionEvent)
@interface InteractionAnalysisPETInteractionEvents : NSObject {
	id _deviceID;
	id _interactionEvents;
}
@end
STUBGEN_CLASS_IMPL(InteractionAnalysisPETInteractionEvents)
@interface MailIntelligencePETContactEvent : NSObject {
	id _callAvgDur;
	id _callBirthday;
	id _callDurEveFri;
	id _callDurEveSat;
	id _callDurEveSun;
	id _callDurEveWeekday;
	id _callDurMorningFri;
	id _callDurMorningSat;
	id _callDurMorningSun;
	id _callDurMorningWeekday;
	id _callDurNightFri;
	id _callDurNightSat;
	id _callDurNightSun;
	id _callDurNightWeekday;
	id _callDurNoonFri;
	id _callDurNoonSat;
	id _callDurNoonSun;
	id _callDurNoonWeekday;
	id _callEveFri;
	id _callEveSat;
	id _callEveSun;
	id _callEveWeekday;
	id _callLongEveFri;
	id _callLongEveSat;
	id _callLongEveSun;
	id _callLongEveWeekday;
	id _callLongMorningFri;
	id _callLongMorningSat;
	id _callLongMorningSun;
	id _callLongMorningWeekday;
	id _callLongNightFri;
	id _callLongNightSat;
	id _callLongNightSun;
	id _callLongNightWeekday;
	id _callLongNoonFri;
	id _callLongNoonSat;
	id _callLongNoonSun;
	id _callLongNoonWeekday;
	id _callLongRatio;
	id _callMaxDur;
	id _callMorningFri;
	id _callMorningSat;
	id _callMorningSun;
	id _callMorningWeekday;
	id _callNightFri;
	id _callNightSat;
	id _callNightSun;
	id _callNightWeekday;
	id _callNoonFri;
	id _callNoonSat;
	id _callNoonSun;
	id _callNoonWeekday;
	id _callOutgoingRatio;
	id _callTotal;
	id _callTotalDur;
	id _contactEmergency;
	id _contactEmergencyFamily;
	id _contactFamilyName;
	id _contactFamilyRelation;
	id _contactFavorite;
	id _contactInAirDrop;
	id _contactInAirDropAtHome;
	id _contactInFMFFavorite;
	id _contactInFMFFollowingMe;
	id _contactInFMFSharingWithMe;
	id _contactInHome;
	id _contactInPhotos;
	id _contactParent;
	id _contactRelation;
	id _firstPartyMsgEveFri;
	id _firstPartyMsgEveSat;
	id _firstPartyMsgEveSun;
	id _firstPartyMsgEveWeekday;
	id _firstPartyMsgMorningFri;
	id _firstPartyMsgMorningSat;
	id _firstPartyMsgMorningSun;
	id _firstPartyMsgMorningWeekday;
	id _firstPartyMsgNightFri;
	id _firstPartyMsgNightSat;
	id _firstPartyMsgNightSun;
	id _firstPartyMsgNightWeekday;
	id _firstPartyMsgNoonFri;
	id _firstPartyMsgNoonSat;
	id _firstPartyMsgNoonSun;
	id _firstPartyMsgNoonWeekday;
	id _firstPartyMsgOutgoingRatio;
	id _firstPartyMsgTotal;
	id _has;
	id _mailIntelligenceContactId;
	id _thirdPartyMsgEveFri;
	id _thirdPartyMsgEveSat;
	id _thirdPartyMsgEveSun;
	id _thirdPartyMsgEveWeekday;
	id _thirdPartyMsgMorningFri;
	id _thirdPartyMsgMorningSat;
	id _thirdPartyMsgMorningSun;
	id _thirdPartyMsgMorningWeekday;
	id _thirdPartyMsgNightFri;
	id _thirdPartyMsgNightSat;
	id _thirdPartyMsgNightSun;
	id _thirdPartyMsgNightWeekday;
	id _thirdPartyMsgNoonFri;
	id _thirdPartyMsgNoonSat;
	id _thirdPartyMsgNoonSun;
	id _thirdPartyMsgNoonWeekday;
	id _thirdPartyMsgTotal;
}
@end
STUBGEN_CLASS_IMPL(MailIntelligencePETContactEvent)
@interface MailIntelligencePETContactEvents : NSObject {
	id _contactEvents;
}
@end
STUBGEN_CLASS_IMPL(MailIntelligencePETContactEvents)
@interface MailIntelligencePETMailIntelligenceAnalysisEvent : NSObject {
	id _batch;
	id _collectionId;
	id _contactEvents;
	id _mailIntelligenceUserId;
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(MailIntelligencePETMailIntelligenceAnalysisEvent)
@interface PersonLinkingLinkedPairEvent : NSObject {
	id _pairs;
	id _userID;
}
@end
STUBGEN_CLASS_IMPL(PersonLinkingLinkedPairEvent)
@interface PersonLinkingPerson : NSObject {
	id _emails;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(PersonLinkingPerson)
@interface PersonLinkingPersonPair : NSObject {
	id _confidence;
	id _grade;
	id _has;
	id _reason;
	id _sourcePerson;
	id _targetPerson;
}
@end
STUBGEN_CLASS_IMPL(PersonLinkingPersonPair)
@interface VisionSignalGradingEntry : NSObject {
	id _count;
	id _has;
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(VisionSignalGradingEntry)
@interface VisionSignalGradingVisionGrade : NSObject {
	id _cameraRollGrade;
	id _childAge;
	id _childGrade;
	id _extractedGrade;
	id _extractedSignals;
	id _has;
	id _identifier;
	id _imageGrade;
	id _numPeople;
}
@end
STUBGEN_CLASS_IMPL(VisionSignalGradingVisionGrade)
@interface VisionSignalGradingVisionGradeEvent : NSObject {
	id _popularityEntries;
	id _visionGrades;
}
@end
STUBGEN_CLASS_IMPL(VisionSignalGradingVisionGradeEvent)
@interface _CDAdvisedInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDAdvisedInteraction)
@interface _CDAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDAttachment)
@interface _CDAttachmentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDAttachmentRecord)
@interface _CDAutoSuCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDAutoSuCache)
@interface _CDAutoSuConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDAutoSuConfig)
@interface _CDCacheCandidate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDCacheCandidate)
@interface _CDCachedPeopleSuggestion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDCachedPeopleSuggestion)
@interface _CDCandidateInteractionTaxonomy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDCandidateInteractionTaxonomy)
@interface _CDComplications : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDComplications)
@interface _CDConstants : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDConstants)
@interface _CDContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContact)
@interface _CDContactChangeHistoryEventVisitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContactChangeHistoryEventVisitor)
@interface _CDContactRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContactRecord)
@interface _CDContactResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContactResolver)
@interface _CDContactStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDContactStatistics)
@interface _CDDataCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDataCollection)
@interface _CDDataCollectionAnonymizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDataCollectionAnonymizer)
@interface _CDDataCollectionSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDataCollectionSession)
@interface _CDDataCollectionUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDataCollectionUtilities)
@interface _CDDateRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDateRange)
@interface _CDDecommissionUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDecommissionUtils)
@interface _CDDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDDeviceInfo)
@interface _CDEntitlementsUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEntitlementsUtilities)
@interface _CDPortraitMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPortraitMetadataKey)
@interface _CDEntityMetadataKey : _CDPortraitMetadataKey {
}
@end
STUBGEN_CLASS_IMPL(_CDEntityMetadataKey)
@interface _CDErrorUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDErrorUtilities)
@interface _CDEventHandlerForActivityLevel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventHandlerForActivityLevel)
@interface _CDEventHandlerForAppInFocus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventHandlerForAppInFocus)
@interface _CDEventHandlerForDefaultPairedNearby : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventHandlerForDefaultPairedNearby)
@interface _CDEventHandlerForWatchNearby : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventHandlerForWatchNearby)
@interface _CDEventIndexerBookmark : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventIndexerBookmark)
@interface _CDEventIndexerContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventIndexerContext)
@interface _CDEventStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventStream)
@interface _CDEventStreamProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventStreamProperties)
@interface _CDEventStreams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventStreams)
@interface _CDEventStreamsRegister : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDEventStreamsRegister)
@interface _CDFileUtility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDFileUtility)
@interface _CDGenericInteractionRanker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDGenericInteractionRanker)
@interface _CDHashUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDHashUtilities)
@interface _CDHomeManagerUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDHomeManagerUtilities)
@interface _CDInBedDetection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInBedDetection)
@interface _CDInBedDetector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInBedDetector)
@interface _CDInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteraction)
@interface _CDInteractionAdviceEngine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionAdviceEngine)
@interface _CDInteractionAdvisor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionAdvisor)
@interface _CDInteractionAdvisorSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionAdvisorSettings)
@interface _CDInteractionAdvisorSimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionAdvisorSimple)
@interface _CDInteractionAdvisorUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionAdvisorUtils)
@interface _CDInteractionCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionCache)
@interface _CDInteractionFeedbackLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionFeedbackLogger)
@interface _CDInteractionHarvester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionHarvester)
@interface _CDInteractionPolicies : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionPolicies)
@interface _CDInteractionPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionPolicy)
@interface _CDInteractionRank : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionRank)
@interface _CDInteractionRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionRecord)
@interface _CDInteractionRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionRecorder)
@interface _CDInteractionStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionStore)
@interface _CDInteractionStoreNotificationReceiver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionStoreNotificationReceiver)
@interface _CDInteractionStoreNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDInteractionStoreNotifier)
@interface _CDKeywordRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDKeywordRecord)
@interface _CDLastInFirstOutLock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDLastInFirstOutLock)
@interface _CDLogging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDLogging)
@interface _CDMDSearchQueryDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDMDSearchQueryDelegate)
@interface _CDMailIntelligencePETDataCollectionUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDMailIntelligencePETDataCollectionUtilities)
@interface _CDMemoryUsageInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDMemoryUsageInterval)
@interface _CDMemoryUsageIntervalTracker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDMemoryUsageIntervalTracker)
@interface _CDMultiLevelRateLimiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDMultiLevelRateLimiter)
@interface _CDPerfMetric : NSObject {
	id _count;
	id _errorCount;
	id _lastElapsedTime;
	id _lastResultCount;
	id _lastUpdateTime;
	id _lock;
	id _maximumElapsedTime;
	id _minimumElapsedTime;
	id _totalElapsedTime;
}
@end
STUBGEN_CLASS_IMPL(_CDPerfMetric)
@interface _CDMutablePerfMetric : _CDPerfMetric {
	id _eventStatsTimerCounter;
	id _os_activity;
	id _os_activity_scope_state;
}
@end
STUBGEN_CLASS_IMPL(_CDMutablePerfMetric)
@interface _CDSizeMetric : NSObject {
	id _count;
	id _firstSize;
	id _firstUpdate;
	id _lastSize;
	id _lastUpdate;
	id _lock;
	id _maximumSize;
	id _minimumSize;
	id _scale;
	id _totalSizes;
}
@end
STUBGEN_CLASS_IMPL(_CDSizeMetric)
@interface _CDMutableSizeMetric : _CDSizeMetric {
}
@end
STUBGEN_CLASS_IMPL(_CDMutableSizeMetric)
@interface _CDObservationCenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDObservationCenter)
@interface _CDOpenDirectoryUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDOpenDirectoryUtilities)
@interface _CDPInteractionStoreDataHarvester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPInteractionStoreDataHarvester)
@interface _CDPModelTuning : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPModelTuning)
@interface _CDPModelTuningState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPModelTuningState)
@interface _CDPPredictionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPPredictionResult)
@interface _CDPSerializedDataHarvester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPSerializedDataHarvester)
@interface _CDPSimpleDataPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPSimpleDataPoint)
@interface _CDPSimpleModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPSimpleModel)
@interface _CDPSimpleModelParameterManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPSimpleModelParameterManager)
@interface _CDPSimpleModelParameterManagerAccountState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPSimpleModelParameterManagerAccountState)
@interface _CDPSimpleModelParameterManagerTuningValue : NSObject {
	id _lambda;
	id _score;
	id _threshold;
	id _w0;
}
@end
STUBGEN_CLASS_IMPL(_CDPSimpleModelParameterManagerTuningValue)
@interface _CDPaths : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPaths)
@interface _CDPeopleSuggester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPeopleSuggester)
@interface _CDPeopleSuggesterContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPeopleSuggesterContext)
@interface _CDPeopleSuggesterSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPeopleSuggesterSettings)
@interface _CDPerfMetricFamily : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPerfMetricFamily)
@interface _CDPeriodicScheduler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPeriodicScheduler)
@interface _CDPeriodicSchedulerJob : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPeriodicSchedulerJob)
@interface _CDPersistedCoalescingTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPersistedCoalescingTimer)
@interface _CDPersonLinkingDataCollectionTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPersonLinkingDataCollectionTask)
@interface _CDPortraitStreams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPortraitStreams)
@interface _CDPrivacyPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDPrivacyPolicy)
@interface _CDQueryInteractionAdvisor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDQueryInteractionAdvisor)
@interface _CDRateLimiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDRateLimiter)
@interface _CDRateAndTotalLimiter : _CDRateLimiter {
}
@end
STUBGEN_CLASS_IMPL(_CDRateAndTotalLimiter)
@interface _CDReceiverNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDReceiverNotifier)
@interface _CDSerializableKeyedData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSerializableKeyedData)
@interface _CDServerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDServerRequest)
@interface _CDSharedMemoryKeyValueStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSharedMemoryKeyValueStore)
@interface _CDSiriLearningSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSiriLearningSettings)
@interface _CDSizeMetricFamily : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSizeMetricFamily)
@interface _CDSleepForAutoSu : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSleepForAutoSu)
@interface _CDSleepPredictor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSleepPredictor)
@interface _CDSleepPredictorMath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSleepPredictorMath)
@interface _CDSocialInteractionAdvisor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSocialInteractionAdvisor)
@interface _CDSpotlightCachedContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightCachedContact)
@interface _CDSpotlightCoalescedDeletionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightCoalescedDeletionManager)
@interface _CDSpotlightCoalescedDeletionOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightCoalescedDeletionOperation)
@interface _CDSpotlightContactResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightContactResolver)
@interface _CDSpotlightDeletionOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightDeletionOperation)
@interface _CDSpotlightEventIndexer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightEventIndexer)
@interface _CDSpotlightEventIndexerDataSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightEventIndexerDataSource)
@interface _CDSpotlightItemRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightItemRecorder)
@interface _CDSpotlightItemRecorderOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightItemRecorderOperation)
@interface _CDSpotlightItemUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightItemUtils)
@interface _CDSpotlightQuerier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSpotlightQuerier)
@interface _CDStringTokenizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDStringTokenizer)
@interface _CDSuggestedPerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDSuggestedPerson)
@interface _CDTemporalInteractionAdvisor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDTemporalInteractionAdvisor)
@interface _CDTopicMetadataKey : _CDPortraitMetadataKey {
}
@end
STUBGEN_CLASS_IMPL(_CDTopicMetadataKey)
@interface _CDUncachedSentinel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDUncachedSentinel)
@interface _CDUserActivityCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDUserActivityCache)
@interface _CDVersionRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDVersionRecord)
@interface _CDVisionSignalGradingDataCollectionTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDVisionSignalGradingDataCollectionTask)
@interface _CDXPCCodecs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDXPCCodecs)
@interface _CDXPCEventPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDXPCEventPublisher)
@interface _CDXPCEventSubscriber : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CDXPCEventSubscriber)
@interface _DKActivityThrottler : NSObject {
	id _cache;
	id _delayScheduledActions;
	id _minimumIntervalScheduledActions;
	id _storeQueue;
}
@end
STUBGEN_CLASS_IMPL(_DKActivityThrottler)
@interface _DKAirPlayPredictionCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAirPlayPredictionCategory)
@interface _DKAirPlayPredictionMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAirPlayPredictionMetadataKey)
@interface _DKAlarmMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAlarmMetadataKey)
@interface _DKAlarmStateCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAlarmStateCategory)
@interface _DKAnyDoubleQuantity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAnyDoubleQuantity)
@interface _DKAnyIntegerCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAnyIntegerCategory)
@interface _DKAnyStringIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAnyStringIdentifier)
@interface _DKTombstoneRequirement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTombstoneRequirement)
@interface _DKAppActivityStreamTombstoneRequirement : _DKTombstoneRequirement {
}
@end
STUBGEN_CLASS_IMPL(_DKAppActivityStreamTombstoneRequirement)
@interface _DKAppClipUsageMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAppClipUsageMetadataKey)
@interface _DKAppInstallMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAppInstallMetadataKey)
@interface _DKAppIntentsStreamTombstoneRequirement : _DKTombstoneRequirement {
}
@end
STUBGEN_CLASS_IMPL(_DKAppIntentsStreamTombstoneRequirement)
@interface _DKAppMediaUsageMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAppMediaUsageMetadataKey)
@interface _DKAppUsageTombstoneRequirement : _DKTombstoneRequirement {
}
@end
STUBGEN_CLASS_IMPL(_DKAppUsageTombstoneRequirement)
@interface _DKApplicationActivityMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKApplicationActivityMetadataKey)
@interface _DKApplicationMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKApplicationMetadataKey)
@interface _DKAudioMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAudioMetadataKey)
@interface _DKAudioRouteCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKAudioRouteCategory)
@interface _DKBacklightMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBacklightMetadataKey)
@interface _DKBatteryPercentageQuantity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBatteryPercentageQuantity)
@interface _DKBatterySaverMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBatterySaverMetadataKey)
@interface _DKBehavioralRuleFeaturesMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBehavioralRuleFeaturesMetadataKey)
@interface _DKBiomePredicateScanner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBiomePredicateScanner)
@interface _DKBiomePredicateValueScanner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBiomePredicateValueScanner)
@interface _DKBiomeQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBiomeQuery)
@interface _DKBiomeStreamCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBiomeStreamCache)
@interface _DKBluetoothMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBluetoothMetadataKey)
@interface _DKBoolCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBoolCategory)
@interface _DKBulletinBoardMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBulletinBoardMetadataKey)
@interface _DKBundleIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKBundleIdentifier)
@interface _DKCKError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCKError)
@interface _DKCalendarMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCalendarMetadataKey)
@interface _DKCallMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCallMetadataKey)
@interface _DKObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKObject)
@interface _DKCategory : _DKObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCategory)
@interface _DKCategoryCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCategoryCache)
@interface _DKObjectMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKObjectMO)
@interface _DKCategoryMO : _DKObjectMO {
}
@end
STUBGEN_CLASS_IMPL(_DKCategoryMO)
@interface _DKObjectType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKObjectType)
@interface _DKCategoryType : _DKObjectType {
}
@end
STUBGEN_CLASS_IMPL(_DKCategoryType)
@interface _DKChangeSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKChangeSet)
@interface _DKChangeSetMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKChangeSetMO)
@interface _DKCloudUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCloudUtilities)
@interface _DKCompatibility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCompatibility)
@interface _DKContactsPrivacyMaintainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKContactsPrivacyMaintainer)
@interface _DKCoreDataStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCoreDataStorage)
@interface _DKCustomCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCustomCategory)
@interface _DKCustomIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCustomIdentifier)
@interface _DKCustomMetadataMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCustomMetadataMO)
@interface _DKCustomQuantity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKCustomQuantity)
@interface _DKDataProtectionMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDataProtectionMonitor)
@interface _DKDataProtectionStateMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDataProtectionStateMonitor)
@interface _DKDebugMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDebugMetadataKey)
@interface _DKDeviceActivityLevelFeedbackMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDeviceActivityLevelFeedbackMetadataKey)
@interface _DKDeviceActivityStandingQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDeviceActivityStandingQuery)
@interface _DKDeviceBatteryPercentageMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDeviceBatteryPercentageMetadataKey)
@interface _DKDeviceIdMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDeviceIdMetadataKey)
@interface _DKDeviceIsPluggedInMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDeviceIsPluggedInMetadataKey)
@interface _DKDeviceStandbyTimerMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDeviceStandbyTimerMetadataKey)
@interface _DKDigitalHealthMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDigitalHealthMetadataKey)
@interface _DKDiscoverabilitySignalsMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDiscoverabilitySignalsMetadataKey)
@interface _DKDiscoverabilityUsageMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDiscoverabilityUsageMetadataKey)
@interface _DKDiskSubsystemIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKDiskSubsystemIdentifier)
@interface _DKEligibleForPredictionTombstoneRequirement : _DKTombstoneRequirement {
}
@end
STUBGEN_CLASS_IMPL(_DKEligibleForPredictionTombstoneRequirement)
@interface _DKEntityCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEntityCategory)
@interface _DKEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEvent)
@interface _DKEventAdapter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventAdapter)
@interface _DKEventCKConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventCKConverter)
@interface _DKEventData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventData)
@interface _DKEventMO : _DKObjectMO {
}
@end
STUBGEN_CLASS_IMPL(_DKEventMO)
@interface _DKQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKQuery)
@interface _DKEventQuery : _DKQuery {
}
@end
STUBGEN_CLASS_IMPL(_DKEventQuery)
@interface _DKEventResultStatsCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventResultStatsCounter)
@interface _DKEventStatsCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStatsCollection)
@interface _DKEventStatsCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStatsCounter)
@interface _DKEventStatsCounterInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStatsCounterInternal)
@interface _DKEventStatsTimerCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStatsTimerCounter)
@interface _DKEventStatsUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStatsUtilities)
@interface _DKEventStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStream)
@interface _DKEventStreamCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventStreamCache)
@interface _DKEventTypeResultStatsCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventTypeResultStatsCounter)
@interface _DKEventTypeStatsCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventTypeStatsCounter)
@interface _DKEventTypeStatsTimerCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKEventTypeStatsTimerCounter)
@interface _DKFamilyPredictionMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKFamilyPredictionMetadataKey)
@interface _DKFetchDatabaseChangesOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKFetchDatabaseChangesOperation)
@interface _DKFetchRecordZoneChangesOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKFetchRecordZoneChangesOperation)
@interface _DKFetchRecordZonesOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKFetchRecordZonesOperation)
@interface _DKHistogram : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKHistogram)
@interface _DKHistogramMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKHistogramMO)
@interface _DKHistogramQuery : _DKQuery {
}
@end
STUBGEN_CLASS_IMPL(_DKHistogramQuery)
@interface _DKHistogramValueMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKHistogramValueMO)
@interface _DKHomeKitAccessoryControlIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKHomeKitAccessoryControlIdentifier)
@interface _DKHomeKitHomeAppViewIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKHomeKitHomeAppViewIdentifier)
@interface _DKHomeKitSceneIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKHomeKitSceneIdentifier)
@interface _DKIdentifier : _DKObject {
}
@end
STUBGEN_CLASS_IMPL(_DKIdentifier)
@interface _DKIdentifierMO : _DKObjectMO {
}
@end
STUBGEN_CLASS_IMPL(_DKIdentifierMO)
@interface _DKIdentifierType : _DKObjectType {
}
@end
STUBGEN_CLASS_IMPL(_DKIdentifierType)
@interface _DKIntentMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKIntentMetadataKey)
@interface _DKKeyValueMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKeyValueMO)
@interface _DKKeyValueStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKeyValueStore)
@interface _DKKnowledgeStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKnowledgeStorage)
@interface _DKKnowledgeStorageLogging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKnowledgeStorageLogging)
@interface _DKKnowledgeStorageSimpleKeyValueStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKnowledgeStorageSimpleKeyValueStore)
@interface _DKKnowledgeStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKnowledgeStore)
@interface _DKKnowledgeSyncStorageAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKKnowledgeSyncStorageAssertion)
@interface _DKLocalChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKLocalChanges)
@interface _DKLocationApplicationActivityMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKLocationApplicationActivityMetadataKey)
@interface _DKLocationIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKLocationIdentifier)
@interface _DKLocationMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKLocationMetadataKey)
@interface _DKMapsShareEtaFeedbackMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMapsShareEtaFeedbackMetadataKey)
@interface _DKMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMetadata)
@interface _DKMetadataHomeAppView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMetadataHomeAppView)
@interface _DKMetadataHomeKitAccessoryControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMetadataHomeKitAccessoryControl)
@interface _DKMetadataHomeKitScene : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMetadataHomeKitScene)
@interface _DKMetadataPersistenceLookupTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMetadataPersistenceLookupTable)
@interface _DKMicroLocationMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMicroLocationMetadataKey)
@interface _DKModifyRecordZonesOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKModifyRecordZonesOperation)
@interface _DKModifyRecordsOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKModifyRecordsOperation)
@interface _DKMotionCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMotionCategory)
@interface _DKMotionMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKMotionMetadataKey)
@interface _DKNotificationEventIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKNotificationEventIdentifier)
@interface _DKNotificationUsageMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKNotificationUsageMetadataKey)
@interface _DKNowPlayingMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKNowPlayingMetadataKey)
@interface _DKObjectFromMOCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKObjectFromMOCache)
@interface _DKObjectMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKObjectMOConverter)
@interface _DKObserverEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKObserverEntry)
@interface _DKOrientationMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKOrientationMetadataKey)
@interface _DKPRChangeSet : NSObject {
	id _deleteEventIDs;
	id _events;
}
@end
STUBGEN_CLASS_IMPL(_DKPRChangeSet)
@interface _DKPRCompressedChangeSet : NSObject {
	id _compressedData;
	id _uncompressedLength;
}
@end
STUBGEN_CLASS_IMPL(_DKPRCompressedChangeSet)
@interface _DKPREvent : NSObject {
	id _compatibilityVersion;
	id _confidence;
	id _creationDate;
	id _endDate;
	id _has;
	id _identifier;
	id _metadatas;
	id _source;
	id _startDate;
	id _stream;
	id _timeZone;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(_DKPREvent)
@interface _DKPREventData : NSObject {
	id _event;
	id _has;
	id _uncompressedLength;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(_DKPREventData)
@interface _DKPRMetadata : NSObject {
	id _entrys;
}
@end
STUBGEN_CLASS_IMPL(_DKPRMetadata)
@interface _DKPRMetadataEntry : NSObject {
	id _has;
	id _index;
	id _key;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(_DKPRMetadataEntry)
@interface _DKPRSource : NSObject {
	id _bundleID;
	id _deviceID;
	id _groupID;
	id _has;
	id _itemID;
	id _sourceID;
	id _userID;
}
@end
STUBGEN_CLASS_IMPL(_DKPRSource)
@interface _DKPRStream : NSObject {
	id _name;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(_DKPRStream)
@interface _DKPRValue : NSObject {
	id _blobValue;
	id _dateValue;
	id _doubleValue;
	id _has;
	id _integerValue;
	id _stringValue;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(_DKPRValue)
@interface _DKPRValueType : NSObject {
	id _type;
	id _typeCode;
}
@end
STUBGEN_CLASS_IMPL(_DKPRValueType)
@interface _DKPeopleSuggesterOutputForSiriNLMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPeopleSuggesterOutputForSiriNLMetadataKey)
@interface _DKSyncOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncOperation)
@interface _DKSyncCompositeOperation : _DKSyncOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncCompositeOperation)
@interface _DKPerformSyncDownOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncDownOperation)
@interface _DKPerformSyncDownPeerAdditionsOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncDownPeerAdditionsOperation)
@interface _DKPerformSyncDownPeerDeletionsOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncDownPeerDeletionsOperation)
@interface _DKPerformSyncDownPeerOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncDownPeerOperation)
@interface _DKPerformSyncUpChangeOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncUpChangeOperation)
@interface _DKPerformSyncUpHistoryAdditionsOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncUpHistoryAdditionsOperation)
@interface _DKPerformSyncUpHistoryDeletionsOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncUpHistoryDeletionsOperation)
@interface _DKPerformSyncUpHistoryOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKPerformSyncUpHistoryOperation)
@interface _DKPeriodMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPeriodMetadataKey)
@interface _DKPhotosEventStreams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPhotosEventStreams)
@interface _DKPhotosMetadataKeys : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPhotosMetadataKeys)
@interface _DKPlatform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPlatform)
@interface _DKPredicateValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPredicateValidator)
@interface _DKPredictionQuery : _DKEventQuery {
}
@end
STUBGEN_CLASS_IMPL(_DKPredictionQuery)
@interface _DKPredictionQueryFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPredictionQueryFeedback)
@interface _DKPredictionTimeline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPredictionTimeline)
@interface _DKPredictor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPredictor)
@interface _DKPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPreferences)
@interface _DKPrivacyMaintainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPrivacyMaintainer)
@interface _DKPrivacyPolicyEnforcer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKPrivacyPolicyEnforcer)
@interface _DKProtobufMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKProtobufMetadata)
@interface _DKQuantity : _DKObject {
}
@end
STUBGEN_CLASS_IMPL(_DKQuantity)
@interface _DKQuantityMO : _DKObjectMO {
}
@end
STUBGEN_CLASS_IMPL(_DKQuantityMO)
@interface _DKQuantityType : _DKObjectType {
}
@end
STUBGEN_CLASS_IMPL(_DKQuantityType)
@interface _DKQueryOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKQueryOperation)
@interface _DKRateLimitPolicyEnforcer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKRateLimitPolicyEnforcer)
@interface _DKRelevantShortcutMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKRelevantShortcutMetadataKey)
@interface _DKResourceIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKResourceIdentifier)
@interface _DKRoutineLocationCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKRoutineLocationCategory)
@interface _DKSafariHistoryMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSafariHistoryMetadataKey)
@interface _DKSearchFeedbackMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSearchFeedbackMetadataKey)
@interface _DKShareSheetFeedbackMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKShareSheetFeedbackMetadataKey)
@interface _DKShareSheetSuggestLessFeedbackMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKShareSheetSuggestLessFeedbackMetadataKey)
@interface _DKSiriIntentEventMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSiriIntentEventMetadataKey)
@interface _DKSiriServiceMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSiriServiceMetadataKey)
@interface _DKSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSource)
@interface _DKSourceMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSourceMO)
@interface _DKSourceMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSourceMOConverter)
@interface _DKStandingQueryExecutor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKStandingQueryExecutor)
@interface _DKStarkMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKStarkMetadataKey)
@interface _DKStructuredMetadataMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKStructuredMetadataMO)
@interface _DKSyncContextObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncContextObject)
@interface _DKSync2Coordinator : _DKSyncContextObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSync2Coordinator)
@interface _DKSync2Policy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSync2Policy)
@interface _DKSync2State : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSync2State)
@interface _DKSync3FeaturePolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSync3FeaturePolicy)
@interface _DKSync3Policy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSync3Policy)
@interface _DKSync3TransportPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSync3TransportPolicy)
@interface _DKSyncBlockCompositeOperation : _DKSyncCompositeOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncBlockCompositeOperation)
@interface _DKSyncBlockOperation : _DKSyncOperation {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncBlockOperation)
@interface _DKSyncChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncChanges)
@interface _DKSyncCloudKitKnowledgeStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncCloudKitKnowledgeStorage)
@interface _DKSyncContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncContext)
@interface _DKSyncContextObjectFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncContextObjectFactory)
@interface _DKSyncCoordinatorLogging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncCoordinatorLogging)
@interface _DKSyncDeletedEventIDs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncDeletedEventIDs)
@interface _DKSyncDownCloudKitKnowledgeStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncDownCloudKitKnowledgeStorage)
@interface _DKSyncErrors : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncErrors)
@interface _DKSyncHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncHistory)
@interface _DKSyncLocalKnowledgeStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncLocalKnowledgeStorage)
@interface _DKSyncMetadataStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncMetadataStorage)
@interface _DKSyncPeer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPeer)
@interface _DKSyncPeerInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPeerInfo)
@interface _DKSyncPeerMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPeerMO)
@interface _DKSyncPeerObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPeerObserver)
@interface _DKSyncPeerStatusTracker : _DKSyncContextObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPeerStatusTracker)
@interface _DKSyncPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPolicy)
@interface _DKSyncPowerlog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncPowerlog)
@interface _DKSyncRapportCommonStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncRapportCommonStorage)
@interface _DKSyncRapportStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncRapportStorage)
@interface _DKSyncRapportContextStorage : _DKSyncRapportStorage {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncRapportContextStorage)
@interface _DKSyncRapportKnowledgeStorage : _DKSyncRapportStorage {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncRapportKnowledgeStorage)
@interface _DKSyncSerializer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncSerializer)
@interface _DKSyncStreamsTombstoneRequirement : _DKTombstoneRequirement {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncStreamsTombstoneRequirement)
@interface _DKSyncToggle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncToggle)
@interface _DKSyncType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncType)
@interface _DKSyncUpCloudKitKnowledgeStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncUpCloudKitKnowledgeStorage)
@interface _DKSyncUrgencyTracker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncUrgencyTracker)
@interface _DKSyncWindow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncWindow)
@interface _DKSyncedFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSyncedFeatures)
@interface _DKSystemEventStreams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKSystemEventStreams)
@interface _DKThrottledActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKThrottledActivity)
@interface _DKTimerMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTimerMetadataKey)
@interface _DKTitleIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTitleIdentifier)
@interface _DKTombstoneMetadataKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTombstoneMetadataKey)
@interface _DKTombstoneNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTombstoneNotifier)
@interface _DKTombstonePolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTombstonePolicy)
@interface _DKTopicIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTopicIdentifier)
@interface _DKTristateCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKTristateCategory)
@interface _DKUIOrientationCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKUIOrientationCategory)
@interface _DKUUIDIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKUUIDIdentifier)
@interface _DKXPCKnowledgeStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DKXPCKnowledgeStore)
