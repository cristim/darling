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

@interface AWDBTLEConnectionStats : NSObject {
	id _complete;
	id _dc0;
	id _dc1;
	id _dc2;
	id _dc3;
	id _dc4;
	id _dc5;
	id _has;
	id _peakOutage;
	id _start;
	id _totalDuration;
}
@end
STUBGEN_CLASS_IMPL(AWDBTLEConnectionStats)
@interface AWDCFNetworkCacheMetrics : NSObject {
	id _bundleID;
	id _has;
	id _timestamp;
	id _totalBytesWritten;
}
@end
STUBGEN_CLASS_IMPL(AWDCFNetworkCacheMetrics)
@interface AWDCFNetworkStreamTaskTiming : NSObject {
	id _connectEnd;
	id _connectStart;
	id _connected;
	id _connectionInit;
	id _domainLookupEnd;
	id _domainLookupStart;
	id _firstRead;
	id _firstWrite;
	id _has;
	id _isCellular;
	id _procname;
	id _resumeStart;
	id _secureConnectionStart;
	id _taskCreationStart;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCFNetworkStreamTaskTiming)
@interface AWDCFNetworkTaskMetrics : NSObject {
	id _activityUUID;
	id _didCompleteWithError;
	id _error;
	id _has;
	id _isBackground;
	id _numberOfRedirects;
	id _numberOfRetries;
	id _schedulingTier;
	id _taskResume;
	id _taskType;
	id _timestamp;
	id _transactionMetrics;
	id _underlyingError;
	id _underlyingErrorDomain;
	id _unused;
}
@end
STUBGEN_CLASS_IMPL(AWDCFNetworkTaskMetrics)
@interface AWDCFNetworkTransactionMetrics : NSObject {
	id _apsRelayAttempted;
	id _apsRelaySucceeded;
	id _connectionUUID;
	id _has;
	id _http3Status;
	id _isRedirected;
	id _networkLoadType;
	id _networkProtocolName;
	id _requestEnd;
	id _requestStart;
	id _responseEnd;
	id _responseStart;
	id _reusedConnection;
	id _timestamp;
	id _totalBytesExpectedToRead;
	id _totalBytesExpectedToWrite;
	id _totalBytesRead;
	id _totalBytesWritten;
}
@end
STUBGEN_CLASS_IMPL(AWDCFNetworkTransactionMetrics)
@interface AWDCFNetworkW3CNavigationTiming : NSObject {
	id _connectEnd;
	id _connectStart;
	id _domainLookupEnd;
	id _domainLookupStart;
	id _fetchStart;
	id _has;
	id _hostname;
	id _isCellular;
	id _isReused;
	id _procname;
	id _redirectCount;
	id _redirectCountW3C;
	id _redirectEnd;
	id _redirectStart;
	id _requestStart;
	id _responseEnd;
	id _responseStart;
	id _secureConnectionStart;
	id _timestamp;
	id _url;
}
@end
STUBGEN_CLASS_IMPL(AWDCFNetworkW3CNavigationTiming)
@interface AWDCaptiveSession : NSObject {
	id _appTriggeredPassiveSymptom;
	id _autoLoginCarrierID;
	id _autoLoginFailed;
	id _autoLoginType;
	id _detectedNotCaptiveHandledByCNP;
	id _durationNetworkNotCaptive;
	id _durationOnNetwork;
	id _handlerCNP;
	id _handlerCNPTriggeredLogOff;
	id _has;
	id _installedCNPDisplayIDs;
	id _isDetectedCaptive;
	id _nonCaptiveDetectedAsCaptive;
	id _passiveCaptivityCorrectDetection;
	id _passiveCaptivityDetected;
	id _passiveCaptivityIncorrectDetection;
	id _passiveCaptivitySymptom;
	id _redirectURLType;
	id _result;
	id _timestamp;
	id _websheetProbeCount;
	id _websheetScrapeResult;
	id _websheetScraped;
	id _whiteListProbeCompletionTime;
	id _whiteListProbeStatus;
	id _wisprDetected;
}
@end
STUBGEN_CLASS_IMPL(AWDCaptiveSession)
@interface AWDChipCountersRx : NSObject {
	id _has;
	id _rxbadcm;
	id _rxbadda;
	id _rxbadds;
	id _rxbadproto;
	id _rxbadsrcmac;
	id _rxbyte;
	id _rxctl;
	id _rxerror;
	id _rxfilter;
	id _rxfragerr;
	id _rxframe;
	id _rxgiant;
	id _rxnobuf;
	id _rxnondata;
	id _rxnoscb;
	id _rxrtry;
	id _rxrunt;
}
@end
STUBGEN_CLASS_IMPL(AWDChipCountersRx)
@interface AWDChipCountersTx : NSObject {
	id _has;
	id _txbyte;
	id _txchit;
	id _txcmiss;
	id _txctl;
	id _txerror;
	id _txframe;
	id _txnoassoc;
	id _txnobuf;
	id _txprshort;
	id _txretrans;
	id _txrunt;
	id _txserr;
}
@end
STUBGEN_CLASS_IMPL(AWDChipCountersTx)
@interface AWDChipErrorCountersTx : NSObject {
	id _has;
	id _txchanrej;
	id _txexptime;
	id _txphycrs;
	id _txphyerr;
	id _txuflo;
}
@end
STUBGEN_CLASS_IMPL(AWDChipErrorCountersTx)
@interface AWDControlFrames : NSObject {
	id _ack;
	id _blockAck;
	id _blockAckRequest;
	id _cFend;
	id _cFendCFack;
	id _cts;
	id _has;
	id _psPoll;
	id _rts;
}
@end
STUBGEN_CLASS_IMPL(AWDControlFrames)
@interface AWDCoreRoutineAssetVersion : NSObject {
	id _contentVersion;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineAssetVersion)
@interface AWDCoreRoutineDeletionGroupStats : NSObject {
	id _has;
	id _itemType;
	id _oldestRecordAgeInDays;
	id _records;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineDeletionGroupStats)
@interface AWDCoreRoutineDeletionRecordStats : NSObject {
	id _ageInDays;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineDeletionRecordStats)
@interface AWDCoreRoutineDeletionStats : NSObject {
	id _deleteType;
	id _groups;
	id _has;
	id _syncEnabled;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineDeletionStats)
@interface AWDCoreRoutineFMCAssistanceInstance : NSObject {
	id _assistanceType;
	id _assistanceValue;
	id _has;
	id _parkingId;
	id _timestamp;
	id _uiPlacement;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCAssistanceInstance)
@interface AWDCoreRoutineFMCCarParkedInstance : NSObject {
	id _has;
	id _horizontalAccuracy;
	id _locationType;
	id _parkingId;
	id _qualityIndicator;
	id _timestamp;
	id _triggerTypes;
	id _userAssistanceRequired;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCCarParkedInstance)
@interface AWDCoreRoutineFMCDailyAssessment : NSObject {
	id _assistances;
	id _assistedParkingEvents;
	id _duration;
	id _engagedParkingEvents;
	id _engagements;
	id _has;
	id _locationType;
	id _parkingEvents;
	id _suppressedParkingEvents;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCDailyAssessment)
@interface AWDCoreRoutineFMCDailyAssessments : NSObject {
	id _assessments;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCDailyAssessments)
@interface AWDCoreRoutineFMCReturnToCarInstance : NSObject {
	id _has;
	id _horizontalAccuracy;
	id _horizontalDistance;
	id _parkingId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCReturnToCarInstance)
@interface AWDCoreRoutineFMCVehicleConnectionEventInstance : NSObject {
	id _eventType;
	id _has;
	id _timestamp;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCVehicleConnectionEventInstance)
@interface AWDCoreRoutineFMCViewedInstance : NSObject {
	id _has;
	id _parkingId;
	id _timestamp;
	id _uiPlacement;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineFMCViewedInstance)
@interface AWDCoreRoutineHeroAppEngagementInstance : NSObject {
	id _actionType;
	id _has;
	id _suggestionId;
	id _timestamp;
	id _uiPlacement;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHeroAppEngagementInstance)
@interface AWDCoreRoutineHeroAppImpressionInstance : NSObject {
	id _has;
	id _suggestionId;
	id _timestamp;
	id _uiPlacement;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHeroAppImpressionInstance)
@interface AWDCoreRoutineHeroAppSuggestionInstance : NSObject {
	id _bundleId;
	id _has;
	id _installed;
	id _lat;
	id _lon;
	id _suggestionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHeroAppSuggestionInstance)
@interface AWDCoreRoutineHintSourceSubmissionInstance : NSObject {
	id _has;
	id _hintSource;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHintSourceSubmissionInstance)
@interface AWDCoreRoutineHintSourceSubmissionSet : NSObject {
	id _has;
	id _instances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHintSourceSubmissionSet)
@interface AWDCoreRoutineHintSourceUsageInstance : NSObject {
	id _has;
	id _hintSource;
	id _isLOI;
	id _isVisit;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHintSourceUsageInstance)
@interface AWDCoreRoutineHintSourceUsageSet : NSObject {
	id _has;
	id _instances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHintSourceUsageSet)
@interface AWDCoreRoutineHistogramBin : NSObject {
	id _count;
	id _has;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineHistogramBin)
@interface AWDCoreRoutineLMPAutofillSelectedInstance : NSObject {
	id _eventId;
	id _has;
	id _interaction;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLMPAutofillSelectedInstance)
@interface AWDCoreRoutineLMPDailyAssessment : NSObject {
	id _dailyEvents;
	id _eventsWithLMPLocation;
	id _eventsWithLocation;
	id _eventsWithMaybeLocation;
	id _has;
	id _timestamp;
	id _visitLMPLocation;
	id _visitLocation;
	id _visitMaybeLocation;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLMPDailyAssessment)
@interface AWDCoreRoutineLMPRequestedInstance : NSObject {
	id _confidence;
	id _eventId;
	id _has;
	id _occurrences;
	id _reason;
	id _suggested;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLMPRequestedInstance)
@interface AWDCoreRoutineLMPResponseInstance : NSObject {
	id _eventId;
	id _has;
	id _interaction;
	id _selected;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLMPResponseInstance)
@interface AWDCoreRoutineLMPScoreBoard : NSObject {
	id _has;
	id _instances;
	id _secondaryInstances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLMPScoreBoard)
@interface AWDCoreRoutineLMPScoreBoardInstance : NSObject {
	id _corrects;
	id _has;
	id _incorrects;
	id _invalids;
	id _keyword;
	id _unknowns;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLMPScoreBoardInstance)
@interface AWDCoreRoutineLearnedLocationReconciliationVisit : NSObject {
	id _alternativeVisits;
	id _datapointCount;
	id _deviceClass;
	id _didUnlock;
	id _has;
	id _newPlace;
	id _percentageTransitions;
	id _percentageVisits;
	id _placeAOIPOI;
	id _placeLabelType;
	id _placeType;
	id _timestamp;
	id _watchPresent;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLearnedLocationReconciliationVisit)
@interface AWDCoreRoutineLearnedLocationReconciliationVisitDensity : NSObject {
	id _countDeviceLost;
	id _has;
	id _timestamp;
	id _totalBranchCount;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLearnedLocationReconciliationVisitDensity)
@interface AWDCoreRoutineLearnedLocationTrainingMetrics : NSObject {
	id _has;
	id _intervalSinceLastAttempt;
	id _latency;
	id _locationsProcessed;
	id _maxIntervalBetweenLocations;
	id _placeCountDevice;
	id _placeCountTotal;
	id _places;
	id _timestamp;
	id _trainedVisits;
	id _visitCountDevice;
	id _visitCountTotal;
	id _visits;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLearnedLocationTrainingMetrics)
@interface AWDCoreRoutineLearnedRouteInstance : NSObject {
	id _failureReason;
	id _has;
	id _latitudeTruncated;
	id _length;
	id _locationTypeHistograms;
	id _longitudeTruncated;
	id _majorGapLengths;
	id _numberOfFilteredLocations;
	id _numberOfInputLocations;
	id _recoveryTime;
	id _roadClassHistograms;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLearnedRouteInstance)
@interface AWDCoreRoutineLocationAwarenessBasicHistogram : NSObject {
	id _counts;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLocationAwarenessBasicHistogram)
@interface AWDCoreRoutineLocationAwarenessHeartbeatStatistics : NSObject {
	id _duration;
	id _has;
	id _heartbeatActiveRequestCount;
	id _heartbeatTimerFiringCount;
	id _heartbeatValidLocationCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLocationAwarenessHeartbeatStatistics)
@interface AWDCoreRoutineLocationAwarenessIntervalHistogram : NSObject {
	id _anyPositiveIntervalHistograms;
	id _duration;
	id _has;
	id _lessThan10mIntervalHistograms;
	id _lessThan200mIntervalHistograms;
	id _lessThan25mIntervalHistograms;
	id _lessThan55mIntervalHistograms;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLocationAwarenessIntervalHistogram)
@interface AWDCoreRoutineLocationAwarenessLocationTimeHistograms : NSObject {
	id _anyPositiveHistogram;
	id _duration;
	id _has;
	id _lessThan10mHistogram;
	id _lessThan200mHistogram;
	id _lessThan20mHistogram;
	id _lessThan55mHistogram;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLocationAwarenessLocationTimeHistograms)
@interface AWDCoreRoutineLocationAwarenessStatistics : NSObject {
	id _activeRequestCount;
	id _activeRequestInterrupted;
	id _activeRequestTimeoutWithCoarseLocation;
	id _activeRequestTimeoutWithLocationServiceDisabled;
	id _activeRequestTimeoutWithLocationServiceEnabledRoutineDisabled;
	id _activeRequestTimeoutWithLocationServiceEnabledRoutineEnabledWifiOff;
	id _activeRequestTimeoutWithOtherReasons;
	id _duration;
	id _has;
	id _skippedRequestDueToRecentFix;
	id _skippedRequestDueToStationary;
	id _timerFiringCount;
	id _timerFiringDelayedCount;
	id _timerFiringDelayedMaxSeconds;
	id _timerFiringDelayedTotalSeconds;
	id _timestamp;
	id _validLocationCount;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLocationAwarenessStatistics)
@interface AWDCoreRoutineLocationTypeItem : NSObject {
	id _has;
	id _locationType;
	id _percentage;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineLocationTypeItem)
@interface AWDCoreRoutineMagicMomentsSuggestionInstance : NSObject {
	id _confidence;
	id _durationSinceLastSuggestion;
	id _has;
	id _reposponceTime;
	id _suggestionId;
	id _suggestions;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicMomentsSuggestionInstance)
@interface AWDCoreRoutineMagicalMomentsExpertInstance : NSObject {
	id _addons;
	id _confidence;
	id _expertType;
	id _has;
	id _instances;
	id _modelType;
	id _sampleCounts;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicalMomentsExpertInstance)
@interface AWDCoreRoutineMagicalMomentsExperts : NSObject {
	id _durationSinceLastSuccessfulTraining;
	id _experts;
	id _has;
	id _suggestions;
	id _timestamp;
	id _trainingTime;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicalMomentsExperts)
@interface AWDCoreRoutineMagicalMomentsFeatureAddon : NSObject {
	id _has;
	id _name;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicalMomentsFeatureAddon)
@interface AWDCoreRoutineMagicalMomentsIndividualMoment : NSObject {
	id _expertType;
	id _has;
	id _modelType;
	id _suggestionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicalMomentsIndividualMoment)
@interface AWDCoreRoutineMagicalMomentsRecommendedAppsHistogramInstance : NSObject {
	id _bundleId;
	id _confidence;
	id _has;
	id _rank;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicalMomentsRecommendedAppsHistogramInstance)
@interface AWDCoreRoutineMagicalMomentsRecommendedAppsHistogramSet : NSObject {
	id _confidenceOfMostConfidentModel;
	id _durationSinceLastSuccessfulTraining;
	id _fallbackModelConfidence;
	id _has;
	id _instances;
	id _modelType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMagicalMomentsRecommendedAppsHistogramSet)
@interface AWDCoreRoutineMapItem : NSObject {
	id _has;
	id _hasMuid;
	id _mapItemSources;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineMapItem)
@interface AWDCoreRoutineModelAlgorithmInstance : NSObject {
	id _addressComponentMatches;
	id _distanceFromTruth;
	id _efficacy;
	id _has;
	id _isRotted;
	id _previousType;
	id _source;
	id _truthSource;
	id _truthType;
	id _type;
	id _uncertainty;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelAlgorithmInstance)
@interface AWDCoreRoutineModelAlgorithmSet : NSObject {
	id _has;
	id _instances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelAlgorithmSet)
@interface AWDCoreRoutineModelAvailability : NSObject {
	id _availability;
	id _has;
	id _precisionRecall;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelAvailability)
@interface AWDCoreRoutineModelClusterMovementInstance : NSObject {
	id _distance;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelClusterMovementInstance)
@interface AWDCoreRoutineModelClusterMovementNoiseSet : NSObject {
	id _has;
	id _instances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelClusterMovementNoiseSet)
@interface AWDCoreRoutineModelClusterStandardDeviationInstance : NSObject {
	id _entryStandardDeviation;
	id _exitStandardDeviation;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelClusterStandardDeviationInstance)
@interface AWDCoreRoutineModelClusterStandardDeviationSet : NSObject {
	id _has;
	id _instances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelClusterStandardDeviationSet)
@interface AWDCoreRoutineModelConsistencyReconsolidation : NSObject {
	id _countOfReconsolidatedLOIs;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelConsistencyReconsolidation)
@interface AWDCoreRoutineModelDominantPlaceCount : NSObject {
	id _count;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelDominantPlaceCount)
@interface AWDCoreRoutineModelLearnedNonGeocodeableEvents : NSObject {
	id _has;
	id _learnedNongeocodableEvents;
	id _nongeocodableEvents;
	id _timestamp;
	id _unlearnedNongeocodableEvents;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelLearnedNonGeocodeableEvents)
@interface AWDCoreRoutineModelLength : NSObject {
	id _has;
	id _length;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelLength)
@interface AWDCoreRoutineModelStatus : NSObject {
	id _enabled;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelStatus)
@interface AWDCoreRoutineModelTransitionInstance : NSObject {
	id _distance;
	id _duration;
	id _has;
	id _transitionHistogram;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelTransitionInstance)
@interface AWDCoreRoutineModelTransitionSet : NSObject {
	id _has;
	id _instances;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelTransitionSet)
@interface AWDCoreRoutineModelVisitCount : NSObject {
	id _count;
	id _has;
	id _timestamp;
	id _visits;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineModelVisitCount)
@interface AWDCoreRoutinePersistenceMirroringAccountDevices : NSObject {
	id _has;
	id _profiles;
	id _timestamp;
	id _topDeviceClass;
	id _totalPlaces;
	id _totalTransitions;
	id _totalVisits;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceMirroringAccountDevices)
@interface AWDCoreRoutinePersistenceMirroringDelegate : NSObject {
	id _creationFailureReason;
	id _has;
	id _mirroringDelegatePresent;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceMirroringDelegate)
@interface AWDCoreRoutinePersistenceMirroringDeviceProfile : NSObject {
	id _ageOfDevice;
	id _deviceClass;
	id _has;
	id _placesAssociatedToDevice;
	id _timeIntervalSinceLastRecordAssociation;
	id _timestamp;
	id _transitionsAssociatedToDevice;
	id _visitsAssociatedToDevice;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceMirroringDeviceProfile)
@interface AWDCoreRoutinePersistenceMirroringOperations : NSObject {
	id _deviceClass;
	id _errorCount;
	id _has;
	id _operationType;
	id _qualityOfService;
	id _recordsChanged;
	id _timeIntervalSinceLastOperation;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceMirroringOperations)
@interface AWDCoreRoutinePersistenceMirroringResetSync : NSObject {
	id _code;
	id _has;
	id _reason;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceMirroringResetSync)
@interface AWDCoreRoutinePersistenceMirroringTickleFight : NSObject {
	id _has;
	id _operationType;
	id _recordType;
	id _tickleTimes;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceMirroringTickleFight)
@interface AWDCoreRoutinePersistenceStore : NSObject {
	id _has;
	id _migratorDestroyedStoreReason;
	id _migratorFailed;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceStore)
@interface AWDCoreRoutinePersistenceStoreMigrationDuration : NSObject {
	id _byteSize;
	id _deviceClass;
	id _didVacuum;
	id _has;
	id _migrationTimeInterval;
	id _nextModelVersion;
	id _previousModelVersion;
	id _storeType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePersistenceStoreMigrationDuration)
@interface AWDCoreRoutinePlace : NSObject {
	id _distanceToOtherPlaces;
	id _mapItem;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutinePlace)
@interface AWDCoreRoutineRankRoutesRequestedInstance : NSObject {
	id _has;
	id _highestRankedRouteScore;
	id _numberOfInputRoutes;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineRankRoutesRequestedInstance)
@interface AWDCoreRoutineRoadClassItem : NSObject {
	id _has;
	id _percentage;
	id _roadClass;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineRoadClassItem)
@interface AWDCoreRoutineSettingsClearAll : NSObject {
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsClearAll)
@interface AWDCoreRoutineSettingsClusterLocationView : NSObject {
	id _countInCluster;
	id _deletionCount;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsClusterLocationView)
