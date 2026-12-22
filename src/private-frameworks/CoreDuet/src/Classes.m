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
@interface _CDEntityMetadataKey : NSObject {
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
@interface _CDMutablePerfMetric : NSObject {
	id _eventStatsTimerCounter;
	id _os_activity;
	id _os_activity_scope_state;
}
@end
STUBGEN_CLASS_IMPL(_CDMutablePerfMetric)
@interface _CDMutableSizeMetric : NSObject {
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