@interface AWDCoreRoutineSettingsClusterLocationVisitView : NSObject {
	id _deletionCount;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsClusterLocationVisitView)
@interface AWDCoreRoutineSettingsClusterView : NSObject {
	id _clusterCount;
	id _elsewhereCount;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsClusterView)
@interface AWDCoreRoutineSettingsDeleteType : NSObject {
	id _deletionMethod;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsDeleteType)
@interface AWDCoreRoutineSettingsEnableDisable : NSObject {
	id _enabled;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsEnableDisable)
@interface AWDCoreRoutineSettingsMapInteraction : NSObject {
	id _deviceClass;
	id _gestureType;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsMapInteraction)
@interface AWDCoreRoutineSettingsSessionDuration : NSObject {
	id _duration;
	id _endedByScreenLock;
	id _has;
	id _sessionId;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineSettingsSessionDuration)
@interface AWDCoreRoutineStateModelConfidence : NSObject {
	id _confidence;
	id _has;
	id _impossibleTransitions;
	id _nearbyLocations;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineStateModelConfidence)
@interface AWDCoreRoutineTrafficConditions : NSObject {
	id _has;
	id _precisionRecall;
	id _predictedLocationOfInterest;
	id _timestamp;
	id _trafficDensity;
	id _vehicleConnected;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineTrafficConditions)
@interface AWDCoreRoutineTransitionMotionType : NSObject {
	id _coreRoutineTransitionMotionTypeAutomotive;
	id _coreRoutineTransitionMotionTypeCycling;
	id _coreRoutineTransitionMotionTypeRunning;
	id _coreRoutineTransitionMotionTypeStationary;
	id _coreRoutineTransitionMotionTypeUnknown;
	id _coreRoutineTransitionMotionTypeWalking;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineTransitionMotionType)
@interface AWDCoreRoutineVisit : NSObject {
	id _dwellTime;
	id _has;
	id _mapItemSources;
	id _possibleMapItems;
	id _selectedMapItem;
}
@end
STUBGEN_CLASS_IMPL(AWDCoreRoutineVisit)
@interface AWDDNSDomainStats : NSObject {
	id _answeredQuerySendCounts;
	id _dnsOverTCPStates;
	id _domain;
	id _expiredAnswerStates;
	id _has;
	id _negAnsweredQuerySendCounts;
	id _negResponseLatencyMs;
	id _networkType;
	id _recordType;
	id _responseLatencyMs;
	id _unansweredQueryDurationMs;
	id _unansweredQuerySendCounts;
}
@end
STUBGEN_CLASS_IMPL(AWDDNSDomainStats)
@interface AWDDataFrames : NSObject {
	id _cFack;
	id _cFackCFpoll;
	id _cFpoll;
	id _dataCFack;
	id _dataCFackCFpoll;
	id _dataCFpoll;
	id _dataFrames;
	id _has;
	id _null;
	id _qoSdata;
	id _qoSdataCFack;
	id _qoSdataCFackCFpoll;
	id _qoSnodataCFack;
	id _qoSnodataCFpoll;
	id _qoSnull;
}
@end
STUBGEN_CLASS_IMPL(AWDDataFrames)
@interface AWDFaceTimeCallAcceptReceived : NSObject {
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallAcceptReceived)
@interface AWDFaceTimeCallAcceptSent : NSObject {
	id _errorCode;
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallAcceptSent)
@interface AWDFaceTimeCallCancelSent : NSObject {
	id _cancelCode;
	id _errorCode;
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallCancelSent)
@interface AWDFaceTimeCallConnected : NSObject {
	id _connectDuration;
	id _connectionType;
	id _currentNatType;
	id _guid;
	id _has;
	id _isVideo;
	id _localNetworkConnection;
	id _onLockScreen;
	id _relayConnectDuration;
	id _remoteNatType;
	id _remoteNetworkConnection;
	id _timestamp;
	id _usesRelay;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallConnected)
@interface AWDFaceTimeCallDeclineSent : NSObject {
	id _declineCode;
	id _errorCode;
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallDeclineSent)
@interface AWDFaceTimeCallEnded : NSObject {
	id _backCameraCaptureDuration;
	id _callDuration;
	id _conferenceMiscError;
	id _connectDuration;
	id _connectionType;
	id _currentNatType;
	id _dataRate;
	id _diagnosticPingAvg;
	id _diagnosticPingMax;
	id _diagnosticPingMin;
	id _diagnosticPingPacketLoss;
	id _endedReason;
	id _frontCameraCaptureDuration;
	id _gameKitError;
	id _genericError;
	id _gksError;
	id _gksReturnCode;
	id _guid;
	id _has;
	id _invitationServiceError;
	id _isAudioInterrupted;
	id _isCallUpgrade;
	id _isInitiator;
	id _isNetworkActive;
	id _isNetworkEnabled;
	id _isNetworkReachable;
	id _isVideo;
	id _isVideoInterrupted;
	id _linkQuality;
	id _localNetworkConnection;
	id _messageDeliveryError;
	id _networkCheckResult;
	id _onLockScreen;
	id _registrationError;
	id _relayConnectDuration;
	id _relayError;
	id _remoteNatType;
	id _remoteNetworkConnection;
	id _timestamp;
	id _usesRelay;
	id _viceroyError;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallEnded)
@interface AWDFaceTimeCallFailed : NSObject {
	id _backCameraCaptureDuration;
	id _callDuration;
	id _conferenceMiscError;
	id _connectDuration;
	id _connectionType;
	id _currentNatType;
	id _dataRate;
	id _diagnosticPingAvg;
	id _diagnosticPingMax;
	id _diagnosticPingMin;
	id _diagnosticPingPacketLoss;
	id _endedReason;
	id _frontCameraCaptureDuration;
	id _gameKitError;
	id _genericError;
	id _gksError;
	id _gksReturnCode;
	id _guid;
	id _has;
	id _invitationServiceError;
	id _isAudioInterrupted;
	id _isCallUpgrade;
	id _isInitiator;
	id _isNetworkActive;
	id _isNetworkEnabled;
	id _isNetworkReachable;
	id _isVideo;
	id _isVideoInterrupted;
	id _linkQuality;
	id _localNetworkConnection;
	id _messageDeliveryError;
	id _networkCheckResult;
	id _onLockScreen;
	id _registrationError;
	id _relayConnectDuration;
	id _relayError;
	id _remoteNatType;
	id _remoteNetworkConnection;
	id _timestamp;
	id _usesRelay;
	id _viceroyError;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallFailed)
@interface AWDFaceTimeCallInterruptionBegan : NSObject {
	id _guid;
	id _has;
	id _isAudioInterrupted;
	id _isVideo;
	id _isVideoInterrupted;
	id _linkQuality;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallInterruptionBegan)
@interface AWDFaceTimeCallInterruptionEnded : NSObject {
	id _guid;
	id _has;
	id _interruptionDuration;
	id _isAudioResumed;
	id _isVideo;
	id _isVideoResumed;
	id _linkQuality;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallInterruptionEnded)
@interface AWDFaceTimeCallInvitationReceived : NSObject {
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallInvitationReceived)
@interface AWDFaceTimeCallInvitationSent : NSObject {
	id _errorCode;
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallInvitationSent)
@interface AWDFaceTimeCallRelayInitiateReceived : NSObject {
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallRelayInitiateReceived)
@interface AWDFaceTimeCallRelayInitiateSent : NSObject {
	id _errorCode;
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallRelayInitiateSent)
@interface AWDFaceTimeCallRelayUpdateReceived : NSObject {
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallRelayUpdateReceived)
@interface AWDFaceTimeCallRelayUpdateSent : NSObject {
	id _errorCode;
	id _guid;
	id _has;
	id _isVideo;
	id _onLockScreen;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallRelayUpdateSent)
@interface AWDFaceTimeCallStarted : NSObject {
	id _guid;
	id _has;
	id _isCallUpgrade;
	id _isToEmail;
	id _isToPhoneNumber;
	id _isVideo;
	id _onLockScreen;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDFaceTimeCallStarted)
@interface AWDHEStats : NSObject {
	id _dlMumimoDur;
	id _dlMumimoPad;
	id _has;
	id _heColormissCnt;
	id _heMyAIDCnt;
	id _heNullZeroAgg;
	id _heRxhemuppduCnt;
	id _heRxhesuppduCnt;
	id _heRxtrigBasic;
	id _heRxtrigBfmCnt;
	id _heRxtrigBsrp;
	id _heRxtrigMubar;
	id _heRxtrigMurts;
	id _heRxtrigMyaid;
	id _heTbppduDur;
	id _heTbppduNdlimCnt;
	id _heTxhesuppduCnt;
	id _heTxtbppdu;
	id _omicntrs;
	id _rxherus;
	id _txherus;
	id _ulAvgTxpwr;
}
@end
STUBGEN_CLASS_IMPL(AWDHEStats)
@interface AWDIDSAppDeliveryReceipt : NSObject {
	id _has;
	id _isToDefaultPairedDevice;
	id _messageSize;
	id _priority;
	id _rTT;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSAppDeliveryReceipt)
@interface AWDIDSClientProcessReceivedMessage : NSObject {
	id _deltaTime;
	id _has;
	id _payloadSize;
	id _priority;
	id _qos;
	id _service;
	id _threadPriority;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSClientProcessReceivedMessage)
@interface AWDIDSCloudLinkReEstablished : NSObject {
	id _has;
	id _linkTimeDelta;
	id _linkType;
	id _priorLinkType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSCloudLinkReEstablished)
@interface AWDIDSConnectedAfterPipeConnectedTimeInMs : NSObject {
	id _connectionTimeInMs;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSConnectedAfterPipeConnectedTimeInMs)
@interface AWDIDSDeviceConnectionDurationEvent : NSObject {
	id _clientInitToClientOpenSocketHandler;
	id _clientInitToDaemonOpenSocket;
	id _clientOpenSocketHandlerToIncomingFirstPacket;
	id _connectionInitToIncomingFirstPacket;
	id _daemonCompletionHandlerToClientOpenSocketCompletion;
	id _daemonCompletionHandlerToIncomingFirstPacket;
	id _daemonOpenSocketToDaemonCompletionHandler;
	id _has;
	id _serviceName;
	id _success;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSDeviceConnectionDurationEvent)
@interface AWDIDSDuplicatedMessage : NSObject {
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSDuplicatedMessage)
@interface AWDIDSExternalIPDetectionTime : NSObject {
	id _has;
	id _timeToSucceed;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSExternalIPDetectionTime)
@interface AWDIDSGenericConnectionSetupDurationEvent : NSObject {
	id _connectionSetupDuration;
	id _connectionType;
	id _errorCode;
	id _has;
	id _linkType;
	id _success;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSGenericConnectionSetupDurationEvent)
@interface AWDIDSLocalDeliveryAppLevelAck : NSObject {
	id _has;
	id _isToDefaultPairedDevice;
	id _linkType;
	id _priority;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalDeliveryAppLevelAck)
@interface AWDIDSLocalDeliveryMessageDelivered : NSObject {
	id _deliveryError;
	id _has;
	id _isToDefaultPairedDevice;
	id _linkType;
	id _messageSize;
	id _priority;
	id _rTT;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalDeliveryMessageDelivered)
@interface AWDIDSLocalDeliveryMessageReceived : NSObject {
	id _has;
	id _isFromDefaultPairedDevice;
	id _linkType;
	id _messageSize;
	id _priority;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalDeliveryMessageReceived)
@interface AWDIDSLocalDeliveryMessageSent : NSObject {
	id _has;
	id _isToDefaultPairedDevice;
	id _linkType;
	id _messageSize;
	id _priority;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalDeliveryMessageSent)
@interface AWDIDSLocalDeliverySocketClosed : NSObject {
	id _bytesReceived;
	id _bytesSent;
	id _closeError;
	id _guid;
	id _has;
	id _isToDefaultPairedDevice;
	id _packetsReceived;
	id _packetsSent;
	id _priority;
	id _service;
	id _socketError;
	id _streamName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalDeliverySocketClosed)
@interface AWDIDSLocalDeliverySocketOpened : NSObject {
	id _guid;
	id _has;
	id _isToDefaultPairedDevice;
	id _openError;
	id _priority;
	id _service;
	id _socketError;
	id _streamName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalDeliverySocketOpened)
@interface AWDIDSLocalMessageRTT : NSObject {
	id _has;
	id _rtt;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalMessageRTT)
@interface AWDIDSLocalMessageTimedOut : NSObject {
	id _expirationDate;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSLocalMessageTimedOut)
@interface AWDIDSMagnetCorruption : NSObject {
	id _corrupted;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSMagnetCorruption)
@interface AWDIDSMagnetCorruptionDetailed : NSObject {
	id _correctFramesSinceLastCorruption;
	id _correctRawBytesSinceLastCorruption;
	id _discardedRawBytes;
	id _has;
	id _linkType;
	id _recoveryTimeInMs;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSMagnetCorruptionDetailed)
@interface AWDIDSMagnetDataCorruptionRecoveryTimeInMs : NSObject {
	id _has;
	id _recoveryTimeInMs;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSMagnetDataCorruptionRecoveryTimeInMs)
@interface AWDIDSMessageDeliveryPath : NSObject {
	id _deliveryPathType;
	id _has;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSMessageDeliveryPath)
@interface AWDIDSNoteMessageReceived : NSObject {
	id _accountType;
	id _fromStorage;
	id _has;
	id _localtimedelta;
	id _servertimestamp;
	id _serviceIdentifier;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSNoteMessageReceived)
@interface AWDIDSOTRSessionNegotiation : NSObject {
	id _duration;
	id _has;
	id _priority;
	id _result;
	id _service;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSOTRSessionNegotiation)
@interface AWDIDSOutgoingMessageDurationTrace : NSObject {
	id _aggregatedMessageSendCount;
	id _avgAggregatedMessageSendDuration;
	id _avgEncryptionDuration;
	id _command;
	id _compressPayloadDuration;
	id _compressPayloadStart;
	id _compressedMessageSize;
	id _encryptionCount;
	id _has;
	id _iDQueryDuration;
	id _iDQueryStart;
	id _messageOnQueueDuration;
	id _messageOnQueueStart;
	id _messagesOnQueue;
	id _priority;
	id _sendToDaemonDuration;
	id _sendToDaemonStart;
	id _service;
	id _storeInDatabaseDuration;
	id _storeInDatabaseStart;
	id _timestamp;
	id _uncompressedMessageSize;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSOutgoingMessageDurationTrace)
@interface AWDIDSQRAllocation : NSObject {
	id _duration;
	id _has;
	id _hasRecipientAccepted;
	id _payloadSize;
	id _result;
	id _service;
	id _timestamp;
	id _topic;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSQRAllocation)
@interface AWDIDSQuickRelay : NSObject {
	id _duration;
	id _eventSubType;
	id _eventType;
	id _has;
	id _interfaceType;
	id _isInitiator;
	id _protocolVersion;
	id _providerType;
	id _resultCode;
	id _retryCount;
	id _serviceName;
	id _skeEnabled;
	id _subServiceName;
	id _timestamp;
	id _transportType;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSQuickRelay)
@interface AWDIDSRealTimeEncryptionFirstReceivedPacketMKMTimeDelta : NSObject {
	id _activeParticipantBucket;
	id _has;
	id _serviceName;
	id _timeDelta;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRealTimeEncryptionFirstReceivedPacketMKMTimeDelta)
@interface AWDIDSRealTimeEncryptionMembershipChangeEventFirstMKMTimeDelta : NSObject {
	id _activeParticipantBucket;
	id _has;
	id _serviceName;
	id _timeDelta;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRealTimeEncryptionMembershipChangeEventFirstMKMTimeDelta)
@interface AWDIDSRealTimeEncryptionMissingPrekeys : NSObject {
	id _activeParticipants;
	id _has;
	id _missingPrekeys;
	id _serviceName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRealTimeEncryptionMissingPrekeys)
@interface AWDIDSRegistrationAccountStatus : NSObject {
	id _accountType;
	id _doesExist;
	id _has;
	id _isEnabled;
	id _isUserDisabled;
	id _isiCloudSignedIn;
	id _isiTunesSignedIn;
	id _registrationError;
	id _registrationErrorReason;
	id _registrationStatus;
	id _serviceIdentifier;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationAccountStatus)
@interface AWDIDSRegistrationAuthenticate : NSObject {
	id _connectionType;
	id _genericError;
	id _guid;
	id _has;
	id _isDSUser;
	id _isPhoneUser;
	id _pOSIXError;
	id _registrationError;
	id _resultCode;
	id _success;
	id _timestamp;
	id _uRLError;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationAuthenticate)
@interface AWDIDSRegistrationAuthenticationParametersReceived : NSObject {
	id _error;
	id _has;
	id _timeIntervalSinceRequest;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationAuthenticationParametersReceived)
@interface AWDIDSRegistrationCompleted : NSObject {
	id _circleStatus;
	id _has;
	id _registrationError;
	id _registrationType;
	id _serviceIdentifier;
	id _timestamp;
	id _wasSuccessful;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationCompleted)
@interface AWDIDSRegistrationControlChosen : NSObject {
	id _has;
	id _isInterestingRegion;
	id _registrationControlStatus;
	id _registrationType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationControlChosen)
@interface AWDIDSRegistrationOperation : NSObject {
	id _connectionType;
	id _genericError;
	id _guid;
	id _has;
	id _heartbeatDelay;
	id _heartbeatRegister;
	id _pOSIXError;
	id _registrationError;
	id _resultCode;
	id _success;
	id _timestamp;
	id _uRLError;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationOperation)
@interface AWDIDSRegistrationPhoneNumberReceivedSMS : NSObject {
	id _guid;
	id _has;
	id _smsRoundTripDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationPhoneNumberReceivedSMS)
@interface AWDIDSRegistrationPhoneNumberValidationFinished : NSObject {
	id _guid;
	id _has;
	id _numberOfSMSSent;
	id _registrationError;
	id _timestamp;
	id _validationDuration;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationPhoneNumberValidationFinished)
@interface AWDIDSRegistrationProfileHandleOperation : NSObject {
	id _connectionType;
	id _genericError;
	id _guid;
	id _has;
	id _pOSIXError;
	id _registrationError;
	id _resultCode;
	id _success;
	id _timestamp;
	id _uRLError;
	id _vettingStatus;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationProfileHandleOperation)
@interface AWDIDSRegistrationProfileOperation : NSObject {
	id _connectionType;
	id _genericError;
	id _guid;
	id _has;
	id _pOSIXError;
	id _registrationError;
	id _resultCode;
	id _success;
	id _timestamp;
	id _uRLError;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationProfileOperation)
@interface AWDIDSRegistrationRenewCredentialsCompleted : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _renewResult;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSRegistrationRenewCredentialsCompleted)
@interface AWDIDSServerStorageStateMachineCompleted : NSObject {
	id _has;
	id _linkType;
	id _serviceIdentifier;
	id _timeTaken;
	id _timestamp;
	id _totalMessages;
	id _wasPrimary;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSServerStorageStateMachineCompleted)
@interface AWDIDSSessionAcceptReceived : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionAcceptReceived)
@interface AWDIDSSessionAcceptSent : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionAcceptSent)
@interface AWDIDSSessionCancelReceived : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionCancelReceived)
@interface AWDIDSSessionCancelSent : NSObject {
	id _guid;
	id _has;
	id _numberOfRecipients;
	id _remoteSessionEndReason;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionCancelSent)
@interface AWDIDSSessionCompleted : NSObject {
	id _clientType;
	id _destinationType;
	id _durationOfSession;
	id _durationToConnect;
	id _endedReason;
	id _guid;
	id _has;
	id _isCellularInterfaceDisallowed;
	id _isInitiator;
	id _isLegacySessionType;
	id _isNetworkActive;
	id _isNetworkEnabled;
	id _isNetworkReachable;
	id _isQREnabled;
	id _isUsingQRDirectly;
	id _isWifiInterfaceDisallowed;
	id _isWithDefaultPairedDevice;
	id _linkProtocol;
	id _linkType;
	id _serviceName;
	id _sessionProtocolVersionNumber;
	id _timestamp;
	id _transportType;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionCompleted)
@interface AWDIDSSessionConnected : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionConnected)
@interface AWDIDSSessionDeclineReceived : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionDeclineReceived)
@interface AWDIDSSessionDeclineSent : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionDeclineSent)
@interface AWDIDSSessionEnded : NSObject {
	id _callDuration;
	id _conferenceMiscError;
	id _connectDuration;
	id _connectionType;
	id _currentNatType;
	id _dataRate;
	id _endedReason;
	id _gameKitError;
	id _genericError;
	id _gksError;
	id _gksReturnCode;
	id _guid;
	id _has;
	id _isInitiator;
	id _isNetworkActive;
	id _isNetworkEnabled;
	id _isNetworkReachable;
	id _linkQuality;
	id _localNetworkConnection;
	id _networkCheckResult;
	id _relayConnectDuration;
	id _remoteNatType;
	id _remoteNetworkConnection;
	id _timestamp;
	id _usesRelay;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionEnded)
@interface AWDIDSSessionInvitationReceived : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionInvitationReceived)
@interface AWDIDSSessionInvitationSent : NSObject {
	id _guid;
	id _has;
	id _numberOfRecipients;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionInvitationSent)
@interface AWDIDSSessionReinitiateConnected : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionReinitiateConnected)
@interface AWDIDSSessionReinitiateRequested : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionReinitiateRequested)
@interface AWDIDSSessionReinitiateStarted : NSObject {
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionReinitiateStarted)
@interface AWDIDSSessionStarted : NSObject {
	id _clientType;
	id _guid;
	id _has;
	id _serviceName;
	id _sessionProtocolVersionNumber;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSessionStarted)
@interface AWDIDSSocketPairConnectionTCPInfo : NSObject {
	id _bandwidth;
	id _currentRTT;
	id _has;
	id _linkType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSSocketPairConnectionTCPInfo)
@interface AWDIDSStreamingReport : NSObject {
	id _bytesReceived;
	id _bytesSent;
	id _guid;
	id _has;
	id _packetsReceived;
	id _packetsSent;
	id _priority;
	id _samplingInterval;
	id _service;
	id _streamName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSStreamingReport)
@interface AWDIDSUniqueIncomingStreamIDs : NSObject {
	id _has;
	id _incomingCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSUniqueIncomingStreamIDs)
@interface AWDIDSWRMLinkRecommendation : NSObject {
	id _has;
	id _infraWiFiState;
	id _magnetState;
	id _primaryLinkType;
	id _recommendedLinkType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWRMLinkRecommendation)
@interface AWDIDSWebTunnelRequestCompleted : NSObject {
	id _deliveryType;
	id _has;
	id _requestSize;
	id _reversePushAttempted;
	id _serviceIdentifier;
	id _timeTaken;
	id _timestamp;
	id _tunnelError;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWebTunnelRequestCompleted)
@interface AWDIDSWiFiSetupAttempt : NSObject {
	id _client;
	id _duration;
	id _has;
	id _result;
	id _timestamp;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWiFiSetupAttempt)
@interface AWDIDSWiProxConnectionFailed : NSObject {
	id _has;
	id _timeToFail;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWiProxConnectionFailed)
@interface AWDIDSWiProxConnectionSuccess : NSObject {
	id _has;
	id _timeToSucceed;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWiProxConnectionSuccess)
@interface AWDIDSWiProxDidConnectToPeer : NSObject {
	id _duration;
	id _has;
	id _resultCode;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWiProxDidConnectToPeer)
@interface AWDIDSWiProxDidDisconnectFromPeer : NSObject {
	id _duration;
	id _has;
	id _resultCode;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWiProxDidDisconnectFromPeer)
@interface AWDIDSWiProxDidSendData : NSObject {
	id _has;
	id _resultCode;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIDSWiProxDidSendData)
@interface AWDIMessageAttachmentDownload : NSObject {
	id _attachmentSize;
	id _connectionType;
	id _downloadDuration;
	id _firstLevelMMCSError;
	id _firstLevelMMCSErrorDomain;
	id _fourthLevelMMCSError;
	id _fourthLevelMMCSErrorDomain;
	id _fzError;
	id _genericError;
	id _guid;
	id _has;
	id _linkQuality;
	id _messageError;
	id _secondLevelMMCSError;
	id _secondLevelMMCSErrorDomain;
	id _thirdLevelMMCSError;
	id _thirdLevelMMCSErrorDomain;
	id _timestamp;
	id _tokenError;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageAttachmentDownload)
@interface AWDIMessageAttachmentUpload : NSObject {
	id _attachmentSize;
	id _connectionType;
	id _firstLevelMMCSError;
	id _firstLevelMMCSErrorDomain;
	id _fourthLevelMMCSError;
	id _fourthLevelMMCSErrorDomain;
	id _fzError;
	id _genericError;
	id _guid;
	id _has;
	id _lastPrewarmDuration;
	id _linkQuality;
	id _messageError;
	id _secondLevelMMCSError;
	id _secondLevelMMCSErrorDomain;
	id _thirdLevelMMCSError;
	id _thirdLevelMMCSErrorDomain;
	id _timeFromLastPrewarm;
	id _timestamp;
	id _tokenError;
	id _uploadDuration;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageAttachmentUpload)
@interface AWDIMessageCloudKitAttachmentDownloadFailed : NSObject {
	id _attachmentGuid;
	id _attachmentSize;
	id _connectionType;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _linkQuality;
	id _messageGuid;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageCloudKitAttachmentDownloadFailed)
@interface AWDIMessageCloudKitSyncFailed : NSObject {
	id _has;
	id _linkQuality;
	id _nestedErrorCode;
	id _nestedErrorDomain;
	id _syncType;
	id _timestamp;
	id _topLevelErrorCode;
	id _topLevelErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageCloudKitSyncFailed)
@interface AWDIMessageCloudKitValidatePurgeableAttachment : NSObject {
	id _attachmentSize;
	id _connectionType;
	id _has;
	id _linkQuality;
	id _operationalErrorCode;
	id _operationalErrorDomain;
	id _timestamp;
	id _validatedAttachment;
	id _validationErrorCode;
	id _validationErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageCloudKitValidatePurgeableAttachment)
@interface AWDIMessageDeduplicated : NSObject {
	id _deduplicationInterval;
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageDeduplicated)
@interface AWDIMessageDeliveredMessage : NSObject {
	id _deliveryDuration;
	id _guid;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageDeliveredMessage)
@interface AWDIMessageDowngrade : NSObject {
	id _durationBeforeDowngrade;
	id _guid;
	id _has;
	id _isManualDowngrade;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageDowngrade)
@interface AWDIMessageHealthCheckPerformed : NSObject {
	id _aliasesMatcheds;
	id _coarseMatcheds;
	id _has;
	id _numMessages;
	id _numMisseds;
	id _numOutOfOrders;
	id _numberOfRequests;
	id _numberOfResponses;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageHealthCheckPerformed)
@interface AWDIMessageNicknamePublished : NSObject {
	id _connectionType;
	id _has;
	id _hasAvatar;
	id _linkQuality;
	id _privateOperationalErrorCode;
	id _privateOperationalErrorDomain;
	id _privateSuccess;
	id _publicOperationalErrorCode;
	id _publicOperationalErrorDomain;
	id _publicSuccess;
	id _timestamp;
	id _updated;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageNicknamePublished)
@interface AWDIMessageNicknameRetrieved : NSObject {
	id _connectionType;
	id _has;
	id _hasAvatar;
	id _linkQuality;
	id _publicOperationalErrorCode;
	id _publicOperationalErrorDomain;
	id _publicSuccess;
	id _timeTaken;
	id _timestamp;
	id _updated;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageNicknameRetrieved)
@interface AWDIMessageQueryFinished : NSObject {
	id _connectionType;
	id _genericError;
	id _guid;
	id _has;
	id _isEmail;
	id _isPhoneNumber;
	id _pOSIXError;
	id _queryDuration;
	id _resultCode;
	id _success;
	id _timestamp;
	id _uRLError;
	id _wasReversePushAttempted;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageQueryFinished)
@interface AWDIMessageReceivedMessage : NSObject {
	id _fzError;
	id _guid;
	id _has;
	id _hasAttachments;
	id _isFromEmail;
	id _isFromPhoneNumber;
	id _isGroupMessage;
	id _isTypingIndicator;
	id _messageError;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageReceivedMessage)
@interface AWDIMessageSentMessage : NSObject {
	id _connectionType;
	id _fzError;
	id _guid;
	id _has;
	id _hasAttachments;
	id _isGroupMessage;
	id _isToEmail;
	id _isToPhoneNumber;
	id _isTypingIndicator;
	id _messageError;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDIMessageSentMessage)
@interface AWDLBClientConnectionReport : NSObject {
	id _bytesReceived;
	id _bytesSent;
	id _connectionDuration;
	id _connectionJoiningFailure;
	id _connectionJoiningLbConnectionMigration;
	id _connectionJoiningLbConnectionState;
	id _connectionServiceId;
	id _dataPathResult;
	id _has;
	id _timeToConnectionFailure;
	id _timeToFirstResponse;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDLBClientConnectionReport)
@interface AWDLBConnectionReport : NSObject {
	id _bytesReceived;
	id _bytesSent;
	id _clientConnectionCount;
	id _connectionAttemptCount;
	id _connectionCellularFallbackCount;
	id _connectionDuration;
	id _connectionFailureCount;
	id _connectionReadyTimes;
	id _connectionSuccessMptcpCount;
	id _connectionSuccessTcpCount;
	id _has;
	id _resumptionFailureCount;
	id _resumptionFailureErrors;
	id _resumptionFailureTimes;
	id _resumptionSuccessCount;
	id _resumptionSuccessTimes;
	id _suspensionCount;
	id _timestamp;
	id _upgradeSuccessAndNotNeededCount;
	id _upgradeSuccessAndPrimaryCount;
}
@end
STUBGEN_CLASS_IMPL(AWDLBConnectionReport)
@interface AWDLBEndpointsFetchReport : NSObject {
	id _connectionCellularFallbackCount;
	id _endpointsFetchTaskBadReplyCount;
	id _endpointsFetchTaskCount;
	id _endpointsFetchTaskFailureCount;
	id _endpointsFetchTaskSuccessCount;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDLBEndpointsFetchReport)
@interface AWDLibnetcoreCellularFallbackReport : NSObject {
	id _dataUsageSnapshotsAtNetworkEvents;
	id _denyReason;
	id _fallbackTimerMsecs;
	id _fellback;
	id _has;
	id _networkEvents;
	id _primaryInterfaceAttemptStatisticsReports;
	id _timeToNetworkEventsMsecs;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreCellularFallbackReport)
@interface AWDLibnetcoreConnectionDataUsageSnapshot : NSObject {
	id _bytesIn;
	id _bytesOut;
	id _has;
	id _multipathBytesInCell;
	id _multipathBytesInInitial;
	id _multipathBytesInWiFi;
	id _multipathBytesOutCell;
	id _multipathBytesOutInitial;
	id _multipathBytesOutWiFi;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreConnectionDataUsageSnapshot)
@interface AWDLibnetcoreConnectionStatisticsReport : NSObject {
	id _appDataStallTimerMsecs;
	id _appReportingDataStallCount;
	id _bestRTTMsecs;
	id _betterRouteEventCount;
	id _bytesDuplicate;
	id _bytesIn;
	id _bytesOut;
	id _bytesOutOfOrder;
	id _bytesRetransmitted;
	id _cellularFallback;
	id _cellularRRCConnected;
	id _connected;
	id _connectedInterfaceType;
	id _connectionEstablishmentTimeMsecs;
	id _connectionReuseCount;
	id _currentRTTMsecs;
	id _dNSAnswersCached;
	id _dNSResolvedTimeMsecs;
	id _firstParty;
	id _flowDurationMsecs;
	id _has;
	id _iPAddressAttemptCount;
	id _interfaceType;
	id _kernelReportedStalls;
	id _kernelReportingConnectionStalled;
	id _kernelReportingReadStalled;
	id _kernelReportingWriteStalled;
	id _multipathBytesInCell;
	id _multipathBytesInInitial;
	id _multipathBytesInWiFi;
	id _multipathBytesOutCell;
	id _multipathBytesOutInitial;
	id _multipathBytesOutWiFi;
	id _multipathServiceType;
	id _packetsDuplicate;
	id _packetsIn;
	id _packetsOut;
	id _packetsOutOfOrder;
	id _packetsRetransmitted;
	id _rTTvariance;
	id _smoothedRTTMsecs;
	id _synRetransmissionCount;
	id _tcpFastOpen;
	id _timeToConnectionEstablishmentMsecs;
	id _timeToConnectionStartMsecs;
	id _timeToDNSResolvedMsecs;
	id _timeToDNSStartMsecs;
	id _trafficClass;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreConnectionStatisticsReport)
@interface AWDLibnetcoreMPTCPStatsReport : NSObject {
	id _has;
	id _mptcpAggregateAllBytes;
	id _mptcpAggregateAttempt;
	id _mptcpAggregateCellBytes;
	id _mptcpBackToWiFi;
	id _mptcpCellDenied;
	id _mptcpCellProxy;
	id _mptcpFirstPartyAggregateAttempt;
	id _mptcpFirstPartyHandoverAttempt;
	id _mptcpFirstPartyInteractiveAttempt;
	id _mptcpHandoverAllBytes;
	id _mptcpHandoverAttempts;
	id _mptcpHandoverCellBytes;
	id _mptcpHandoverCellSubflowFromWiFi;
	id _mptcpHandoverWiFiSubflowFromCell;
	id _mptcpHandshakeAggregateSuccess;
	id _mptcpHandshakeAggregateSuccessFirstParty;
	id _mptcpHandshakeHandoverSuccessCell;
	id _mptcpHandshakeHandoverSuccessCellFirstParty;
	id _mptcpHandshakeHandoverSuccessWiFi;
	id _mptcpHandshakeHandoverSuccessWiFiFirstParty;
	id _mptcpHandshakeInteractiveSuccess;
	id _mptcpHandshakeInteractiveSuccessFirstParty;
	id _mptcpHeuristicFallback;
	id _mptcpHeuristicFallbackFirstParty;
	id _mptcpInteractiveAllBytes;
	id _mptcpInteractiveAttempt;
	id _mptcpInteractiveCellBytes;
	id _mptcpInteractiveCellUsage;
	id _mptcpTriggeredCell;
	id _mptcpWiFiProxy;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreMPTCPStatsReport)
@interface AWDLibnetcoreMbufStatsReport : NSObject {
	id _has;
	id _mbuf16KBTotal;
	id _mbuf256BTotal;
	id _mbuf2KBTotal;
	id _mbuf4KBTotal;
	id _mbufDrainCount;
	id _mbufMemReleased;
	id _sockAtMBLimit;
	id _sockMBcnt;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreMbufStatsReport)
@interface AWDLibnetcoreNetworkdStatsReport : NSObject {
	id _fallbackConnectionCount;
	id _has;
	id _totalConnectionCount;
	id _totalSuccessfulConnectionCount;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreNetworkdStatsReport)
@interface AWDLibnetcoreRNFActivityNotification : NSObject {
	id _has;
	id _hasRnfActivity;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreRNFActivityNotification)
@interface AWDLibnetcoreStatsReport : NSObject {
	id _has;
	id _mbufStatisticsReport;
	id _mptcpStatisticsReport;
	id _networkdStatisticsReport;
	id _nwAPIUsageReport;
	id _reportReason;
	id _tcpECNInterfaceReports;
	id _tcpECNStatisticsReport;
	id _tcpStatisticsReport;
	id _tcpTFOStatisticsReport;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreStatsReport)
@interface AWDLibnetcoreTCPConnectionReport : NSObject {
	id _cellularFallbackReport;
	id _clientIdentifier;
	id _connectionAttemptStatisticsReports;
	id _connectionStatisticsReport;
	id _delegated;
	id _has;
	id _iPAddressAttemptCount;
	id _reportReason;
	id _sourceAppIdentifier;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreTCPConnectionReport)
@interface AWDLibnetcoreTCPECNInterfaceStatsReport : NSObject {
	id _has;
	id _interfaceType;
	id _ipProtocol;
	id _tcpECNIntClientSetup;
	id _tcpECNIntClientSuccess;
	id _tcpECNIntConnNoPLCE;
	id _tcpECNIntConnPLCE;
	id _tcpECNIntConnPLNoCE;
	id _tcpECNIntConnRecvCE;
	id _tcpECNIntConnRecvECE;
	id _tcpECNIntFallbackCE;
	id _tcpECNIntFallbackDropRst;
	id _tcpECNIntFallbackDropRxmt;
	id _tcpECNIntFallbackReorder;
	id _tcpECNIntFallbackSYNRst;
	id _tcpECNIntFallbackSynLoss;
	id _tcpECNIntNotSupportedPeer;
	id _tcpECNIntOffAvgRTT;
	id _tcpECNIntOffDropRst;
	id _tcpECNIntOffDropRxmt;
	id _tcpECNIntOffOOBPer;
	id _tcpECNIntOffRTTVar;
	id _tcpECNIntOffReorderPer;
	id _tcpECNIntOffRxmtPer;
	id _tcpECNIntOffSACKE;
	id _tcpECNIntOffTotalOOPkts;
	id _tcpECNIntOffTotalRxPkts;
	id _tcpECNIntOffTotalRxmtPkts;
	id _tcpECNIntOffTotalTxPkts;
	id _tcpECNIntOnAvgRTT;
	id _tcpECNIntOnDropRst;
	id _tcpECNIntOnDropRxmt;
	id _tcpECNIntOnOOBPer;
	id _tcpECNIntOnRTTVar;
	id _tcpECNIntOnReorderPer;
	id _tcpECNIntOnSACKE;
	id _tcpECNIntOnTotalOOPkts;
	id _tcpECNIntOnTotalRxPkts;
	id _tcpECNIntOnTotalRxmtPkts;
	id _tcpECNIntOnTotalTxPkts;
	id _tcpECNIntRecvCE;
	id _tcpECNIntRecvECE;
	id _tcpECNIntRxmtPer;
	id _tcpECNIntSentECE;
	id _tcpECNIntServerSetup;
	id _tcpECNIntServerSuccess;
	id _tcpECNIntSynAckLost;
	id _tcpECNIntSynLost;
	id _tcpECNIntTotalConnections;
	id _tcpUnsentDataAtSleepCnt;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreTCPECNInterfaceStatsReport)
@interface AWDLibnetcoreTCPECNStatsReport : NSObject {
	id _has;
	id _tcpECNClientNegotiationEnabled;
	id _tcpECNClientSetup;
	id _tcpECNClientSuccess;
	id _tcpECNConnNoPacketLossCE;
	id _tcpECNConnPacketLossCE;
	id _tcpECNConnPacketLossNoCE;
	id _tcpECNConnRecvCE;
	id _tcpECNConnRecvECE;
	id _tcpECNFallbackCE;
	id _tcpECNFallbackReorder;
	id _tcpECNFallbackSynLoss;
	id _tcpECNNotSupportedPeer;
	id _tcpECNRecvCE;
	id _tcpECNRecvECE;
	id _tcpECNSentECE;
	id _tcpECNServerNegotiationEnabled;
	id _tcpECNServerSetup;
	id _tcpECNServerSuccess;
	id _tcpECNSynAckLost;
	id _tcpECNSynLost;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreTCPECNStatsReport)
@interface AWDLibnetcoreTCPKernelStats : NSObject {
	id _has;
	id _numTfoBlackholed;
	id _numTfoCookieInvalid;
	id _numTfoCookieRcv;
	id _numTfoCookieReq;
	id _numTfoCookieReqRcv;
	id _numTfoCookieSent;
	id _numTfoFallback;
	id _numTfoSynDataAcked;
	id _numTfoSynDataRcv;
	id _numTfoSynDataSent;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreTCPKernelStats)
@interface AWDLibnetcoreTCPStatsReport : NSObject {
	id _has;
	id _tcpConnectionAccepts;
	id _tcpConnectionAttempts;
	id _tcpIPv4AvgRTT;
	id _tcpIPv6AvgRTT;
	id _tcpRecvPLR;
	id _tcpSendPLR;
	id _tcpSendReorderRate;
	id _tcpSendTLRTO;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreTCPStatsReport)
@interface AWDLibnetcoreTCPTFOStatsReport : NSObject {
	id _has;
	id _numTfoBlackholed;
	id _numTfoCookieInvalid;
	id _numTfoCookieRcv;
	id _numTfoCookieReq;
	id _numTfoCookieReqRcv;
	id _numTfoCookieSent;
	id _numTfoFallback;
	id _numTfoSynDataAcked;
	id _numTfoSynDataRcv;
	id _numTfoSynDataSent;
}
@end
STUBGEN_CLASS_IMPL(AWDLibnetcoreTCPTFOStatsReport)
@interface AWDLinkQualityMeasurements : NSObject {
	id _aPTxDataStall;
	id _accessPointOUI;
	id _availWLANDurMS;
	id _availWLANRxDurMS;
	id _availWLANTxDurMS;
	id _avgTxLatencyMS;
	id _bTAntennaDurMS;
	id _baselineThroughput;
	id _cCA;
	id _concurrentIntDurMS;
	id _delayedThroughput;
	id _expectedThroughput;
	id _has;
	id _highRxDataPERFalse;
	id _highRxDataPERTrue;
	id _highRxDecryptErrsFalse;
	id _highRxDecryptErrsTrue;
	id _highRxDupsFalse;
	id _highRxDupsTrue;
	id _highRxFCSErrsFalse;
	id _highRxFCSErrsTrue;
	id _highRxOverflowsFalse;
	id _highRxOverflowsTrue;
	id _highRxPhyPERFalse;
	id _highRxPhyPERTrue;
	id _highRxReplaysFalse;
	id _highRxReplaysTrue;
	id _highRxRetriesFalse;
	id _highRxRetriesTrue;
	id _highTxLatencyFalse;
	id _highTxLatencyTrue;
	id _highTxPerFalse;
	id _highTxPerTrue;
	id _highTxRetriesFalse;
	id _highTxRetriesTrue;
	id _infraDutyCycle;
	id _inputThroughput;
	id _is2GBand;
	id _isFGTraffic;
	id _lTECoexDurationMS;
	id _lastScanReason;
	id _lowAvailWLANDurFalse;
	id _lowAvailWLANDurTrue;
	id _lowAvailWLANRxDurFalse;
	id _lowAvailWLANRxDurTrue;
	id _lowAvailWLANTxDurFalse;
	id _lowAvailWLANTxDurTrue;
	id _lowTxAMPDUDensityFalse;
	id _lowTxAMPDUDensityTrue;
	id _lowTxPhyRateFalse;
	id _lowTxPhyRateTrue;
	id _maxQueueFullDurMS;
	id _measurementDurMS;
	id _offChanDurMS;
	id _outputThroughput;
	id _phyRxActivityDurMS;
	id _phyTxActivityDurMS;
	id _rC1CoexDurationMS;
	id _rC2CoexDurationMS;
	id _rSSI;
	id _rxAmpduTxBaMismatch;
	id _rxCRSErrs;
	id _rxDecryErrs;
	id _rxDupErrs;
	id _rxFCSErrs;
	id _rxFrames;
	id _rxGoodPlcps;
	id _rxLowFrameCountFalse;
	id _rxLowFrameCountTrue;
	id _rxOvflErrs;
	id _rxPLCPErrs;
	id _rxPhyRate;
	id _rxReplayErrs;
	id _rxRetries;
	id _rxThroughput;
	id _sNR;
	id _symptomsFails;
	id _tVPMActiveDurationMS;
	id _testThroughput;
	id _timeSinceLastRecovery;
	id _timestamp;
	id _txAMPDUDensity;
	id _txCompBytes;
	id _txCompPkts;
	id _txDelayBytes;
	id _txExpectedAMPDUDensity;
	id _txFails;
	id _txFrames;
	id _txLowFrameCountFalse;
	id _txLowFrameCountTrue;
	id _txOutputBelowExpectedFalse;
	id _txOutputBelowExpectedTrue;
	id _txOutputBelowInputFalse;
	id _txOutputBelowInputTrue;
	id _txPhyRate;
	id _txQueueFullFalse;
	id _txQueueFullTrue;
	id _txRetries;
	id _txSubBytes;
	id _txSubPkts;
}
@end
STUBGEN_CLASS_IMPL(AWDLinkQualityMeasurements)
@interface AWDMDNSResponderDNSMessageSizeStats : NSObject {
	id _has;
	id _querySizeCounts;
	id _responseSizeCounts;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderDNSMessageSizeStats)
@interface AWDMDNSResponderDNSStatistics : NSObject {
	id _has;
	id _stats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderDNSStatistics)
@interface AWDMDNSResponderResolveStats : NSObject {
	id _domains;
	id _has;
	id _servers;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderResolveStats)
@interface AWDMDNSResponderResolveStatsDNSServer : NSObject {
	id _address;
	id _has;
	id _networkType;
	id _serverID;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderResolveStatsDNSServer)
@interface AWDMDNSResponderResolveStatsDomain : NSObject {
	id _hostnames;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderResolveStatsDomain)
@interface AWDMDNSResponderResolveStatsHostname : NSObject {
	id _name;
	id _results;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderResolveStatsHostname)
@interface AWDMDNSResponderResolveStatsResult : NSObject {
	id _count;
	id _data;
	id _has;
	id _serverID;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderResolveStatsResult)
@interface AWDMDNSResponderServicesStats : NSObject {
	id _has;
	id _maxServicesCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMDNSResponderServicesStats)
@interface AWDMMCSChunkingInfo : NSObject {
	id _byteCount;
	id _cancelled;
	id _chunkCount;
	id _chunkingErrors;
	id _duration;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _startTime;
}
@end
STUBGEN_CLASS_IMPL(AWDMMCSChunkingInfo)
@interface AWDMMCSError : NSObject {
	id _code;
	id _domain;
	id _has;
	id _underlyingErrors;
}
@end
STUBGEN_CLASS_IMPL(AWDMMCSError)
@interface AWDMMCSGetRequestInfo : NSObject {
	id _allItemsFailed;
	id _allItemsSuccessful;
	id _authHttpInfos;
	id _cancelErrors;
	id _cancelledErrorCode;
	id _cancelledErrorDomain;
	id _ckContainerId;
	id _clientId;
	id _completeHttpInfos;
	id _containerHttpInfos;
	id _duration;
	id _errors;
	id _has;
	id _itemCount;
	id _itemCountFailed;
	id _itemCountSuccessful;
	id _itemsNeedingChunks;
	id _localBytes;
	id _requestErrorCode;
	id _requestErrorDomain;
	id _resumedBytes;
	id _startTime;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMMCSGetRequestInfo)
@interface AWDMMCSHttpInfo : NSObject {
	id _adaptiveTcpReadTimeout;
	id _adaptiveTcpWriteTimeout;
	id _allowsCellular;
	id _allowsPowerNapScheduling;
	id _cancelled;
	id _connectionReused;
	id _duration;
	id _errorCode;
	id _errorDomain;
	id _fastFail;
	id _finalTryInRequest;
	id _forceNondiscretionary;
	id _has;
	id _httpErrors;
	id _httpStatus;
	id _inlineEdgeComplete;
	id _interfaceIdentifier;
	id _locatorHostname;
	id _locatorPeerAddress;
	id _locatorPort;
	id _locatorScheme;
	id _networkServiceType;
	id _networkUsed;
	id _powerPluggedInAtEnd;
	id _powerPluggedInAtStart;
	id _powerPluggedInWhenQueued;
	id _proxyUsed;
	id _qualityOfService;
	id _requestSize;
	id _requiresPowerPluggedIn;
	id _responseReceivedDuration;
	id _responseSize;
	id _startTime;
	id _tcpInfos;
	id _timedOut;
	id _transactionComplete;
}
@end
STUBGEN_CLASS_IMPL(AWDMMCSHttpInfo)
@interface AWDMMCSPutRequestInfo : NSObject {
	id _allItemsFailed;
	id _allItemsSuccessful;
	id _authHttpInfos;
	id _cancelErrors;
	id _cancelledErrorCode;
	id _cancelledErrorDomain;
	id _chunkingInfos;
	id _chunksUploaded;
	id _ckContainerId;
	id _clientId;
	id _completeHttpInfos;
	id _containerHttpInfos;
	id _duration;
	id _errors;
	id _has;
	id _itemCount;
	id _itemCountFailed;
	id _itemCountSuccessful;
	id _itemsAlreadyPresentCount;
	id _itemsNotPresentCount;
	id _itemsPartiallyPresentCount;
	id _requestErrorCode;
	id _requestErrorDomain;
	id _startTime;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMMCSPutRequestInfo)
@interface AWDMMCSTcpInfo : NSObject {
	id _has;
	id _tcpiCellRxbytes;
	id _tcpiCellRxpackets;
	id _tcpiCellTxbytes;
	id _tcpiCellTxpackets;
	id _tcpiFlags;
	id _tcpiLastOutif;
	id _tcpiOptions;
	id _tcpiRcvMss;
	id _tcpiRcvNxt;
	id _tcpiRcvSpace;
	id _tcpiRcvWscale;
	id _tcpiRto;
	id _tcpiRttbest;
	id _tcpiRttcur;
	id _tcpiRttvar;
	id _tcpiRxbytes;
	id _tcpiRxduplicatebytes;
	id _tcpiRxoutoforderbytes;
	id _tcpiRxpackets;
	id _tcpiSndBw;
	id _tcpiSndCwnd;
	id _tcpiSndMss;
	id _tcpiSndNxt;
	id _tcpiSndSbbytes;
	id _tcpiSndSsthresh;
	id _tcpiSndWnd;
	id _tcpiSndWscale;
	id _tcpiSrtt;
	id _tcpiState;
	id _tcpiSynrexmits;
	id _tcpiTxbytes;
	id _tcpiTxpackets;
	id _tcpiTxretransmitbytes;
	id _tcpiTxunacked;
	id _tcpiUnused1;
	id _tcpiUnused2;
	id _tcpiWifiRxbytes;
	id _tcpiWifiRxpackets;
	id _tcpiWifiTxbytes;
	id _tcpiWifiTxpackets;
}
@end
STUBGEN_CLASS_IMPL(AWDMMCSTcpInfo)
@interface AWDMPTCPConnectionInterfaceReport : NSObject {
	id _dataInKB;
	id _dataOutKB;
	id _has;
	id _interfaceName;
	id _postConnectSubflowFailureErrors;
	id _postConnectTcpFallbackCount;
	id _secondaryFlowFailureCount;
	id _secondaryFlowSuccessCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMPTCPConnectionInterfaceReport)
@interface AWDMPTCPConnectionReport : NSObject {
	id _clientId;
	id _establishmentCellularFallback;
	id _establishmentFailureError;
	id _establishmentForcedTcpFallback;
	id _establishmentInterfaceName;
	id _establishmentSuccess;
	id _establishmentSynRetransmits;
	id _establishmentTcpFallback;
	id _establishmentTime;
	id _has;
	id _interfaceReports;
	id _postConnectMultiHomed;
	id _postConnectSessionLifetime;
	id _postConnectSingleHomed;
	id _postConnectSubflowAttemptCount;
	id _postConnectSubflowMaxSubflowCount;
	id _subflowSwitchingCount;
	id _subflowSwitchingReports;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMPTCPConnectionReport)
@interface AWDMPTCPSubflowSwitchingReport : NSObject {
	id _has;
	id _switchCount;
	id _switchFromInterfaceName;
	id _switchToInterfaceName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDMPTCPSubflowSwitchingReport)
@interface AWDMacCountersRx : NSObject {
	id _has;
	id _rxackucast;
	id _rxcfrmmcast;
	id _rxcfrmocast;
	id _rxcfrmucast;
	id _rxctsocast;
	id _rxctsucast;
	id _rxdfrmmcast;
	id _rxdfrmocast;
	id _rxdfrmucastmbss;
	id _rxmfrmmcast;
	id _rxmfrmocast;
	id _rxmfrmucastmbss;
	id _rxrtsocast;
	id _rxrtsucast;
}
@end
STUBGEN_CLASS_IMPL(AWDMacCountersRx)
@interface AWDMacCountersRxErrors : NSObject {
	id _has;
	id _rxbadfcs;
	id _rxbadplcp;
	id _rxcrsglitch;
	id _rxfrmtoolong;
	id _rxfrmtooshrt;
	id _rxinvmachdr;
	id _rxstrt;
}
@end
STUBGEN_CLASS_IMPL(AWDMacCountersRxErrors)
@interface AWDManagementFrames : NSObject {
	id _aTIM;
	id _action;
	id _assocRequest;
	id _assocResponse;
	id _auth;
	id _beacon;
	id _deauth;
	id _disassoc;
	id _has;
	id _probeRequest;
	id _probeResponse;
	id _reassocRequest;
	id _reassocResponse;
}
@end
STUBGEN_CLASS_IMPL(AWDManagementFrames)
@interface AWDNWAPIUsage : NSObject {
	id _has;
	id _ifFltrAttach;
	id _ifFltrAttachOs;
	id _ifNetagentEnabled;
	id _ifnetAlloc;
	id _ifnetAllocOs;
	id _ipFltrAdd;
	id _ipFltrAddOs;
	id _nexusFlowInet6Datagram;
	id _nexusFlowInet6Stream;
	id _nexusFlowInetDatagram;
	id _nexusFlowInetStream;
	id _pfAddrule;
	id _pfAddruleOs;
	id _sockAlloc;
	id _sockAllocKernel;
	id _sockAllocKernelOs;
	id _sockDomainInet;
	id _sockDomainInet6;
	id _sockDomainKey;
	id _sockDomainLocal;
	id _sockDomainMultipath;
	id _sockDomainNdrv;
	id _sockDomainOther;
	id _sockDomainRoute;
	id _sockDomainSystem;
	id _sockFltrRegister;
	id _sockFltrRegisterOs;
	id _sockInetMcastJoin;
	id _sockInetMcastJoinOs;
	id _sockNecpClientuuidCount;
	id _sockNetInet6Dgram;
	id _sockNetInet6DgramConnected;
	id _sockNetInet6DgramDns;
	id _sockNetInet6DgramNoData;
	id _sockNetInet6Stream;
	id _sockNetInetDgram;
	id _sockNetInetDgramConnected;
	id _sockNetInetDgramDns;
	id _sockNetInetDgramNoData;
	id _sockNetInetStream;
	id _timeSinceLastReport;
	id _timestamp;
	id _vmnetStart;
}
@end
STUBGEN_CLASS_IMPL(AWDNWAPIUsage)
@interface AWDNWAccumulator : NSObject {
	id _durations;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(AWDNWAccumulator)
@interface AWDNWActivity : NSObject {
	id _activityDomain;
	id _activityLabel;
	id _activityUUID;
	id _bundleID;
	id _deviceReport;
	id _has;
	id _investigationID;
	id _isRetry;
	id _l2Report;
	id _parentActivityUUID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDNWActivity)
@interface AWDNWActivityEmptyTrigger : NSObject {
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDNWActivityEmptyTrigger)
@interface AWDNWActivityEpilogue : NSObject {
	id _activity;
	id _completionReason;
	id _deviceReport;
	id _durationMsecs;
	id _fragmentsQuenched;
	id _has;
	id _l2Report;
	id _timestamp;
	id _underlyingErrorCode;
	id _underlyingErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(AWDNWActivityEpilogue)
@interface AWDNWConnectionReport : NSObject {
	id _activities;
	id _appleApp;
	id _appleHost;
	id _bestRTT;
	id _bundleID;
	id _bytesDuplicate;
	id _bytesIn;
	id _bytesOut;
	id _bytesOutOfOrder;
	id _bytesRetransmitted;
	id _connectedAddressFamily;
	id _connectedAddressIndex;
	id _connectedInterfaceType;
	id _connectionMode;
	id _connectionReuseCount;
	id _connectionUUID;
	id _currentRTT;
	id _customProxyConfigured;
	id _dataStallCount;
	id _deviceReport;
	id _dnsProtocol;
	id _dnsProvider;
	id _effectiveBundleID;
	id _failureReason;
	id _fallbackEligible;
	id _firstAddressFamily;
	id _firstParty;
	id _flowConnectMilliseconds;
	id _flowDurationMilliseconds;
	id _has;
	id _ipv4AddressCount;
	id _ipv4Available;
	id _ipv4DNSServerCount;
	id _ipv6AddressCount;
	id _ipv6Available;
	id _ipv6DNSServerCount;
	id _isDaemon;
	id _isPathConstrained;
	id _isPathExpensive;
	id _l2Report;
	id _multipathBytesInCell;
	id _multipathBytesInInitial;
	id _multipathBytesInWiFi;
	id _multipathBytesOutCell;
	id _multipathBytesOutInitial;
	id _multipathBytesOutWiFi;
	id _multipathConfigured;
	id _multipathServiceType;
	id _packetsIn;
	id _packetsOut;
	id _pathTriggerMilliseconds;
	id _processName;
	id _prohibitsConstrained;
	id _prohibitsExpensive;
	id _proxyMilliseconds;
	id _rTTvariance;
	id _resolutionMilliseconds;
	id _resolutionRequired;
	id _secondsSinceInterfaceChange;
	id _smoothedRTT;
	id _stackLevel;
	id _synRetransmissionCount;
	id _synthesizedExtraIPv6Address;
	id _synthesizedIPv6Address;
	id _systemProxyConfigured;
	id _tfoConfigured;
	id _tfoUsed;
	id _timestamp;
	id _tlsConfigured;
	id _tlsHandshakeTimedOut;
	id _tlsMilliseconds;
	id _tlsVersion;
	id _tlsVersionTimeout;
	id _trafficClass;
	id _transportProtocol;
	id _triggeredPath;
	id _usedFallback;
	id _usedProxyType;
	id _weakFallback;
}
@end
STUBGEN_CLASS_IMPL(AWDNWConnectionReport)
@interface AWDNWDeviceReport : NSObject {
	id _batteryAbsoluteCapacity;
	id _batteryAccumulator;
	id _batteryAtCriticalLevel;
	id _batteryAtWarnLevel;
	id _batteryCurrentCapacity;
	id _batteryDesignCapacity;
	id _batteryExternalPowerIsConnected;
	id _batteryFullyCharged;
	id _batteryIsCharging;
	id _batteryMaximumCapacity;
	id _batteryPercentage;
	id _batteryTimeRemaining;
	id _batteryVoltage;
	id _cellularMode;
	id _devicePluggedIn;
	id _deviceScreenOn;
	id _has;
	id _motionState;
	id _thermalPressure;
}
@end
STUBGEN_CLASS_IMPL(AWDNWDeviceReport)
@interface AWDNWDurationAccumulation : NSObject {
	id _name;
	id _states;
}
@end
STUBGEN_CLASS_IMPL(AWDNWDurationAccumulation)
@interface AWDNWDurationAccumulationState : NSObject {
	id _duration;
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(AWDNWDurationAccumulationState)
@interface AWDNWL2Report : NSObject {
	id _cellularBand;
	id _cellularBandInfo;
	id _cellularBandwidth;
	id _cellularBars;
	id _cellularCellType;
	id _cellularKnownGood;
	id _cellularLqm;
	id _cellularMcc;
	id _cellularMnc;
	id _cellularPid;
	id _cellularPowerCostDownload;
	id _cellularPowerCostUpload;
	id _cellularRadioTechnology;
	id _cellularTac;
	id _cellularUarfcn;
	id _has;
	id _wifiKnownGood;
	id _wifiLqm;
	id _wifiRadioTechnology;
	id _wifiRssi;
}
@end
STUBGEN_CLASS_IMPL(AWDNWL2Report)
@interface AWDNetworkServiceProxyConnectionStatistics : NSObject {
	id _alternatePathCount;
	id _captivePresentCount;
	id _captivePresentFailedCount;
	id _connectionCount;
	id _connectionDurationBuckets;
	id _exceededMssCount;
	id _has;
	id _interfaceType;
	id _mptcpSuccessCount;
	id _protocolType;
	id _restrictedNetworkCount;
	id _restrictedNetworkFailedCount;
	id _resultConnectionResetCount;
	id _resultNetworkUnavailableCount;
	id _resultResponseTimeoutCount;
	id _resultSendFailureCount;
	id _resultServerBusyCount;
	id _resultServerDetachedCount;
	id _resultServerInterruptCount;
	id _resultServerOfflineCount;
	id _resultServerOrphanedCount;
	id _resultServerSessionExpiredCount;
	id _resultServerUnreachableCount;
	id _resultSuccessCount;
	id _resultUnknownErrorCount;
	id _tfoSuccessCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDNetworkServiceProxyConnectionStatistics)
@interface AWDNetworkServiceProxyControlRequestStatistics : NSObject {
	id _has;
	id _interfaceType;
	id _protocolType;
	id _requestCount;
	id _requestType;
	id _responseTimeBuckets;
	id _resultCertificateFailureCount;
	id _resultConnectionResetCount;
	id _resultNetworkUnavailableCount;
	id _resultResponseTimeoutCount;
	id _resultSendFailureCount;
	id _resultServerUnreachableCount;
	id _resultSuccessCount;
	id _resultUnknownErrorCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDNetworkServiceProxyControlRequestStatistics)
@interface AWDNetworkServiceProxyProbeStatistics : NSObject {
	id _alternateProbeTimeMsecs;
	id _genericDNSProbeTimeMsecs;
	id _genericProbeTimeMsecs;
	id _has;
	id _interfaceType;
	id _label;
	id _protocolType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDNetworkServiceProxyProbeStatistics)
@interface AWDNetworkServiceProxyRequestStatistics : NSObject {
	id _directConnectionCount;
	id _directConnectionFailedCount;
	id _directConnectionFirstByteBuckets;
	id _directConnectionLastByteBuckets;
	id _firstByteBuckets;
	id _firstPartyServiceName;
	id _has;
	id _interfaceType;
	id _lastByteBuckets;
	id _protocolType;
	id _requestCount;
	id _requestFailedCount;
	id _timestamp;
	id _udpRttBuckets;
}
@end
STUBGEN_CLASS_IMPL(AWDNetworkServiceProxyRequestStatistics)
@interface AWDNwExclusionCount : NSObject {
	id _has;
	id _reasonCode;
	id _rssi;
	id _usageRank;
}
@end
STUBGEN_CLASS_IMPL(AWDNwExclusionCount)
@interface AWDOMICntrs : NSObject {
	id _has;
	id _heOmitxDlmursdrec;
	id _heOmitxDlmursdrecAck;
	id _heOmitxDur;
	id _heOmitxRetries;
	id _heOmitxSched;
	id _heOmitxSuccess;
	id _heOmitxTxnsts;
	id _heOmitxTxnstsAck;
	id _heOmitxUlmucfg;
	id _heOmitxUlmucfgAck;
}
@end
STUBGEN_CLASS_IMPL(AWDOMICntrs)
@interface AWDOSAnalyticsSubmissions : NSObject {
	id _connection;
	id _has;
	id _logs;
	id _response;
	id _routing;
	id _seconds;
	id _sizeBytes;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDOSAnalyticsSubmissions)
@interface AWDRxPhyErrors : NSObject {
	id _bphyBadplcp;
	id _bphyRxcrsglitch;
	id _has;
	id _rfdisable;
}
@end
STUBGEN_CLASS_IMPL(AWDRxPhyErrors)
@interface AWDSMSReceivedMessage : NSObject {
	id _ctError;
	id _fzError;
	id _guid;
	id _has;
	id _hasAttachments;
	id _isFromEmail;
	id _isFromPhoneNumber;
	id _isGroupMessage;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSMSReceivedMessage)
@interface AWDSMSSentMessage : NSObject {
	id _ctError;
	id _fzError;
	id _guid;
	id _has;
	id _hasAttachments;
	id _isGroupMessage;
	id _isToEmail;
	id _isToPhoneNumber;
	id _sendDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSMSSentMessage)
@interface AWDSafariActivatedHomeScreenQuickActionEvent : NSObject {
	id _has;
	id _quickAction;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariActivatedHomeScreenQuickActionEvent)
@interface AWDSafariAutoFillAuthenticationEvent : NSObject {
	id _category;
	id _client;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _onPageLoad;
	id _status;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariAutoFillAuthenticationEvent)
@interface AWDSafariAutoFillAuthenticationPreferenceEvent : NSObject {
	id _has;
	id _requiresAuthentication;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariAutoFillAuthenticationPreferenceEvent)
@interface AWDSafariCKBookmarksMigrationFinishedEvent : NSObject {
	id _duration;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _migratorType;
	id _result;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariCKBookmarksMigrationFinishedEvent)
@interface AWDSafariCKBookmarksMigrationStartedEvent : NSObject {
	id _has;
	id _localState;
	id _migratorType;
	id _remoteState;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariCKBookmarksMigrationStartedEvent)
@interface AWDSafariCKBookmarksSyncEvent : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _result;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariCKBookmarksSyncEvent)
@interface AWDSafariContactAutoFillDidFillCustomContactSetEvent : NSObject {
	id _has;
	id _isShowingMeCardSets;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariContactAutoFillDidFillCustomContactSetEvent)
@interface AWDSafariContactAutoFillDidSelectSetEvent : NSObject {
	id _hadPreviouslyCustomizedSet;
	id _has;
	id _selectedSet;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariContactAutoFillDidSelectSetEvent)
@interface AWDSafariContactAutoFillDidShowSetsEvent : NSObject {
	id _has;
	id _isShowingMeCardSets;
	id _isShowingPreviouslyCustomizedSet;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariContactAutoFillDidShowSetsEvent)
@interface AWDSafariDedupedDAVBookmarksEvent : NSObject {
	id _dedupeCount;
	id _foldersWithDupesCount;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariDedupedDAVBookmarksEvent)
@interface AWDSafariDidReceiveInvalidMessageFromWebProcessEvent : NSObject {
	id _has;
	id _messageName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariDidReceiveInvalidMessageFromWebProcessEvent)
@interface AWDSafariDidTerminateWebProcessBeforeNavigation : NSObject {
	id _has;
	id _terminationReason;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariDidTerminateWebProcessBeforeNavigation)
@interface AWDSafariDuplicatedPasswordsWarningEvent : NSObject {
	id _duplicatedPasswordsWarningInteractionType;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariDuplicatedPasswordsWarningEvent)
@interface AWDSafariEnterPasswordsPreferencesEvent : NSObject {
	id _has;
	id _percentageOfDuplicatedPasswords;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariEnterPasswordsPreferencesEvent)
@interface AWDSafariEnterTwoUpEvent : NSObject {
	id _has;
	id _method;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariEnterTwoUpEvent)
@interface AWDSafariInteractedWithGeneratedPasswordEvent : NSObject {
	id _generatedPasswordInteractionType;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariInteractedWithGeneratedPasswordEvent)
@interface AWDSafariPageLoadCompleteEvent : NSObject {
	id _configurationID;
	id _errorCode;
	id _has;
	id _pageID;
	id _pageLoadTime;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariPageLoadCompleteEvent)
@interface AWDSafariPageLoadStartedEvent : NSObject {
	id _configurationID;
	id _has;
	id _pageID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariPageLoadStartedEvent)
@interface AWDSafariParticipatedInPasswordAutoFill : NSObject {
	id _autoFillInteractionType;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariParticipatedInPasswordAutoFill)
@interface AWDSafariReaderActiveOptInOutEvent : NSObject {
	id _has;
	id _state;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariReaderActiveOptInOutEvent)
@interface AWDSafariReaderChangedOptInOutEvent : NSObject {
	id _action;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariReaderChangedOptInOutEvent)
@interface AWDSafariSafeBrowsingUserActionAfterSeeingWarningEvent : NSObject {
	id _action;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariSafeBrowsingUserActionAfterSeeingWarningEvent)
@interface AWDSafariSafeBrowsingWarningShownEvent : NSObject {
	id _has;
	id _provider;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariSafeBrowsingWarningShownEvent)
@interface AWDSafariSelectedFavoritesGridItemEvent : NSObject {
	id _displayContext;
	id _has;
	id _itemsPerRow;
	id _row;
	id _section;
	id _sectionIndex;
	id _timestamp;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariSelectedFavoritesGridItemEvent)
@interface AWDSafariSetAutoFillQuickTypeSuggestionEvent : NSObject {
	id _category;
	id _formProperty;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariSetAutoFillQuickTypeSuggestionEvent)
@interface AWDSafariSharedPasswordEvent : NSObject {
	id _has;
	id _initiatedSharePasswordOutcome;
	id _passwordSharingMechanism;
	id _receivedSharedPasswordOutcome;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariSharedPasswordEvent)
@interface AWDSafariTappedAutoFillQuickTypeSuggestionEvent : NSObject {
	id _category;
	id _formProperty;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariTappedAutoFillQuickTypeSuggestionEvent)
@interface AWDSafariTappedOnToolbarButtonEvent : NSObject {
	id _button;
	id _has;
	id _timestamp;
	id _usedLongTap;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariTappedOnToolbarButtonEvent)
@interface AWDSafariTwoFingerTappedOnLinkEvent : NSObject {
	id _has;
	id _outcome;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariTwoFingerTappedOnLinkEvent)
@interface AWDSafariUnableToSilentlyMigrateToCKBookmarksEvent : NSObject {
	id _has;
	id _reasons;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariUnableToSilentlyMigrateToCKBookmarksEvent)
@interface AWDSafariUsingPrivateBrowsingEvent : NSObject {
	id _has;
	id _inPrivateBrowsing;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariUsingPrivateBrowsingEvent)
@interface AWDSafariVersioningEvent : NSObject {
	id _has;
	id _timestamp;
	id _variant;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariVersioningEvent)
@interface AWDSafariViewControllerDismissedEvent : NSObject {
	id _has;
	id _method;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariViewControllerDismissedEvent)
@interface AWDSafariViewControllerPresentedFromHostAppEvent : NSObject {
	id _has;
	id _hostAppBundleID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariViewControllerPresentedFromHostAppEvent)
@interface AWDSafariViewControllerTappedOnToolbarButtonEvent : NSObject {
	id _button;
	id _has;
	id _timestamp;
	id _usedLongTap;
}
@end
STUBGEN_CLASS_IMPL(AWDSafariViewControllerTappedOnToolbarButtonEvent)
@interface AWDScanStatsPerSlice : NSObject {
	id _avgAgeScan;
	id _has;
	id _numAbort;
	id _numChanScanneds;
	id _numScanBlankeds;
	id _numScanModes;
	id _numScanWifiCritical;
	id _scanObjects;
}
@end
STUBGEN_CLASS_IMPL(AWDScanStatsPerSlice)
@interface AWDSidecarBssSteering : NSObject {
	id _attemptPeerCount;
	id _attemptStatus;
	id _bssSyncChannel;
	id _bssSyncChannelFlags;
	id _completionTime;
	id _has;
	id _peerChannel;
	id _peerChannelFlags;
	id _policyCode;
	id _selfInfraChannel;
	id _selfInfraChannelFlags;
	id _targetChannel;
	id _targetChannelFlags;
	id _trafficType;
}
@end
STUBGEN_CLASS_IMPL(AWDSidecarBssSteering)
@interface AWDSidecarHistogramBin : NSObject {
	id _binEnd;
	id _binStart;
	id _has;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(AWDSidecarHistogramBin)
@interface AWDSidecarPeerTraffic : NSObject {
	id _has;
	id _rxDataRates;
	id _rxFWDelays;
	id _rxIPCDelays;
	id _rxRSSIs;
	id _rxTotalDelays;
	id _txCCAs;
	id _txDataRates;
	id _txErrorCount;
	id _txExpiredCount;
	id _txFWDelays;
	id _txHWDelays;
	id _txIPCDelays;
	id _txPacketBurstIntervals;
	id _txPacketBurstSizes;
	id _txRetries;
	id _txSuccessCount;
	id _txTotalDelays;
}
@end
STUBGEN_CLASS_IMPL(AWDSidecarPeerTraffic)
@interface AWDSiriNetworkAnalyzerRun : NSObject {
	id _analyzingSuccessfulRetry;
	id _gatewayPingDuration;
	id _gatewayPingsDropped;
	id _gatewayPingsSent;
	id _gatewayStatus;
	id _has;
	id _interface;
	id _isUserRequest;
	id _knownURLLoadDuration;
	id _sendBufferBytesRemaining;
	id _siriSaltURLLoadDuration;
	id _siriURLLoadDuration;
	id _timestamp;
	id _wwanPreferred;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriNetworkAnalyzerRun)
@interface AWDSiriRequestRecord : NSObject {
	id _beaconPer;
	id _btRetransmissionRateRx;
	id _btRetransmissionRateTx;
	id _btRssi;
	id _btTech;
	id _endTimestamp;
	id _errorCode;
	id _errorDomain;
	id _expectedThroughputVIBE;
	id _has;
	id _iRATRecommendation;
	id _iRATRecommendationDelay;
	id _idsErrorCode;
	id _idsMessageDelay;
	id _idsSocketDelay;
	id _lsmRecommendationBe;
	id _nwtype;
	id _packetLifetimeVIBE;
	id _packetLossRateVIBE;
	id _requestStatus;
	id _startTimestamp;
	id _timeToFirstWord;
	id _transportHistorys;
	id _underlyingErrorCode;
	id _underlyingErrorDomain;
	id _wifiCCA;
	id _wifiRSSI;
	id _wifiSNR;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriRequestRecord)
@interface AWDSiriServerConnectionFailed : NSObject {
	id _connectionType;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriServerConnectionFailed)
@interface AWDSiriServerConnectionOpen : NSObject {
	id _connectionType;
	id _duration;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriServerConnectionOpen)
@interface AWDSiriServerConnectionStart : NSObject {
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriServerConnectionStart)
@interface AWDSiriSession : NSObject {
	id _companionModel;
	id _companionOS;
	id _has;
	id _sessionEndTimestamp;
	id _sessionStartTimestamp;
	id _siriRequests;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriSession)
@interface AWDSiriSessionLoadTimeout : NSObject {
	id _connectionTechnology;
	id _connectionURL;
	id _has;
	id _interfaceIndex;
	id _sendBufferSize;
	id _timestamp;
	id _wwanPreferred;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriSessionLoadTimeout)
@interface AWDSiriSpeechRecognized : NSObject {
	id _durationFromVoiceRecordingEnd;
	id _durationFromVoiceSendEnd;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriSpeechRecognized)
@interface AWDSiriVoiceRecordingEnd : NSObject {
	id _duration;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriVoiceRecordingEnd)
@interface AWDSiriVoiceRecordingStart : NSObject {
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriVoiceRecordingStart)
@interface AWDSiriVoiceSendEnd : NSObject {
	id _duration;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriVoiceSendEnd)
@interface AWDSiriVoiceSendStart : NSObject {
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSiriVoiceSendStart)
@interface AWDSlowWiFiNotification : NSObject {
	id _actionField;
	id _facetimeCallInProgress;
	id _has;
	id _recoveryAction;
	id _recoveryReason;
	id _timestamp;
	id _userInput;
}
@end
STUBGEN_CLASS_IMPL(AWDSlowWiFiNotification)
@interface AWDSlowWiFiReport : NSObject {
	id _has;
	id _linkQualSamples;
	id _slowNotice;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDSlowWiFiReport)
@interface AWDTCPConnectionInfo : NSObject {
	id _dnsResolutionLatency;
	id _has;
	id _interfaceType;
	id _tcpHandshakeLatency;
	id _tcpRetransmissions;
	id _tcpRxBytes;
	id _tcpTxBytes;
	id _tlsLatency;
}
@end
STUBGEN_CLASS_IMPL(AWDTCPConnectionInfo)
@interface AWDThroughputEvaluation : NSObject {
	id _actualHighBandwidth;
	id _actualLowBandwidth;
	id _appType;
	id _badDecisionsCounterVIBE;
	id _badDecisionsCounterVO;
	id _bcnPer;
	id _btRssi;
	id _btWiFiCoexState;
	id _bufferInterval;
	id _cca;
	id _cellARFCN;
	id _cellBandInfo;
	id _cellChannelBW;
	id _cellEstimatedBW;
	id _cellLteRSRQ;
	id _cellModelConfidenceLevel;
	id _cellModelVersion;
	id _cellNrRSRP;
	id _cellNrRSRQ;
	id _cellNrSNR;
	id _cellNsaEnabled;
	id _cellRsrp;
	id _cellSinr;
	id _cmDataSentCount;
	id _cmDataSentDuration;
	id _cmEstimatedBandwidth;
	id _coldStartType;
	id _decisionVIBE;
	id _decisionVO;
	id _deviation;
	id _devicePointOfInterest;
	id _estimatedHighBandwidth;
	id _estimatedLowBandwidth;
	id _estimatedSpeed;
	id _event;
	id _expectedThroughputVIBE;
	id _expectedThroughputVO;
	id _goodDecisionsCounterVIBE;
	id _goodDecisionsCounterVO;
	id _has;
	id _invalidDecisionsCounterVIBE;
	id _invalidDecisionsCounterVO;
	id _isFR1;
	id _isWfiCaptive;
	id _lqmScoreBT;
	id _lqmScoreWifi;
	id _lqmScorecellular;
	id _lteMaxScheduledMimoLayersInACell;
	id _maxDLCAConfigured;
	id _maxOfActualLowBandwidth;
	id _maxULCAConfigured;
	id _mlPredictedCellBW;
	id _mlPredictedWiFiBW;
	id _movingAvgHighBandwidth;
	id _movingAvgLowBandwidth;
	id _nrConfiguredBw;
	id _nrMaxDlModulation;
	id _nrTotalScheduledMimoLayers;
	id _pActualLowBandwidth;
	id _packetLifetimeVIBE;
	id _packetLossRateVIBE;
	id _phyRate;
	id _pkgLifeTimeVO;
	id _pktLifeTimeVO;
	id _pktLossRateVO;
	id _qbssLoad;
	id _ratType;
	id _ratioDupeBytes;
	id _ratioOOBBytes;
	id _rrcState;
	id _rxRetransmissionRate;
	id _rxRetry;
	id _tcpRTTAvg;
	id _tcpRTTmin;
	id _tcpRTTvar;
	id _totalConfiguredBw;
	id _totalConfiguredMimoLayers;
	id _txRetransmissionRate;
	id _txber;
	id _videoStreamingStallTime;
	id _weightedAveragePhyrateRx;
	id _weightedAveragePhyrateTx;
	id _weightedAverageRssi;
	id _weightedAverageSnr;
	id _wifChannelBW;
	id _wifChannelType;
	id _wifiCapability;
	id _wifiModelConfidenceLevel;
	id _wifiModelVersion;
	id _wifiRssi;
	id _wifiSinr;
	id _wifichannel;
	id _wifiguardinterval;
	id _wifilowDataMode;
	id _wifimcsindex;
	id _wifinumberOfSpatialStreams;
	id _wrmRecommendedRAT;
}
@end
STUBGEN_CLASS_IMPL(AWDThroughputEvaluation)
@interface AWDTransportHistoryRecord : NSObject {
	id _connectionInfos;
	id _connectionMethod;
	id _has;
	id _timestampFailure;
	id _transport;
	id _transportSwitchReasonErrorCode;
	id _transportSwitchReasonErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(AWDTransportHistoryRecord)
@interface AWDVPNSession : NSObject {
	id _appVpnUsed;
	id _connectFailed;
	id _disconnectReason;
	id _duration;
	id _has;
	id _inBytes;
	id _ipv4Installed;
	id _ipv6Installed;
	id _outBytes;
	id _protocol;
	id _proxyInstalled;
	id _reassertCount;
	id _systemAuthenMethod;
	id _timestamp;
	id _triggerTrafficClass;
	id _triggerType;
	id _userAuthenMethod;
}
@end
STUBGEN_CLASS_IMPL(AWDVPNSession)
@interface AWDWAAssociatedAPInfo : NSObject {
	id _deviceNameData;
	id _deviceNameElement;
	id _manufacturerElement;
	id _modelName;
	id _modelNumber;
}
@end
STUBGEN_CLASS_IMPL(AWDWAAssociatedAPInfo)
@interface AWDWADiagnosisActionAssociationDifferences : NSObject {
	id _additionalInfo;
	id _changedChannel;
	id _changedDNSPrimary;
	id _changedDNSSecondary;
	id _changedMAC;
	id _eventType;
	id _has;
	id _newBSSID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWADiagnosisActionAssociationDifferences)
@interface AWDWAPeerDiscoveryInfo : NSObject {
	id _has;
	id _iOSPeers;
	id _macOSPeers;
	id _numPeersDiscovered;
	id _tvOSPeers;
}
@end
STUBGEN_CLASS_IMPL(AWDWAPeerDiscoveryInfo)
@interface AWDWAQuickDpsStats : NSObject {
	id _awdlActivityThreshold;
	id _ccaThreshold;
	id _has;
	id _isDpsValidationDisabled;
	id _probabilityThreshold;
	id _quickDpsResetRecommendation;
	id _quickDpsTimeSincePreviousTriggerMinutes;
	id _rssiThreshold;
	id _screenOffThreshold;
	id _screenOnThreshold;
	id _screenStateOn;
	id _stallPrediction;
	id _stallProbability;
	id _suppressedReason;
}
@end
STUBGEN_CLASS_IMPL(AWDWAQuickDpsStats)
@interface AWDWASymptomsDnsStats : NSObject {
	id _configType;
	id _dpsNotificationReceivedDuringStudy;
	id _has;
	id _impactedServersAtStudyEnd;
	id _impactedServersAtStudyStart;
	id _isCaptiveServerIPResolved;
	id _isPingEnqueueFailing;
	id _lanHealthAfterDecision;
	id _lanHealthBeforeDecision;
	id _netscoreAtStudyEnd;
	id _netscoreAtStudyStart;
	id _netscoreHealthAfterDecision;
	id _netscoreHealthBeforeDecision;
	id _numIpv4DnsServers;
	id _numIpv6DnsServers;
	id _numLocalDnsServers;
	id _numRemoteDnsServers;
	id _slowWiFiNotificationReceivedDuringStudy;
	id _stallscoreAtStudyEnd;
	id _stallscoreAtStudyStart;
	id _stallscoreHealthAfterDecision;
	id _stallscoreHealthBeforeDecision;
	id _suppressedReason;
	id _symptomsDnsRecommendation;
	id _symptomsDnsTimeSincePreviousTriggerMinutes;
	id _symptomsDnsscreenStateOn;
	id _totalDnsServers;
	id _wanHealthAfterDecision;
	id _wanHealthBeforeDecision;
}
@end
STUBGEN_CLASS_IMPL(AWDWASymptomsDnsStats)
@interface AWDWPA2Counters : NSObject {
	id _ccmpfmterr;
	id _ccmpreplay;
	id _ccmpundec;
	id _decsuccess;
	id _fourwayfail;
	id _has;
	id _tkipcntrmsr;
	id _tkipicverr;
	id _tkipmicfaill;
	id _tkipreplay;
	id _wepexcluded;
	id _wepicverr;
	id _wepundec;
}
@end
STUBGEN_CLASS_IMPL(AWDWPA2Counters)
@interface AWDWRMAntSelPolicyStats : NSObject {
	id _has;
	id _hasAntConstraint;
	id _isCoexBand;
	id _issueBand;
	id _issueType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMAntSelPolicyStats)
@interface AWDWRMFacetimeRecommendation : NSObject {
	id _alertedMode;
	id _audioErasure;
	id _bssLoad;
	id _captiveNetworks;
	id _cca;
	id _cellMode;
	id _cellRsrp;
	id _cellRsrq;
	id _cellSnr;
	id _counter;
	id _dataLQM;
	id _facetimeAction;
	id _facetimePacketLoss;
	id _facetimeTimeDelay;
	id _has;
	id _iRATRecommendation;
	id _iRATRecommendationReason;
	id _isPCDetected;
	id _isStallDetected;
	id _qbssLoad;
	id _ratType;
	id _signalBar;
	id _stationCount;
	id _timestamp;
	id _videoErasure;
	id _voiceLQM;
	id _wifiEstimatedBandwitdh;
	id _wifiRssi;
	id _wifiRxPhyRate;
	id _wifiRxRetry;
	id _wifiSNR;
	id _wifiTxPER;
	id _wifiTxPhyRate;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMFacetimeRecommendation)
@interface AWDWRMLinkPrefChange1 : NSObject {
	id _count;
	id _has;
	id _nCallActive;
	id _nCallIdle;
	id _nCellularGood;
	id _nData;
	id _nNegativeStatusUpdate;
	id _nPositiveStatusUpdate;
	id _nRunning;
	id _nStationary;
	id _nStatusUpdateDelayBin1;
	id _nStatusUpdateDelayBin2;
	id _nStatusUpdateDelayBin3;
	id _nStatusUpdateDelayBin4;
	id _nStatusUpdateDelayBin5;
	id _nStatusUpdateDelayBin6;
	id _nUnknownStatusUpdat;
	id _nVehicular;
	id _nVoice;
	id _nWalking;
	id _nWifiBadBcn;
	id _nWifiBadLoad;
	id _nWifiBadPER;
	id _nWifiBadRSSI;
	id _nWifiBadSNR;
	id _nWifiBadTransportRTP;
	id _nWifiBadTransportSymptom;
	id _nWifiNotInit;
	id _nWifiNotReady;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMLinkPrefChange1)
@interface AWDWRMLinkPrefChange2 : NSObject {
	id _count;
	id _has;
	id _nCallActive;
	id _nCallIdle;
	id _nCelluarBadEcio;
	id _nCelluarBadLQM;
	id _nCelluarBadRSRP;
	id _nCelluarBadSignal;
	id _nCellularNotReady;
	id _nData;
	id _nHandoverNotPerformed;
	id _nHandoverPerformed;
	id _nHandoverUnknown;
	id _nRunning;
	id _nStationary;
	id _nStatusUpdateDelayBin1;
	id _nStatusUpdateDelayBin2;
	id _nStatusUpdateDelayBin3;
	id _nStatusUpdateDelayBin4;
	id _nStatusUpdateDelayBin5;
	id _nStatusUpdateDelayBin6;
	id _nVehicular;
	id _nVoice;
	id _nWalking;
	id _nWifiGood;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMLinkPrefChange2)
@interface AWDWRMLinkPrefChangeEvent : NSObject {
	id _appType;
	id _bcnPer;
	id _bssLoad;
	id _callStatus;
	id _captiveNetworks;
	id _ccStatusUpdate;
	id _ccStatusUpdateDelay;
	id _cca;
	id _cellRSRP;
	id _cellSINR;
	id _changeDirection;
	id _changeReasons;
	id _dataAppStatus;
	id _dataLQM;
	id _dataLinkPref;
	id _decisionVIBE;
	id _decisionVO;
	id _expectedThroughputVIBE;
	id _expectedThroughputVO;
	id _has;
	id _lqmScoreWifi;
	id _motionState;
	id _packetLifetimeVIBE;
	id _pkgLifeTimeVO;
	id _pktLossRateVO;
	id _qbssLoad;
	id _ratType;
	id _serviceType;
	id _serviceTypeOfLastGrant;
	id _signalBar;
	id _stationCount;
	id _timeToLastDecision;
	id _timeToLastReverseDecision;
	id _timeToLastReverseGrant;
	id _timestamp;
	id _voiceLQM;
	id _voiceLinkPref;
	id _wifiEstimatedBandwitdh;
	id _wifiRssi;
	id _wifiRxPhyRate;
	id _wifiRxRetry;
	id _wifiSNR;
	id _wifiTxPER;
	id _wifiTxPhyRate;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMLinkPrefChangeEvent)
@interface AWDWRMLinkPrefInit : NSObject {
	id _countCellular;
	id _countWifi;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMLinkPrefInit)
@interface AWDWRMLinkStateChange : NSObject {
	id _btRssi;
	id _bundleID;
	id _ccAssertion;
	id _enableCMAS;
	id _enableTelephony;
	id _has;
	id _isTriggeredByProximityChange;
	id _mModeState;
	id _mModeStateDuration;
	id _newLinkState;
	id _oldLinkState;
	id _prevMModeState;
	id _siriApp;
	id _timestamp;
	id _triggerType;
	id _wifiProximity;
	id _wifiRssi;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMLinkStateChange)
@interface AWDWRMStreamingReport : NSObject {
	id _counter;
	id _duration;
	id _durationLPM;
	id _durationOffline;
	id _has;
	id _instValues;
	id _isEnd;
	id _lPM;
	id _numStall;
	id _offline;
	id _online;
	id _samplePeriods;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMStreamingReport)
@interface AWDWRMULCACoexStats : NSObject {
	id _has;
	id _timestamp;
	id _uLCACriCarDLBW;
	id _uLCACriCarDLFreq;
	id _uLCACriCarULBW;
	id _uLCACriCarULFreq;
	id _uLCAHasCoexBand;
	id _uLCAPriCarDLBW;
	id _uLCAPriCarDLFreq;
	id _uLCAPriCarULBW;
	id _uLCAPriCarULFreq;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMULCACoexStats)
@interface AWDWRMWiFiCallingEnd : NSObject {
	id _aTMRegistrationState;
	id _bBAudioErasures;
	id _bBAudioPacketLoss;
	id _bSSLoad;
	id _beaconRate;
	id _callEndReason;
	id _callId;
	id _captiveNetwork;
	id _hOBool;
	id _hOCapability;
	id _has;
	id _iPSecTunnelStatus;
	id _iWLANStatus;
	id _lTECTRSRP;
	id _lTEDataLQM;
	id _lTEQoSAvailable;
	id _lTERSRP;
	id _lTESINR;
	id _lTETxPower;
	id _lTEVoiceLQM;
	id _latteDejitterBufferUnderflow;
	id _latteErasures;
	id _latteNominalJitterBufferSize;
	id _latteRTPPacketLoss;
	id _servingCellRAT;
	id _servingCellRSRP;
	id _servingCellSINR;
	id _sessionId;
	id _signalBar;
	id _timestamp;
	id _wOWEnabled;
	id _wRMRecommendedRAT;
	id _wiFiBSSIDChange;
	id _wiFiPreferred;
	id _wiFiRSSI;
	id _wiFiRxRetry;
	id _wiFiSINR;
	id _wiFiTxPER;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMWiFiCallingEnd)
@interface AWDWRMWiFiCell5GData : NSObject {
	id _applicationCategory;
	id _cellDataLQM;
	id _cellDlBw;
	id _cellEstimatedBw;
	id _cellEstimatedLoad;
	id _cellLteEstimatedThroughput;
	id _cellLteRSRP;
	id _cellLteRSRQ;
	id _cellLteSNR;
	id _cellMaxDlCaNumConfigured;
	id _cellMaxUlCaNumConfigured;
	id _cellNrEstimatedThroughput;
	id _cellNrFR2active;
	id _cellNrRSRP;
	id _cellNrRSRQ;
	id _cellNrSNR;
	id _cellNsaEnabled;
	id _cellRatType;
	id _cellRrcState;
	id _cellTotalMimoLayers;
	id _cellUlBw;
	id _cellularRecommendationConfidence;
	id _cellularRecommendationScore;
	id _fr2DBRecommendation;
	id _has;
	id _highThermalTemperatureNotification;
	id _locationDBFR1Count;
	id _locationDBFR2Count;
	id _radioCoverage;
	id _radioFrequency;
	id _recommendedlink;
	id _timestamp;
	id _totalNrBandwidth;
	id _triggerReason;
	id _wRMRecommendationReason;
	id _wiFiPredictedThroughput;
	id _wiFiThroughput;
	id _wifPoi;
	id _wifiCca;
	id _wifiEstThoughtput;
	id _wifiQbssLoad;
	id _wifiRecommendationConfidence;
	id _wifiRecommendationScore;
	id _wifiRssi;
	id _wifiRxRetry;
	id _wifiSnr;
	id _wifiStationCount;
	id _wifiTxPER;
	id _wifiWghtAVGRXPHYRATE;
	id _wifiWghtAVGSNR;
	id _wifiWghtAVGTXPHYRATE;
	id _wifiWgtAVGRSSI;
	id _wifiWifiEstThoughtputConfidence;
}
@end
STUBGEN_CLASS_IMPL(AWDWRMWiFiCell5GData)
@interface AWDWiFiActionFrameEvent : NSObject {
	id _actionCode;
	id _btmAbridged;
	id _btmBssTerminationIncluded;
	id _btmDisassociationImminent;
	id _btmDisassociationTimeout;
	id _btmEssTerminationIncluded;
	id _btmHasPreferredCandidateList;
	id _btmTerminationDuration;
	id _btmValidityInterval;
	id _categoryCode;
	id _dialogToken;
	id _environmentType;
	id _frameType;
	id _has;
	id _oui;
	id _status;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiActionFrameEvent)
@interface AWDWiFiAwdlSidecar : NSObject {
	id _bgDuration;
	id _bgEntryCount;
	id _channelSequences;
	id _dfspState;
	id _fgDuration;
	id _has;
	id _infraDisconnectedCount;
	id _isSDB;
	id _peerRssi24G;
	id _peerRssi5G;
	id _sidecarBssSteering;
	id _sidecarPeerTraffic;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiAwdlSidecar)
@interface AWDWiFiAwdlSidecarCoalesced : NSObject {
	id _has;
	id _pencilOffCount;
	id _pencilOnCount;
	id _remoteBgDuration;
	id _remoteBgEntryCount;
	id _remoteFgDuration;
	id _remotePeerRssi24G;
	id _remotePeerRssi5G;
	id _remoteSidecarBssSteering;
	id _remoteSidecarPeerTraffic;
	id _remotefIsSDB;
	id _selfBgDuration;
	id _selfBgEntryCount;
	id _selfFgDuration;
	id _selfIsSDB;
	id _selfPeerRssi24G;
	id _selfPeerRssi5G;
	id _selfSidecarBssSteering;
	id _selfSidecarPeerTraffic;
	id _sessionUUID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiAwdlSidecarCoalesced)
@interface AWDWiFiBlacklistingEvent : NSObject {
	id _blacklistedDuration;
	id _blacklistedReason;
	id _blacklistedSubreason;
	id _has;
	id _networkFlags;
	id _oui;
	id _securityType;
	id _timestamp;
	id _unblacklistingReason;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiBlacklistingEvent)
@interface AWDWiFiCLTM : NSObject {
	id _has;
	id _sliceStats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiCLTM)
@interface AWDWiFiCLTMSliceSpecific : NSObject {
	id _batteryVoltage;
	id _batteryVoltageBucketeds;
	id _cltmIndex;
	id _cltmIndexBucketeds;
	id _has;
	id _numActiveChains;
	id _numActiveChainsBucketeds;
	id _ppm;
	id _ppmBucketeds;
	id _temperature;
	id _temperatureBucketeds;
	id _timestamp;
	id _txDutyCycle;
	id _txDutyCycleBucketeds;
	id _txPowerBackoff;
	id _txPowerBackoffBucketeds;
	id _updateCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiCLTMSliceSpecific)
@interface AWDWiFiConnectionQuality : NSObject {
	id _additionalUniqueIDs;
	id _assocReason;
	id _associatedTime;
	id _band;
	id _bytesInActive;
	id _bytesInTotal;
	id _bytesOutActive;
	id _bytesOutTotal;
	id _captiveFlag;
	id _cca;
	id _channel;
	id _channelWidth;
	id _colocatedState;
	id _dataStalls;
	id _disassocReason;
	id _failedConnections;
	id _faultyStay;
	id _has;
	id _hotspot20;
	id _lat;
	id _lon;
	id _lowLQMStay;
	id _lowqStay;
	id _lqmTranCount;
	id _otherUniqueIDs;
	id _overAllStay;
	id _packetsIn;
	id _packetsOut;
	id _phyMode;
	id _reTxBytes;
	id _receivedDupes;
	id _roundTripTimeAvg;
	id _roundTripTimeAvgActive;
	id _roundTripTimeMin;
	id _roundTripTimeMinActive;
	id _roundTripTimeVar;
	id _roundTripTimeVarActive;
	id _rssi;
	id _rxOutOfOrderBytes;
	id _securityType;
	id _snr;
	id _successfulConnections;
	id _timeOfDay;
	id _timestamp;
	id _uniqueID;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiConnectionQuality)
@interface AWDWiFiDPSAWDLSnapshot : NSObject {
	id _duration;
	id _has;
	id _sdb;
	id _ts;
	id _use;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSAWDLSnapshot)
@interface AWDWiFiDPSActiveProbeStats : NSObject {
	id _has;
	id _rttGatewayBE;
	id _rttGatewayBK;
	id _rttGatewayVI;
	id _rttGatewayVO;
	id _rttPrimaryDnsBE;
	id _rttPrimaryDnsBK;
	id _rttPrimaryDnsVI;
	id _rttPrimaryDnsVO;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSActiveProbeStats)
@interface AWDWiFiDPSBTSnapshot : NSObject {
	id _duration;
	id _has;
	id _ts;
	id _use;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSBTSnapshot)
@interface AWDWiFiDPSCountersSample : NSObject {
	id _controllerStats;
	id _has;
	id _peerStats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSCountersSample)
@interface AWDWiFiDPSEpilogue : NSObject {
	id _accessPointInfos;
	id _action;
	id _actionIntVal;
	id _afterRecommendedAction;
	id _associationChanges;
	id _beforeAction;
	id _changes;
	id _discoveredPeerInfo;
	id _has;
	id _isAssociatedAtStudyEnd;
	id _qDpsStats;
	id _studyType;
	id _symptomsDnsStats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSEpilogue)
@interface AWDWiFiDPSNotification : NSObject {
	id _facetimeCallInProgress;
	id _has;
	id _problemAC;
	id _symptom;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSNotification)
@interface AWDWiFiDPSPerACTxCompletionSnapshot : NSObject {
	id _chipModeError;
	id _dropped;
	id _expired;
	id _firmwareFreePacket;
	id _forceLifetimeExp;
	id _has;
	id _maxRetries;
	id _noAck;
	id _noBuf;
	id _noResources;
	id _success;
	id _txFailure;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSPerACTxCompletionSnapshot)
@interface AWDWiFiDPSReport : NSObject {
	id _dpsCounterSamples;
	id _dpsEpiloge;
	id _has;
	id _probeResults;
	id _snapshot;
	id _stallNotifications;
	id _timestamp;
	id _usbEvents;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSReport)
@interface AWDWiFiDPSSnapshot : NSObject {
	id _awdlSnapshot;
	id _btSnapshot;
	id _lteSnapshot;
	id _rc1Snapshot;
	id _rc2Snapshot;
	id _txCompletionSnapshotBE;
	id _txCompletionSnapshotBK;
	id _txCompletionSnapshotVI;
	id _txCompletionSnapshotVO;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiDPSSnapshot)
@interface AWDWiFiLPMReport : NSObject {
	id _associatedDuration;
	id _associatedSleepDuration;
	id _beaconReceivedInLpas;
	id _beaconsEarlyTerminatedInLpas;
	id _beaconsMissedInLpas;
	id _beaconsScheduledInLpas;
	id _has;
	id _lpasPowerBudgetRemaining;
	id _lpasPowerPeriodRemaining;
	id _phyOffDuration;
	id _powerConsumedInSelfManagedLPASMode;
	id _powerConsumptionDueToAWDLRx;
	id _powerConsumptionDueToAWDLTx;
	id _powerConsumptionDueToAssocScan;
	id _powerConsumptionDueToEPNOScan;
	id _powerConsumptionDueToFRTS;
	id _powerConsumptionDueToMac;
	id _powerConsumptionDueToRF;
	id _powerConsumptionDueToRoamScan;
	id _powerConsumptionDueToRx;
	id _powerConsumptionDueToTx;
	id _powerConsumptionDueToUserScan;
	id _receiveDuration;
	id _roamDuration;
	id _sleepDuration;
	id _timestamp;
	id _totalLPASDuration;
	id _totalLpasPowerBudget;
	id _totalLpasPowerMonitoringPeriod;
	id _totalTimeForBugetExpiry;
	id _transmitDuration;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLPMReport)
@interface AWDWiFiLTECoexBin : NSObject {
	id _ctsnotrxafterrts;
	id _has;
	id _rxframe;
	id _rxrtry;
	id _txassocreq;
	id _txassocrsp;
	id _txdeauth;
	id _txframe;
	id _txnocts;
	id _txreassocreq;
	id _txreassocrsp;
	id _txretrans;
	id _txrts;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLTECoexBin)
@interface AWDWiFiLTECoexCounters : NSObject {
	id _has;
	id _heavyLTECoexBin;
	id _lightLTECoexBin;
	id _noLTECoexBin;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLTECoexCounters)
@interface AWDWiFiLTECoexTxBlanking : NSObject {
	id _has;
	id _timestamp;
	id _type4BlankingCount;
	id _type4BlankingTimeInMS;
	id _type4ResumeCount;
	id _type7BlankingCount;
	id _type7BlankingTimeInMS;
	id _type7ResumeCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLTECoexTxBlanking)
@interface AWDWiFiLTEWCI2Counters : NSObject {
	id _has;
	id _lteTxPowerLimitCount;
	id _lteTxPowerLimitTimeInMS;
	id _timeSharingWLANIntervalCount;
	id _timeSharingWLANTimeInMS;
	id _timestamp;
	id _type4DueToTimerExpiryCount;
	id _type4HonouredCount;
	id _type4HonouredTimeInMS;
	id _wci2Counters;
	id _wlanProtectionFramesDueToLTECoexCount;
	id _wlanRxPriCount;
	id _wlanRxPriTimeInMS;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLTEWCI2Counters)
@interface AWDWiFiLTEWCI2CountersSliceSpecific : NSObject {
	id _has;
	id _lteTxPowerLimitCount;
	id _lteTxPowerLimitTimeInMS;
	id _timeSharingWLANIntervalCount;
	id _timeSharingWLANTimeInMS;
	id _timestamp;
	id _type4DueToTimerExpiryCount;
	id _type4HonouredCount;
	id _type4HonouredTimeInMS;
	id _wlanProtectionFramesDueToLTECoexCount;
	id _wlanRxPriCount;
	id _wlanRxPriTimeInMS;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLTEWCI2CountersSliceSpecific)
@interface AWDWiFiLprxStats : NSObject {
	id _has;
	id _lprxEnterCnt;
	id _lprxExitCnt;
	id _phyActiveCount;
	id _phyActiveDuration;
	id _phySearchCount;
	id _phySearchDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiLprxStats)
@interface AWDWiFiMetric11axLinkChangeData : NSObject {
	id _akmSuites;
	id _bcnFrmsHistorys;
	id _bcnPerHistorys;
	id _capabilities;
	id _channel;
	id _channelWidth;
	id _enhancedSecurityType;
	id _flags;
	id _fwTxFrmsHistorys;
	id _fwTxPerHistorys;
	id _gatewayARPHistory;
	id _has;
	id _heBEParamRecord;
	id _heBKParamRecord;
	id _heBSSLoadIE;
	id _heBssMcsNss;
	id _heCapabilitiesIE;
	id _heMacCapSubfields;
	id _heOperationIE;
	id _heOpsParams;
	id _hePhyCapSubfields;
	id _heRxTxMcsMap;
	id _heStaCnt;
	id _heUtilization;
	id _heVIParamRecord;
	id _heVOParamRecord;
	id _htASel;
	id _htAmpduParams;
	id _htExtended;
	id _htInfo;
	id _htSupportedMcsSet;
	id _htTxBf;
	id _isInVol;
	id _isLinkUp;
	id _mcastCipher;
	id _muEDCAParametersIE;
	id _oui;
	id _phyMode;
	id _reason;
	id _rssiHistorys;
	id _securityType;
	id _subreason;
	id _timestamp;
	id _txFrmsHistorys;
	id _txPerHistorys;
	id _ucastCipher;
	id _vhtInfo;
	id _vhtSupportedMcsSet;
	id _wpaProtocol;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetric11axLinkChangeData)
@interface AWDWiFiMetric11axStats : NSObject {
	id _has;
	id _hestats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetric11axStats)
@interface AWDWiFiMetricActiveProbeStats : NSObject {
	id _avgRTTLargePktSize;
	id _avgRTTMediumPktSize;
	id _avgRTTSmallPktSize;
	id _has;
	id _maxRTTLargePktSize;
	id _maxRTTMediumPktSize;
	id _maxRTTSmallPktSize;
	id _minRTTLargePktSize;
	id _minRTTMediumPktSize;
	id _minRTTSmallPktSize;
	id _perLargePktSize;
	id _perMediumPktSize;
	id _perSmallPktSize;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricActiveProbeStats)
@interface AWDWiFiMetricCustomNetworkSetting : NSObject {
	id _autoProxySetCount;
	id _bootpSetCount;
	id _customNetworkCount;
	id _dhcpSetCount;
	id _has;
	id _manualProxySetCount;
	id _staticSetCount;
	id _timestamp;
	id _totalNetworkCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricCustomNetworkSetting)
@interface AWDWiFiMetricExtendedTrapInfo : NSObject {
	id _backplanes;
	id _bus;
	id _deepSleeps;
	id _has;
	id _macEnabs;
	id _macs;
	id _memoryDumps;
	id _pcieQueueStates;
	id _phyTxErrThreshs;
	id _phys;
	id _psmWDs;
	id _sequence;
	id _signatures;
	id _stackTraces;
	id _ucodeErrors;
	id _wlcStates;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricExtendedTrapInfo)
@interface AWDWiFiMetricHotspotTransportType : NSObject {
	id _bt;
	id _has;
	id _timestamp;
	id _usb;
	id _wifi;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricHotspotTransportType)
@interface AWDWiFiMetricIPv4DHCPLatency : NSObject {
	id _dhcpLatencyMilliSecs;
	id _dhcpLeaseMins;
	id _has;
	id _privateMacType;
	id _securityType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricIPv4DHCPLatency)
@interface AWDWiFiMetricInterfaceStats : NSObject {
	id _a2dpAssocMinutes;
	id _cellularDataRxBytes;
	id _cellularDataTxBytes;
	id _has;
	id _hidAssocMinutes;
	id _scoAssocMinutes;
	id _statsCollectionMinutes;
	id _timestamp;
	id _wifiA2dpRxBytes;
	id _wifiA2dpTxBytes;
	id _wifiAssocMinutes;
	id _wifiHidRxBytes;
	id _wifiHidTxBytes;
	id _wifiRxBytes;
	id _wifiScoRxBytes;
	id _wifiScoTxBytes;
	id _wifiTxBytes;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricInterfaceStats)
@interface AWDWiFiMetricJoinTimeout : NSObject {
	id _associationStates;
	id _channels;
	id _has;
	id _joinClassificationInfos;
	id _joinTargetClassificationInfos;
	id _sequence;
	id _totalNumberOfJoinAttempts;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricJoinTimeout)
@interface AWDWiFiMetricLinkChangeData : NSObject {
	id _akmSuites;
	id _associationDuration;
	id _bcnFrmsHistorys;
	id _bcnPerHistorys;
	id _capabilities;
	id _channel;
	id _channelSwitchDuringHostSleep;
	id _channelSwitchDuringHostWake;
	id _channelWidth;
	id _countryCode;
	id _enhancedSecurityType;
	id _flags;
	id _fwTxFrmsHistorys;
	id _fwTxPerHistorys;
	id _gatewayARPHistory;
	id _has;
	id _htASel;
	id _htAmpduParams;
	id _htExtended;
	id _htInfo;
	id _htSupportedMcsSet;
	id _htTxBf;
	id _isInVol;
	id _isLinkUp;
	id _locale;
	id _localeSource;
	id _mcastCipher;
	id _oui;
	id _phyMode;
	id _privateMacType;
	id _reason;
	id _rssiHistorys;
	id _rxCSAFrames;
	id _securityType;
	id _subreason;
	id _timestamp;
	id _txFrmsHistorys;
	id _txPerHistorys;
	id _ucastCipher;
	id _vhtInfo;
	id _vhtSupportedMcsSet;
	id _wpaProtocol;
	id _wpsConfigMethods;
	id _wpsDeviceNameData;
	id _wpsDeviceNameElement;
	id _wpsManufacturerElement;
	id _wpsModelName;
	id _wpsModelNumber;
	id _wpsPrimaryDeviceTypeCategory;
	id _wpsPrimaryDeviceTypeSubCategory;
	id _wpsResponseType;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricLinkChangeData)
@interface AWDWiFiMetricNetworkPrefs : NSObject {
	id _adhocNetsCount;
	id _applePersHotspotNetsCount;
	id _atjCanceledCount;
	id _atjEnabled;
	id _atjUsedCount;
	id _captiveNetsCount;
	id _eapNetsCount;
	id _has;
	id _hiddenNetsCount;
	id _mostUsedCount;
	id _mostUsedNetworks;
	id _openNonCaptiveNetsCount;
	id _prefNetsCount;
	id _timestamp;
	id _wapiNetsCount;
	id _wepNetsCount;
	id _wpaNetsCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricNetworkPrefs)
@interface AWDWiFiMetricRssiHistory : NSObject {
	id _bcnFrmsHistorys;
	id _bcnPerHistorys;
	id _fwTxFrmsHistorys;
	id _fwTxPerHistorys;
	id _gatewayARPHistory;
	id _has;
	id _rssiHistorys;
	id _timestamp;
	id _txFrmsHistorys;
	id _txPerHistorys;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricRssiHistory)
@interface AWDWiFiMetricScanStats : NSObject {
	id _has;
	id _scanStats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricScanStats)
@interface AWDWiFiMetricWiFiStats : NSObject {
	id _has;
	id _timestamp;
	id _wifiStats;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricWiFiStats)
@interface AWDWiFiMetricWowState : NSObject {
	id _has;
	id _isWowEnabled;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricWowState)
@interface AWDWiFiMetricsAssociationHistory : NSObject {
	id _associationEvents;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsAssociationHistory)
@interface AWDWiFiMetricsAutoJoinNwExclusion : NSObject {
	id _has;
	id _reasonCode;
	id _rssi;
	id _usageRank;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsAutoJoinNwExclusion)
@interface AWDWiFiMetricsHealthUIEvent : NSObject {
	id _eventType;
	id _has;
	id _hashCode;
	id _healthIssues;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsHealthUIEvent)
@interface AWDWiFiMetricsKnownNetworksEvent : NSObject {
	id _bundleID;
	id _colocatedState;
	id _eventType;
	id _has;
	id _networkScore;
	id _networkSecurity;
	id _networkTypeBitMap;
	id _oui;
	id _switchToCount;
	id _switchedAwayFromCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsKnownNetworksEvent)
@interface AWDWiFiMetricsManagerAssociationEvent : NSObject {
	id _eventInfo;
	id _eventType;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerAssociationEvent)
@interface AWDWiFiMetricsManagerAutoJoinCumulative : NSObject {
	id _ajScansPerformedWithLocation;
	id _ajScansPerformedWithoutLocation;
	id _bandScanCount24;
	id _bandScanCount5;
	id _ccaBitmap;
	id _didAssocTo5GHzAfterBroadcastPeriodicAllBandScanCount;
	id _excludedDueToAJBlacklistCounts;
	id _has;
	id _rssiBitmap;
	id _scanTypesCounts;
	id _timestamp;
	id _userChoseToAssociateToAJBlacklistedCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerAutoJoinCumulative)
@interface AWDWiFiMetricsManagerAutoJoinRecord : NSObject {
	id _bandExclusionReason;
	id _bandScanCount24;
	id _bandScanCount5;
	id _beganTimestamp;
	id _ccaBitmap;
	id _endedTimestamp;
	id _enteredKnownNetworkGeotagLocationTimeStamp;
	id _has;
	id _knownNetworksFoundInScans;
	id _lastScanError;
	id _lastScanType;
	id _networksExcludedFromAJDueToThresholds;
	id _nwExclusionCount;
	id _resetReason;
	id _resetTypes;
	id _retryIndex;
	id _rssiBitmap;
	id _scanResultFound;
	id _scanTypes;
	id _scannedNetworksExcludedFromAJDueToBlacklistReasonCounts;
	id _state;
	id _timestamp;
	id _wakeTimestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerAutoJoinRecord)
@interface AWDWiFiMetricsManagerAutoJoinSession : NSObject {
	id _has;
	id _records;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerAutoJoinSession)
@interface AWDWiFiMetricsManagerAwdlUsage : NSObject {
	id _advertiseAddFilteredCount;
	id _advertiseAddTotalCount;
	id _advertiseDeleteFilteredCount;
	id _advertiseDeleteTotalCount;
	id _appRxBytes;
	id _appTxBytes;
	id _browseAddFilteredCount;
	id _browseAddTotalCount;
	id _browseDeleteFilteredCount;
	id _browseDeleteTotalCount;
	id _cachedPeersCapOther;
	id _cachedPeersDifferentInfra;
	id _cachedPeersNotAssociated;
	id _cachedPeersOn24G;
	id _cachedPeersOn5G;
	id _cachedPeersOnDFS;
	id _cachedPeersOnOther;
	id _cachedPeersSameInfra;
	id _d2dMigrationStats;
	id _dfspAirplayConnected;
	id _dfspAirplayFailed;
	id _dfspCSAReceivedFromAP;
	id _dfspCSAReceivedFromPeer;
	id _dfspResume;
	id _dfspSuspect;
	id _flags;
	id _has;
	id _hopCountHistograms;
	id _ifPacketFailures;
	id _ifRxBytes;
	id _ifTxBytes;
	id _noServiceIdleTime;
	id _numAirplaySessions;
	id _numDynSdbAirplayAllowed;
	id _numDynSdbEntrySuccess;
	id _numDynSdbExitDueToRate;
	id _numDynSdbReEntrySuccess;
	id _numOfCachedPeers;
	id _numOfPeers;
	id _parentRssiHistograms;
	id _peerInfraChannel;
	id _peerInfraChannelFlags;
	id _periodInMinutes;
	id _selfCapOther;
	id _selfInfraChannel;
	id _selfInfraChannelFlags;
	id _services;
	id _states;
	id _syncChangesCount;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerAwdlUsage)
@interface AWDWiFiMetricsManagerBGScanBlacklistedNetworks : NSObject {
	id _blacklistingHistorys;
	id _has;
	id _interfaceName;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerBGScanBlacklistedNetworks)
@interface AWDWiFiMetricsManagerBTCoexModeChange : NSObject {
	id _a2dpConnectionCount;
	id _clamshellClosed;
	id _coexMode;
	id _has;
	id _hidConnectionCount;
	id _rssi;
	id _scoConnectionCount;
	id _timestamp;
	id _wifiInfraChainConfig;
	id _wifiInfraChannel;
	id _wifiInfraPhyMode;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerBTCoexModeChange)
@interface AWDWiFiMetricsManagerBTCoexStats : NSObject {
	id _antennaGrants;
	id _antennaOwnership2BT;
	id _antennaOwnership2WLAN;
	id _antennaRequests;
	id _beaconLostCnt;
	id _enbledStateOff;
	id _enbledStateOn;
	id _envelopeLowToHighAccumulatedMsec;
	id _guardTimeMicroseconds;
	id _has;
	id _highUcodeLatency;
	id _hybridStateOff;
	id _hybridStateOn;
	id _psRequestTxCnt;
	id _psnullExceeded;
	id _requestsA2DP;
	id _requestsACL;
	id _requestsBLE;
	id _requestsBLEScan;
	id _requestsInquiry;
	id _requestsInquiryScan;
	id _requestsMSS;
	id _requestsOther;
	id _requestsPARK;
	id _requestsPage;
	id _requestsPageScan;
	id _requestsSCO;
	id _requestsSniff;
	id _requestseSCO;
	id _resumeTimeAccumulatedMsec;
	id _rxMPDUCountPerMCSs;
	id _scoReservedSlotDenyCount;
	id _scoRetransmission1DenyCount;
	id _scoRetransmission2DenyCount;
	id _tdmStateOff;
	id _tdmStateOn;
	id _timeTillResumeAccumulatedMsec;
	id _timestamp;
	id _txCTS2Self;
	id _txMPDUCountPerMCSs;
	id _wlanPreempted;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerBTCoexStats)
@interface AWDWiFiMetricsManagerBlacklistedNetworkInfo : NSObject {
	id _blacklistingRecords;
	id _has;
	id _networkFlags;
	id _reserverdInfo;
	id _ssidHash;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerBlacklistedNetworkInfo)
@interface AWDWiFiMetricsManagerBlacklistingInstanceInfo : NSObject {
	id _blacklistingReason;
	id _blacklistingTimestamp;
	id _has;
	id _reservedInfo;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerBlacklistingInstanceInfo)
@interface AWDWiFiMetricsManagerChipCounters : NSObject {
	id _frameCounterPerInterfaces;
	id _frameCounters;
	id _has;
	id _mcastWPA2Counters;
	id _rxGeneralStats;
	id _rxMACCounterStats;
	id _rxMACErrorStats;
	id _rxPhyErrors;
	id _timestamp;
	id _txErrorStats;
	id _txGeneralStats;
	id _ucastWPA2Counters;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerChipCounters)
@interface AWDWiFiMetricsManagerChipMemory : NSObject {
	id _has;
	id _heapFree;
	id _heapFreeMax;
	id _heapFreeMin;
	id _heapTotal;
	id _heapTotalMax;
	id _heapTotalMin;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerChipMemory)
@interface AWDWiFiMetricsManagerDeviceCount : NSObject {
	id _deviceCount;
	id _deviceIdentifierMap;
	id _deviceInitFailureReason;
	id _has;
	id _timeSinceBoot;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerDeviceCount)
@interface AWDWiFiMetricsManagerEvent : NSObject {
	id _has;
	id _reason;
	id _status;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerEvent)
@interface AWDWiFiMetricsManagerFrameCounterStats : NSObject {
	id _has;
	id _rxControl;
	id _rxData;
	id _rxManagement;
	id _timestamp;
	id _txControl;
	id _txData;
	id _txManagement;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerFrameCounterStats)
@interface AWDWiFiMetricsManagerInfraInterface : NSObject {
	id _activityDown;
	id _activityInvoluntarilyDown;
	id _activityRoaming;
	id _activityScanning;
	id _activityUp;
	id _avgCCA;
	id _avgCCA0pct;
	id _avgCCA100pct;
	id _avgCCA125pct;
	id _avgCCA25pct;
	id _avgCCA375pct;
	id _avgCCA50pct;
	id _avgCCA625pct;
	id _avgCCA75pct;
	id _avgCCA875pct;
	id _dataTransferRateMpbs;
	id _effectiveDataTransferRateMpbs;
	id _effectiveLinkRateMpbs;
	id _has;
	id _linkLatency0ms;
	id _linkLatency1024ms;
	id _linkLatency128ms;
	id _linkLatency256ms;
	id _linkLatency512ms;
	id _linkLatency64ms;
	id _linkLatencyMs;
	id _linkOpen0pct;
	id _linkOpen100pct;
	id _linkOpen125pct;
	id _linkOpen25pct;
	id _linkOpen375pct;
	id _linkOpen50pct;
	id _linkOpen625pct;
	id _linkOpen75pct;
	id _linkOpen875pct;
	id _linkOpenPct;
	id _linkRateMbps;
	id _lqm;
	id _lqmBad;
	id _lqmGood;
	id _lqmOff;
	id _lqmPoor;
	id _lqmUnknown;
	id _rxBytes;
	id _rxPackets;
	id _timestamp;
	id _txBytes;
	id _txBytesBe;
	id _txBytesBk;
	id _txBytesVi;
	id _txBytesVo;
	id _txPackets;
	id _txPacketsBe;
	id _txPacketsBk;
	id _txPacketsVi;
	id _txPacketsVo;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerInfraInterface)
@interface AWDWiFiMetricsManagerLastSSIDInfo : NSObject {
	id _has;
	id _lastSSIDAttempted;
	id _lastSSIDConnectedTo;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerLastSSIDInfo)
@interface AWDWiFiMetricsManagerLeakyAPStats : NSObject {
	id _has;
	id _hashCode;
	id _leakyApDecision;
	id _leakyApStats;
	id _oui;
	id _timestamp;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerLeakyAPStats)
@interface AWDWiFiMetricsManagerLinkQualityStats : NSObject {
	id _has;
	id _statRecords;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerLinkQualityStats)
@interface AWDWiFiMetricsManagerNetworkTransitionCumulative : NSObject {
	id _channelScanCounts;
	id _colocatedNetworksFoundCount;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerNetworkTransitionCumulative)
@interface AWDWiFiMetricsManagerNetworkTransitionRecord : NSObject {
	id _beganTimestamp;
	id _channelScanCounts;
	id _endedTimestamp;
	id _errors;
	id _gotIPTimestamp;
	id _has;
	id _state;
	id _timestamp;
	id _trigger;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerNetworkTransitionRecord)
@interface AWDWiFiMetricsManagerNetworkTransitionSession : NSObject {
	id _has;
	id _records;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerNetworkTransitionSession)
@interface AWDWiFiMetricsManagerOneStatsAssociationInfo : NSObject {
	id _btCoexModeChange;
	id _btCoexStats;
	id _chipCounters;
	id _chipCountersPerSlices;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerOneStatsAssociationInfo)
@interface AWDWiFiMetricsManagerP2pLegacyUsageReport : NSObject {
	id _activationsSinceLastReport;
	id _has;
	id _longestActiveDurationSinceLastReport;
	id _shortestActiveDurationSinceLastReport;
	id _timestamp;
	id _totalActiveDurationSinceLastReport;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerP2pLegacyUsageReport)
@interface AWDWiFiMetricsManagerPowerStatsUpdateEvent : NSObject {
	id _associatedSleepDur;
	id _has;
	id _roamDur;
	id _timestamp;
	id _totalDur;
	id _type;
	id _unassociatedSleepDur;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerPowerStatsUpdateEvent)
@interface AWDWiFiMetricsManagerPowerStickiness : NSObject {
	id _enabled;
	id _has;
	id _stickiness;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerPowerStickiness)
@interface AWDWiFiMetricsManagerRCU1CoexModeChange : NSObject {
	id _channelNum;
	id _denyDuration;
	id _disableDuration;
	id _fwDenyCount;
	id _has;
	id _offAirplayMode;
	id _offWifiMode;
	id _onAirplayMode;
	id _onWifiMode;
	id _powerOnDuration;
	id _tddDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerRCU1CoexModeChange)
@interface AWDWiFiMetricsManagerRangingReport : NSObject {
	id _awdlLatency;
	id _has;
	id _numMeasurements;
	id _peerMasterChannel;
	id _peerPreferredChannel;
	id _peerPreferredChannelFlags;
	id _protocolVersion;
	id _rangingBandwidth;
	id _rangingChannel;
	id _rangingChannelQuality;
	id _rangingLatency;
	id _resultFlags;
	id _resultStatus;
	id _rttSamples;
	id _selfMasterChannel;
	id _selfPreferredChannel;
	id _selfPreferredChannelFlags;
	id _timestamp;
	id _validCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerRangingReport)
@interface AWDWiFiMetricsManagerRoamStatus : NSObject {
	id _associatedDur;
	id _ccaInt;
	id _ccaOthers;
	id _ccaSelf;
	id _ccaTotal;
	id _flags;
	id _has;
	id _hostReason;
	id _lateRoam;
	id _latency;
	id _motionState;
	id _offChannelDt;
	id _originAKMs;
	id _originBcnPer;
	id _originChannel;
	id _originEnhancedSecurityType;
	id _originFwTxPer;
	id _originOui;
	id _originPhyMode;
	id _originRssi;
	id _originTxPer;
	id _profileType;
	id _reason;
	id _roamScanDuration;
	id _securityType;
	id _status;
	id _targetAKMs;
	id _targetChannel;
	id _targetEnhancedSecurityType;
	id _targetOui;
	id _targetPhyMode;
	id _targetRssi;
	id _timestamp;
	id _voipActive;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerRoamStatus)
@interface AWDWiFiMetricsManagerSoftError : NSObject {
	id _apOUI;
	id _appId;
	id _batteryChargeLevel;
	id _btCoexModeChange;
	id _btCoexStats;
	id _channel;
	id _chipCounters;
	id _chipCountersPerSlices;
	id _has;
	id _inCar;
	id _lastSoftErrorUserFeedbk;
	id _lowPowerMode;
	id _motionState;
	id _sample1Cca;
	id _sample1Rssi;
	id _sample1Snr;
	id _sample1TimeStamp;
	id _sample2Cca;
	id _sample2Rssi;
	id _sample2Snr;
	id _sample2TimeStamp;
	id _softErrorType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerSoftError)
@interface AWDWiFiMetricsManagerSoftErrorUserFeedback : NSObject {
	id _has;
	id _softErrorInstanceCounters;
	id _softErrorUserConfirmationCounters;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerSoftErrorUserFeedback)
@interface AWDWiFiMetricsManagerStateMachine : NSObject {
	id _has;
	id _stateChanges;
	id _stateDuration;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerStateMachine)
@interface AWDWiFiMetricsManagerUserBlacklistEvent : NSObject {
	id _apuuid;
	id _blacklistDuration;
	id _dstChange;
	id _eventType;
	id _has;
	id _locState;
	id _moState;
	id _securityType;
	id _ssid;
	id _timestamp;
	id _trigger;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerUserBlacklistEvent)
@interface AWDWiFiMetricsManagerWatchdogEvent : NSObject {
	id _available;
	id _backTraces;
	id _deviceIdentifierMap;
	id _eventId;
	id _fileName;
	id _flags;
	id _function;
	id _has;
	id _joinTimeoutInfo;
	id _lineNumber;
	id _linkRegister;
	id _minorReason;
	id _oui;
	id _programCounter;
	id _reason;
	id _reasonString;
	id _recoveryLatency;
	id _subreason;
	id _timestamp;
	id _trapInfo;
	id _version;
	id _wpsConfigMethods;
	id _wpsDeviceNameData;
	id _wpsDeviceNameElement;
	id _wpsManufacturerElement;
	id _wpsModelName;
	id _wpsModelNumber;
	id _wpsPrimaryDeviceTypeCategory;
	id _wpsPrimaryDeviceTypeSubCategory;
	id _wpsResponseType;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerWatchdogEvent)
@interface AWDWiFiMetricsManagerWifidAvailability : NSObject {
	id _has;
	id _pid;
	id _timestamp;
	id _wifidBootTimeDiff;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsManagerWifidAvailability)
@interface AWDWiFiMetricsScanObj : NSObject {
	id _durScans;
	id _has;
	id _numScans;
	id _scanType;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiMetricsScanObj)
@interface AWDWiFiNWActivity : NSObject {
	id _activities;
	id _apProfile;
	id _btleConnections;
	id _controllerStats;
	id _has;
	id _interfaceStats;
	id _linkQualSample;
	id _peerStats;
	id _scores;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivity)
@interface AWDWiFiNWActivityAggregateMetrics : NSObject {
	id _has;
	id _kCtlTxCTS;
	id _kCtlTxRTS;
	id _kMACRxControlFrameMatchingRA;
	id _kMACRxControlFrameOtherRA;
	id _kMACRxDataFrameMatchingRA;
	id _kMACRxDataFrameOtherRA;
	id _kMACRxUnicastCTStoMAC;
	id _kMACRxUnicastCTStoOther;
	id _kMACRxUnicastRTStoMAC;
	id _kMACRxUnicastRTStoOther;
	id _kRxBadFCS;
	id _kRxBadPLCP;
	id _kRxCRCGlitch;
	id _kRxDataErrors;
	id _kRxFrames;
	id _kRxGoodPLCP;
	id _kRxRetryBitSet;
	id _kTxFrames;
	id _kTxRetransmission;
	id _kdot11MultipleRetryCount;
	id _kdot11RTSFailureCount;
	id _kdot11RTSSuccessCount;
	id _kdot11RetryCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityAggregateMetrics)
@interface AWDWiFiNWActivityAssoc : NSObject {
	id _assocDoneFailed;
	id _assocDoneSuccess;
	id _assocFailed;
	id _assocReady;
	id _assocSuccess;
	id _authFailed;
	id _authSuccess;
	id _bssDisallowEvent;
	id _bssidChanged;
	id _chanSwitchEvent;
	id _crashTracerTrig;
	id _deauthReceived;
	id _decryptError;
	id _disassocReceived;
	id _dpsSymptom;
	id _escoTrafficInd;
	id _has;
	id _homeChanQualChanged;
	id _linkChanged;
	id _macAddrChanged;
	id _pruned;
	id _rc1Stats;
	id _rc2Stats;
	id _reassocFailed;
	id _reassocSuccess;
	id _roamFailed;
	id _roamPrep;
	id _roamScanEnd;
	id _roamScanStart;
	id _roamSuccess;
	id _rssiChanged;
	id _scanDone;
	id _scanInternalDone;
	id _scanResults;
	id _scanSummary;
	id _slowWiFiSymptom;
	id _ssidChanged;
	id _supplicant;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityAssoc)
@interface AWDWiFiNWActivityBtCoex : NSObject {
	id _a2dpdeny;
	id _a2dpgrant;
	id _aptxafterpm;
	id _audiodeny;
	id _audiogrant;
	id _btabort;
	id _btrequestReason;
	id _cts;
	id _duration;
	id _grant;
	id _has;
	id _pm;
	id _psnullretrycount;
	id _request;
	id _sniffdeny;
	id _sniffgrant;
	id _ucodehighlatency;
	id _wlanrxpreempt;
	id _wlantxpreempt;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityBtCoex)
@interface AWDWiFiNWActivityBtCoexReqestReason : NSObject {
	id _a2dp;
	id _acl;
	id _ble;
	id _blescan;
	id _esco;
	id _has;
	id _inquiry;
	id _inquiryscan;
	id _mss;
	id _other;
	id _page;
	id _pagescan;
	id _park;
	id _sco;
	id _sniff;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityBtCoexReqestReason)
@interface AWDWiFiNWActivityControllerStats : NSObject {
	id _aggregateMetrics;
	id _backoffStuck;
	id _btCoex;
	id _ccCaptureDriverLogs;
	id _channel;
	id _channelBandwidth;
	id _channelsVisited0;
	id _channelsVisited1;
	id _commanderHalted;
	id _commandsIssued;
	id _controllerResets;
	id _has;
	id _impedingFunctions;
	id _iorSuccess;
	id _iorWA;
	id _phyrate;
	id _powerActivity;
	id _rxmdpuLosts;
	id _rxmpduWMEs;
	id _scanActivity;
	id _txmpduWMEs;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityControllerStats)
@interface AWDWiFiNWActivityHistogramBin : NSObject {
	id _bin;
	id _has;
	id _hits;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityHistogramBin)
@interface AWDWiFiNWActivityImpedingFunctions : NSObject {
	id _activechains0;
	id _activechains1;
	id _cTLMIndex1s;
	id _cTLMIndexs;
	id _ctlmid0;
	id _ctlmid1;
	id _has;
	id _ppm0;
	id _ppm1;
	id _rc1Duration;
	id _rc1Request;
	id _rc1wlanCrit;
	id _rc1wlanCritDuration;
	id _rc2Duration;
	id _rc2Grant;
	id _rc2LongGrant;
	id _rc2Request;
	id _rc2cts2a;
	id _sdbtdm;
	id _temp0;
	id _temp1;
	id _tvpmindex0;
	id _tvpmindex1;
	id _txDutyCyclePct1s;
	id _txDutyCyclePcts;
	id _txPowerBackoffDB1s;
	id _txPowerBackoffDBs;
	id _txduty0;
	id _txduty1;
	id _txpowerbackoff0;
	id _txpowerbackoff1;
	id _voltage0;
	id _voltage1;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityImpedingFunctions)
@interface AWDWiFiNWActivityInterfaceStats : NSObject {
	id _assoc;
	id _awdlMode;
	id _bytes;
	id _consecutivedps;
	id _dps;
	id _has;
	id _npeers;
	id _packets;
	id _peers;
	id _role;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityInterfaceStats)
@interface AWDWiFiNWActivityMpduLost : NSObject {
	id _bALost;
	id _nonBALost;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityMpduLost)
@interface AWDWiFiNWActivityMpduWME : NSObject {
	id _has;
	id _tid0;
	id _tid1;
	id _tid2;
	id _tid3;
	id _tid4;
	id _tid5;
	id _tid6;
	id _tid7;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityMpduWME)
@interface AWDWiFiNWActivityPeerStats : NSObject {
	id _acCompletions;
	id _bytes;
	id _ccaValue;
	id _ccas;
	id _completions;
	id _has;
	id _hashID;
	id _ibssCCA;
	id _interferenceCCA;
	id _nfValue;
	id _obssCCA;
	id _ofdmDesense;
	id _packets;
	id _qbssCCA;
	id _qbssSTACount;
	id _role;
	id _rssiValue;
	id _rssis;
	id _rxLatencyTID0s;
	id _rxLatencyTID1s;
	id _rxLatencyTID2s;
	id _rxLatencyTID3s;
	id _rxLatencyTID4s;
	id _rxLatencyTID5s;
	id _rxLatencyTID6s;
	id _rxLatencyTID7s;
	id _snrValue;
	id _snrs;
	id _txLatencyBEs;
	id _txLatencyBKs;
	id _txLatencyVIs;
	id _txLatencyVOs;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityPeerStats)
@interface AWDWiFiNWActivityPerACTxCompletions : NSObject {
	id _ac;
	id _dpsNotifications;
	id _durSinceLastEnqueue;
	id _durSinceLastEnqueueAtLastCheck;
	id _durSinceLastFailedComp;
	id _durSinceLastSuccessfulComp;
	id _expiredComp;
	id _failedComp;
	id _failedCompletionsAtLastCheck;
	id _has;
	id _noAckComp;
	id _otherErrComp;
	id _qeuedPackets;
	id _sinceLastEnqueueHowManyFailed;
	id _sinceLastEnqueueHowManySuccess;
	id _sinceLastSuccessHowManyFailed;
	id _success;
	id _successfulCompletionsAtLastCheck;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityPerACTxCompletions)
@interface AWDWiFiNWActivityPowerPStats : NSObject {
	id _has;
	id _kRadioPhyReportRxDur;
	id _kRadioPhyReportTxDur;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityPowerPStats)
@interface AWDWiFiNWActivityPowerStats : NSObject {
	id _has;
	id _kRadioPhyReportRxDur;
	id _kRadioPhyReportTxDur;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityPowerStats)
@interface AWDWiFiNWActivityRateAndAggregation : NSObject {
	id _ampduAGGs;
	id _rxMCSSuccess;
	id _rxVHTSuccess;
	id _txMCSSuccess;
	id _txVHTSuccess;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityRateAndAggregation)
@interface AWDWiFiNWActivityScanActivity : NSObject {
	id _assocCount;
	id _assocDur;
	id _has;
	id _otherCount;
	id _otherDur;
	id _pnoBSSIDCount;
	id _pnoBSSIDDur;
	id _pnoSSIDCount;
	id _pnoSSIDDur;
	id _roamCount;
	id _roamDur;
	id _userCount;
	id _userDur;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityScanActivity)
@interface AWDWiFiNWActivityStateBin : NSObject {
	id _has;
	id _residentTime;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityStateBin)
@interface AWDWiFiNWActivityTraffic : NSObject {
	id _has;
	id _traffic;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityTraffic)
@interface AWDWiFiNWActivityTxCompletions : NSObject {
	id _chipmodeerror;
	id _expired;
	id _has;
	id _internalerror;
	id _ioerror;
	id _mbfree;
	id _noack;
	id _nobuf;
	id _noremotepeer;
	id _noresources;
	id _success;
	id _txfailure;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiNWActivityTxCompletions)
@interface AWDWiFiOtaSystemInfo : NSObject {
	id _beaconInfo;
	id _bssid;
	id _channel;
	id _channelWidth;
	id _has;
	id _locale;
	id _localeSource;
	id _ssid;
	id _timestamp;
	id _wpsConfigMethods;
	id _wpsDeviceNameData;
	id _wpsDeviceNameElement;
	id _wpsManufacturerElement;
	id _wpsModelName;
	id _wpsModelNumber;
	id _wpsPrimaryDeviceTypeCategory;
	id _wpsPrimaryDeviceTypeSubCategory;
	id _wpsResponseType;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiOtaSystemInfo)
@interface AWDWiFiP2PAirplayMetrics : NSObject {
	id _avgCCAPeerInfraChannels;
	id _avgCCASelfInfraChannels;
	id _avgCCASocialChannels;
	id _awdlVersion;
	id _clientModeDuration;
	id _csaDuringDfspMode;
	id _csaToDfsChannel;
	id _dfsProxyMode;
	id _forceRoamHasChannelsCnt;
	id _forceRoamHasNoChannel;
	id _has;
	id _inRetroMode;
	id _infraDisconnectedCount;
	id _missingAWStartEventCount;
	id _peerInfraChannel;
	id _peerInfraChannelFlags;
	id _peerIsSDB;
	id _peerRSSIs;
	id _psfEnabledCount;
	id _roamOutOfOtherCount;
	id _roamOutOfOtherFailure;
	id _roamOutOfOtherSuccess;
	id _routablePeerCount;
	id _rxBytes;
	id _selfInfraChannel;
	id _selfInfraChannelFlags;
	id _selfIsSDB;
	id _senderPlatform;
	id _sequenceNumberNotUpdatedCount;
	id _serverModeDuration;
	id _splitModeDuration;
	id _startingRSSI;
	id _timestamp;
	id _totalDuration;
	id _totalPeerCount;
	id _txBytes;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiP2PAirplayMetrics)
@interface AWDWiFiQualityScore : NSObject {
	id _channelQuality;
	id _has;
	id _rxLatency;
	id _rxLoss;
	id _txLatency;
	id _txLoss;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiQualityScore)
@interface AWDWiFiRangingRttData : NSObject {
	id _bitErrorRate;
	id _channel;
	id _coreId;
	id _flags;
	id _has;
	id _losPeakRatio;
	id _peerBitErrorRate;
	id _peerCoreId;
	id _peerLosPeakRatio;
	id _peerPhyError;
	id _peerSnr;
	id _phyError;
	id _rssi;
	id _rtt;
	id _snr;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiRangingRttData)
@interface AWDWiFiRetStats : NSObject {
	id _has;
	id _retDuration;
	id _rxDuration;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiRetStats)
@interface AWDWiFiSDB : NSObject {
	id _has;
	id _realTimeSessionStateResultingInSubmission;
	id _sliceStats;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiSDB)
@interface AWDWiFiSDBSliceSpecific : NSObject {
	id _ackTxPowerBackoffCount;
	id _has;
	id _timestamp;
	id _txDeferDuration;
	id _txDeferredCount;
	id _txMuteCount;
	id _txPathEnableReqCount;
	id _txPathMuteCount;
	id _txPriDuration;
	id _txPriorityCount;
	id _txaDuration;
	id _txaONCount;
	id _txaPORCount;
	id _txaTimeoutCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiSDBSliceSpecific)
@interface AWDWiFiSlowWiFiReport : NSObject {
	id _has;
	id _linkQualSamples;
	id _slowNotice;
	id _timestamp;
	id _usbEvents;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiSlowWiFiReport)
@interface AWDWiFiSoftAP : NSObject {
	id _appleDeviceConnectCount;
	id _appleDeviceDisconnectCount;
	id _bringUpMethod;
	id _channel;
	id _familyDevice;
	id _has;
	id _lowPowerModeDuration;
	id _misToSoftAPActiveTimeInMilliseconds;
	id _otherDeviceConnectCount;
	id _otherDeviceDisconnectCount;
	id _reasonCode;
	id _securityTypes;
	id _sessionDuration;
	id _ssidChanged;
	id _teardownReason;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiSoftAP)
@interface AWDWiFiSoftAPClient : NSObject {
	id _enhancedSecurityType;
	id _failureReason;
	id _familyDevice;
	id _has;
	id _joinedByAutoHS;
	id _rssi;
	id _switchedToAnotherNetwork;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiSoftAPClient)
@interface AWDWiFiTDM : NSObject {
	id _sliceStats;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiTDM)
@interface AWDWiFiTDMSlice : NSObject {
	id _ackTxPowerBackoffCount;
	id _has;
	id _txDeferDuration;
	id _txDeferredCount;
	id _txMuteCount;
	id _txPathEnableReqCount;
	id _txPathMuteCount;
	id _txPriDuration;
	id _txPriorityCount;
	id _txaDuration;
	id _txaONCount;
	id _txaPORCount;
	id _txaTimeoutCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiTDMSlice)
@interface AWDWiFiTxInhibitEvent : NSObject {
	id _has;
	id _state;
	id _timestamp;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiTxInhibitEvent)
@interface AWDWiFiUIConfigureEvent : NSObject {
	id _has;
	id _previousType;
	id _process;
	id _timestamp;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUIConfigureEvent)
@interface AWDWiFiUIEvent : NSObject {
	id _has;
	id _process;
	id _state;
	id _stateEnum;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUIEvent)
@interface AWDWiFiUIJoinEvent : NSObject {
	id _error;
	id _has;
	id _process;
	id _section;
	id _sectionCounts;
	id _securityType;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUIJoinEvent)
@interface AWDWiFiUIScanCount : NSObject {
	id _has;
	id _max;
	id _section;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUIScanCount)
@interface AWDWiFiUIScanSession : NSObject {
	id _counts;
	id _duration;
	id _has;
	id _process;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUIScanSession)
@interface AWDWiFiUSBEventNotification : NSObject {
	id _durationSinceUSBEventInSeconds;
	id _has;
	id _isVendorApple;
	id _smartCCADesenseSupported;
	id _usbAction;
	id _usbTotal;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUSBEventNotification)
@interface AWDWiFiUsageSnapshot : NSObject {
	id _duration;
	id _has;
	id _ts;
	id _use;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiUsageSnapshot)
@interface AWDWiFiWcpsStats : NSObject {
	id _avgCca;
	id _avgRssi;
	id _avgRxRetry;
	id _avgSnr;
	id _avgTxAirLatency;
	id _avgTxPacketLoss;
	id _avgTxRetrans;
	id _cntAwdlActive;
	id _cntDisBtConnLatHi;
	id _cntDisBtEv3;
	id _cntRedBtConnLatLow;
	id _cntRedBtDisconnLatHi;
	id _cntVoBadPeriods;
	id _cntVoGoodPeriods;
	id _durationBucket;
	id _endCca;
	id _endLinkState;
	id _endRssi;
	id _endRxRetry;
	id _endSnr;
	id _endTxAirLatency;
	id _endTxPacketLoss;
	id _endTxRetrans;
	id _has;
	id _maxCca;
	id _maxRssi;
	id _maxRxRetry;
	id _maxTxAirLatency;
	id _maxTxPacketLoss;
	id _maxTxRetrans;
	id _maxnSnr;
	id _minCca;
	id _minRssi;
	id _minRxRetry;
	id _minSnr;
	id _minTxAirLatency;
	id _minTxPacketLoss;
	id _minTxRetrans;
	id _percentageActive;
	id _percentagePowerSave;
	id _percentageWcpsDisabled;
	id _percentageWcpsEnabled;
	id _percentageWcpsReduced;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWiFiWcpsStats)
@interface AWDWifiAssociation : NSObject {
	id _band;
	id _bssidOui;
	id _channel;
	id _countryCode;
	id _deauthReason;
	id _deauthSourceOui;
	id _error;
	id _has;
	id _noise;
	id _phymode;
	id _privateMacType;
	id _security;
	id _signal;
	id _timestamp;
	id _txrate;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiAssociation)
@interface AWDWifiAwdlD2dMigrationStats : NSObject {
	id _avgCCA;
	id _channel;
	id _has;
	id _migrationRole;
	id _peerRssi;
	id _rxBytes;
	id _sessionDuration;
	id _txBytes;
	id _txFailureCount;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiAwdlD2dMigrationStats)
@interface AWDWifiAwdlHistogramBin : NSObject {
	id _binEnd;
	id _binStart;
	id _has;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiAwdlHistogramBin)
@interface AWDWifiAwdlServiceRecord : NSObject {
	id _duration;
	id _has;
	id _opcode;
	id _serviceId;
	id _serviceKey;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiAwdlServiceRecord)
@interface AWDWifiAwdlStateInfo : NSObject {
	id _count;
	id _duration;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiAwdlStateInfo)
@interface AWDWifiCallingCallEndReport : NSObject {
	id _callID;
	id _dlVocoderBitRate;
	id _frameErasureRateHistograms;
	id _frameErasureRateMean;
	id _has;
	id _jitterBufferResidencyTime95Percentile;
	id _jitterBufferResidencyTimeHistograms;
	id _jitterBufferResidencyTimeMean;
	id _jitterBufferResidencyTimeMedian;
	id _jitterBufferUnderflowRateHistograms;
	id _jitterBufferUnderflowRateMean;
	id _ratType;
	id _rtpPacketLossRateHistograms;
	id _rtpPacketLossRateMean;
	id _timestamp;
	id _ulVocoderBitRate;
	id _vocoderSampleRate;
	id _vocoderType;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiCallingCallEndReport)
@interface AWDWifiHardwareVersion : NSObject {
	id _hardwareVersion;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiHardwareVersion)
@interface AWDWifiLinkQualityRecord : NSObject {
	id _arpFailureCount;
	id _bcnPerSign;
	id _bcnRcvs;
	id _bcnSched;
	id _dnsServersImpacted;
	id _dnsServersTotal;
	id _fwTxFail;
	id _fwTxFrames;
	id _fwTxPerSign;
	id _fwTxRetrans;
	id _gateOpenTime;
	id _gwArpExpiry;
	id _has;
	id _metricReason;
	id _netScore;
	id _rapidLqmDuration;
	id _roamWaitTime;
	id _rssi;
	id _rxFrames;
	id _sympAwdCode;
	id _sympSign;
	id _tdEvalDuration;
	id _trafficWatchDuration;
	id _trafficWatchRx;
	id _trafficWatchTime;
	id _trgDisc;
	id _txFail;
	id _txFrames;
	id _txPerSign;
	id _txRetrans;
	id _usrImpact;
	id _usrInput;
	id _validState;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiLinkQualityRecord)
@interface AWDWifiMetricWiFiTetheredDeviceOUI : NSObject {
	id _has;
	id _tetheredOUI;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiMetricWiFiTetheredDeviceOUI)
@interface AWDWifiMostUsedNetworks : NSObject {
	id _apOUI;
	id _apOui;
	id _bundleID;
	id _has;
	id _networkScore;
	id _networkScoreBitMap;
	id _securityType;
	id _switchToCount;
	id _switchedAwayFromCount;
	id _timeUsed;
	id _timeUsedMinutes;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiMostUsedNetworks)
@interface AWDWifiP2PAirplayHistogramBin : NSObject {
	id _binEnd;
	id _binStart;
	id _count;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiP2PAirplayHistogramBin)
@interface AWDWifiPowerState : NSObject {
	id _has;
	id _powerState;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiPowerState)
@interface AWDWifiStats : NSObject {
	id _averageCCA;
	id _avgJitterRx;
	id _avgLatencyTx;
	id _avgRetx;
	id _avgRssi;
	id _avgTimeBackoff;
	id _dataTransferRateMpbs;
	id _effectiveDataTransferRateMpbs;
	id _effectiveLinkRateMpbs;
	id _has;
	id _linkRateMbps;
	id _phyType;
	id _powerSaveDur;
	id _rxbytes;
	id _txbytes;
}
@end
STUBGEN_CLASS_IMPL(AWDWifiStats)
