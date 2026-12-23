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

@interface ACTVSchemaACTVButtonInteractionDetected : NSObject {
	id _buttonInteractionType;
	id _buttonName;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ACTVSchemaACTVButtonInteractionDetected)
@interface ACTVSchemaACTVClientEvent : NSObject {
	id _buttonInteractionDetected;
	id _eventMetadata;
	id _turnActivated;
}
@end
STUBGEN_CLASS_IMPL(ACTVSchemaACTVClientEvent)
@interface ACTVSchemaACTVClientEventMetadata : NSObject {
	id _activationEventId;
}
@end
STUBGEN_CLASS_IMPL(ACTVSchemaACTVClientEventMetadata)
@interface ACTVSchemaACTVTurnActivated : NSObject {
	id _turnId;
}
@end
STUBGEN_CLASS_IMPL(ACTVSchemaACTVTurnActivated)
@interface ANCSchemaANCAppNotificationMetadata : NSObject {
	id _commsNotificationType;
	id _has;
	id _isAskWithSiriEnabled;
	id _isSmsEligible;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCAppNotificationMetadata)
@interface ANCSchemaANCAudioDevice : NSObject {
	id _productIdentifier;
	id _vendorIdentifier;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCAudioDevice)
@interface ANCSchemaANCBackgroundContent : NSObject {
	id _has;
	id _isFocusModeEnabled;
	id _mediaType;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCBackgroundContent)
@interface ANCSchemaANCClientEvent : NSObject {
	id _eventMetadata;
	id _notificationReceived;
	id _notificationReceivedTier1;
	id _userResponseEvaluated;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCClientEvent)
@interface ANCSchemaANCClientEventMetadata : NSObject {
	id _ancId;
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCClientEventMetadata)
@interface ANCSchemaANCNotificationReceived : NSObject {
	id _announcementCategory;
	id _appCategory;
	id _backgroundContent;
	id _bobbleEnabled;
	id _bobbleSupported;
	id _connectedAudioDevice;
	id _has;
	id _isTimeSensitiveAnnouncement;
	id _linkId;
	id _notificationMetadata;
	id _targetPlatform;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCNotificationReceived)
@interface ANCSchemaANCNotificationReceivedTier1 : NSObject {
	id _appBundleId;
	id _has;
	id _isRedactedDueToOptOut;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCNotificationReceivedTier1)
@interface ANCSchemaANCServerEvent : NSObject {
	id _eventMetadata;
	id _userResponseEvaluated;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCServerEvent)
@interface ANCSchemaANCServerEventMetadata : NSObject {
	id _ancId;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCServerEventMetadata)
@interface ANCSchemaANCServerUserResponseEvaluated : NSObject {
	id _has;
	id _userResponseCategory;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCServerUserResponseEvaluated)
@interface ANCSchemaANCUserResponseEvaluated : NSObject {
	id _has;
	id _userResponseCategory;
}
@end
STUBGEN_CLASS_IMPL(ANCSchemaANCUserResponseEvaluated)
@interface ASRSchemaASRActiveConfigUpdateContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRActiveConfigUpdateContext)
@interface ASRSchemaASRActiveConfigUpdateEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRActiveConfigUpdateEnded)
@interface ASRSchemaASRActiveConfigUpdateStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRActiveConfigUpdateStarted)
@interface ASRSchemaASRAlternativeSelectionTextCategorized : NSObject {
	id _fullCorrectedText;
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAlternativeSelectionTextCategorized)
@interface ASRSchemaASRAppLanguageModelLoadContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppLanguageModelLoadContext)
@interface ASRSchemaASRAppLanguageModelLoadEnded : NSObject {
	id _foregroundCheckTimeInNs;
	id _has;
	id _loadTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppLanguageModelLoadEnded)
@interface ASRSchemaASRAppLanguageModelLoadFailed : NSObject {
	id _foregroundCheckTimeInNs;
	id _has;
	id _loadTimeInNs;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppLanguageModelLoadFailed)
@interface ASRSchemaASRAppLanguageModelLoadStarted : NSObject {
	id _has;
	id _modelLocale;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppLanguageModelLoadStarted)
@interface ASRSchemaASRAppleNeuralEngineCompilationContext : NSObject {
	id _ended;
	id _started;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppleNeuralEngineCompilationContext)
@interface ASRSchemaASRAppleNeuralEngineCompilationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppleNeuralEngineCompilationEnded)
@interface ASRSchemaASRAppleNeuralEngineCompilationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppleNeuralEngineCompilationStarted)
@interface ASRSchemaASRAppleNeuralEngineModelInitializationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppleNeuralEngineModelInitializationContext)
@interface ASRSchemaASRAppleNeuralEngineModelInitializationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppleNeuralEngineModelInitializationEnded)
@interface ASRSchemaASRAppleNeuralEngineModelInitializationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAppleNeuralEngineModelInitializationStarted)
@interface ASRSchemaASRAssetLoadContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAssetLoadContext)
@interface ASRSchemaASRAssetLoadEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAssetLoadEnded)
@interface ASRSchemaASRAssetLoadStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAssetLoadStarted)
@interface ASRSchemaASRAudioPacketArrivalContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioPacketArrivalContext)
@interface ASRSchemaASRAudioPacketArrivalEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioPacketArrivalEnded)
@interface ASRSchemaASRAudioPacketArrivalStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioPacketArrivalStarted)
@interface ASRSchemaASRAudioPacketContainingEndOfFirstWordReadyUpstream : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioPacketContainingEndOfFirstWordReadyUpstream)
@interface ASRSchemaASRAudioSpeechPacketArrivalContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioSpeechPacketArrivalContext)
@interface ASRSchemaASRAudioSpeechPacketArrivalEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioSpeechPacketArrivalEnded)
@interface ASRSchemaASRAudioSpeechPacketArrivalStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioSpeechPacketArrivalStarted)
@interface ASRSchemaASRAudioSpeechPacketFirstSecondAfterFirstSpeechPacketArrived : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRAudioSpeechPacketFirstSecondAfterFirstSpeechPacketArrived)
@interface ASRSchemaASRCancelled : NSObject {
	id _has;
	id _metrics;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRCancelled)
@interface ASRSchemaASRClientEvent : NSObject {
	id _activeConfigUpdateContext;
	id _alternativeSelectionTextCategorized;
	id _appLanguageModelLoadContext;
	id _appleNeuralEngineCompilationContext;
	id _appleNeuralEngineModelInitializationContext;
	id _assetLoadContext;
	id _audioPacketArrivalContext;
	id _audioPacketContainingEndOfFirstWordReadyUpstream;
	id _audioSpeechPacketArrivalContext;
	id _audioSpeechPacketFirstSecondAfterFirstSpeechPacketArrived;
	id _contextualEntityCollectionTriggered;
	id _contextualEntityRetrievalContext;
	id _dictationVoiceCommandInfoTier1;
	id _dictationVoiceCommandMetricsReported;
	id _embeddedSpeechProcessContext;
	id _eventMetadata;
	id _finalAudioPacketContainingSpeechReadyUpstream;
	id _finalAudioPacketContainingSpeechReceived;
	id _finalResultGenerated;
	id _firstAudioPacketProcessed;
	id _firstAudioPacketReadyUpstream;
	id _firstAudioPacketRecorded;
	id _firstSecondAfterLeadingSilenceProcessed;
	id _frameProcessingReady;
	id _initializationContext;
	id _intermediateUtteranceInfoTier1;
	id _jitLanguageModelEnrollmentEndedTier1;
	id _languageModelEnrollmentContext;
	id _leadingSilenceProcessed;
	id _manualEditClassificationContext;
	id _manualEditMetricClassified;
	id _manualEditTextClassified;
	id _packageGenerated;
	id _partialResultGenerated;
	id _personalizationUserEditNamedEntityMetrics;
	id _preheatContext;
	id _recognitionResultTier1;
	id _requestContext;
	id _rescoringDeliberationResultTier1;
	id _sampledAudioFileDeleted;
	id _sampledAudioFileDeletionFailed;
	id _sampledAudioFileEnqueueFailed;
	id _sampledAudioFileEnqueued;
	id _sampledAudioFileStorageFailed;
	id _sampledAudioFileStored;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRClientEvent)
@interface ASRSchemaASRClientEventMetadata : NSObject {
	id _asrId;
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRClientEventMetadata)
@interface ASRSchemaASRConfusionPairToken : NSObject {
	id _correctedTokens;
	id _has;
	id _recognizedTokens;
	id _recognizedTokensStartIndex;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRConfusionPairToken)
@interface ASRSchemaASRContextualEntityCollectionTriggered : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRContextualEntityCollectionTriggered)
@interface ASRSchemaASRContextualEntityRetrievalContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRContextualEntityRetrievalContext)
@interface ASRSchemaASRContextualEntityRetrievalEnded : NSObject {
	id _retrievedEntityStates;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRContextualEntityRetrievalEnded)
@interface ASRSchemaASRContextualEntityRetrievalStarted : NSObject {
	id _enabledTasks;
	id _has;
	id _maxEnrolled;
	id _maxEntityChars;
	id _maxEntityWords;
	id _rejectedContextTypes;
	id _rejectedEntityTypes;
	id _requestTask;
	id _retrievalTimeout;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRContextualEntityRetrievalStarted)
@interface ASRSchemaASRContextualEntityState : NSObject {
	id _contextType;
	id _enrollmentResult;
	id _entityType;
	id _has;
	id _rejectReason;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRContextualEntityState)
@interface ASRSchemaASRDictationVoiceCommandInfoTier1 : NSObject {
	id _commandUtterance;
	id _dictationVoiceCommandLinkId;
	id _payload;
	id _previousUtterance;
	id _target;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRDictationVoiceCommandInfoTier1)
@interface ASRSchemaASRDictationVoiceCommandMetricsReported : NSObject {
	id _commandEndTimeInNs;
	id _commandParserEndTimeInNs;
	id _commandParserStartTimeInNs;
	id _dictationVoiceCommandLinkId;
	id _has;
	id _recognitionResultLinkId;
	id _utteranceEndTimeInNs;
	id _utteranceStartTimeInNs;
	id _voiceCommandId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRDictationVoiceCommandMetricsReported)
@interface ASRSchemaASREmbeddedSpeechProcessContext : NSObject {
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASREmbeddedSpeechProcessContext)
@interface ASRSchemaASREmbeddedSpeechProcessStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASREmbeddedSpeechProcessStarted)
@interface ASRSchemaASREmojiMetrics : NSObject {
	id _has;
	id _isEmojiDisambiguationUsed;
	id _isEmojiExpectedButNotRecognized;
	id _isEmojiPersonalizationUsed;
	id _recognizedEmojis;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASREmojiMetrics)
@interface ASRSchemaASREnded : NSObject {
	id _metrics;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASREnded)
@interface ASRSchemaASREntityMetadata : NSObject {
	id _entityRank;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASREntityMetadata)
@interface ASRSchemaASRFailed : NSObject {
	id _metrics;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFailed)
@interface ASRSchemaASRFinalAudioPacketContainingSpeechReadyUpstream : NSObject {
	id _loggableSharedUserId;
	id _loggableUserIdHash;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFinalAudioPacketContainingSpeechReadyUpstream)
@interface ASRSchemaASRFinalAudioPacketContainingSpeechReceived : NSObject {
	id _exists;
	id _has;
	id _loggableSharedUserId;
	id _loggableUserIdHash;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFinalAudioPacketContainingSpeechReceived)
@interface ASRSchemaASRFinalResultGenerated : NSObject {
	id _correctAlignedPartialResultIndexLists;
	id _correctAlignedUnfilteredPartialResultIndexLists;
	id _correctPartialResultIndexLists;
	id _has;
	id _isAfterResume;
	id _tokenSilenceStartTimeInNsLists;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFinalResultGenerated)
@interface ASRSchemaASRFirstAudioPacketProcessed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFirstAudioPacketProcessed)
@interface ASRSchemaASRFirstAudioPacketReadyUpstream : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFirstAudioPacketReadyUpstream)
@interface ASRSchemaASRFirstAudioPacketRecorded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFirstAudioPacketRecorded)
@interface ASRSchemaASRFirstSecondAfterLeadingSilenceProcessed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFirstSecondAfterLeadingSilenceProcessed)
@interface ASRSchemaASRFrameProcessingReady : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFrameProcessingReady)
@interface ASRSchemaASRFullPayloadCorrectionContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFullPayloadCorrectionContext)
@interface ASRSchemaASRFullPayloadCorrectionEnded : NSObject {
	id _has;
	id _linkId;
	id _responseTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFullPayloadCorrectionEnded)
@interface ASRSchemaASRFullPayloadCorrectionFailed : NSObject {
	id _errorType;
	id _has;
	id _responseTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFullPayloadCorrectionFailed)
@interface ASRSchemaASRFullPayloadCorrectionInfoTier1 : NSObject {
	id _fullPayloadCorrectorInput;
	id _fullPayloadCorrectorOutput;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFullPayloadCorrectionInfoTier1)
@interface ASRSchemaASRFullPayloadCorrectionStarted : NSObject {
	id _has;
	id _utteranceEndTimeInNs;
	id _utteranceStartTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRFullPayloadCorrectionStarted)
@interface ASRSchemaASRInitializationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRInitializationContext)
@interface ASRSchemaASRInitializationEnded : NSObject {
	id _compilationDone;
	id _exists;
	id _has;
	id _isSpeechRecognizerCreated;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRInitializationEnded)
@interface ASRSchemaASRInitializationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRInitializationStarted)
@interface ASRSchemaASRIntermediateUtteranceInfoTier1 : NSObject {
	id _loggableSharedUserId;
	id _loggableUserIdHash;
	id _phoneticMatchInput;
	id _phoneticMatchOutput;
	id _unrepairedPostItn;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRIntermediateUtteranceInfoTier1)
@interface ASRSchemaASRInterpolationWeightBundle : NSObject {
	id _endTimeInNs;
	id _has;
	id _startTimeInNs;
	id _weights;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRInterpolationWeightBundle)
@interface ASRSchemaASRInterpretation : NSObject {
	id _tokens;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRInterpretation)
@interface ASRSchemaASRJitLanguageModelEnrollmentContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRJitLanguageModelEnrollmentContext)
@interface ASRSchemaASRJitLanguageModelEnrollmentEnded : NSObject {
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRJitLanguageModelEnrollmentEnded)
@interface ASRSchemaASRJitLanguageModelEnrollmentEndedTier1 : NSObject {
	id _dialogContexts;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRJitLanguageModelEnrollmentEndedTier1)
@interface ASRSchemaASRJitLanguageModelEnrollmentStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRJitLanguageModelEnrollmentStarted)
@interface ASRSchemaASRLMEOverActivationEdit : NSObject {
	id _has;
	id _speechProfileCategory;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRLMEOverActivationEdit)
@interface ASRSchemaASRLeadingSilenceProcessed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRLeadingSilenceProcessed)
@interface ASRSchemaASRManualEditClassificationContext : NSObject {
	id _ended;
	id _failed;
	id _originalAsrId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRManualEditClassificationContext)
@interface ASRSchemaASRManualEditClassificationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRManualEditClassificationEnded)
@interface ASRSchemaASRManualEditClassificationFailed : NSObject {
	id _errorCode;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRManualEditClassificationFailed)
@interface ASRSchemaASRManualEditClassificationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRManualEditClassificationStarted)
@interface ASRSchemaASRManualEditMetricClassified : NSObject {
	id _has;
	id _numDeletions;
	id _numInsertions;
	id _numSubstitutions;
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRManualEditMetricClassified)
@interface ASRSchemaASRManualEditTextClassified : NSObject {
	id _fullCorrectedText;
	id _manualEdits;
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRManualEditTextClassified)
@interface ASRSchemaASRNamedEntityUserEdit : NSObject {
	id _entityTaggerCategory;
	id _has;
	id _isNamedEntityPresentInSpeechProfile;
	id _isNamedEntityPresentInVisualContext;
	id _speechProfileCategories;
	id _visualContextCategories;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRNamedEntityUserEdit)
@interface ASRSchemaASROneBestTranscriptTier1 : NSObject {
	id _postItn;
	id _rawRecognition;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASROneBestTranscriptTier1)
@interface ASRSchemaASRPackage : NSObject {
	id _postItn;
	id _rawRecognition;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPackage)
@interface ASRSchemaASRPackageGenerated : NSObject {
	id _acousticModelVersion;
	id _has;
	id _hasNoVoiceCommandAfterRespeakCheck;
	id _hasVoiceCommandAfterReranking;
	id _hasVoiceCommandEditIntent;
	id _hasVoiceCommandInExhaustiveParses;
	id _hasVoiceCommandParses;
	id _isFinal;
	id _loggableSharedUserId;
	id _loggableUserIdHash;
	id _modelVersion;
	id _package;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPackageGenerated)
@interface ASRSchemaASRPartialResultGenerated : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPartialResultGenerated)
@interface ASRSchemaASRPersonalizationUserEditNamedEntityMetrics : NSObject {
	id _has;
	id _lmeOverActivationEdits;
	id _namedEntityUserEdits;
	id _numTotalEdit;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPersonalizationUserEditNamedEntityMetrics)
@interface ASRSchemaASRPhrase : NSObject {
	id _interpretations;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPhrase)
@interface ASRSchemaASRPreheatContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPreheatContext)
@interface ASRSchemaASRPreheatEnded : NSObject {
	id _has;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPreheatEnded)
@interface ASRSchemaASRPreheatFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPreheatFailed)
@interface ASRSchemaASRPreheatStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRPreheatStarted)
@interface ASRSchemaASRRecognitionMetrics : NSObject {
	id _appleNeuralEngineCpuTimeInNs;
	id _audioDurationInNs;
	id _averageActiveTokensPerFrame;
	id _continuousListeningEnabled;
	id _cpuInstructionsInMillionsPerSecond;
	id _cpuRealTimeFactor;
	id _eagerCustomerPerceivedLatencyInNs;
	id _eagerEnabled;
	id _emojiMetrics;
	id _has;
	id _inverseTextNormalizationDurationForFinalResultInNs;
	id _inverseTextNormalizationDurationInNs;
	id _languageModelInterpolationWeights;
	id _numIngestedNeuralContextualBiasingEmbeddings;
	id _numLanguageModelEnrollmentDataStreams;
	id _numberOfInverseTextNormalizationRuns;
	id _numberOfSecondaryPassRuns;
	id _pageInsWaitTimeInNs;
	id _pauseReasons;
	id _pausedAudioDurationsInNs;
	id _personalizedLanguageModelAgeInNs;
	id _personalizedLanguageModelWeight;
	id _phoneticMatchDecoderName;
	id _recognitionDurationInNs;
	id _recognitionHardware;
	id _recognizerComponents;
	id _rescoringDeliberationResult;
	id _secondaryPassDurationInNs;
	id _signalToNoiseRatioInDecibels;
	id _utteranceConcatenationEnabled;
	id _utteranceDetectionEnabled;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRecognitionMetrics)
@interface ASRSchemaASRRecognitionResult : NSObject {
	id _linkId;
	id _phrases;
	id _utterances;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRecognitionResult)
@interface ASRSchemaASRRecognitionResultTier1 : NSObject {
	id _linkId;
	id _tokens;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRecognitionResultTier1)
@interface ASRSchemaASRRecognizerComponents : NSObject {
	id _decodable;
	id _decoder;
	id _frontend;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRecognizerComponents)
@interface ASRSchemaASRRequestContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRequestContext)
@interface ASRSchemaASRRescoringDeliberationEvent : NSObject {
	id _eventDuration;
	id _eventType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRescoringDeliberationEvent)
@interface ASRSchemaASRRescoringDeliberationResult : NSObject {
	id _has;
	id _rescoringEvents;
	id _rescoringFinalizeDuration;
	id _rescoringLinkId;
	id _rescoringResultDuration;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRescoringDeliberationResult)
@interface ASRSchemaASRRescoringDeliberationResultTier1 : NSObject {
	id _linkId;
	id _modifiedTranscript;
	id _originalTranscript;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRRescoringDeliberationResultTier1)
@interface ASRSchemaASRSampledAudioFileDeleted : NSObject {
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRSampledAudioFileDeleted)
@interface ASRSchemaASRSampledAudioFileDeletionFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _originalAsrId;
	id _underlyingErrorCode;
	id _underlyingErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRSampledAudioFileDeletionFailed)
@interface ASRSchemaASRSampledAudioFileEnqueueFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _originalAsrId;
	id _underlyingErrorCode;
	id _underlyingErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRSampledAudioFileEnqueueFailed)
@interface ASRSchemaASRSampledAudioFileEnqueued : NSObject {
	id _audioCodec;
	id _has;
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRSampledAudioFileEnqueued)
@interface ASRSchemaASRSampledAudioFileStorageFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _sampledAudioStorageFailureReason;
	id _underlyingErrorCode;
	id _underlyingErrorDomain;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRSampledAudioFileStorageFailed)
@interface ASRSchemaASRSampledAudioFileStored : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRSampledAudioFileStored)
@interface ASRSchemaASRStarted : NSObject {
	id _atypicalSpeechEnabled;
	id _datapackVersion;
	id _dictationUiInteractionId;
	id _geoLanguageModelLoaded;
	id _geoLanguageModelRegion;
	id _hammerVersion;
	id _has;
	id _isEmptyTextField;
	id _isHighQualityAsset;
	id _modelLocale;
	id _portraitExperimentVariantName;
	id _speechProfileAgeInNs;
	id _startState;
	id _task;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRStarted)
@interface ASRSchemaASRToken : NSObject {
	id _acousticCost;
	id _appendSpaceAfter;
	id _confidence;
	id _endTimeInNs;
	id _entityMetadata;
	id _graphCost;
	id _has;
	id _isAutoPunctuation;
	id _isModifiedByAutoPunctuation;
	id _linkIndex;
	id _punctuationText;
	id _silenceStartTimeInNs;
	id _startTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRToken)
@interface ASRSchemaASRTokenTier1 : NSObject {
	id _ipaPhoneSequence;
	id _phoneSequence;
	id _text;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRTokenTier1)
@interface ASRSchemaASRUtterance : NSObject {
	id _interpretationIndices;
}
@end
STUBGEN_CLASS_IMPL(ASRSchemaASRUtterance)
@interface ASRSpeechProfileSchemaASRSpeechProfileClientEvent : NSObject {
	id _eventMetadata;
	id _speechProfileUpdateContext;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileClientEvent)
@interface ASRSpeechProfileSchemaASRSpeechProfileClientEventMetadata : NSObject {
	id _speechProfileId;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileClientEventMetadata)
@interface ASRSpeechProfileSchemaASRSpeechProfileEntityCleanupMetrics : NSObject {
	id _has;
	id _isCleanupIngestionEnabled;
	id _numEntitiesCleaned;
	id _numEntitiesContainingEmoji;
	id _numEntitiesContainingSpecialCharacters;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileEntityCleanupMetrics)
@interface ASRSpeechProfileSchemaASRSpeechProfileEntityExtractionMetrics : NSObject {
	id _has;
	id _isExtractionIngestionEnabled;
	id _isExtractionSetupSuccessful;
	id _numEntitiesContainingExtractions;
	id _numEntitiesExtracted;
	id _numEntitiesExtractionAttempted;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileEntityExtractionMetrics)
@interface ASRSpeechProfileSchemaASRSpeechProfileUpdateContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileUpdateContext)
@interface ASRSpeechProfileSchemaASRSpeechProfileUpdateEnded : NSObject {
	id _entityCleanupMetrics;
	id _entityExtractionMetrics;
	id _has;
	id _totalNumEntitiesReceived;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileUpdateEnded)
@interface ASRSpeechProfileSchemaASRSpeechProfileUpdateFailed : NSObject {
	id _has;
	id _speechProfileUpdateFailureReason;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileUpdateFailed)
@interface ASRSpeechProfileSchemaASRSpeechProfileUpdateStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ASRSpeechProfileSchemaASRSpeechProfileUpdateStarted)
@interface ASVSchemaASVClientEvent : NSObject {
	id _asvOutputVolumeQueried;
	id _asvUserIntentDetected;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(ASVSchemaASVClientEvent)
@interface ASVSchemaASVClientEventMetadata : NSObject {
	id _asvId;
}
@end
STUBGEN_CLASS_IMPL(ASVSchemaASVClientEventMetadata)
@interface ASVSchemaASVOutputVolumeQueried : NSObject {
	id _backgroundNoiseActivityLevel;
	id _backgroundNoiseLevel;
	id _has;
	id _invocationType;
	id _isMediaPlaybackOn;
	id _isPermanentOffsetEnabled;
	id _musicLoudnessLevel;
	id _outputVolume;
	id _permanentOffsetFactor;
	id _speakerDistance;
	id _speakerSpeechLevel;
}
@end
STUBGEN_CLASS_IMPL(ASVSchemaASVOutputVolumeQueried)
@interface ASVSchemaASVUserIntentDetected : NSObject {
	id _has;
	id _isPermanentOffsetEnabled;
	id _permanentOffsetFactor;
	id _userIntentType;
	id _userIntentVolume;
}
@end
STUBGEN_CLASS_IMPL(ASVSchemaASVUserIntentDetected)
@interface CAARSchemaCAARActionFeatureSet : NSObject {
	id _actionCandidateId;
	id _actionIdentifier;
	id _actionLevelDisambiguationHistory;
	id _appHistoryFeatures;
	id _appLevelDisambiguationHistory;
	id _appNameMentioned;
	id _domainProtectionLevel;
	id _entitySaliencyMaxScore;
	id _entityTypeMentioned;
	id _has;
	id _isAmbiguousFirstRunPreviouslyShown;
	id _isAppInForeground;
	id _isAutoShortcutEnabled;
	id _isAutoshortcut;
	id _isAutoshortcutAppOnScreen;
	id _isColdOpenAllowlist;
	id _isDefaultLinkAction;
	id _isHighConfidence;
	id _isInterpretableAsUniversalCommand;
	id _isLinkAction;
	id _isLinkActionOnScreen;
	id _isRepeatedFlowHandlerId;
	id _isTopRankedParse;
	id _isTopRankedPlugin;
	id _isVocabNameMatch;
	id _nlParseProbability;
	id _numSalientEntities;
	id _proactiveFeatures;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARActionFeatureSet)
@interface CAARSchemaCAARActionLevelDisambiguationHistory : NSObject {
	id _has;
	id _minutesSinceLastActionDisambiguationForThisAction;
	id _minutesSinceLastDisambiguationForSameActions;
	id _minutesSinceLastDisambiguationSameActions;
	id _numActionDisambiguationsLasTenMinutes;
	id _numActionDisambiguationsLastInfinity;
	id _numActionDisambiguationsLastOneDay;
	id _numActionDisambiguationsLastOneHour;
	id _numActionDisambiguationsLastSevenDays;
	id _numActionDisambiguationsLastSixHours;
	id _numActionDisambiguationsLastTwentyEightDays;
	id _numActionDisambiguationsLastTwoMinutes;
	id _numSelectedActionDisambiguationsLastInfinity;
	id _numSelectedActionDisambiguationsLastOneDay;
	id _numSelectedActionDisambiguationsLastOneHour;
	id _numSelectedActionDisambiguationsLastSevenDays;
	id _numSelectedActionDisambiguationsLastSixHours;
	id _numSelectedActionDisambiguationsLastTenMinutes;
	id _numSelectedActionDisambiguationsLastTwentyEightDays;
	id _numSelectedActionDisambiguationsLastTwoMinutes;
	id _wasActionSelectedInLastDisambiguation;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARActionLevelDisambiguationHistory)
@interface CAARSchemaCAARActionModelOutput : NSObject {
	id _actionCandidateId;
	id _has;
	id _modelScore;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARActionModelOutput)
@interface CAARSchemaCAARAppHistoryFeatures : NSObject {
	id _has;
	id _numAppLaunchesLastInfinity;
	id _numAppLaunchesLastOneDay;
	id _numAppLaunchesLastOneHour;
	id _numAppLaunchesLastSevenDays;
	id _numAppLaunchesLastSixHours;
	id _numAppLaunchesLastTenMinutes;
	id _numAppLaunchesLastTwentyEightDays;
	id _numAppLaunchesLastTwoMinutes;
	id _numMinutesSinceAppInstalled;
	id _numMinutesSinceAppLastLaunched;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARAppHistoryFeatures)
@interface CAARSchemaCAARAppLevelDisambiguationHistory : NSObject {
	id _has;
	id _minutesSinceLastDisambiguationSameApps;
	id _numAppDisambiguationsLastInfinity;
	id _numAppDisambiguationsLastOneDay;
	id _numAppDisambiguationsLastOneHour;
	id _numAppDisambiguationsLastSevenDays;
	id _numAppDisambiguationsLastSixHours;
	id _numAppDisambiguationsLastTenMinutes;
	id _numAppDisambiguationsLastTwentyEightDays;
	id _numAppDisambiguationsLastTwoMinutes;
	id _numSelectedAppDisambiguationsLastInfinity;
	id _numSelectedAppDisambiguationsLastOneDay;
	id _numSelectedAppDisambiguationsLastOneHour;
	id _numSelectedAppDisambiguationsLastSevenDays;
	id _numSelectedAppDisambiguationsLastSixHours;
	id _numSelectedAppDisambiguationsLastTenMinutes;
	id _numSelectedAppDisambiguationsLastTwentyEightDays;
	id _numSelectedAppDisambiguationsTwoMinutes;
	id _wasAppSelectedInLastDisambiguation;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARAppLevelDisambiguationHistory)
@interface CAARSchemaCAARClientEvent : NSObject {
	id _caarRequestContext;
	id _eventMetadata;
	id _featuresGenerated;
	id _modelExecuted;
	id _tieBreakersExecuted;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARClientEvent)
@interface CAARSchemaCAARClientEventMetadata : NSObject {
	id _caarId;
	id _requestId;
	id _resultCandidateId;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARClientEventMetadata)
@interface CAARSchemaCAARFeaturesGenerated : NSObject {
	id _actionFeatureSets;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARFeaturesGenerated)
@interface CAARSchemaCAARModelExecuted : NSObject {
	id _asset;
	id _has;
	id _isShadowLog;
	id _modelOutput;
	id _trialEnrollment;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARModelExecuted)
@interface CAARSchemaCAARModelOutput : NSObject {
	id _actionModelOutputs;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARModelOutput)
@interface CAARSchemaCAARProactiveFeatures : NSObject {
	id _appRelevanceScore;
	id _has;
	id _intentRelevanceScore;
	id _isAppInTopFiveRelevance;
	id _isAppInTopOneRelevance;
	id _isAppInTopTenRelevance;
	id _isIntentInTopFiveRelevance;
	id _isIntentInTopOneRelevance;
	id _isIntentInTopTenRelevance;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARProactiveFeatures)
@interface CAARSchemaCAARRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARRequestContext)
@interface CAARSchemaCAARRequestFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARRequestFailed)
@interface CAARSchemaCAARRequestReceived : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARRequestReceived)
@interface CAARSchemaCAARResponseGenerated : NSObject {
	id _actionCandidateIds;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARResponseGenerated)
@interface CAARSchemaCAARScoreBoost : NSObject {
	id _actionCandidateId;
	id _boost;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARScoreBoost)
@interface CAARSchemaCAARTieBreaker : NSObject {
	id _actionCandidateBoosts;
	id _has;
	id _isTieBreakerSupported;
	id _tieBreakerName;
	id _wasTieBreakerForcedSkipped;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARTieBreaker)
@interface CAARSchemaCAARTieBreakersExecuted : NSObject {
	id _tiebreakers;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARTieBreakersExecuted)
@interface CAARSchemaCAARTrialEnrollment : NSObject {
	id _deploymentId;
	id _experimentId;
	id _rolloutId;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(CAARSchemaCAARTrialEnrollment)
@interface CAMSchemaCAMAggregateFeatureValue : NSObject {
	id _has;
	id _mean;
	id _numInteractions;
	id _variance;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMAggregateFeatureValue)
@interface CAMSchemaCAMAutoSendFeaturesGenerated : NSObject {
	id _userAsrScore;
	id _userAsrScoreTargetApp;
	id _userAsrScoreTargetContact;
	id _userAsrScoreWhenCompleted;
	id _userAsrScoreWhenRejected;
	id _userPayloadLengthInCharacters;
	id _userPayloadLengthInCharactersTargetApp;
	id _userPayloadLengthInCharactersTargetContact;
	id _userPayloadLengthInCharactersWhenCompleted;
	id _userPayloadLengthInCharactersWhenRejected;
	id _userRejectRate;
	id _userRejectRateTargetApp;
	id _userRejectRateTargetContact;
	id _userRejectRateWhenConfirmDecision;
	id _userRejectRateWhenSkipDecision;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMAutoSendFeaturesGenerated)
@interface CAMSchemaCAMClientEvent : NSObject {
	id _autoSendFeaturesGenerated;
	id _eventMetadata;
	id _modelExecuted;
	id _requestReceived;
	id _responseGenerated;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMClientEvent)
@interface CAMSchemaCAMClientEventMetadata : NSObject {
	id _camId;
	id _feature;
	id _has;
	id _requestId;
	id _resultCandidateId;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMClientEventMetadata)
@interface CAMSchemaCAMModelExecuted : NSObject {
	id _asset;
	id _has;
	id _isShadowLog;
	id _modelId;
	id _prediction;
	id _predictionScore;
	id _predictionThreshold;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMModelExecuted)
@interface CAMSchemaCAMModelId : NSObject {
	id _modelName;
	id _modelVersion;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMModelId)
@interface CAMSchemaCAMRequestReceived : NSObject {
	id _features;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMRequestReceived)
@interface CAMSchemaCAMResponse : NSObject {
	id _action;
	id _enforcer;
	id _has;
	id _responseStatusCode;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMResponse)
@interface CAMSchemaCAMResponseGenerated : NSObject {
	id _response;
}
@end
STUBGEN_CLASS_IMPL(CAMSchemaCAMResponseGenerated)
@interface CDASchemaCDAAdvertisementData : NSObject {
	id _audioHash;
	id _confidenceScore;
	id _deviceClass;
	id _deviceGroup;
	id _goodnessScore;
	id _has;
	id _isFromContextCollector;
	id _isSelf;
	id _productType;
	id _tieBreaker;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAAdvertisementData)
@interface CDASchemaCDAClientEvent : NSObject {
	id _cdaAdvertisingEndChanged;
	id _cdaAdvertisingStartChanged;
	id _debugElectionDecisionMade;
	id _deviceElectionStateContext;
	id _electionDecisionMade;
	id _electionTimerEnded;
	id _eventMetadata;
	id _userFeedbackCompleted;
	id _userFeedbackParticipantCollectionReported;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAClientEvent)
@interface CDASchemaCDAClientEventMetadata : NSObject {
	id _cdaId;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAClientEventMetadata)
@interface CDASchemaCDADebugElectionDecisionMade : NSObject {
	id _advertisementDatas;
	id _deviceGroup;
	id _has;
	id _isCrossDeviceArbitrationAllowed;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDADebugElectionDecisionMade)
@interface CDASchemaCDADeviceAdvertisingEndContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDADeviceAdvertisingEndContext)
@interface CDASchemaCDADeviceAdvertisingStartContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDADeviceAdvertisingStartContext)
@interface CDASchemaCDADeviceStateActivityEnded : NSObject {
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDADeviceStateActivityEnded)
@interface CDASchemaCDADeviceStateActivityStarted : NSObject {
	id _has;
	id _state;
	id _trigger;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDADeviceStateActivityStarted)
@interface CDASchemaCDADeviceStateContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDADeviceStateContext)
@interface CDASchemaCDAElectionAdvertisingEndEnded : NSObject {
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAElectionAdvertisingEndEnded)
@interface CDASchemaCDAElectionAdvertisingEndStarted : NSObject {
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAElectionAdvertisingEndStarted)
@interface CDASchemaCDAElectionAdvertisingStartEnded : NSObject {
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAElectionAdvertisingStartEnded)
@interface CDASchemaCDAElectionAdvertisingStartStarted : NSObject {
	id _advertisementDelay;
	id _advertisementInterval;
	id _has;
	id _state;
	id _voiceTriggerLatency;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAElectionAdvertisingStartStarted)
@interface CDASchemaCDAElectionDecisionMade : NSObject {
	id _decision;
	id _goodnessScoreBoosts;
	id _has;
	id _heardParticipants;
	id _previousDecision;
	id _rawGoodnessScore;
	id _thisDevice;
	id _timeSinceLastDecisionInMs;
	id _version;
	id _winningDevice;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAElectionDecisionMade)
@interface CDASchemaCDAElectionTimerEnded : NSObject {
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAElectionTimerEnded)
@interface CDASchemaCDAParticipant : NSObject {
	id _deviceClass;
	id _electionParticipantId;
	id _goodnessScore;
	id _has;
	id _productType;
	id _rotatedElectionParticipantId;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAParticipant)
@interface CDASchemaCDAScoreBoosters : NSObject {
	id _deviceBoost;
	id _has;
	id _isTrump;
	id _recentAlarmBoost;
	id _recentMotionBoost;
	id _recentPlaybackBoost;
	id _recentRaiseToWakeBoost;
	id _recentSiriRequestBoost;
	id _recentUnlockBoost;
	id _trumpReason;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAScoreBoosters)
@interface CDASchemaCDAUserFeedbackCompleted : NSObject {
	id _dataCollectionGroup;
	id _expectedWinnerElectionParticipantId;
	id _expectedWinnerSiriSpeechId;
	id _experimentId;
	id _failureReasonCategory;
	id _has;
	id _hasResponseFromMultipleDevices;
	id _isCorrectDeviceSelected;
	id _surveyId;
	id _userFeedbackStatus;
	id _userReportedResponseDeviceDistance;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAUserFeedbackCompleted)
@interface CDASchemaCDAUserFeedbackParticipant : NSObject {
	id _advertisement;
	id _alarmState;
	id _build;
	id _cdaId;
	id _decision;
	id _granularBoostDecay;
	id _granularBoostValue;
	id _halTargetSiriSpeechId;
	id _has;
	id _isNearMiss;
	id _locale;
	id _mediaState;
	id _productTypes;
	id _psdScore;
	id _rawGoodnessScore;
	id _requestId;
	id _roomNameHash;
	id _scoreBoosters;
	id _siriSpeechId;
	id _timeSinceLastWinInMilliseconds;
	id _timeSinceTriggerInMilliseconds;
	id _timerState;
	id _triggerType;
	id _trumpReason;
	id _voiceTriggerTimeNS;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAUserFeedbackParticipant)
@interface CDASchemaCDAUserFeedbackParticipantCollectionReported : NSObject {
	id _surveyId;
	id _userFeedbackParticipants;
}
@end
STUBGEN_CLASS_IMPL(CDASchemaCDAUserFeedbackParticipantCollectionReported)
@interface CLPInstSchemaCLPCDMReplaySampleContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplaySampleContext)
@interface CLPInstSchemaCLPCDMReplaySampleEnded : NSObject {
	id _comparatorResults;
	id _has;
	id _isReplaySuccessful;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplaySampleEnded)
@interface CLPInstSchemaCLPCDMReplaySampleFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplaySampleFailed)
@interface CLPInstSchemaCLPCDMReplaySampleStarted : NSObject {
	id _has;
	id _originalRequestId;
	id _resultCandidateId;
	id _trpId;
	id _utteranceRepetitionsInCalendarWeek;
	id _wasHabitualUserDuringCalendarWeek;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplaySampleStarted)
@interface CLPInstSchemaCLPCDMReplayTaskContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplayTaskContext)
@interface CLPInstSchemaCLPCDMReplayTaskEnded : NSObject {
	id _has;
	id _replayedSampleCount;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplayTaskEnded)
@interface CLPInstSchemaCLPCDMReplayTaskStarted : NSObject {
	id _availableSiriAssets;
	id _habitualUsages;
	id _has;
	id _pluginTaskAsset;
	id _replayType;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCDMReplayTaskStarted)
@interface CLPInstSchemaCLPClientEvent : NSObject {
	id _cdmReplaySampleContext;
	id _cdmReplayTaskContext;
	id _curareAppIntentSampleClassificationContext;
	id _curareAppIntentTaskClassificationContext;
	id _eventMetadata;
	id _nlv4SampleEvaluationContext;
	id _nlv4TaskEvaluationContext;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPClientEvent)
@interface CLPInstSchemaCLPClientEventMetadata : NSObject {
	id _clpId;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPClientEventMetadata)
@interface CLPInstSchemaCLPCurareAppIntentSampleClassificationContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentSampleClassificationContext)
@interface CLPInstSchemaCLPCurareAppIntentSampleClassificationEnded : NSObject {
	id _has;
	id _probability;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentSampleClassificationEnded)
@interface CLPInstSchemaCLPCurareAppIntentSampleClassificationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentSampleClassificationFailed)
@interface CLPInstSchemaCLPCurareAppIntentSampleClassificationStarted : NSObject {
	id _originalRequestId;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentSampleClassificationStarted)
@interface CLPInstSchemaCLPCurareAppIntentTaskClassificationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentTaskClassificationContext)
@interface CLPInstSchemaCLPCurareAppIntentTaskClassificationEnded : NSObject {
	id _classifiedSampleCount;
	id _has;
	id _positiveCount;
	id _sampleCount;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentTaskClassificationEnded)
@interface CLPInstSchemaCLPCurareAppIntentTaskClassificationStarted : NSObject {
	id _classifierModelAsset;
	id _classifierModelType;
	id _has;
	id _nlv4AssetVersion;
	id _nlv4AssetVersionOverride;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPCurareAppIntentTaskClassificationStarted)
@interface CLPInstSchemaCLPNLv4SampleEvaluationContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4SampleEvaluationContext)
@interface CLPInstSchemaCLPNLv4SampleEvaluationEnded : NSObject {
	id _evaluated;
	id _evaluationResult;
	id _evaluationResultOnTheFirstUserParse;
	id _has;
	id _matchedIndex;
	id _userProfileSandboxRequested;
	id _userStatedTaskOnTheFirstUserParse;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4SampleEvaluationEnded)
@interface CLPInstSchemaCLPNLv4SampleEvaluationFailed : NSObject {
	id _has;
	id _userProfileSandboxFailure;
	id _xpcClientDisconnected;
	id _xpcClientNLURequestTimeout;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4SampleEvaluationFailed)
@interface CLPInstSchemaCLPNLv4SampleEvaluationStarted : NSObject {
	id _batchChunkId;
	id _batchNumChunks;
	id _has;
	id _syntheticRequestId;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4SampleEvaluationStarted)
@interface CLPInstSchemaCLPNLv4TaskEvaluationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4TaskEvaluationContext)
@interface CLPInstSchemaCLPNLv4TaskEvaluationEnded : NSObject {
	id _accuracyOnAnyUserParse;
	id _accuracyOnTheFirstUserParseCount;
	id _evaluationCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4TaskEvaluationEnded)
@interface CLPInstSchemaCLPNLv4TaskEvaluationStarted : NSObject {
	id _evaluationEnvironment;
	id _evaluationType;
	id _experimentType;
	id _has;
	id _isDebugTask;
	id _nlv4AssetVersion;
	id _nlv4AssetVersionOverride;
	id _recipeType;
	id _sampleCount;
	id _syntheticDatasetVersion;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaCLPNLv4TaskEvaluationStarted)
@interface CLPInstSchemaHabitualUsageByCalendarWeekInformation : NSObject {
	id _calendarWeekNumber;
	id _has;
	id _wasHabitualUserDuringCalendarWeek;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaHabitualUsageByCalendarWeekInformation)
@interface CLPInstSchemaServiceNodeComparatorResult : NSObject {
	id _comparatorName;
	id _has;
	id _isMatched;
	id _isValidOriginalItem;
	id _isValidReplayedItem;
	id _mismatchedFields;
}
@end
STUBGEN_CLASS_IMPL(CLPInstSchemaServiceNodeComparatorResult)
@interface CMSchemaCMClientEvent : NSObject {
	id _eventMetadata;
	id _insertContext;
	id _searchContext;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMClientEvent)
@interface CMSchemaCMClientEventMetadata : NSObject {
	id _cmId;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMClientEventMetadata)
@interface CMSchemaCMInsertContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMInsertContext)
@interface CMSchemaCMInsertEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMInsertEnded)
@interface CMSchemaCMInsertFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMInsertFailed)
@interface CMSchemaCMInsertStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMInsertStarted)
@interface CMSchemaCMSearchContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMSearchContext)
@interface CMSchemaCMSearchEnded : NSObject {
	id _has;
	id _highestMatchScore;
	id _lowestMatchScore;
	id _resultCount;
	id _searchStrategy;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMSearchEnded)
@interface CMSchemaCMSearchFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMSearchFailed)
@interface CMSchemaCMSearchStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CMSchemaCMSearchStarted)
@interface CNVSchemaCNVActionCandidate : NSObject {
	id _actionCandidateId;
	id _affinityScore;
	id _has;
	id _linkMetadata;
	id _parseHypothesisId;
	id _plugin;
	id _pommesId;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVActionCandidate)
@interface CNVSchemaCNVActionCandidatesCollated : NSObject {
	id _collatedActionCandidates;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVActionCandidatesCollated)
@interface CNVSchemaCNVActionCandidatesGenerated : NSObject {
	id _actionCandidates;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVActionCandidatesGenerated)
@interface CNVSchemaCNVActionCandidatesGeneratedTier1 : NSObject {
	id _metadataTier1s;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVActionCandidatesGeneratedTier1)
@interface CNVSchemaCNVClientEvent : NSObject {
	id _actionCandidatesCollated;
	id _actionCandidatesGenerated;
	id _actionCandidatesGeneratedTier1;
	id _cnvUsoGraphTier1;
	id _decisionEngineResponseReported;
	id _disambiguationContext;
	id _eventMetadata;
	id _executionCommitContext;
	id _executionOverridesEvaluated;
	id _executionPrepareContext;
	id _findFlowContext;
	id _flowPluginExecutionContext;
	id _flowPluginInputContext;
	id _flowPluginLoadContext;
	id _intentEagerExecutionContext;
	id _intentFinalExecutionContext;
	id _intentReformationContext;
	id _postFlowPrepareContext;
	id _preFlowPrepareContext;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVClientEvent)
@interface CNVSchemaCNVClientEventMetadata : NSObject {
	id _cnvId;
	id _requestId;
	id _resultCandidateId;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVClientEventMetadata)
@interface CNVSchemaCNVDecisionEngineResponseReported : NSObject {
	id _flowHandlerId;
	id _has;
	id _isExistingFlowSelected;
	id _isInterpretableAsUniversalCommand;
	id _parseHypothesisId;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVDecisionEngineResponseReported)
@interface CNVSchemaCNVDisambiguationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVDisambiguationContext)
@interface CNVSchemaCNVDisambiguationDialogGenerated : NSObject {
	id _actionCandidateIds;
	id _dialogType;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVDisambiguationDialogGenerated)
@interface CNVSchemaCNVDisambiguationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVDisambiguationFailed)
@interface CNVSchemaCNVDisambiguationFollowupHandled : NSObject {
	id _actionCandidateId;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVDisambiguationFollowupHandled)
@interface CNVSchemaCNVExecutionCommitContext : NSObject {
	id _contextId;
	id _ended;
	id _hypothesisId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionCommitContext)
@interface CNVSchemaCNVExecutionCommitEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionCommitEnded)
@interface CNVSchemaCNVExecutionCommitStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionCommitStarted)
@interface CNVSchemaCNVExecutionOverridesEvaluated : NSObject {
	id _executionOverrideDecision;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionOverridesEvaluated)
@interface CNVSchemaCNVExecutionPrepareContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionPrepareContext)
@interface CNVSchemaCNVExecutionPrepareEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionPrepareEnded)
@interface CNVSchemaCNVExecutionPrepareStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVExecutionPrepareStarted)
@interface CNVSchemaCNVFindFlowContext : NSObject {
	id _contextId;
	id _ended;
	id _hypothesisId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFindFlowContext)
@interface CNVSchemaCNVFindFlowEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFindFlowEnded)
@interface CNVSchemaCNVFindFlowStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFindFlowStarted)
@interface CNVSchemaCNVFlowPluginExecutionContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginExecutionContext)
@interface CNVSchemaCNVFlowPluginExecutionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginExecutionEnded)
@interface CNVSchemaCNVFlowPluginExecutionStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginExecutionStarted)
@interface CNVSchemaCNVFlowPluginInputContext : NSObject {
	id _contextId;
	id _ended;
	id _hypothesisId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginInputContext)
@interface CNVSchemaCNVFlowPluginInputEnded : NSObject {
	id _has;
	id _hasTopicChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginInputEnded)
@interface CNVSchemaCNVFlowPluginInputStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginInputStarted)
@interface CNVSchemaCNVFlowPluginLoadContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _hypothesisId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginLoadContext)
@interface CNVSchemaCNVFlowPluginLoadContextEnded : NSObject {
	id _exists;
	id _has;
	id _hasPluginCached;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginLoadContextEnded)
@interface CNVSchemaCNVFlowPluginLoadContextFailed : NSObject {
	id _errorCode;
	id _has;
	id _hasPluginCached;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginLoadContextFailed)
@interface CNVSchemaCNVFlowPluginLoadContextStarted : NSObject {
	id _has;
	id _plugin;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVFlowPluginLoadContextStarted)
@interface CNVSchemaCNVIntentEagerExecutionCancelled : NSObject {
	id _cancellationReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentEagerExecutionCancelled)
@interface CNVSchemaCNVIntentEagerExecutionContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentEagerExecutionContext)
@interface CNVSchemaCNVIntentEagerExecutionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentEagerExecutionEnded)
@interface CNVSchemaCNVIntentEagerExecutionFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentEagerExecutionFailed)
@interface CNVSchemaCNVIntentEagerExecutionStarted : NSObject {
	id _has;
	id _plugin;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentEagerExecutionStarted)
@interface CNVSchemaCNVIntentFinalExecutionCancelled : NSObject {
	id _cancellationReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentFinalExecutionCancelled)
@interface CNVSchemaCNVIntentFinalExecutionContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _hypothesisId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentFinalExecutionContext)
@interface CNVSchemaCNVIntentFinalExecutionEnded : NSObject {
	id _bypassReason;
	id _eagerStatus;
	id _has;
	id _maxRss;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentFinalExecutionEnded)
@interface CNVSchemaCNVIntentFinalExecutionFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentFinalExecutionFailed)
@interface CNVSchemaCNVIntentFinalExecutionStarted : NSObject {
	id _has;
	id _plugin;
	id _stackDepth;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentFinalExecutionStarted)
@interface CNVSchemaCNVIntentReformationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentReformationContext)
@interface CNVSchemaCNVIntentReformationEnded : NSObject {
	id _reformedIntent;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentReformationEnded)
@interface CNVSchemaCNVIntentReformationFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentReformationFailed)
@interface CNVSchemaCNVIntentReformationStarted : NSObject {
	id _has;
	id _targetPlugin;
	id _transformer;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVIntentReformationStarted)
@interface CNVSchemaCNVLinkMetadata : NSObject {
	id _has;
	id _linkActionId;
	id _linkId;
	id _systemProtocol;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVLinkMetadata)
@interface CNVSchemaCNVLinkMetadataTier1 : NSObject {
	id _appBundleId;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVLinkMetadataTier1)
@interface CNVSchemaCNVPostFlowPrepareContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVPostFlowPrepareContext)
@interface CNVSchemaCNVPostFlowPrepareEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVPostFlowPrepareEnded)
@interface CNVSchemaCNVPostFlowPrepareStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVPostFlowPrepareStarted)
@interface CNVSchemaCNVPreFlowPrepareContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVPreFlowPrepareContext)
@interface CNVSchemaCNVPreFlowPrepareEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVPreFlowPrepareEnded)
@interface CNVSchemaCNVPreFlowPrepareStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVPreFlowPrepareStarted)
@interface CNVSchemaCNVUsoGraphTier1 : NSObject {
	id _usoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCNVUsoGraphTier1)
@interface CNVSchemaCollatedActionCandidate : NSObject {
	id _alternativeActionCandidateIds;
	id _primaryActionCandidateId;
}
@end
STUBGEN_CLASS_IMPL(CNVSchemaCollatedActionCandidate)
@interface CloudKitSchemaCKChangeReported : NSObject {
	id _changeTokenExpired;
	id _changeType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CloudKitSchemaCKChangeReported)
@interface CloudKitSchemaCKClientEvent : NSObject {
	id _cloudKitChangeReported;
	id _cloudKitErrorReported;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(CloudKitSchemaCKClientEvent)
@interface CloudKitSchemaCKErrorReported : NSObject {
	id _errorType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(CloudKitSchemaCKErrorReported)
@interface CloudKitSchemaCloudKitEventMetadata : NSObject {
	id _ckId;
}
@end
STUBGEN_CLASS_IMPL(CloudKitSchemaCloudKitEventMetadata)
@interface DHTSchemaDHTDeleteTrigger : NSObject {
	id _deleteTimestampMs;
	id _deletionTriggerEvent;
	id _has;
	id _id;
	id _siriDeviceId;
	id _speechId;
}
@end
STUBGEN_CLASS_IMPL(DHTSchemaDHTDeleteTrigger)
@interface DHTSchemaDHTServerEvent : NSObject {
	id _deleteTrigger;
}
@end
STUBGEN_CLASS_IMPL(DHTSchemaDHTServerEvent)
@interface DIMSchemaDIMClientEvent : NSObject {
	id _deviceFixedContext;
	id _ephemeralIdentifiers;
	id _ephemeralToAggregationIdentifierMap;
	id _experimentContext;
	id _localeNotRecognized;
	id _onDeviceDigest;
	id _siriAccountInformation;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMClientEvent)
@interface DIMSchemaDIMDataSharingSettings : NSObject {
	id _has;
	id _isAppAnalyticsEnabled;
	id _isDiagnosticsAndUsageEnabled;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMDataSharingSettings)
@interface DIMSchemaDIMDeviceFixedContext : NSObject {
	id _availableDictationKeyboards;
	id _countryCode;
	id _dataCollectionId;
	id _dataSharingOptInState;
	id _dataSharingSettings;
	id _deviceType;
	id _effectiveSystemLanguage;
	id _entitySyncSettings;
	id _has;
	id _homeKitConfiguration;
	id _isLongLivedIDUploadDisabled;
	id _isLowPowerModeEnabled;
	id _isStoreDemoMode;
	id _preferredLanguages;
	id _programCode;
	id _searchDataOptOutState;
	id _siriInputLocale;
	id _siriInputLocaleV2;
	id _siriVoiceSettings;
	id _systemBuild;
	id _systemLocale;
	id _systemLocaleV2;
	id _timeIntervalSince1970;
	id _timezoneOffset;
	id _watchDeviceAttributes;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMDeviceFixedContext)
@interface DIMSchemaDIMEphemeralIdentifiers : NSObject {
	id _has;
	id _homeEphemeralId;
	id _secondsSinceEphemeralIdCreation;
	id _userEphemeralId;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMEphemeralIdentifiers)
@interface DIMSchemaDIMEphemeralToAggregationIdentifierMap : NSObject {
	id _deviceAggregationId;
	id _has;
	id _userAggregationId;
	id _userAggregationIdExpirationTimestampMs;
	id _userAggregationIdRotationTimestampMs;
	id _userEphemeralId;
	id _userSamplingId;
	id _userSamplingIdExpirationTimestampMs;
	id _userSamplingIdRotationTimestampMs;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMEphemeralToAggregationIdentifierMap)
@interface DIMSchemaDIMExperimentContext : NSObject {
	id _experimentInfos;
	id _experimentalBucketId;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMExperimentContext)
@interface DIMSchemaDIMExperimentInfo : NSObject {
	id _deploymentId;
	id _experimentId;
	id _has;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMExperimentInfo)
@interface DIMSchemaDIMLocaleNotRecognized : NSObject {
	id _unknownLocale;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMLocaleNotRecognized)
@interface DIMSchemaDIMOnDeviceDigest : NSObject {
	id _daysWithTwoAssistantSpeechRequestsPerWeek;
	id _daysWithTwoValidAssistantTurnsPerWeek;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMOnDeviceDigest)
@interface DIMSchemaDIMSiriAccountInformation : NSObject {
	id _siriDeviceId;
	id _siriSpeechId;
	id _siriUserId;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMSiriAccountInformation)
@interface DIMSchemaDIMWatchDeviceAttributes : NSObject {
	id _has;
	id _isSatellitePaired;
	id _watchArmOrientation;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaDIMWatchDeviceAttributes)
@interface DIMSchemaEntitySyncSettings : NSObject {
	id _has;
	id _isMediaEntitySyncEnabled;
}
@end
STUBGEN_CLASS_IMPL(DIMSchemaEntitySyncSettings)
@interface DODMLASRSchemaDODMLASRAlignmentInfo : NSObject {
	id _editDistance;
	id _has;
	id _numDeletions;
	id _numInsertions;
	id _numSubstitutions;
	id _referenceName;
	id _referenceSize;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRAlignmentInfo)
@interface DODMLASRSchemaDODMLASRAudioFileResult : NSObject {
	id _asrId;
	id _decodingResults;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRAudioFileResult)
@interface DODMLASRSchemaDODMLASRAudioFileResultTier1 : NSObject {
	id _linkId;
	id _oneBestTranscripts;
	id _recognitionResult;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRAudioFileResultTier1)
@interface DODMLASRSchemaDODMLASRChoiceInfo : NSObject {
	id _acousticCost;
	id _graphCost;
	id _has;
	id _tokens;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRChoiceInfo)
@interface DODMLASRSchemaDODMLASRConfusionPair : NSObject {
	id _asrId;
	id _editMethod;
	id _editReason;
	id _errorCode;
	id _has;
	id _recognizedTextStartIndex;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRConfusionPair)
@interface DODMLASRSchemaDODMLASRConfusionPairTier1 : NSObject {
	id _correctedTokens;
	id _leftContextToken;
	id _recognizedTokens;
	id _rightContextToken;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRConfusionPairTier1)
@interface DODMLASRSchemaDODMLASRContextualReplayBiomeRecordCreated : NSObject {
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRContextualReplayBiomeRecordCreated)
@interface DODMLASRSchemaDODMLASRContextualReplayBiomeRecordDeleted : NSObject {
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRContextualReplayBiomeRecordDeleted)
@interface DODMLASRSchemaDODMLASRDecodingMetrics : NSObject {
	id _averageActiveTokensPerFrame;
	id _has;
	id _jitLanguageModelEnrollmentDurationInMs;
	id _jitQueryDurationInMs;
	id _languageModelInterpolationWeights;
	id _postprocessingEntityCategoryCounts;
	id _preprocessingEntityCategoryCounts;
	id _wallRealTimeFactor;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRDecodingMetrics)
@interface DODMLASRSchemaDODMLASRDecodingResult : NSObject {
	id _alignments;
	id _configName;
	id _decodeDurationInNs;
	id _decodingMetrics;
	id _entityScoreResults;
	id _has;
	id _oneBestTranscriptLinkIndex;
	id _tokens;
	id _utterances;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRDecodingResult)
@interface DODMLASRSchemaDODMLASREntityCategoryCount : NSObject {
	id _count;
	id _entityCategory;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASREntityCategoryCount)
@interface DODMLASRSchemaDODMLASREntityScore : NSObject {
	id _entityTaggerCategory;
	id _has;
	id _numEntityErrors;
	id _numTotalEntities;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASREntityScore)
@interface DODMLASRSchemaDODMLASREntityScoringResult : NSObject {
	id _entityScores;
	id _referenceName;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASREntityScoringResult)
@interface DODMLASRSchemaDODMLASREvaluationMetrics : NSObject {
	id _bestWeight;
	id _devs;
	id _externals;
	id _has;
	id _tests;
	id _totalDurationInMs;
	id _trains;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASREvaluationMetrics)
@interface DODMLASRSchemaDODMLASRFullPayloadCorrectionExperimentContext : NSObject {
	id _fullPayloadCorrectionContext;
	id _originalAsrId;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRFullPayloadCorrectionExperimentContext)
@interface DODMLASRSchemaDODMLASRFullPayloadCorrectionExperimentInfoTier1 : NSObject {
	id _infoTier1;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRFullPayloadCorrectionExperimentInfoTier1)
@interface DODMLASRSchemaDODMLASRFullPayloadCorrectionExperimentPostAnalysis : NSObject {
	id _asrFullPayloadCorrectedToUserEdit;
	id _asrOutputToUserEdit;
	id _has;
	id _trueCorrections;
	id _trueRegressions;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRFullPayloadCorrectionExperimentPostAnalysis)
@interface DODMLASRSchemaDODMLASRLanguageModelMetrics : NSObject {
	id _has;
	id _linearInterpolationWeight;
	id _ngramHits;
	id _numInvalidTokens;
	id _numInvalidUtterances;
	id _numOutOfVocabularyWords;
	id _numUtterances;
	id _numWords;
	id _perplexity;
	id _perplexityOne;
	id _totalDurationInMs;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRLanguageModelMetrics)
@interface DODMLASRSchemaDODMLASRModelMetrics : NSObject {
	id _configName;
	id _conversionDurationInMs;
	id _has;
	id _modelTrainingStatusCode;
	id _ngramOrder;
	id _numFiniteStateTransducerArcs;
	id _numFiniteStateTransducerStates;
	id _optimizationDurationInMs;
	id _residualAdaptationWeight;
	id _totalDurationInMs;
	id _trainingDurationInMs;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRModelMetrics)
@interface DODMLASRSchemaDODMLASRNgramHits : NSObject {
	id _hits;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRNgramHits)
@interface DODMLASRSchemaDODMLASRPersonalizationExperimentContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRPersonalizationExperimentContext)
@interface DODMLASRSchemaDODMLASRPersonalizationExperimentEnded : NSObject {
	id _audioFileResult;
	id _audioFileResults;
	id _datapackVersion;
	id _deviceThermalState;
	id _experimentStatusCode;
	id _has;
	id _numAudioFilesAvailable;
	id _numAudioFilesSelected;
	id _personalizedLanguageModelMetrics;
	id _textFetchDurationInNs;
	id _textProcessingDurationInNs;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRPersonalizationExperimentEnded)
@interface DODMLASRSchemaDODMLASRPersonalizationExperimentStarted : NSObject {
	id _deviceThermalState;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRPersonalizationExperimentStarted)
@interface DODMLASRSchemaDODMLASRPersonalizedLanguageModelMetrics : NSObject {
	id _evaluationMetrics;
	id _has;
	id _modelMetrics;
	id _transcriptionMetrics;
	id _userLocale;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRPersonalizedLanguageModelMetrics)
@interface DODMLASRSchemaDODMLASRResultInfo : NSObject {
	id _choices;
	id _has;
	id _isAligned;
	id _stageName;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRResultInfo)
@interface DODMLASRSchemaDODMLASRTokenInfo : NSObject {
	id _acousticCost;
	id _has;
	id _languageModelCosts;
	id _numBackoffs;
	id _silenceAcousticCost;
	id _token;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRTokenInfo)
@interface DODMLASRSchemaDODMLASRTranscriptMetadata : NSObject {
	id _has;
	id _numDocumentsAccepted;
	id _numDocumentsDictated;
	id _numDocumentsRejected;
	id _numDocumentsTyped;
	id _numSentencesAccepted;
	id _numSentencesMungeChanged;
	id _numSentencesMungeRejected;
	id _numSentencesRejected;
	id _numTokensAccepted;
	id _numTokensDictated;
	id _numTokensEstimatedExamined;
	id _numTokensEstimatedRejected;
	id _numTokensOutOfVocabularyAccepted;
	id _numTokensTyped;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRTranscriptMetadata)
@interface DODMLASRSchemaDODMLASRTranscriptionMetrics : NSObject {
	id _dev;
	id _external;
	id _test;
	id _train;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRTranscriptionMetrics)
@interface DODMLASRSchemaDODMLASRUserEditExperimentContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRUserEditExperimentContext)
@interface DODMLASRSchemaDODMLASRUserEditExperimentEnded : NSObject {
	id _errorCode;
	id _has;
	id _linkId;
	id _numAudioFilesAvailable;
	id _numAudioFilesSelected;
	id _redecodingResults;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRUserEditExperimentEnded)
@interface DODMLASRSchemaDODMLASRUserEditExperimentEndedTier1 : NSObject {
	id _confusionPairs;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRUserEditExperimentEndedTier1)
@interface DODMLASRSchemaDODMLASRUserEditExperimentRedecodingResults : NSObject {
	id _asrId;
	id _confusionPairs;
	id _datapackVersion;
	id _errorCode;
	id _has;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRUserEditExperimentRedecodingResults)
@interface DODMLASRSchemaDODMLASRUserEditExperimentStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRUserEditExperimentStarted)
@interface DODMLASRSchemaDODMLASRUtteranceInfo : NSObject {
	id _endTimeInNs;
	id _has;
	id _results;
	id _startTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(DODMLASRSchemaDODMLASRUtteranceInfo)
@interface DODMLSchemaDODMLClientEvent : NSObject {
	id _audioFileResultTier1;
	id _contextualReplayBiomeRecordCreated;
	id _contextualReplayBiomeRecordDeleted;
	id _eventMetadata;
	id _fullPayloadCorrectionExperimentContext;
	id _fullPayloadCorrectionExperimentPostAnalysis;
	id _fullPayloadCorrectionExperimentTier1;
	id _personalizationExperimentContext;
	id _userEditExperimentContext;
	id _userEditExperimentEndedTier1;
}
@end
STUBGEN_CLASS_IMPL(DODMLSchemaDODMLClientEvent)
@interface DODMLSchemaDODMLClientEventMetadata : NSObject {
	id _dodMlId;
	id _experimentName;
	id _has;
	id _trialDeploymentId;
	id _trialExperimentId;
	id _trialTreatmentId;
}
@end
STUBGEN_CLASS_IMPL(DODMLSchemaDODMLClientEventMetadata)
@interface DUSchemaDUContent : NSObject {
	id _dataPayload;
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDUContent)
@interface DUSchemaDUEvent : NSObject {
	id _content;
	id _metadata;
	id _searchSessionRecord;
	id _speechAudioRecord;
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDUEvent)
@interface DUSchemaDUEventMetadata : NSObject {
	id _assetIdentifier;
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDUEventMetadata)
@interface DUSchemaDUResponse : NSObject {
	id _assetIdentifier;
	id _has;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDUResponse)
@interface DUSchemaDUSearchSessionRecord : NSObject {
	id _has;
	id _sessionId;
	id _sessionStartTimestampMs;
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDUSearchSessionRecord)
@interface DUSchemaDUSpeechAudioRecord : NSObject {
	id _audioCreatedTimestampMs;
	id _codec;
	id _has;
	id _interactionId;
	id _language;
	id _speechId;
	id _speechIdString;
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDUSpeechAudioRecord)
@interface DUSchemaDataUploadContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDataUploadContent)
@interface DUSchemaDataUploadEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDataUploadEvent)
@interface DUSchemaDataUploadEventMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DUSchemaDataUploadEventMetadata)
@interface DUSchemaSpeechAudioRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DUSchemaSpeechAudioRecord)
@interface DUServiceUploadResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DUServiceUploadResponse)
@interface DialogEngineSchemaDLGENGClientEvent : NSObject {
	id _DLGENGNamedEntitiesUsed;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(DialogEngineSchemaDLGENGClientEvent)
@interface DialogEngineSchemaDLGENGClientEventMetadata : NSObject {
	id _dialogEngineId;
	id _requestId;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(DialogEngineSchemaDLGENGClientEventMetadata)
@interface DialogEngineSchemaDLGENGNamedEntitiesUsed : NSObject {
	id _catId;
	id _has;
	id _namedEntities;
}
@end
STUBGEN_CLASS_IMPL(DialogEngineSchemaDLGENGNamedEntitiesUsed)
@interface DialogEngineSchemaDialogEngineNamedEntity : NSObject {
	id _catParameter;
	id _catParameterValue;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(DialogEngineSchemaDialogEngineNamedEntity)
@interface DonationSchemaSDSpeechDonationEvent : NSObject {
	id _eventMetaData;
	id _speechSampleDonation;
}
@end
STUBGEN_CLASS_IMPL(DonationSchemaSDSpeechDonationEvent)
@interface DonationSchemaSDSpeechDonationEventMetaData : NSObject {
	id _deviceType;
	id _has;
	id _sdId;
	id _systemBuild;
}
@end
STUBGEN_CLASS_IMPL(DonationSchemaSDSpeechDonationEventMetaData)
@interface DonationSchemaSDSpeechSampleDonation : NSObject {
	id _asrTask;
	id _attributes;
	id _audioCaptureDevice;
	id _captureDate;
	id _donationID;
	id _donorBundleID;
	id _evaluation;
	id _expected;
	id _has;
	id _locale;
	id _transcription;
}
@end
STUBGEN_CLASS_IMPL(DonationSchemaSDSpeechSampleDonation)
@interface EXPSchemaEXPTrialExperiment : NSObject {
	id _allocationStatus;
	id _compatibilityVersion;
	id _deploymentId;
	id _experimentId;
	id _experimentNamespace;
	id _has;
	id _lastUpdatedAtInMs;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(EXPSchemaEXPTrialExperiment)
@interface EXPSchemaEXPTrialRollout : NSObject {
	id _deploymentId;
	id _has;
	id _namespaces;
	id _rampId;
	id _rolloutId;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(EXPSchemaEXPTrialRollout)
@interface EXPSchemaEXPTrialRolloutNamespace : NSObject {
	id _compatibilityVersion;
	id _factorPackId;
	id _has;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(EXPSchemaEXPTrialRolloutNamespace)
@interface EXPSearchSchemaEXPSearchClientEvent : NSObject {
	id _sessionExperiments;
}
@end
STUBGEN_CLASS_IMPL(EXPSearchSchemaEXPSearchClientEvent)
@interface EXPSearchSchemaEXPSearchSessionExperiments : NSObject {
	id _activeExperiments;
	id _searchSessionId;
}
@end
STUBGEN_CLASS_IMPL(EXPSearchSchemaEXPSearchSessionExperiments)
@interface EXPSiriSchemaEXPAllocationChangelogSnapshot : NSObject {
	id _allocations;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPAllocationChangelogSnapshot)
@interface EXPSiriSchemaEXPAllocationSnapshot : NSObject {
	id _allocations;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPAllocationSnapshot)
@interface EXPSiriSchemaEXPClientExperimentTriggeredTier1 : NSObject {
	id _allocations;
	id _codepathId;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPClientExperimentTriggeredTier1)
@interface EXPSiriSchemaEXPClientSiriRequestExperimentTriggeredTier1 : NSObject {
	id _allocations;
	id _codepathId;
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPClientSiriRequestExperimentTriggeredTier1)
@interface EXPSiriSchemaEXPRolloutChangeSnapshot : NSObject {
	id _has;
	id _rollouts;
	id _trialRolloutUpdateReceivedAtTimestampInMs;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPRolloutChangeSnapshot)
@interface EXPSiriSchemaEXPServerCounterfactualTriggered : NSObject {
	id _codepathId;
	id _counterfactualSummary;
	id _diffOutcome;
	id _has;
	id _isCounterfactualDifferent;
	id _pegasusId;
	id _resultCandidateId;
	id _treatmentSummary;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPServerCounterfactualTriggered)
@interface EXPSiriSchemaEXPServerCounterfactualTriggeredTier1 : NSObject {
	id _allocations;
	id _codepathId;
	id _compareRankingAtK;
	id _counterfactualAllocations;
	id _counterfactualSummary;
	id _diffOutcome;
	id _has;
	id _isCounterfactualDifferent;
	id _kValue;
	id _pegasusId;
	id _resultCandidateId;
	id _treatmentSummary;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPServerCounterfactualTriggeredTier1)
@interface EXPSiriSchemaEXPServerExperimentTriggeredTier1 : NSObject {
	id _allocations;
	id _codepathId;
	id _pegasusId;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPServerExperimentTriggeredTier1)
@interface EXPSiriSchemaEXPSiriClientEvent : NSObject {
	id _SiriRequestExperimentTriggered;
	id _allocationChangelogSnapshot;
	id _allocationSnapshot;
	id _experimentTriggered;
	id _rolloutChangeSnapshot;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPSiriClientEvent)
@interface EXPSiriSchemaEXPSiriPegasusResponseSummary : NSObject {
	id _canonicalIds;
	id _catId;
	id _confidenceScore;
	id _has;
	id _isLowConfidenceKnowledgeResult;
	id _responseStatus;
	id _resultDomain;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPSiriPegasusResponseSummary)
@interface EXPSiriSchemaEXPSiriServerEvent : NSObject {
	id _counterfactualTriggered;
	id _counterfactualTriggeredNonTier1;
	id _experimentTriggered;
}
@end
STUBGEN_CLASS_IMPL(EXPSiriSchemaEXPSiriServerEvent)
@interface ExecutorSiriSchemaExecutorAppIntentCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorAppIntentCallContext)
@interface ExecutorSiriSchemaExecutorAppIntentCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorAppIntentCallEnded)
@interface ExecutorSiriSchemaExecutorAppIntentCallFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorAppIntentCallFailed)
@interface ExecutorSiriSchemaExecutorAppIntentCallStarted : NSObject {
	id _appIntentSessionId;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorAppIntentCallStarted)
@interface ExecutorSiriSchemaExecutorClientEvent : NSObject {
	id _eventMetadata;
	id _executorAppIntentCallContext;
	id _executorIdentifierQueryCallContext;
	id _executorPersonQueryCallContext;
	id _executorRequestContext;
	id _executorSearchToolQueryCallContext;
	id _executorStringQueryEntityCallContext;
	id _executorStringQueryEntityMatcherCallContext;
	id _executorStringQueryLocationCallContext;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorClientEvent)
@interface ExecutorSiriSchemaExecutorClientEventMetadata : NSObject {
	id _executorId;
	id _has;
	id _ifRequestId;
	id _spanId;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorClientEventMetadata)
@interface ExecutorSiriSchemaExecutorIdentifierQueryCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorIdentifierQueryCallContext)
@interface ExecutorSiriSchemaExecutorIdentifierQueryCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorIdentifierQueryCallEnded)
@interface ExecutorSiriSchemaExecutorIdentifierQueryCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorIdentifierQueryCallFailed)
@interface ExecutorSiriSchemaExecutorIdentifierQueryCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorIdentifierQueryCallStarted)
@interface ExecutorSiriSchemaExecutorPersonQueryCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorPersonQueryCallContext)
@interface ExecutorSiriSchemaExecutorPersonQueryCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorPersonQueryCallEnded)
@interface ExecutorSiriSchemaExecutorPersonQueryCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorPersonQueryCallFailed)
@interface ExecutorSiriSchemaExecutorPersonQueryCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorPersonQueryCallStarted)
@interface ExecutorSiriSchemaExecutorRequestCanceled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorRequestCanceled)
@interface ExecutorSiriSchemaExecutorRequestContext : NSObject {
	id _canceled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorRequestContext)
@interface ExecutorSiriSchemaExecutorRequestEnded : NSObject {
	id _has;
	id _outcome;
	id _success;
	id _toolDisambiguation;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorRequestEnded)
@interface ExecutorSiriSchemaExecutorRequestFailed : NSObject {
	id _error;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorRequestFailed)
@interface ExecutorSiriSchemaExecutorRequestStarted : NSObject {
	id _has;
	id _inputPayload;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorRequestStarted)
@interface ExecutorSiriSchemaExecutorSearchToolQueryCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorSearchToolQueryCallContext)
@interface ExecutorSiriSchemaExecutorSearchToolQueryCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorSearchToolQueryCallEnded)
@interface ExecutorSiriSchemaExecutorSearchToolQueryCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorSearchToolQueryCallFailed)
@interface ExecutorSiriSchemaExecutorSearchToolQueryCallStarted : NSObject {
	id _executorSearchToolQueryType;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorSearchToolQueryCallStarted)
@interface ExecutorSiriSchemaExecutorStringQueryEntityCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityCallContext)
@interface ExecutorSiriSchemaExecutorStringQueryEntityCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityCallEnded)
@interface ExecutorSiriSchemaExecutorStringQueryEntityCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityCallFailed)
@interface ExecutorSiriSchemaExecutorStringQueryEntityCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityCallStarted)
@interface ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallContext)
@interface ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallEnded)
@interface ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallFailed)
@interface ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryEntityMatcherCallStarted)
@interface ExecutorSiriSchemaExecutorStringQueryLocationCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryLocationCallContext)
@interface ExecutorSiriSchemaExecutorStringQueryLocationCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryLocationCallEnded)
@interface ExecutorSiriSchemaExecutorStringQueryLocationCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryLocationCallFailed)
@interface ExecutorSiriSchemaExecutorStringQueryLocationCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ExecutorSiriSchemaExecutorStringQueryLocationCallStarted)
@interface FLOWLINKSchemaFLOWLINKAction : NSObject {
	id _actionIdentifierName;
	id _has;
	id _linkId;
	id _parameters;
	id _presentationStyle;
	id _systemProtocol;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKAction)
@interface FLOWLINKSchemaFLOWLINKActionConfirmationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConfirmationContext)
@interface FLOWLINKSchemaFLOWLINKActionConfirmationEnded : NSObject {
	id _has;
	id _isCorrectAction;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConfirmationEnded)
@interface FLOWLINKSchemaFLOWLINKActionConfirmationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConfirmationStarted)
@interface FLOWLINKSchemaFLOWLINKActionContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionContext)
@interface FLOWLINKSchemaFLOWLINKActionConversionContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConversionContext)
@interface FLOWLINKSchemaFLOWLINKActionConversionEnded : NSObject {
	id _action;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConversionEnded)
@interface FLOWLINKSchemaFLOWLINKActionConversionFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConversionFailed)
@interface FLOWLINKSchemaFLOWLINKActionConversionStarted : NSObject {
	id _parseHypothesisId;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionConversionStarted)
@interface FLOWLINKSchemaFLOWLINKActionExecutionContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionExecutionContext)
@interface FLOWLINKSchemaFLOWLINKActionExecutionEnded : NSObject {
	id _has;
	id _hasOutputToPresent;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionExecutionEnded)
@interface FLOWLINKSchemaFLOWLINKActionExecutionStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionExecutionStarted)
@interface FLOWLINKSchemaFLOWLINKActionParameter : NSObject {
	id _has;
	id _isArray;
	id _name;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameter)
@interface FLOWLINKSchemaFLOWLINKActionParameterConfirmationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameterConfirmationContext)
@interface FLOWLINKSchemaFLOWLINKActionParameterConfirmationEnded : NSObject {
	id _has;
	id _isCorrectParameter;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameterConfirmationEnded)
@interface FLOWLINKSchemaFLOWLINKActionParameterConfirmationStarted : NSObject {
	id _parameter;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameterConfirmationStarted)
@interface FLOWLINKSchemaFLOWLINKActionParameterDisambiguationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameterDisambiguationContext)
@interface FLOWLINKSchemaFLOWLINKActionParameterDisambiguationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameterDisambiguationEnded)
@interface FLOWLINKSchemaFLOWLINKActionParameterDisambiguationStarted : NSObject {
	id _parameter;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParameterDisambiguationStarted)
@interface FLOWLINKSchemaFLOWLINKActionParametersUpdated : NSObject {
	id _parameters;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionParametersUpdated)
@interface FLOWLINKSchemaFLOWLINKActionPromptForValueContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionPromptForValueContext)
@interface FLOWLINKSchemaFLOWLINKActionPromptForValueEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionPromptForValueEnded)
@interface FLOWLINKSchemaFLOWLINKActionPromptForValueStarted : NSObject {
	id _parameter;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionPromptForValueStarted)
@interface FLOWLINKSchemaFLOWLINKActionTier1 : NSObject {
	id _appBundleId;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKActionTier1)
@interface FLOWLINKSchemaFLOWLINKAppShortcutFirstRunConfirmationContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKAppShortcutFirstRunConfirmationContext)
@interface FLOWLINKSchemaFLOWLINKAppShortcutFirstRunConfirmationEnded : NSObject {
	id _has;
	id _isUserResponseAffirmative;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKAppShortcutFirstRunConfirmationEnded)
@interface FLOWLINKSchemaFLOWLINKAppShortcutFirstRunConfirmationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKAppShortcutFirstRunConfirmationStarted)
@interface FLOWLINKSchemaFLOWLINKAppShortcutGeneralizedExecutionUsed : NSObject {
	id _appShortcutId;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKAppShortcutGeneralizedExecutionUsed)
@interface FLOWLINKSchemaFLOWLINKAutoShortcutTemplateUsed : NSObject {
	id _autoshortcutTemplate;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKAutoShortcutTemplateUsed)
@interface FLOWLINKSchemaFLOWLINKClientEvent : NSObject {
	id _actionConfirmationContext;
	id _actionConversionContext;
	id _actionExecutionContext;
	id _actionParameterConfirmationContext;
	id _actionParameterDisambiguationContext;
	id _actionParameterUpdated;
	id _actionPromptForValueContext;
	id _appShortcutFirstRunConfirmationContext;
	id _appShortcutGeneralizedExecutionUsed;
	id _autoShortcutTemplateUsed;
	id _entityDisambiguationContext;
	id _eventMetadata;
	id _linkActionContext;
	id _linkActionTier1;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKClientEvent)
@interface FLOWLINKSchemaFLOWLINKEntityDisambiguationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKEntityDisambiguationContext)
@interface FLOWLINKSchemaFLOWLINKEntityDisambiguationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKEntityDisambiguationEnded)
@interface FLOWLINKSchemaFLOWLINKEntityDisambiguationFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKEntityDisambiguationFailed)
@interface FLOWLINKSchemaFLOWLINKEntityDisambiguationStarted : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLINKEntityDisambiguationStarted)
@interface FLOWLINKSchemaFLOWLinkActionCancelled : NSObject {
	id _cancellationInitiator;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLinkActionCancelled)
@interface FLOWLINKSchemaFLOWLinkActionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLinkActionEnded)
@interface FLOWLINKSchemaFLOWLinkActionFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLinkActionFailed)
@interface FLOWLINKSchemaFLOWLinkActionStarted : NSObject {
	id _currentAction;
}
@end
STUBGEN_CLASS_IMPL(FLOWLINKSchemaFLOWLinkActionStarted)
@interface FLOWSchemaFLOWAppContext : NSObject {
	id _appResolutionType;
	id _appVersion;
	id _bundleId;
	id _has;
	id _isSmartEnoughAppSelectionUsed;
	id _protectedAppType;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWAppContext)
@interface FLOWSchemaFLOWAppleMusicVoicePreviewOfferNotShown : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWAppleMusicVoicePreviewOfferNotShown)
@interface FLOWSchemaFLOWBriefingContext : NSObject {
	id _briefingAttribute;
	id _enabledFeatures;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWBriefingContext)
@interface FLOWSchemaFLOWClientEvent : NSObject {
	id _appleMusicVoicePreviewOfferNotShown;
	id _eventMetadata;
	id _flowContactTier1;
	id _flowDomainExecutionContext;
	id _flowEntityContextTier1;
	id _flowStep;
	id _locationAccessPermissionPromptContext;
	id _mediaPlayerPlaybackContextTier1;
	id _mediaPlayerRadioStationContextTier1;
	id _pegasusContextTier1;
	id _smsAttachmentMetadataTier1;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWClientEvent)
@interface FLOWSchemaFLOWContact : NSObject {
	id _has;
	id _isRelationship;
	id _isUnnamedPhoneNumber;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWContact)
@interface FLOWSchemaFLOWContactTier1 : NSObject {
	id _contactName;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWContactTier1)
@interface FLOWSchemaFLOWCrossIntentRankerResponse : NSObject {
	id _crossDomainRankerScoreKeepers;
	id _crossIntentRankerScoreKeepers;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWCrossIntentRankerResponse)
@interface FLOWSchemaFLOWDomainContext : NSObject {
	id _briefingContext;
	id _homeAutomationContext;
	id _homeCommunicationContext;
	id _identityContext;
	id _informationPluginContext;
	id _mediaPlayerContext;
	id _notificationContext;
	id _pegasusContext;
	id _phoneCallContext;
	id _photosContext;
	id _safariContext;
	id _smsContext;
	id _voiceShortcutContext;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWDomainContext)
@interface FLOWSchemaFLOWDomainExecutionContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWDomainExecutionContext)
@interface FLOWSchemaFLOWDomainExecutionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWDomainExecutionEnded)
@interface FLOWSchemaFLOWDomainExecutionFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWDomainExecutionFailed)
@interface FLOWSchemaFLOWDomainExecutionMetadata : NSObject {
	id _domainExecutionAppIntentBundleID;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWDomainExecutionMetadata)
@interface FLOWSchemaFLOWDomainExecutionStarted : NSObject {
	id _domainExecutionMetadata;
	id _domainExecutionType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWDomainExecutionStarted)
@interface FLOWSchemaFLOWEntityContext : NSObject {
	id _has;
	id _linkId;
	id _numberOfEntitiesShown;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWEntityContext)
@interface FLOWSchemaFLOWEntityContextTier1 : NSObject {
	id _entitiesPresenteds;
	id _entitySelected;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWEntityContextTier1)
@interface FLOWSchemaFLOWEntityTier1 : NSObject {
	id _entityId;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWEntityTier1)
@interface FLOWSchemaFLOWEventMetadata : NSObject {
	id _flowId;
	id _requestId;
	id _resultCandidateId;
	id _subRequestId;
	id _taskId;
	id _trpId;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWEventMetadata)
@interface FLOWSchemaFLOWHomeAutomationCommand : NSObject {
	id _commandDuration;
	id _commandErrorReason;
	id _commandId;
	id _commandOutcome;
	id _commandType;
	id _has;
	id _homeAutomationRequests;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeAutomationCommand)
@interface FLOWSchemaFLOWHomeAutomationContext : NSObject {
	id _homeAutomationCommand;
	id _homeContext;
	id _homeKitServiceResponses;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeAutomationContext)
@interface FLOWSchemaFLOWHomeAutomationRequest : NSObject {
	id _has;
	id _homeAutomationRequestDuration;
	id _homeAutomationRequestErrorReasons;
	id _homeAutomationRequestId;
	id _homeAutomationRequestMetadata;
	id _homeAutomationRequestOutcome;
	id _homeAutomationRequestType;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeAutomationRequest)
@interface FLOWSchemaFLOWHomeAutomationRequestMetadata : NSObject {
	id _conditionType;
	id _fulfilledEntityCount;
	id _has;
	id _isHomeAutomationRequestAsynchronous;
	id _isIntentSelectionCacheHit;
	id _isRecurring;
	id _smallestTargetedContainer;
	id _targetAttribute;
	id _targetedEntityCount;
	id _targetedEntityTypes;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeAutomationRequestMetadata)
@interface FLOWSchemaFLOWHomeCommunicationContext : NSObject {
	id _has;
	id _homeContext;
	id _sendOrReplyContext;
	id _taskType;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeCommunicationContext)
@interface FLOWSchemaFLOWHomeCommunicationSendOrReply : NSObject {
	id _targetTypes;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeCommunicationSendOrReply)
@interface FLOWSchemaFLOWHomeContext : NSObject {
	id _appleTvCount;
	id _has;
	id _hasCurrentHome;
	id _homeCount;
	id _homePodCount;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeContext)
@interface FLOWSchemaFLOWHomeKitServiceResponse : NSObject {
	id _has;
	id _homeKitServiceType;
	id _numServicesCompleted;
	id _numServicesFailed;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWHomeKitServiceResponse)
@interface FLOWSchemaFLOWIdentityContext : NSObject {
	id _profileSwitchContext;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWIdentityContext)
@interface FLOWSchemaFLOWInformationPluginContext : NSObject {
	id _eventType;
	id _executedPegasusDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWInformationPluginContext)
@interface FLOWSchemaFLOWKGQAExecution : NSObject {
	id _attributes;
	id _has;
	id _isDisputedResponse;
	id _isWebExtractedFact;
	id _kgQAUsecase;
	id _nlgKey;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWKGQAExecution)
@interface FLOWSchemaFLOWKGQAExecutionTier1 : NSObject {
	id _answerId;
	id _primaryEntities;
	id _secondaryEntities;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWKGQAExecutionTier1)
@interface FLOWSchemaFLOWKeyboardUsageMetadata : NSObject {
	id _has;
	id _isEmojiUsed;
	id _levenshteinEditDistance;
	id _numCharsAdded;
	id _numCharsDeleted;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWKeyboardUsageMetadata)
@interface FLOWSchemaFLOWLanguageConfidence : NSObject {
	id _confidenceScore;
	id _has;
	id _languageCode;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLanguageConfidence)
@interface FLOWSchemaFLOWLanguageConfidenceArray : NSObject {
	id _languageConfidences;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLanguageConfidenceArray)
@interface FLOWSchemaFLOWLanguageConfidenceMatrix : NSObject {
	id _languageConfidenceArrays;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLanguageConfidenceMatrix)
@interface FLOWSchemaFLOWLocationAccessPermissionPromptContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLocationAccessPermissionPromptContext)
@interface FLOWSchemaFLOWLocationAccessPermissionPromptEnded : NSObject {
	id _has;
	id _isPreciseLocationResult;
	id _permissionStatusResult;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLocationAccessPermissionPromptEnded)
@interface FLOWSchemaFLOWLocationAccessPermissionPromptFailed : NSObject {
	id _failureReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLocationAccessPermissionPromptFailed)
@interface FLOWSchemaFLOWLocationAccessPermissionPromptStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWLocationAccessPermissionPromptStarted)
@interface FLOWSchemaFLOWMapsEntity : NSObject {
	id _addressId;
	id _mapsFeatureId;
	id _muid;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMapsEntity)
@interface FLOWSchemaFLOWMapsExecution : NSObject {
	id _has;
	id _isProxySearchResult;
	id _isSearchAlongRouteRequest;
	id _isSpellCorrected;
	id _mapsFeature;
	id _mapsQueryLabel;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMapsExecution)
@interface FLOWSchemaFLOWMapsExecutionTier1 : NSObject {
	id _mapsEntities;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMapsExecutionTier1)
@interface FLOWSchemaFLOWMediaPlayerContext : NSObject {
	id _activeSubscriptions;
	id _airPlayRouteSettingStatus;
	id _airPlaySuccessfullyPlayingDevicesCount;
	id _airPlayTargetedDevicesCount;
	id _appleMusicVoicePreviewOfferNotShown;
	id _appleMusicVoiceUserSubscriptionState;
	id _has;
	id _isAppleMusicVoiceEligible;
	id _isMusicSubscriber;
	id _isSiriForAirPlayRequest;
	id _isWholeHouseAudio;
	id _mediaPlayerPlaybackContext;
	id _mediaType;
	id _taskType;
	id _userPersona;
	id _wasOnScreenItemSelected;
	id _wholeHouseAudioDestinationContext;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerContext)
@interface FLOWSchemaFLOWMediaPlayerMediaItem : NSObject {
	id _artist;
	id _entityId;
	id _has;
	id _isAlternative;
	id _isNlsContainerResult;
	id _isNlsResult;
	id _mediaType;
	id _title;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerMediaItem)
@interface FLOWSchemaFLOWMediaPlayerPlaybackContext : NSObject {
	id _contentSource;
	id _endpoint;
	id _executionSource;
	id _has;
	id _linkId;
	id _playlistContext;
	id _radioStationContext;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerPlaybackContext)
@interface FLOWSchemaFLOWMediaPlayerPlaybackContextTier1 : NSObject {
	id _adamId;
	id _adamIdString;
	id _contentTitle;
	id _has;
	id _isNlsContainerResult;
	id _isNlsResult;
	id _linkId;
	id _searchResults;
	id _u2UsoGraph;
	id _u2UsoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerPlaybackContextTier1)
@interface FLOWSchemaFLOWMediaPlayerPlaylistContext : NSObject {
	id _has;
	id _playlistSubtype;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerPlaylistContext)
@interface FLOWSchemaFLOWMediaPlayerRadioStationContext : NSObject {
	id _has;
	id _linkId;
	id _radioStationSubtype;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerRadioStationContext)
@interface FLOWSchemaFLOWMediaPlayerRadioStationContextTier1 : NSObject {
	id _linkId;
	id _stationSeedName;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMediaPlayerRadioStationContextTier1)
@interface FLOWSchemaFLOWMessageTapback : NSObject {
	id _has;
	id _isGUITapback;
	id _isTapback;
	id _isTapbackRemoved;
	id _tapbackWasChanged;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWMessageTapback)
@interface FLOWSchemaFLOWNotificationContext : NSObject {
	id _has;
	id _isHighlight;
	id _isLongNotification;
	id _isSummarized;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWNotificationContext)
@interface FLOWSchemaFLOWPegasusContext : NSObject {
	id _crossIntentRankerResponse;
	id _has;
	id _intent;
	id _isHandOffExecution;
	id _kgQAExecution;
	id _linkId;
	id _mapsExecution;
	id _otherProviders;
	id _primaryProvider;
	id _productArea;
	id _sportsExecution;
	id _webAnswerExecution;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWPegasusContext)
@interface FLOWSchemaFLOWPegasusContextTier1 : NSObject {
	id _intentTier1;
	id _kgQAExecutionTier1;
	id _linkId;
	id _mapsExecutionTier1;
	id _sportsExecutionTier1;
	id _webAnswerExecutionTier1;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWPegasusContextTier1)
@interface FLOWSchemaFLOWPhoneCallContext : NSObject {
	id _contact;
	id _emergencyContext;
	id _has;
	id _isThirdPartyFaceTime;
	id _personTypes;
	id _phoneCallAppType;
	id _phoneCallType;
	id _recipientTypes;
	id _searchCallHistoryIntent;
	id _userPersona;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWPhoneCallContext)
@interface FLOWSchemaFLOWPhoneCallEmergencyContext : NSObject {
	id _emergencyCallType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWPhoneCallEmergencyContext)
@interface FLOWSchemaFLOWPhotosContext : NSObject {
	id _entityType;
	id _faceType;
	id _has;
	id _taskType;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWPhotosContext)
@interface FLOWSchemaFLOWPlatformContext : NSObject {
	id _entityContext;
	id _entityContextValue;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWPlatformContext)
@interface FLOWSchemaFLOWProfileSwitchContext : NSObject {
	id _has;
	id _profileSwitchByNameType;
	id _profileSwitchDurationInMs;
	id _profileSwitchFailureReason;
	id _profileSwitchMethod;
	id _profileSwitchOutcome;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWProfileSwitchContext)
@interface FLOWSchemaFLOWRichAttachmentIntelligenceFeatureUsage : NSObject {
	id _isReadingIntelligenceAttempteds;
	id _isReadingIntelligenceUseds;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWRichAttachmentIntelligenceFeatureUsage)
@interface FLOWSchemaFLOWSPORTSExecution : NSObject {
	id _has;
	id _isDisambiguation;
	id _isLiveScoreRequest;
	id _isMachineUtterance;
	id _isSnippetNextCardRequest;
	id _isSportsWatchFaceRequest;
	id _sportsUsecase;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSPORTSExecution)
@interface FLOWSchemaFLOWSafariContext : NSObject {
	id _has;
	id _taskType;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSafariContext)
@interface FLOWSchemaFLOWServerEvent : NSObject {
	id _eventMetadata;
	id _flowStep;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWServerEvent)
@interface FLOWSchemaFLOWSmsAttachmentMetadata : NSObject {
	id _has;
	id _linkId;
	id _smsAttachmentType;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSmsAttachmentMetadata)
@interface FLOWSchemaFLOWSmsAttachmentMetadataTier1 : NSObject {
	id _foregroundAppBundleId;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSmsAttachmentMetadataTier1)
@interface FLOWSchemaFLOWSmsAudioContext : NSObject {
	id _has;
	id _messageDurationMs;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSmsAudioContext)
@interface FLOWSchemaFLOWSmsContext : NSObject {
	id _appendingActionReadMessagesCount;
	id _audioContext;
	id _contact;
	id _emojiUsed;
	id _has;
	id _isGroupMessages;
	id _isLongMessage;
	id _isLongMessageLists;
	id _isMultiLinguals;
	id _isReadables;
	id _isReply;
	id _isSenderShortCode;
	id _isSenderShortCodeLists;
	id _isSummarized;
	id _keyboardUsed;
	id _languageConfidenceMatrix;
	id _messageDurationMs;
	id _messageDurationsInSeconds;
	id _messageType;
	id _personTypes;
	id _readMessageTypes;
	id _recipientTypes;
	id _richAttachmentIntelligenceFeatureUsage;
	id _summarySourceType;
	id _tapback;
	id _textContext;
	id _textMessageLength;
	id _userPersona;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSmsContext)
@interface FLOWSchemaFLOWSmsTextContentMetadata : NSObject {
	id _flowKeyboardUsageMetadata;
	id _has;
	id _isPayloadMultilingual;
	id _isPunctuationUsed;
	id _messageCharLength;
	id _messageWordLength;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSmsTextContentMetadata)
@interface FLOWSchemaFLOWSmsTextContext : NSObject {
	id _smsAttachmentMetadata;
	id _smsTextContentMetadata;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSmsTextContext)
@interface FLOWSchemaFLOWSportsExecutionTier1 : NSObject {
	id _athleteEntities;
	id _eventEntities;
	id _leagues;
	id _sportNames;
	id _teamEntities;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWSportsExecutionTier1)
@interface FLOWSchemaFLOWState : NSObject {
	id _currentTaskName;
	id _currentTaskType;
	id _flowStateReason;
	id _flowStateReasonDescription;
	id _flowStateType;
	id _has;
	id _resolvedSlotName;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWState)
@interface FLOWSchemaFLOWStateReason : NSObject {
	id _has;
	id _statusReason;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWStateReason)
@interface FLOWSchemaFLOWStep : NSObject {
	id _appContext;
	id _domainContexts;
	id _flowState;
	id _has;
	id _platformContexts;
	id _platformRelatedContext;
	id _sequenceNum;
	id _timestampMs;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWStep)
@interface FLOWSchemaFLOWTextMessageLength : NSObject {
	id _has;
	id _messageCharLength;
	id _messageWordLength;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWTextMessageLength)
@interface FLOWSchemaFLOWVoiceShortcutAction : NSObject {
	id _appId;
	id _intentCategory;
	id _intentNLDomain;
	id _intentName;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWVoiceShortcutAction)
@interface FLOWSchemaFLOWVoiceShortcutContext : NSObject {
	id _voiceShortcutActions;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWVoiceShortcutContext)
@interface FLOWSchemaFLOWWebAnswerExecution : NSObject {
	id _allowListType;
	id _answerClass;
	id _answerType;
	id _fuzzyMatchType;
	id _has;
	id _quality;
	id _subDomain;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWWebAnswerExecution)
@interface FLOWSchemaFLOWWebAnswerExecutionTier1 : NSObject {
	id _answerId;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWWebAnswerExecutionTier1)
@interface FLOWSchemaFLOWholeHouseAudioDestinationContext : NSObject {
	id _deviceSuccessCount;
	id _eligibleDeviceCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLOWSchemaFLOWholeHouseAudioDestinationContext)
@interface FLSchemaFLActionEvaluationContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLActionEvaluationContext)
@interface FLSchemaFLActionEvaluationEnded : NSObject {
	id _actionStatementId;
	id _candidateEvaluations;
	id _evaluationType;
	id _has;
	id _ifSessionId;
	id _taskEvaluation;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLActionEvaluationEnded)
@interface FLSchemaFLActionEvaluationFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLActionEvaluationFailed)
@interface FLSchemaFLActionEvaluationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLActionEvaluationStarted)
@interface FLSchemaFLCandidateCategory : NSObject {
	id _parameter;
	id _tool;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLCandidateCategory)
@interface FLSchemaFLCandidateEvaluation : NSObject {
	id _candidateCategory;
	id _candidateIdentifier;
	id _has;
	id _outcome;
	id _resolution;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLCandidateEvaluation)
@interface FLSchemaFLCandidateIdentifier : NSObject {
	id _candidateId;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLCandidateIdentifier)
@interface FLSchemaFLCandidateInteraction : NSObject {
	id _alignment;
	id _has;
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLCandidateInteraction)
@interface FLSchemaFLClientEvent : NSObject {
	id _donationContext;
	id _evaluationContext;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLClientEvent)
@interface FLSchemaFLClientEventMetadata : NSObject {
	id _flId;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLClientEventMetadata)
@interface FLSchemaFLInteractionDonationContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLInteractionDonationContext)
@interface FLSchemaFLInteractionDonationEnded : NSObject {
	id _absoluteTime;
	id _actionStatementId;
	id _candidates;
	id _donationTime;
	id _donationTrigger;
	id _has;
	id _ifSessionId;
	id _tuple;
	id _wasTupleDonated;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLInteractionDonationEnded)
@interface FLSchemaFLInteractionDonationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLInteractionDonationStarted)
@interface FLSchemaFLParameterCandidateCategory : NSObject {
	id _parameterNameId;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLParameterCandidateCategory)
@interface FLSchemaFLTaskEvaluation : NSObject {
	id _actionResolutionState;
	id _evaluationNodes;
	id _has;
	id _taskOutcome;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLTaskEvaluation)
@interface FLSchemaFLTaskEvaluationNode : NSObject {
	id _evaluator;
	id _has;
	id _result;
	id _sources;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLTaskEvaluationNode)
@interface FLSchemaFLTaskOutcome : NSObject {
	id _has;
	id _promptStatus;
	id _taskStatus;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLTaskOutcome)
@interface FLSchemaFLToolCandidateCategory : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLToolCandidateCategory)
@interface FLSchemaFLTupleInteraction : NSObject {
	id _alignment;
	id _has;
	id _identifiers;
}
@end
STUBGEN_CLASS_IMPL(FLSchemaFLTupleInteraction)
@interface GATSchemaGATClientEvent : NSObject {
	id _confirmationSnippet;
	id _confirmationSnippetPresented;
	id _confirmationSnippetUserAction;
	id _confirmationSnippetUserActioned;
	id _createSessionContext;
	id _eventMetadata;
	id _generativeRequestContext;
	id _imageResizingContext;
	id _loadScreenContentContext;
	id _modelAgentCaptured;
	id _notForMeResponseReturned;
	id _registerMediaContext;
	id _requestContext;
	id _responseMetadataCaptured;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATClientEvent)
@interface GATSchemaGATClientEventMetadata : NSObject {
	id _gatId;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATClientEventMetadata)
@interface GATSchemaGATConfirmationSnippetPresented : NSObject {
	id _confirmationDialogName;
	id _has;
	id _requestedAgent;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATConfirmationSnippetPresented)
@interface GATSchemaGATConfirmationSnippetUserActionEvent : NSObject {
	id _has;
	id _outcome;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATConfirmationSnippetUserActionEvent)
@interface GATSchemaGATConfirmationSnippetUserActioned : NSObject {
	id _has;
	id _outcome;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATConfirmationSnippetUserActioned)
@interface GATSchemaGATCreateSessionContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATCreateSessionContext)
@interface GATSchemaGATCreateSessionEventEnded : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATCreateSessionEventEnded)
@interface GATSchemaGATCreateSessionEventFailed : NSObject {
	id _error;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATCreateSessionEventFailed)
@interface GATSchemaGATCreateSessionEventStarted : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATCreateSessionEventStarted)
@interface GATSchemaGATError : NSObject {
	id _code;
	id _domain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATError)
@interface GATSchemaGATFileMetadata : NSObject {
	id _has;
	id _sizeInKB;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATFileMetadata)
@interface GATSchemaGATGenerativeRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATGenerativeRequestContext)
@interface GATSchemaGATGenerativeRequestEventEnded : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATGenerativeRequestEventEnded)
@interface GATSchemaGATGenerativeRequestEventFailed : NSObject {
	id _error;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATGenerativeRequestEventFailed)
@interface GATSchemaGATGenerativeRequestEventStarted : NSObject {
	id _genAIAgentUsed;
	id _has;
	id _llmAgentName;
	id _mediaQAUseCase;
	id _usecase;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATGenerativeRequestEventStarted)
@interface GATSchemaGATImageMetadata : NSObject {
	id _has;
	id _sizeInKB;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATImageMetadata)
@interface GATSchemaGATImageResizingContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATImageResizingContext)
@interface GATSchemaGATImageResizingEventEnded : NSObject {
	id _has;
	id _processedMediaSizeInKBs;
	id _processedMediaType;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATImageResizingEventEnded)
@interface GATSchemaGATImageResizingEventFailed : NSObject {
	id _error;
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATImageResizingEventFailed)
@interface GATSchemaGATImageResizingEventStarted : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATImageResizingEventStarted)
@interface GATSchemaGATLoadScreenContentContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATLoadScreenContentContext)
@interface GATSchemaGATLoadScreenContentEventEnded : NSObject {
	id _has;
	id _originalMediaSizeInKBs;
	id _originalMediaType;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATLoadScreenContentEventEnded)
@interface GATSchemaGATLoadScreenContentEventFailed : NSObject {
	id _error;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATLoadScreenContentEventFailed)
@interface GATSchemaGATLoadScreenContentEventStarted : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATLoadScreenContentEventStarted)
@interface GATSchemaGATModelAgentCaptured : NSObject {
	id _has;
	id _requestedAgent;
	id _settingsAgent;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATModelAgentCaptured)
@interface GATSchemaGATNotForMeResponseReturned : NSObject {
	id _has;
	id _isUtteranceRewritten;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATNotForMeResponseReturned)
@interface GATSchemaGATPnRMetrics : NSObject {
	id _fileCount;
	id _generativeRequestDurationInSeconds;
	id _generativeResultCharactersCount;
	id _has;
	id _imageCount;
	id _imageResizingDurationInSeconds;
	id _imageResizingRateKBsPerSecond;
	id _loadScreenContentDurationInSeconds;
	id _loadScreenContentRateKBsPerSecond;
	id _registerMediaDurationInSeconds;
	id _registerMediaRateKBsPerSecond;
	id _startSiriSessionDurationInSeconds;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATPnRMetrics)
@interface GATSchemaGATPresentConfirmationSnippetEvent : NSObject {
	id _confirmationDialogName;
	id _has;
	id _requestedAgent;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATPresentConfirmationSnippetEvent)
@interface GATSchemaGATRegisterMediaContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRegisterMediaContext)
@interface GATSchemaGATRegisterMediaEventEnded : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRegisterMediaEventEnded)
@interface GATSchemaGATRegisterMediaEventFailed : NSObject {
	id _error;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRegisterMediaEventFailed)
@interface GATSchemaGATRegisterMediaEventStarted : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRegisterMediaEventStarted)
@interface GATSchemaGATRequestCanceled : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRequestCanceled)
@interface GATSchemaGATRequestContext : NSObject {
	id _canceled;
	id _ended;
	id _failed;
	id _handoff;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRequestContext)
@interface GATSchemaGATRequestEnded : NSObject {
	id _perfMetrics;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRequestEnded)
@interface GATSchemaGATRequestFailed : NSObject {
	id _error;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRequestFailed)
@interface GATSchemaGATRequestHandoff : NSObject {
	id _exist;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRequestHandoff)
@interface GATSchemaGATRequestStarted : NSObject {
	id _appIntentName;
	id _clientTraceId;
	id _has;
	id _isConfirmationPromptSettingEnabled;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRequestStarted)
@interface GATSchemaGATRichFormatResponseMetadataCaptured : NSObject {
	id _responseSegments;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRichFormatResponseMetadataCaptured)
@interface GATSchemaGATRichFormatResponseSegment : NSObject {
	id _file;
	id _has;
	id _image;
	id _mediaType;
	id _mimeType;
	id _text;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATRichFormatResponseSegment)
@interface GATSchemaGATTextMetadata : NSObject {
	id _characterCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GATSchemaGATTextMetadata)
@interface GMSSchemaGMSClientEvent : NSObject {
	id _eventMetadata;
	id _gmsModelRequestContext;
	id _gmsPrivateCloudMetricsReceived;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSClientEvent)
@interface GMSSchemaGMSClientEventMetadata : NSObject {
	id _gmsId;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSClientEventMetadata)
@interface GMSSchemaGMSModelRequestContext : NSObject {
	id _ended;
	id _failed;
	id _started;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSModelRequestContext)
@interface GMSSchemaGMSModelRequestEnded : NSObject {
	id _has;
	id _imageCount;
	id _imagePerSecond;
	id _kbPerSecond;
	id _responseCharactersCount;
	id _responseKbCount;
	id _responseTimeInMilliseconds;
	id _responseTokensCount;
	id _timeToFirstTokenInSeconds;
	id _timeToLastTokenInSeconds;
	id _tokensPerSecond;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSModelRequestEnded)
@interface GMSSchemaGMSModelRequestFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _errorDomainString;
	id _gmsErrorCode;
	id _has;
	id _openAIErrorCode;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSModelRequestFailed)
@interface GMSSchemaGMSModelRequestStarted : NSObject {
	id _accountType;
	id _clientTraceId;
	id _configVersion;
	id _executorTraceID;
	id _externalPartner;
	id _genAIAgentUsed;
	id _gmsClientRequestIdentifier;
	id _has;
	id _isUserSignedIn;
	id _isWebSearchUsed;
	id _modelLocation;
	id _modelName;
	id _modelParty;
	id _modelVersion;
	id _promptVersion;
	id _useCase;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSModelRequestStarted)
@interface GMSSchemaGMSPrivateCloudMetrics : NSObject {
	id _extendLatencyMillis;
	id _gmsPrivateCloudSpeculativeDecodingMetrics;
	id _has;
	id _inputTokensCount;
	id _outputTokensCount;
	id _timeToFirstTokenMillis;
	id _tokenRate;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSPrivateCloudMetrics)
@interface GMSSchemaGMSPrivateCloudMetricsReceived : NSObject {
	id _clientTraceId;
	id _gmsCaller;
	id _gmsPrivateCloudMetrics;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSPrivateCloudMetricsReceived)
@interface GMSSchemaGMSPrivateCloudSpeculativeDecodingMetrics : NSObject {
	id _draftModelInferenceCallCount;
	id _draftModelTotalInferenceLatencyMillis;
	id _draftOutputTokenCount;
	id _draftSteps;
	id _has;
	id _speculativeDecodingAcceptanceRate;
	id _targetModelInferenceCallCount;
	id _targetModelTotalInferenceLatencyMillis;
	id _targetOutputTokenCount;
}
@end
STUBGEN_CLASS_IMPL(GMSSchemaGMSPrivateCloudSpeculativeDecodingMetrics)
@interface GRPSchemaGroupedMessagesClientEvent : NSObject {
	id _groupedBy;
	id _orderedMessages;
	id _producerMetadata;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaGroupedMessagesClientEvent)
@interface GRPSchemaGroupedMessagesGrouping : NSObject {
	id _clockIdentifier;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaGroupedMessagesGrouping)
@interface GRPSchemaGroupedMessagesServerEvent : NSObject {
	id _anyEvents;
	id _orderedAnyEvents;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaGroupedMessagesServerEvent)
@interface GRPSchemaOrderedMessage : NSObject {
	id _has;
	id _logicalEventTimestampInNs;
	id _siriEventTypeUnion;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaOrderedMessage)
@interface GRPSchemaProducerMetadata : NSObject {
	id _trialExperiment;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaProducerMetadata)
@interface GRPSchemaSiriEventTypeUnion : NSObject {
	id _ancClientEvent;
	id _asrClientEvent;
	id _caarClientEvent;
	id _camClientEvent;
	id _cdaClientEvent;
	id _clpClientEvent;
	id _cnvClientEvent;
	id _dimClientEvent;
	id _dodmlClientEvent;
	id _expSearchClientEvent;
	id _expSiriClientEvent;
	id _flowClientEvent;
	id _flowLinkClientEvent;
	id _gradingOptInStateChange;
	id _halClientEvent;
	id _homeClientEvent;
	id _homeKitClientEvent;
	id _ihClientEvent;
	id _inferenceClientEvent;
	id _lrClientEvent;
	id _mhClientEvent;
	id _mwtClientEvent;
	id _netClientEvent;
	id _nlxClientEvent;
	id _optInClientEvent;
	id _optinStatePropagationEvent;
	id _orchClientEvent;
	id _petUploadEvent;
	id _plusClientEvent;
	id _pommmesClientEvent;
	id _provisionalEvent;
	id _requestLinkEvent;
	id _rfClientEvent;
	id _rfgClientEvent;
	id _rrClientEvent;
	id _rssClientEvent;
	id _sadClientEvent;
	id _scClientEvent;
	id _sicClientEvent;
	id _siriSetupClientEvent;
	id _srstClientEvent;
	id _sugClientEvent;
	id _testExecutionEvent;
	id _ttsClientEvent;
	id _ueiClientEvent;
	id _uspClientEvent;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaSiriEventTypeUnion)
@interface GRPSchemaTrialExperimentIdentifiers : NSObject {
	id _deploymentId;
	id _experimentId;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(GRPSchemaTrialExperimentIdentifiers)
@interface GRRSchemaGRRClientEvent : NSObject {
	id _eventMetadata;
	id _featureExtractionContext;
	id _hypothesisRankingContext;
	id _systemErrorOccurred;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRClientEvent)
@interface GRRSchemaGRRClientEventMetadata : NSObject {
	id _grrId;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRClientEventMetadata)
@interface GRRSchemaGRRFeature : NSObject {
	id _applicationsInForeground;
	id _asrRank;
	id _canResolveContactByRelationship;
	id _configuredSiriLanguage;
	id _contactHasRequestedAddressDetail;
	id _contactMatchConfidence;
	id _deviceIsPlayingAudio;
	id _inputOrigin;
	id _isActiveAlarmPresent;
	id _isActiveAppointmentPresent;
	id _isAnnounceEnabled;
	id _isAppInstalled;
	id _isAppMatchPresent;
	id _isAppRunning;
	id _isArtistPresent;
	id _isAudioPlaying;
	id _isContactNameResolved;
	id _isEmailAvailable;
	id _isFollowUp;
	id _isMediaItemEntityPresent;
	id _isMessagingPossible;
	id _isMessagingPossibleForSendMessageIntent;
	id _isPhoneCallPossible;
	id _isPhoneCallPossibleForPhoneCallIntent;
	id _isPhoneNumberAvailable;
	id _isPhoneNumberContactResolvable;
	id _isPreviousTurnSendEmptyMessage;
	id _isSettingOn;
	id _isTimerActive;
	id _isVideoPlaying;
	id _numberOfContactsResolved;
	id _previousFlowDomain;
	id _requestTimeBeginMs;
	id _sharingAppActive;
	id _sharingEntityPresent;
	id _sharingRecipientPresent;
	id _smsAttachmentExists;
	id _smsAttributeRecipientExists;
	id _smsAttributeSenderExists;
	id _smsPhoneNumberMentioned;
	id _smsTextPayloadExists;
	id _timeSinceLastValidRequestMs;
	id _topTopics;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRFeature)
@interface GRRSchemaGRRFeatureExtracted : NSObject {
	id _featureNames;
	id _features;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRFeatureExtracted)
@interface GRRSchemaGRRFeatureExtractionContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRFeatureExtractionContext)
@interface GRRSchemaGRRFeatureExtractionStarted : NSObject {
	id _source;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRFeatureExtractionStarted)
@interface GRRSchemaGRRFeatureFlag : NSObject {
	id _featureFlagKey;
	id _has;
	id _isEnabled;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRFeatureFlag)
@interface GRRSchemaGRRHypothesisRanked : NSObject {
	id _rankings;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRHypothesisRanked)
@interface GRRSchemaGRRHypothesisRankingContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRHypothesisRankingContext)
@interface GRRSchemaGRRHypothesisRankingStarted : NSObject {
	id _assetVersion;
	id _featureFlags;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRHypothesisRankingStarted)
@interface GRRSchemaGRRRanking : NSObject {
	id _has;
	id _parseId;
	id _parseType;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRRanking)
@interface GRRSchemaGRRSource : NSObject {
	id _has;
	id _sourceId;
	id _sourceType;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRSource)
@interface GRRSchemaGRRStringList : NSObject {
	id _stringNames;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRStringList)
@interface GRRSchemaGRRSystemErrorOccurred : NSObject {
	id _errorCode;
	id _errorMessage;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(GRRSchemaGRRSystemErrorOccurred)
@interface HALSchemaHALAlarmContext : NSObject {
	id _has;
	id _timeSinceAlarmFiredInSeconds;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALAlarmContext)
@interface HALSchemaHALClientEvent : NSObject {
	id _companionDeviceCommunicationContext;
	id _companionDeviceDiscoveryContext;
	id _contextCollectorFetchContext;
	id _crossDeviceCommandContext;
	id _eventMetadata;
	id _forceFetchContext;
	id _localFetchContext;
	id _nearbyPersonalDevicesReported;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALClientEvent)
@interface HALSchemaHALClientEventMetadata : NSObject {
	id _halId;
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALClientEventMetadata)
@interface HALSchemaHALCompanionDeviceCommunicationContext : NSObject {
	id _ended;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCompanionDeviceCommunicationContext)
@interface HALSchemaHALCompanionDeviceCommunicationEnded : NSObject {
	id _connectionType;
	id _didConnectionTimeOut;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCompanionDeviceCommunicationEnded)
@interface HALSchemaHALCompanionDeviceDiscoveryContext : NSObject {
	id _ended;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCompanionDeviceDiscoveryContext)
@interface HALSchemaHALCompanionDeviceDiscoveryEnded : NSObject {
	id _deviceProximity;
	id _discoveryType;
	id _has;
	id _hasNullPeerIdentityServicesId;
	id _hasOtheriOSActiveDevices;
	id _isMeDevice;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCompanionDeviceDiscoveryEnded)
@interface HALSchemaHALContextCollectorFetchContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALContextCollectorFetchContext)
@interface HALSchemaHALContextCollectorFetchEnded : NSObject {
	id _has;
	id _numDeviceContextsFetched;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALContextCollectorFetchEnded)
@interface HALSchemaHALContextCollectorFetchFailed : NSObject {
	id _failureReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALContextCollectorFetchFailed)
@interface HALSchemaHALContextCollectorFetchStarted : NSObject {
	id _has;
	id _isContextCollectorLocal;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALContextCollectorFetchStarted)
@interface HALSchemaHALCrossDeviceCommandExecutionContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCrossDeviceCommandExecutionContext)
@interface HALSchemaHALCrossDeviceCommandExecutionEnded : NSObject {
	id _action;
	id _actionResult;
	id _has;
	id _homeKitTarget;
	id _selecteds;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCrossDeviceCommandExecutionEnded)
@interface HALSchemaHALCrossDeviceCommandExecutionFailed : NSObject {
	id _action;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCrossDeviceCommandExecutionFailed)
@interface HALSchemaHALCrossDeviceCommandExecutionStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALCrossDeviceCommandExecutionStarted)
@interface HALSchemaHALDevice : NSObject {
	id _alarmContext;
	id _deviceFamily;
	id _deviceProximity;
	id _has;
	id _mediaPlayerContext;
	id _powerState;
	id _siriInputLocale;
	id _systemBuild;
	id _timerContext;
	id _voiceTriggerContext;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALDevice)
@interface HALSchemaHALForceFetchContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALForceFetchContext)
@interface HALSchemaHALForceFetchEnded : NSObject {
	id _has;
	id _numDeviceContextsFetched;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALForceFetchEnded)
@interface HALSchemaHALForceFetchFailed : NSObject {
	id _failureReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALForceFetchFailed)
@interface HALSchemaHALForceFetchStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALForceFetchStarted)
@interface HALSchemaHALLocalFetchContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALLocalFetchContext)
@interface HALSchemaHALLocalFetchEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALLocalFetchEnded)
@interface HALSchemaHALLocalFetchFailed : NSObject {
	id _failureReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALLocalFetchFailed)
@interface HALSchemaHALLocalFetchStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALLocalFetchStarted)
@interface HALSchemaHALMediaPlayerContext : NSObject {
	id _has;
	id _state;
	id _timeSinceLastMediaPlaybackInSeconds;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALMediaPlayerContext)
@interface HALSchemaHALNearbyPersonalDevicesReported : NSObject {
	id _has;
	id _iMacCount;
	id _iPadCount;
	id _iPhoneCount;
	id _macBookCount;
	id _macStudioCount;
	id _watchCount;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALNearbyPersonalDevicesReported)
@interface HALSchemaHALTimerContext : NSObject {
	id _has;
	id _timeSinceTimerFiredInSeconds;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALTimerContext)
@interface HALSchemaHALVoiceTriggerContext : NSObject {
	id _has;
	id _timeSinceVoiceTriggerHeardInSeconds;
}
@end
STUBGEN_CLASS_IMPL(HALSchemaHALVoiceTriggerContext)
@interface HOMESchemaHOMEAssistantDeviceBirthday : NSObject {
	id _has;
	id _month;
	id _year;
}
@end
STUBGEN_CLASS_IMPL(HOMESchemaHOMEAssistantDeviceBirthday)
@interface HOMESchemaHOMEAssistantInfoReported : NSObject {
	id _hashedHomeId;
}
@end
STUBGEN_CLASS_IMPL(HOMESchemaHOMEAssistantInfoReported)
@interface HOMESchemaHOMEClientEvent : NSObject {
	id _assistantDeviceBirthday;
	id _assistantInfoReported;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(HOMESchemaHOMEClientEvent)
@interface HOMESchemaHOMEClientEventMetadata : NSObject {
	id _homeComponentId;
}
@end
STUBGEN_CLASS_IMPL(HOMESchemaHOMEClientEventMetadata)
@interface HomeKitSchemaHKAccessoryOperationReported : NSObject {
	id _accessoryCategory;
	id _communicationProtocol;
	id _consecutiveFailureCount;
	id _finalErrorCode;
	id _finalErrorDomain;
	id _has;
	id _operationType;
	id _residentFirstDuration;
	id _residentFirstErrorCode;
	id _residentFirstErrorDomain;
	id _sharedMetricsId;
	id _totalDuration;
	id _transportType;
	id _wasCached;
	id _wasLocal;
	id _wasRapportSlow;
	id _wasRemoteAccessAllowed;
	id _wasResidentFirstEnabled;
}
@end
STUBGEN_CLASS_IMPL(HomeKitSchemaHKAccessoryOperationReported)
@interface HomeKitSchemaHKAudioTopologyReported : NSObject {
	id _audioTopology;
	id _has;
	id _isLeader;
}
@end
STUBGEN_CLASS_IMPL(HomeKitSchemaHKAudioTopologyReported)
@interface HomeKitSchemaHKClientEvent : NSObject {
	id _audioTopologyReported;
	id _eventMetadata;
	id _homeKitAccessoryOperationReported;
}
@end
STUBGEN_CLASS_IMPL(HomeKitSchemaHKClientEvent)
@interface HomeKitSchemaHomeKitEventMetadata : NSObject {
	id _hkId;
}
@end
STUBGEN_CLASS_IMPL(HomeKitSchemaHomeKitEventMetadata)
@interface IASchemaIAClientEvent : NSObject {
	id _eventMetadata;
	id _siriMissEvaluationContext;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIAClientEvent)
@interface IASchemaIAClientEventMetadata : NSObject {
	id _iaId;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIAClientEventMetadata)
@interface IASchemaIASiriMissEvaluationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIASiriMissEvaluationContext)
@interface IASchemaIASiriMissEvaluationEnded : NSObject {
	id _has;
	id _isSiriMiss;
	id _voiceTriggerSummary;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIASiriMissEvaluationEnded)
@interface IASchemaIASiriMissEvaluationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIASiriMissEvaluationFailed)
@interface IASchemaIASiriMissEvaluationStarted : NSObject {
	id _assetVersion;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIASiriMissEvaluationStarted)
@interface IASchemaIAVoiceTriggerEventSummary : NSObject {
	id _firstPassDetectionTimestampInSec;
	id _firstPassPeakScoreHS;
	id _firstPassPeakScoreJS;
	id _has;
	id _hasAppIntentEvent;
	id _hasAppLaunchEvent;
	id _hasDeviceUnlockEvent;
	id _hasNextRejection;
	id _hasNextTurn;
	id _hasTextInputEvent;
	id _invocationTypeId;
	id _isNextTurnValid;
	id _mitigationScore;
	id _mitigationScoreThreshold;
	id _nextTurnId;
	id _nextTurnInvocationSource;
	id _repetitionSimilarityScore;
	id _tdSpeakerRecognizerCombinedScore;
	id _tdSpeakerRecognizerCombinedThreshold;
	id _timeDeltaToAppIntentEventInSec;
	id _timeDeltaToAppLaunchInSec;
	id _timeDeltaToDeviceUnlockInSec;
	id _timeDeltaToNextRejectionInSec;
	id _timeDeltaToNextTurnInSec;
	id _timeDeltaToTextInputInSec;
	id _triggerScoreHS;
	id _triggerScoreHSThreshold;
	id _triggerScoreJS;
	id _triggerScoreJSThreshold;
	id _userActionTimeThreshold;
	id _voiceTriggerConfigVersion;
}
@end
STUBGEN_CLASS_IMPL(IASchemaIAVoiceTriggerEventSummary)
@interface IDENTITYSchemaIDENTITYAskUserForDisambiguationDecisionReported : NSObject {
	id _has;
	id _isUserDisambiguationSkipped;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYAskUserForDisambiguationDecisionReported)
@interface IDENTITYSchemaIDENTITYClientEvent : NSObject {
	id _entityKitRequestContext;
	id _eventMetadata;
	id _firstIdentityReceived;
	id _firstVoiceIdSubmitted;
	id _resultCandidateReceived;
	id _scoreCardsGenerated;
	id _userDisambiguationDecisionReported;
	id _userPresenceSourceCaptured;
	id _usersPresencesCaptured;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYClientEvent)
@interface IDENTITYSchemaIDENTITYClientEventMetadata : NSObject {
	id _identityId;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYClientEventMetadata)
@interface IDENTITYSchemaIDENTITYFirstIdentityReceived : NSObject {
	id _identityScoreCard;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYFirstIdentityReceived)
@interface IDENTITYSchemaIDENTITYFirstVoiceObservationSubmitted : NSObject {
	id _voiceScoreCard;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYFirstVoiceObservationSubmitted)
@interface IDENTITYSchemaIDENTITYIDScoreCard : NSObject {
	id _classification;
	id _has;
	id _identityScores;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYIDScoreCard)
@interface IDENTITYSchemaIDENTITYIdentityRequestContext : NSObject {
	id _failed;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYIdentityRequestContext)
@interface IDENTITYSchemaIDENTITYIdentityRequestFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYIdentityRequestFailed)
@interface IDENTITYSchemaIDENTITYResultCandidateReceived : NSObject {
	id _has;
	id _identityScoreCard;
	id _isSelected;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYResultCandidateReceived)
@interface IDENTITYSchemaIDENTITYScoreCardsGenerated : NSObject {
	id _identityScoreCard;
	id _voiceScoreCard;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYScoreCardsGenerated)
@interface IDENTITYSchemaIDENTITYScoreTuple : NSObject {
	id _confidenceScore;
	id _has;
	id _loggableSharedUserId;
	id _userEphemeralId;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYScoreTuple)
@interface IDENTITYSchemaIDENTITYUserPresenceMetadata : NSObject {
	id _has;
	id _loggableMultiUserSharedUserId;
	id _userEphemeralId;
	id _userLocation;
	id _userLocationSource;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYUserPresenceMetadata)
@interface IDENTITYSchemaIDENTITYUserPresenceSourceCaptured : NSObject {
	id _has;
	id _userPresenceSource;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYUserPresenceSourceCaptured)
@interface IDENTITYSchemaIDENTITYUsersPresencesCaptured : NSObject {
	id _usersPresences;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYUsersPresencesCaptured)
@interface IDENTITYSchemaIDENTITYVoiceScoreCard : NSObject {
	id _classification;
	id _has;
	id _identityScores;
}
@end
STUBGEN_CLASS_IMPL(IDENTITYSchemaIDENTITYVoiceScoreCard)
@interface IFPlatformRequestSchemaIFPlanCycleGenerated : NSObject {
	id _planCycleId;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlanCycleGenerated)
@interface IFPlatformRequestSchemaIFPlatformRequestClientEvent : NSObject {
	id _eventMetadata;
	id _ifPlanCycleGenerated;
	id _ifPlatformRequestContext;
	id _ifPlatformRequestInvoked;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestClientEvent)
@interface IFPlatformRequestSchemaIFPlatformRequestClientEventMetadata : NSObject {
	id _has;
	id _ifRequestId;
	id _postingSpanId;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestClientEventMetadata)
@interface IFPlatformRequestSchemaIFPlatformRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestContext)
@interface IFPlatformRequestSchemaIFPlatformRequestEnded : NSObject {
	id _handledError;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestEnded)
@interface IFPlatformRequestSchemaIFPlatformRequestFailed : NSObject {
	id _criticalError;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestFailed)
@interface IFPlatformRequestSchemaIFPlatformRequestInvoked : NSObject {
	id _clientTraceId;
	id _ifSessionId;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestInvoked)
@interface IFPlatformRequestSchemaIFPlatformRequestStarted : NSObject {
	id _has;
	id _ifPlatformRequestTarget;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformRequestSchemaIFPlatformRequestStarted)
@interface IFPlatformSchemaIFPlatformClientEvent : NSObject {
	id _eventMetadata;
	id _ifPlatformTargetContext;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformSchemaIFPlatformClientEvent)
@interface IFPlatformSchemaIFPlatformClientEventMetadata : NSObject {
	id _has;
	id _ifSessionId;
	id _postingSpanId;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformSchemaIFPlatformClientEventMetadata)
@interface IFPlatformSchemaIFPlatformTargetContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformSchemaIFPlatformTargetContext)
@interface IFPlatformSchemaIFPlatformTargetEnded : NSObject {
	id _handledError;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformSchemaIFPlatformTargetEnded)
@interface IFPlatformSchemaIFPlatformTargetFailed : NSObject {
	id _criticalError;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformSchemaIFPlatformTargetFailed)
@interface IFPlatformSchemaIFPlatformTargetStarted : NSObject {
	id _has;
	id _ifPlatformTarget;
}
@end
STUBGEN_CLASS_IMPL(IFPlatformSchemaIFPlatformTargetStarted)
@interface IFTSchemaASTExprContinuePlanningVariant : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTExprContinuePlanningVariant)
@interface IFTSchemaASTFlatExprCallVariant : NSObject {
	id _exists;
	id _has;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprCallVariant)
@interface IFTSchemaASTFlatExprCancelVariant : NSObject {
	id _exists;
	id _has;
	id _rawEventId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprCancelVariant)
@interface IFTSchemaASTFlatExprConfirmVariant : NSObject {
	id _exists;
	id _has;
	id _rawEventId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprConfirmVariant)
@interface IFTSchemaASTFlatExprDotVariant : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprDotVariant)
@interface IFTSchemaASTFlatExprIndexVariant : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprIndexVariant)
@interface IFTSchemaASTFlatExprInfixVariant : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprInfixVariant)
@interface IFTSchemaASTFlatExprPickOneVariant : NSObject {
	id _exists;
	id _has;
	id _rawEventId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprPickOneVariant)
@interface IFTSchemaASTFlatExprPickVariant : NSObject {
	id _exists;
	id _has;
	id _pickType;
	id _rawEventId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprPickVariant)
@interface IFTSchemaASTFlatExprPrefixVariant : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprPrefixVariant)
@interface IFTSchemaASTFlatExprRejectVariant : NSObject {
	id _exists;
	id _has;
	id _rawEventId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprRejectVariant)
@interface IFTSchemaASTFlatExprResolveToolVariant : NSObject {
	id _exists;
	id _has;
	id _toolIds;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprResolveToolVariant)
@interface IFTSchemaASTFlatExprSayVariant : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprSayVariant)
@interface IFTSchemaASTFlatExprSearchVariant : NSObject {
	id _exists;
	id _has;
	id _isLowConfidenceKnowledge;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprSearchVariant)
@interface IFTSchemaASTFlatExprSearchVariantTier1 : NSObject {
	id _linkId;
	id _query;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprSearchVariantTier1)
@interface IFTSchemaASTFlatExprUndoVariant : NSObject {
	id _exists;
	id _has;
	id _rawEventId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprUndoVariant)
@interface IFTSchemaASTFlatExprUpdateParametersVariant : NSObject {
	id _updates;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprUpdateParametersVariant)
@interface IFTSchemaASTFlatExprUpdateVariant : NSObject {
	id _exists;
	id _has;
	id _kind;
	id _lhs;
	id _paths;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatExprUpdateVariant)
@interface IFTSchemaASTFlatValue : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTFlatValue)
@interface IFTSchemaASTPath : NSObject {
	id _collectionIndex;
	id _has;
	id _parameterName;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTPath)
@interface IFTSchemaASTPickType : NSObject {
	id _index;
	id _none;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaASTPickType)
@interface IFTSchemaIFTASTFlatExpr : NSObject {
	id _call;
	id _cancel;
	id _confirm;
	id _continuePlanning;
	id _dot;
	id _endOfPlan;
	id _index;
	id _infix;
	id _noMatchingTool;
	id _pick;
	id _pickOne;
	id _prefix;
	id _reject;
	id _resolveTool;
	id _say;
	id _search;
	id _undo;
	id _update;
	id _updateParameters;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTASTFlatExpr)
@interface IFTSchemaIFTAction : NSObject {
	id _actionParameterValues;
	id _bundleId;
	id _exists;
	id _has;
	id _isConfirmed;
	id _planEventId;
	id _statementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTAction)
@interface IFTSchemaIFTActionCancellation : NSObject {
	id _cancelledActionStatementId;
	id _exists;
	id _has;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionCancellation)
@interface IFTSchemaIFTActionConfirmation : NSObject {
	id _confirmed;
	id _denied;
	id _exists;
	id _has;
	id _selectedInDisambiguation;
	id _systemStyle;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionConfirmation)
@interface IFTSchemaIFTActionConfirmationSystemStyle : NSObject {
	id _generativeAIEnablement;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionConfirmationSystemStyle)
@interface IFTSchemaIFTActionConfirmationSystemStyleGenerativeAIEnablement : NSObject {
	id _bundleId;
	id _has;
	id _isExplicit;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionConfirmationSystemStyleGenerativeAIEnablement)
@interface IFTSchemaIFTActionFailure : NSObject {
	id _exists;
	id _failure;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionFailure)
@interface IFTSchemaIFTActionFailureDeveloperDefinedError : NSObject {
	id _code;
	id _domain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionFailureDeveloperDefinedError)
@interface IFTSchemaIFTActionFailureFailure : NSObject {
	id _actionCanceled;
	id _actionFailureDeveloperDefinedError;
	id _actionNotAllowed;
	id _bluetoothDisabled;
	id _developerDefinedError;
	id _entityNotFound;
	id _featureCurrentlyRestricted;
	id _locationDisabled;
	id _networkFailure;
	id _noMatchingTool;
	id _partialFailure;
	id _preciseLocationDisabled;
	id _preflightCheckFailure;
	id _searchSucceededNoMatchingTool;
	id _unableToCancel;
	id _unableToHandleRequest;
	id _unableToUndo;
	id _unsupportedOnDevice;
	id _valueDisambiguationRejected;
	id _wifiDisabled;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionFailureFailure)
@interface IFTSchemaIFTActionParameterContext : NSObject {
	id _actionClass;
	id _has;
	id _statementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionParameterContext)
@interface IFTSchemaIFTActionParameterValue : NSObject {
	id _confirmed;
	id _denied;
	id _selectedInDisambiguation;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionParameterValue)
@interface IFTSchemaIFTActionRequirement : NSObject {
	id _appRequirement;
	id _exists;
	id _has;
	id _permissionRequirement;
	id _systemRequirement;
	id _unsupported;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionRequirement)
@interface IFTSchemaIFTActionResolverRequest : NSObject {
	id _exists;
	id _has;
	id _isAuthenticated;
	id _isClientAction;
	id _isConfirmed;
	id _resolvedParameters;
	id _statementId;
	id _toolId;
	id _unresolvedParameterSets;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionResolverRequest)
@interface IFTSchemaIFTActionSuccess : NSObject {
	id _appLaunched;
	id _didShowInAppResult;
	id _exists;
	id _followUpAction;
	id _has;
	id _returnValue;
	id _shouldOpen;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTActionSuccess)
@interface IFTSchemaIFTApp : NSObject {
	id _bundleId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTApp)
@interface IFTSchemaIFTAppRequirement : NSObject {
	id _accountSetupRequired;
	id _signInRequired;
	id _userConfirmationRequired;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTAppRequirement)
@interface IFTSchemaIFTCallExpression : NSObject {
	id _parameters;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCallExpression)
@interface IFTSchemaIFTCallExpressionParameters : NSObject {
	id _callParameterName;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCallExpressionParameters)
@interface IFTSchemaIFTCancelExpression : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCancelExpression)
@interface IFTSchemaIFTCandidate : NSObject {
	id _has;
	id _promptStatus;
	id _source;
	id _statementId;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCandidate)
@interface IFTSchemaIFTCandidatePromptStatus : NSObject {
	id _confirmed;
	id _notPrompted;
	id _picked;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCandidatePromptStatus)
@interface IFTSchemaIFTClientAction : NSObject {
	id _exists;
	id _has;
	id _statementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTClientAction)
@interface IFTSchemaIFTClientEvent : NSObject {
	id _actionCancelled;
	id _actionCreated;
	id _actionResolverRequestCreated;
	id _astFlatExprSearchVariantTier1;
	id _clientActionCreated;
	id _contextPrewarmCompleted;
	id _contextPrewarmRequest;
	id _contextRetrieved;
	id _continuePlanning;
	id _criticalError;
	id _entitySpanMatched;
	id _eventMetadata;
	id _executionPreconditionEvaluatorRequest;
	id _planCreated;
	id _queriesCreated;
	id _queriesExecuted;
	id _queryDecorationPrePlannerResult;
	id _queryDecorationResult;
	id _recoverableError;
	id _request;
	id _requestContextTextContentTier1;
	id _responseGenerationRequest;
	id _sessionStart;
	id _skipStatement;
	id _statementEvaluated;
	id _systemResponseGenerated;
	id _terminate;
	id _toolResolution;
	id _toolsRetrieved;
	id _variablesSet;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTClientEvent)
@interface IFTSchemaIFTClientEventMetadata : NSObject {
	id _clientApplicationId;
	id _clientTraceId;
	id _has;
	id _ifEventId;
	id _ifRequestId;
	id _ifSessionId;
	id _initiatedSpans;
	id _postingSpanId;
	id _sender;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTClientEventMetadata)
@interface IFTSchemaIFTCollectionValue : NSObject {
	id _typeIdentifier;
	id _values;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCollectionValue)
@interface IFTSchemaIFTConfirmExpression : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTConfirmExpression)
@interface IFTSchemaIFTContextPrewarmCompleted : NSObject {
	id _originatingPrewarmRequestId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTContextPrewarmCompleted)
@interface IFTSchemaIFTContextPrewarmRequest : NSObject {
	id _prewarmRequestId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTContextPrewarmRequest)
@interface IFTSchemaIFTContextRetrieved : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTContextRetrieved)
@interface IFTSchemaIFTContinuePlanning : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTContinuePlanning)
@interface IFTSchemaIFTContinuePlanningExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTContinuePlanningExpression)
@interface IFTSchemaIFTCurrencyAmount : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCurrencyAmount)
@interface IFTSchemaIFTCustom : NSObject {
	id _bundleId;
	id _customTypeName;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTCustom)
@interface IFTSchemaIFTDateComponents : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTDateComponents)
@interface IFTSchemaIFTDisplayRepresentation : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTDisplayRepresentation)
@interface IFTSchemaIFTDotExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTDotExpression)
@interface IFTSchemaIFTEndOfPlanExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTEndOfPlanExpression)
@interface IFTSchemaIFTEntitySpanMatchResult : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTEntitySpanMatchResult)
@interface IFTSchemaIFTEntityValue : NSObject {
	id _displayRepresentation;
	id _typeIdentifier;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTEntityValue)
@interface IFTSchemaIFTEnumerationValue : NSObject {
	id _displayRepresentation;
	id _typeIdentifier;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTEnumerationValue)
@interface IFTSchemaIFTExecutionPreconditionEvaluatorRequest : NSObject {
	id _request;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTExecutionPreconditionEvaluatorRequest)
@interface IFTSchemaIFTExecutionPreconditionEvaluatorRequestActionRequest : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTExecutionPreconditionEvaluatorRequestActionRequest)
@interface IFTSchemaIFTExecutorError : NSObject {
	id _failedToExecute;
	id _other;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTExecutorError)
@interface IFTSchemaIFTExplicitResolutionRequest : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTExplicitResolutionRequest)
@interface IFTSchemaIFTExpression : NSObject {
	id _call;
	id _cancel;
	id _confirm;
	id _continuePlanning;
	id _dot;
	id _endOfPlan;
	id _explicitResolutionRequest;
	id _format;
	id _getMentionedApps;
	id _index;
	id _infix;
	id _noMatchingTool;
	id _open;
	id _payload;
	id _pick;
	id _pickOne;
	id _prefix;
	id _reject;
	id _resolveTool;
	id _say;
	id _search;
	id _statementId;
	id _structuredSearch;
	id _undo;
	id _updateParameters;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTExpression)
@interface IFTSchemaIFTFile : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTFile)
@interface IFTSchemaIFTFollowUpAction : NSObject {
	id _action;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTFollowUpAction)
@interface IFTSchemaIFTFollowUpActionExecutableAction : NSObject {
	id _linkAction;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTFollowUpActionExecutableAction)
@interface IFTSchemaIFTFollowUpActionExecutableActionLinkAction : NSObject {
	id _bundleId;
	id _has;
	id _linkShowOutputActionOptions;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTFollowUpActionExecutableActionLinkAction)
@interface IFTSchemaIFTFormatExpression : NSObject {
	id _statementIds;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTFormatExpression)
@interface IFTSchemaIFTGetMentionedAppsExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTGetMentionedAppsExpression)
@interface IFTSchemaIFTIndexExpression : NSObject {
	id _exists;
	id _has;
	id _previousStatementId;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTIndexExpression)
@interface IFTSchemaIFTInfixExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTInfixExpression)
@interface IFTSchemaIFTInitiatedSpans : NSObject {
	id _has;
	id _participant;
	id _spanId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTInitiatedSpans)
@interface IFTSchemaIFTIntelligenceFlowError : NSObject {
	id _code;
	id _domain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTIntelligenceFlowError)
@interface IFTSchemaIFTInterpretedStatementResult : NSObject {
	id _actionEventId;
	id _originProgramStatementId;
	id _originTaskStatementId;
	id _outcome;
	id _resultStatementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTInterpretedStatementResult)
@interface IFTSchemaIFTMeasurement : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTMeasurement)
@interface IFTSchemaIFTNoMatchingToolExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTNoMatchingToolExpression)
@interface IFTSchemaIFTOpenExpression : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTOpenExpression)
@interface IFTSchemaIFTParameter : NSObject {
	id _candidate;
	id _collectionIndex;
	id _has;
	id _key;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameter)
@interface IFTSchemaIFTParameterCandidatesNotFound : NSObject {
	id _exists;
	id _has;
	id _parameterId;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterCandidatesNotFound)
@interface IFTSchemaIFTParameterConfirmation : NSObject {
	id _exists;
	id _has;
	id _item;
	id _parameterId;
	id _parameterIndex;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterConfirmation)
@interface IFTSchemaIFTParameterDisambiguation : NSObject {
	id _exists;
	id _has;
	id _items;
	id _parameterId;
	id _parameterIndex;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterDisambiguation)
@interface IFTSchemaIFTParameterNeedsValue : NSObject {
	id _exists;
	id _has;
	id _parameterId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterNeedsValue)
@interface IFTSchemaIFTParameterNotAllowed : NSObject {
	id _exists;
	id _has;
	id _parameterId;
	id _reason;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterNotAllowed)
@interface IFTSchemaIFTParameterQuery : NSObject {
	id _context;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterQuery)
@interface IFTSchemaIFTParameterSet : NSObject {
	id _parameters;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTParameterSet)
@interface IFTSchemaIFTPayloadExpression : NSObject {
	id _statementIds;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPayloadExpression)
@interface IFTSchemaIFTPaymentMethod : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPaymentMethod)
@interface IFTSchemaIFTPermissionRequirement : NSObject {
	id _bluetoothPermissionRequired;
	id _contactsPermissionRequired;
	id _locationPermissionRequired;
	id _photosPermissionRequired;
	id _preciseLocationPermissionRequired;
	id _shortcutsPermissionRequired;
	id _siriPermissionRequired;
	id _wifiPermissionRequired;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPermissionRequirement)
@interface IFTSchemaIFTPerson : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPerson)
@interface IFTSchemaIFTPickExpression : NSObject {
	id _has;
	id _index;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPickExpression)
@interface IFTSchemaIFTPickOneExpression : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPickOneExpression)
@interface IFTSchemaIFTPlacemark : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPlacemark)
@interface IFTSchemaIFTPlan : NSObject {
	id _exists;
	id _has;
	id _overrideId;
	id _planSource;
	id _statements;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPlan)
@interface IFTSchemaIFTPlanGenerationError : NSObject {
	id _planGenerationModelOutputError;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPlanGenerationError)
@interface IFTSchemaIFTPlanGenerationModelOutputError : NSObject {
	id _error;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPlanGenerationModelOutputError)
@interface IFTSchemaIFTPlannerError : NSObject {
	id _failedToPlan;
	id _networkError;
	id _other;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPlannerError)
@interface IFTSchemaIFTPrefixExpression : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPrefixExpression)
@interface IFTSchemaIFTPrimitive : NSObject {
	id _exists;
	id _has;
	id _primitiveType;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPrimitive)
@interface IFTSchemaIFTPrimitiveValue : NSObject {
	id _app;
	id _currencyAmount;
	id _file;
	id _measurement;
	id _paymentMethod;
	id _person;
	id _placemark;
	id _primitiveBool;
	id _primitiveDateComponents;
	id _primitiveDecimal;
	id _primitiveDouble;
	id _primitiveInt;
	id _primitiveNull;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTPrimitiveValue)
@interface IFTSchemaIFTProgramStatement : NSObject {
	id _expression;
	id _expressionName;
	id _has;
	id _isRoot;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTProgramStatement)
@interface IFTSchemaIFTQuery : NSObject {
	id _has;
	id _sortOrder;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQuery)
@interface IFTSchemaIFTQueryDecorationPrePlannerResult : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQueryDecorationPrePlannerResult)
@interface IFTSchemaIFTQueryDecorationResult : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQueryDecorationResult)
@interface IFTSchemaIFTQueryResults : NSObject {
	id _candidates;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQueryResults)
@interface IFTSchemaIFTQueryStep : NSObject {
	id _context;
	id _exists;
	id _has;
	id _payloadType;
	id _queries;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQueryStep)
@interface IFTSchemaIFTQueryStepResults : NSObject {
	id _exists;
	id _has;
	id _originProgramStatementId;
	id _queryResults;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQueryStepResults)
@interface IFTSchemaIFTQueryValue : NSObject {
	id _query;
	id _typeIdentifier;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTQueryValue)
@interface IFTSchemaIFTRecoverableError : NSObject {
	id _planGenerationError;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRecoverableError)
@interface IFTSchemaIFTRejectExpression : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRejectExpression)
@interface IFTSchemaIFTRequest : NSObject {
	id _content;
	id _exists;
	id _has;
	id _isSafetyMode;
	id _prescribedPlan;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequest)
@interface IFTSchemaIFTRequestContent : NSObject {
	id _promptResolution;
	id _speech;
	id _stop;
	id _text;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContent)
@interface IFTSchemaIFTRequestContentHeadGestureContent : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContentHeadGestureContent)
@interface IFTSchemaIFTRequestContentSpeechContent : NSObject {
	id _candidates;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContentSpeechContent)
@interface IFTSchemaIFTRequestContentStopContent : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContentStopContent)
@interface IFTSchemaIFTRequestContentTextContent : NSObject {
	id _linkId;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContentTextContent)
@interface IFTSchemaIFTRequestContentTextContentTier1 : NSObject {
	id _linkId;
	id _textQuery;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContentTextContentTier1)
@interface IFTSchemaIFTRequestContentTouchContent : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestContentTouchContent)
@interface IFTSchemaIFTRequestPrescribedPlan : NSObject {
	id _convertTool;
	id _knowledgeTool;
	id _openSuccessValueFromLatestRequestTool;
	id _openTool;
	id _searchTool;
	id _textTool;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlan)
@interface IFTSchemaIFTRequestPrescribedPlanConvertTool : NSObject {
	id _has;
	id _isExplicit;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlanConvertTool)
@interface IFTSchemaIFTRequestPrescribedPlanKnowledgeTool : NSObject {
	id _has;
	id _isExplicit;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlanKnowledgeTool)
@interface IFTSchemaIFTRequestPrescribedPlanOpenSuccessValueFromLatestRequestTool : NSObject {
	id _elementAtIndex;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlanOpenSuccessValueFromLatestRequestTool)
@interface IFTSchemaIFTRequestPrescribedPlanOpenTool : NSObject {
	id _elementAtIndex;
	id _has;
	id _resultStatementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlanOpenTool)
@interface IFTSchemaIFTRequestPrescribedPlanSearchTool : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlanSearchTool)
@interface IFTSchemaIFTRequestPrescribedPlanTextTool : NSObject {
	id _has;
	id _isExplicit;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTRequestPrescribedPlanTextTool)
@interface IFTSchemaIFTResolveToolExpression : NSObject {
	id _toolIds;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTResolveToolExpression)
@interface IFTSchemaIFTResponseGenerationRequest : NSObject {
	id _actionStepResultEventIds;
	id _statementResults;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTResponseGenerationRequest)
@interface IFTSchemaIFTResponseManifest : NSObject {
	id _has;
	id _parameters;
	id _useTemplateAsFallback;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTResponseManifest)
@interface IFTSchemaIFTResponseParameter : NSObject {
	id _has;
	id _isRequired;
	id _profanityFilter;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTResponseParameter)
@interface IFTSchemaIFTSayExpression : NSObject {
	id _statementIds;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSayExpression)
@interface IFTSchemaIFTSearchExpression : NSObject {
	id _has;
	id _pickOne;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSearchExpression)
@interface IFTSchemaIFTSessionCoordinatorError : NSObject {
	id _failedToConvertClientEvent;
	id _failedToWriteTranscript;
	id _other;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSessionCoordinatorError)
@interface IFTSchemaIFTSessionError : NSObject {
	id _executorError;
	id _other;
	id _plannerError;
	id _sessionCoordinatorError;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSessionError)
@interface IFTSchemaIFTSessionStart : NSObject {
	id _has;
	id _originatingDeviceWasLocal;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSessionStart)
@interface IFTSchemaIFTSkipStatement : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSkipStatement)
@interface IFTSchemaIFTSpeechRequestCandidate : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSpeechRequestCandidate)
@interface IFTSchemaIFTStatementId : NSObject {
	id _has;
	id _index;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStatementId)
@interface IFTSchemaIFTStatementOutcome : NSObject {
	id _actionConfirmation;
	id _actionRequirement;
	id _failure;
	id _parameterCandidatesNotFounds;
	id _parameterConfirmation;
	id _parameterDisambiguation;
	id _parameterNeedsValue;
	id _parameterNotAllowed;
	id _success;
	id _toolDisambiguation;
	id _valueDisambiguation;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStatementOutcome)
@interface IFTSchemaIFTStatementResult : NSObject {
	id _actionEventId;
	id _exists;
	id _has;
	id _originProgramStatementId;
	id _originTaskStatementId;
	id _payload;
	id _resultStatementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStatementResult)
@interface IFTSchemaIFTStatementResultPayload : NSObject {
	id _outcome;
	id _response;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStatementResultPayload)
@interface IFTSchemaIFTStructuredSearchExpression : NSObject {
	id _has;
	id _isExpanded;
	id _parameters;
	id _properties;
	id _returnType;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStructuredSearchExpression)
@interface IFTSchemaIFTStructuredSearchExpressionParameters : NSObject {
	id _statementId;
	id _structuredSearchParameterName;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStructuredSearchExpressionParameters)
@interface IFTSchemaIFTStructuredSearchProperty : NSObject {
	id _exists;
	id _has;
	id _previousAnswerReferenceStatementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTStructuredSearchProperty)
@interface IFTSchemaIFTSystemPromptResolution : NSObject {
	id _actionEventId;
	id _has;
	id _input;
	id _inputModality;
	id _statementId;
	id _systemResponseEventId;
	id _userAction;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemPromptResolution)
@interface IFTSchemaIFTSystemPromptResolutionActionCancellation : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemPromptResolutionActionCancellation)
@interface IFTSchemaIFTSystemPromptResolutionInput : NSObject {
	id _headGesture;
	id _speech;
	id _text;
	id _touch;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemPromptResolutionInput)
@interface IFTSchemaIFTSystemPromptResolutionRequirementResolution : NSObject {
	id _has;
	id _isRequirementSatisfied;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemPromptResolutionRequirementResolution)
@interface IFTSchemaIFTSystemPromptResolutionUserAction : NSObject {
	id _actionCanceled;
	id _disambiguationIndexSelected;
	id _isActionConfirmed;
	id _isParameterConfirmed;
	id _requirementAddressed;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemPromptResolutionUserAction)
@interface IFTSchemaIFTSystemRequirement : NSObject {
	id _appLaunchRequired;
	id _authenticationRequired;
	id _carBluetoothIncompatible;
	id _carPlayIncompatible;
	id _deviceUnlockRequired;
	id _protectedAppApprovalRequired;
	id _userAuthenticationRequired;
	id _userLocationForSystemRequired;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemRequirement)
@interface IFTSchemaIFTSystemRequirementAuthenticationRequest : NSObject {
	id _authenticationLevel;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemRequirementAuthenticationRequest)
@interface IFTSchemaIFTSystemRequirementProtectedAppRequest : NSObject {
	id _bundleId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemRequirementProtectedAppRequest)
@interface IFTSchemaIFTSystemRequirementUserLocationForSystemRequest : NSObject {
	id _has;
	id _isPreciseLocationRequired;
	id _timeoutForLocationFetch;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemRequirementUserLocationForSystemRequest)
@interface IFTSchemaIFTSystemResponse : NSObject {
	id _exists;
	id _has;
	id _interpretedStatementResults;
	id _outcome;
	id _statementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTSystemResponse)
@interface IFTSchemaIFTTerminate : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTTerminate)
@interface IFTSchemaIFTToolDefinition : NSObject {
	id _has;
	id _toolId;
	id _toolType;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTToolDefinition)
@interface IFTSchemaIFTToolDisambiguation : NSObject {
	id _assistantSchemaKind;
	id _exists;
	id _has;
	id _tools;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTToolDisambiguation)
@interface IFTSchemaIFTToolResolution : NSObject {
	id _exists;
	id _has;
	id _originProgramStatementId;
	id _statementId;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTToolResolution)
@interface IFTSchemaIFTToolRetrievalResponse : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTToolRetrievalResponse)
@interface IFTSchemaIFTTypeIdentifier : NSObject {
	id _custom;
	id _primitive;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTTypeIdentifier)
@interface IFTSchemaIFTTypeInstance : NSObject {
	id _collection;
	id _typeIdentifier;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTTypeInstance)
@interface IFTSchemaIFTTypedValue : NSObject {
	id _collection;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTTypedValue)
@interface IFTSchemaIFTUndoExpression : NSObject {
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTUndoExpression)
@interface IFTSchemaIFTUpdateParameter : NSObject {
	id _has;
	id _kind;
	id _parameterId;
	id _parameterIndex;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTUpdateParameter)
@interface IFTSchemaIFTUpdateParametersExpression : NSObject {
	id _callStatementId;
	id _updates;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTUpdateParametersExpression)
@interface IFTSchemaIFTValue : NSObject {
	id _entity;
	id _enumeration;
	id _primitive;
	id _query;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTValue)
@interface IFTSchemaIFTValueDisambiguation : NSObject {
	id _exists;
	id _has;
	id _items;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTValueDisambiguation)
@interface IFTSchemaIFTValueExpression : NSObject {
	id _array;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTValueExpression)
@interface IFTSchemaIFTValueExpressionArrayVariant : NSObject {
	id _statementIds;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTValueExpressionArrayVariant)
@interface IFTSchemaIFTVariableStep : NSObject {
	id _exists;
	id _has;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(IFTSchemaIFTVariableStep)
@interface IHSchemaIHClientEvent : NSObject {
	id _eventMetadata;
	id _modelEvaluationContext;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHClientEvent)
@interface IHSchemaIHClientEventMetadata : NSObject {
	id _ihId;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHClientEventMetadata)
@interface IHSchemaIHModelEvaluationContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHModelEvaluationContext)
@interface IHSchemaIHModelEvaluationEnded : NSObject {
	id _score;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHModelEvaluationEnded)
@interface IHSchemaIHModelEvaluationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHModelEvaluationFailed)
@interface IHSchemaIHModelEvaluationStarted : NSObject {
	id _modelId;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHModelEvaluationStarted)
@interface IHSchemaIHScore : NSObject {
	id _has;
	id _lowerBoundary;
	id _score;
	id _upperBoundary;
}
@end
STUBGEN_CLASS_IMPL(IHSchemaIHScore)
@interface INFERENCESchemaINFERENCEABModelEvaluated : NSObject {
	id _has;
	id _isDecisionCorrect;
	id _isModelConfirmation;
	id _isModelDisambiguation;
	id _modelVersion;
	id _numCandidateApps;
	id _projectIntent;
	id _userPersona;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEABModelEvaluated)
@interface INFERENCESchemaINFERENCEABModelResultTriggered : NSObject {
	id _has;
	id _projectIntent;
	id _triggerReason;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEABModelResultTriggered)
@interface INFERENCESchemaINFERENCEAsrEuclidEmbedding : NSObject {
	id _euclidDebugMetrics;
	id _euclidServiceMetrics;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEAsrEuclidEmbedding)
@interface INFERENCESchemaINFERENCEBackgroundContactHandleSignalSet : NSObject {
	id _has;
	id _peopleSuggesterScore;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEBackgroundContactHandleSignalSet)
@interface INFERENCESchemaINFERENCEBackgroundContactSignalSet : NSObject {
	id _handlesWithBgPrivacySignals;
	id _has;
	id _isMatchWithRelationName;
	id _peopleSuggesterScoreSumForContact;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEBackgroundContactSignalSet)
@interface INFERENCESchemaINFERENCECRRTrainingSampleCollected : NSObject {
	id _anonymizedContactIdentifiers;
	id _crrCommsAppSelectionJointId;
	id _forcePrompt;
	id _has;
	id _intentTypeName;
	id _interactionContext;
	id _interactionDurationInSecBucket;
	id _isEntityCandidateRetrievalEnabled;
	id _isInteractionExecuted;
	id _isInteractionSuccess;
	id _isPlusContactSuggesterEnabled;
	id _matches;
	id _modelVersion;
	id _resolutionState;
	id _resolutionType;
	id _resolverConfig;
	id _trialEnrollment;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECRRTrainingSampleCollected)
@interface INFERENCESchemaINFERENCECandidateInfo : NSObject {
	id _anonymizedEntityIdentifier;
	id _candidateType;
	id _has;
	id _isShownToUser;
	id _rank;
	id _score;
	id _searchProvider;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECandidateInfo)
@interface INFERENCESchemaINFERENCEClientEvent : NSObject {
	id _abModelEvaluated;
	id _abModelResultTriggered;
	id _asrEuclidEmbedding;
	id _commsAppSelectionGroundTruthGenerated;
	id _contactCandidatesInfoGenerated;
	id _crrTrainingSampleCollected;
	id _eventMetadata;
	id _musicAppSelectionGroundTruthGenerated;
	id _notebookAppSelectionGroundTruthGenerated;
	id _pervasiveEntityResolutionGroundTruthGenerated;
	id _resolutionQueryInfoGenerated;
	id _resolutionRequestContext;
	id _seasExecutionPathReported;
	id _simpleTaskInfoGenerated;
	id _userPromptSelectedInfoGenerated;
	id _videoPlayOnThirdPartyAppGroundTruthGenerated;
	id _videoSmartAppSelectionDisambiguation;
	id _workoutsAppSelectionGroundTruthGenerated;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEClientEvent)
@interface INFERENCESchemaINFERENCEClientEventMetadata : NSObject {
	id _inferenceId;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEClientEventMetadata)
@interface INFERENCESchemaINFERENCECommonAppDependentEntityFrequencyAndRecencySignals : NSObject {
	id _appUsageCountForEntity10Min;
	id _appUsageCountForEntity14Days;
	id _appUsageCountForEntity1Day;
	id _appUsageCountForEntity1Hr;
	id _appUsageCountForEntity28Days;
	id _appUsageCountForEntity2Min;
	id _appUsageCountForEntity6Hrs;
	id _appUsageCountForEntity7Days;
	id _appUsageCountForEntityFromSiri10Min;
	id _appUsageCountForEntityFromSiri14Days;
	id _appUsageCountForEntityFromSiri1Day;
	id _appUsageCountForEntityFromSiri1Hr;
	id _appUsageCountForEntityFromSiri28Days;
	id _appUsageCountForEntityFromSiri2Min;
	id _appUsageCountForEntityFromSiri6Hrs;
	id _appUsageCountForEntityFromSiri7Days;
	id _appUsageCountForEntityFromSiriInf;
	id _appUsageCountForEntityInf;
	id _has;
	id _recencyOrderOfAppUsageForEntityFromSiri;
	id _recencyOrderOfAppUsedForEntity;
	id _taskAbandonCountForEntityInUsingApp10Min;
	id _taskAbandonCountForEntityInUsingApp14Days;
	id _taskAbandonCountForEntityInUsingApp1Day;
	id _taskAbandonCountForEntityInUsingApp1Hr;
	id _taskAbandonCountForEntityInUsingApp28Days;
	id _taskAbandonCountForEntityInUsingApp2Min;
	id _taskAbandonCountForEntityInUsingApp6Hrs;
	id _taskAbandonCountForEntityInUsingApp7Days;
	id _taskAbandonCountForEntityInUsingAppInf;
	id _timeSinceAppUsedForEntityFromSiriInSec;
	id _timeSinceAppUsedForEntityInSec;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommonAppDependentEntityFrequencyAndRecencySignals)
@interface INFERENCESchemaINFERENCECommonAppDependentFrequencyAndRecencySignals : NSObject {
	id _appUsageCount10Min;
	id _appUsageCount14Days;
	id _appUsageCount1Day;
	id _appUsageCount1Hr;
	id _appUsageCount28Days;
	id _appUsageCount2Min;
	id _appUsageCount6Hrs;
	id _appUsageCount7Days;
	id _appUsageCountFromSiri10Min;
	id _appUsageCountFromSiri14Days;
	id _appUsageCountFromSiri1Day;
	id _appUsageCountFromSiri1Hr;
	id _appUsageCountFromSiri28Days;
	id _appUsageCountFromSiri2Min;
	id _appUsageCountFromSiri6Hrs;
	id _appUsageCountFromSiri7Days;
	id _appUsageCountFromSiriInf;
	id _appUsageCountInf;
	id _has;
	id _recencyOrderOfAppUsageFromSiri;
	id _recencyOrderOfAppUsed;
	id _taskAbandonCountInUsingApp10Min;
	id _taskAbandonCountInUsingApp14Days;
	id _taskAbandonCountInUsingApp1Day;
	id _taskAbandonCountInUsingApp1Hr;
	id _taskAbandonCountInUsingApp28Days;
	id _taskAbandonCountInUsingApp2Min;
	id _taskAbandonCountInUsingApp6Hrs;
	id _taskAbandonCountInUsingApp7Days;
	id _taskAbandonCountInUsingAppInf;
	id _timeSinceAppUsedFromSiriInSec;
	id _timeSinceAppUsedInSec;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommonAppDependentFrequencyAndRecencySignals)
@interface INFERENCESchemaINFERENCECommonAppDependentSignals : NSObject {
	id _appBundleId;
	id _appDependentEntityFrequencyAndRecencySignals;
	id _appDependentFrequencyAndRecencySignals;
	id _appScoreFromModel;
	id _compoundActiveBundleScore;
	id _has;
	id _isFirstPartyBundle;
	id _isForegroundApp;
	id _isResolvedApp;
	id _timeSinceAppLastLaunchedInSec;
	id _timeSpentByUserInAppToday;
	id _totalTimeSpentByUserInAppPerDay;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommonAppDependentSignals)
@interface INFERENCESchemaINFERENCECommonAppIndependentSignals : NSObject {
	id _appResolutionType;
	id _appSelectionUses;
	id _clientDayOfWeek;
	id _has;
	id _isClientDaylight;
	id _modelVersion;
	id _rawClientHourOfDay;
	id _rawCountry;
	id _rawLanguage;
	id _rawLocale;
	id _rawRequestDeviceCategory;
	id _rawStateOrProvince;
	id _sirikitResponseCode;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommonAppIndependentSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionGroundTruthGenerated : NSObject {
	id _crrCommsAppSelectionJointId;
	id _inferenceCommsAppSelectionTrainingAppDependentSignals;
	id _inferenceCommsAppSelectionTrainingAppIndependentSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionGroundTruthGenerated)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingAppDependentMessageSignals : NSObject {
	id _appAffinityScoreForMessages;
	id _appAffinityScoreForMessagesReceived;
	id _appAffinityScoreForMessagesUsingSiri;
	id _appFreqForMessages;
	id _appFreqForMessagesForCountryCode;
	id _appFreqForMessagesUsingSiri;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingAppDependentMessageSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingAppDependentPhoneCallSignals : NSObject {
	id _appAffinityScoreForPhoneCall;
	id _appAffinityScoreForPhoneCallReceived;
	id _appAffinityScoreForPhoneCallUsingSiri;
	id _appFreqForPhoneCall;
	id _appFreqForPhoneCallForCountryCode;
	id _appFreqForPhoneCallUsingSiri;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingAppDependentPhoneCallSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingAppDependentSignals : NSObject {
	id _appTimeSpentAffinityScore;
	id _appTimeSpentInSec;
	id _contactDependentSignals;
	id _has;
	id _isDefaultApp;
	id _isFirstPartyApp;
	id _isForegroundApp;
	id _isRequestByHandleType;
	id _isRequestByLabel;
	id _isResolvedApp;
	id _isResolvedContactInApp;
	id _messageSignals;
	id _phoneCallSignals;
	id _timeSinceAppContactLastLaunchedInSec;
	id _timeSinceAppLastLaunchedInSec;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingAppDependentSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingAppIndependentSignals : NSObject {
	id _appResolutionType;
	id _communicationType;
	id _has;
	id _requestOriginLanguage;
	id _requestOriginLocale;
	id _userPersona;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingAppIndependentSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingContactDependentMessageSignals : NSObject {
	id _appContactAffinityScoreForMessages;
	id _appContactAffinityScoreForMessagesReceived;
	id _appContactAffinityScoreForMessagesUsingSiri;
	id _appContactFreqForMessages;
	id _appContactFreqForMessages10Min;
	id _appContactFreqForMessages1Day;
	id _appContactFreqForMessages1Hr;
	id _appContactFreqForMessages28Day;
	id _appContactFreqForMessages2Min;
	id _appContactFreqForMessages6Hr;
	id _appContactFreqForMessages7Day;
	id _appContactFreqForMessagesHaptic;
	id _appContactFreqForMessagesInf;
	id _appContactFreqForMessagesUsingSiri;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingContactDependentMessageSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingContactDependentPhoneCallSignals : NSObject {
	id _appContactAffinityScoreForPhoneCall;
	id _appContactAffinityScoreForPhoneCallReceived;
	id _appContactAffinityScoreForPhoneCallUsingSiri;
	id _appContactFreqForPhoneCall;
	id _appContactFreqForPhoneCall10Min;
	id _appContactFreqForPhoneCall1Day;
	id _appContactFreqForPhoneCall1Hr;
	id _appContactFreqForPhoneCall28Day;
	id _appContactFreqForPhoneCall2Min;
	id _appContactFreqForPhoneCall6Hr;
	id _appContactFreqForPhoneCall7Day;
	id _appContactFreqForPhoneCallHaptic;
	id _appContactFreqForPhoneCallInf;
	id _appContactFreqForPhoneCallUsingSiri;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingContactDependentPhoneCallSignals)
@interface INFERENCESchemaINFERENCECommsAppSelectionTrainingContactDependentSignals : NSObject {
	id _contactDependentMessageSignals;
	id _contactDependentPhoneCallSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCECommsAppSelectionTrainingContactDependentSignals)
@interface INFERENCESchemaINFERENCEConfirmationPromptContext : NSObject {
	id _anonymizedEntityPresented;
	id _has;
	id _resolution;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEConfirmationPromptContext)
@interface INFERENCESchemaINFERENCEContact : NSObject {
	id _anonymizedContactIdentifier;
	id _anonymizedHandleValues;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContact)
@interface INFERENCESchemaINFERENCEContactCandidatesInfoGenerated : NSObject {
	id _candidates;
	id _contactQueryMetadata;
	id _has;
	id _isEntityCandidateRetrievalEnabled;
	id _ontologySource;
	id _originalResolutionContextId;
	id _queryId;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactCandidatesInfoGenerated)
@interface INFERENCESchemaINFERENCEContactFeatureSet : NSObject {
	id _allHandlesMatched;
	id _allPrimaryNameTokensAreInQuery;
	id _allQueryMatched;
	id _freqAnyGroup0MinTo2Min;
	id _freqAnyGroup10MinTo1Hr;
	id _freqAnyGroup1DayTo7Day;
	id _freqAnyGroup1HrTo6Hr;
	id _freqAnyGroup28DayToInf;
	id _freqAnyGroup2MinTo10Min;
	id _freqAnyGroup6HrTo1Day;
	id _freqAnyGroup7DayTo28Day;
	id _freqSameGroup0MinTo2Min;
	id _freqSameGroup10MinTo1Hr;
	id _freqSameGroup1DayTo7Day;
	id _freqSameGroup1HrTo6Hr;
	id _freqSameGroup28DayToInf;
	id _freqSameGroup2MinTo10Min;
	id _freqSameGroup6HrTo1Day;
	id _freqSameGroup7DayTo28Day;
	id _has;
	id _hasSuggestedProperties;
	id _isFamilyNameMatch;
	id _isFavorite;
	id _isGivenNameMatch;
	id _isHighQualityRequestMatch;
	id _isHypocorism;
	id _isMeCardRelation;
	id _isMiddleNameMatch;
	id _isNamePrefixMatch;
	id _isNameSuffixMatch;
	id _isNicknameMatch;
	id _isOrganizationNameMatch;
	id _isPartialNameMatch;
	id _isRecent;
	id _isRecentInSameDomain;
	id _isRecentInSiriRequest;
	id _isRecentlyCorrected;
	id _isRelationAlias;
	id _isSuggested;
	id _isWeakOrganizationMatch;
	id _numPrimaryTokens;
	id _recencyRank;
	id _recencyRankInSameDomain;
	id _recencyRankInSiriRequest;
	id _speechAlternativeRanksFamilyNameRank;
	id _speechAlternativeRanksGivenNameRank;
	id _speechAlternativeRanksMiddleNameRank;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactFeatureSet)
@interface INFERENCESchemaINFERENCEContactHandleSignalSet : NSObject {
	id _has;
	id _historyStats;
	id _isAllowedType;
	id _isFaceTimeable;
	id _isFavorite;
	id _isNotFaceTimeable;
	id _isPartialQueryValueMatch;
	id _isPreferredType;
	id _isQueryExactMatch;
	id _isQueryMatch;
	id _isRecentInAnyGroup;
	id _isRecentInSameGroup;
	id _isSuggestedHandle;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactHandleSignalSet)
@interface INFERENCESchemaINFERENCEContactMatch : NSObject {
	id _backgroundSignalSet;
	id _contactSignalSet;
	id _contactValue;
	id _featureSet;
	id _has;
	id _isShownToUser;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactMatch)
@interface INFERENCESchemaINFERENCEContactQueryMetadata : NSObject {
	id _has;
	id _hasContactId;
	id _hasHandleLabel;
	id _hasHandleValue;
	id _hasMeReference;
	id _hasName;
	id _hasRelationship;
	id _isEmergencyQuery;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactQueryMetadata)
@interface INFERENCESchemaINFERENCEContactResolverConfig : NSObject {
	id _actionType;
	id _appBundleIds;
	id _contactSearchSuggestedType;
	id _domainsToSearchForHistory;
	id _has;
	id _isSearchingFirstPartyContacts;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactResolverConfig)
@interface INFERENCESchemaINFERENCEContactSignalSet : NSObject {
	id _areAllPrimaryContactTokensInQuery;
	id _areAllQueryTokensInContact;
	id _areQueryDiacriticsRemoved;
	id _fractionOfCommunalDevicesMatchingCandidate;
	id _handlesWithPrivacySignalSets;
	id _has;
	id _hasHandleWithAllowedType;
	id _hasHandleWithPreferredType;
	id _hasSuggestedProperties;
	id _historyStats;
	id _historyStatsInSameDomain;
	id _historyStatsInSiriRequests;
	id _isAsrE3Signal;
	id _isCommunalRequest;
	id _isFavorite;
	id _isFromNLXSearch;
	id _isFromSRRSearch;
	id _isFromStandardSearch;
	id _isHypocorism;
	id _isMeCard;
	id _isMeCardRelation;
	id _isMeCardRelationExactMatch;
	id _isOnlyCandidate;
	id _isPartialNameMatch;
	id _isPlusSignal;
	id _isQueryNameDerivedFromRelationshipLabel;
	id _isQueryNormalized;
	id _isQueryRelationshipLabelDerivedFromName;
	id _isQueryStrippedOfPunctuation;
	id _isQueryStrippedOfSymbols;
	id _isQueryStrippedOfTitles;
	id _isQueryStrippedOfWhitespace;
	id _isRecent;
	id _isRecentInSameDomain;
	id _isRecentInSiriRequest;
	id _isRecentlyCorrected;
	id _isRelationAlias;
	id _isSuggestedContact;
	id _isThirdPartyMatch;
	id _isTransliterated;
	id _nlxScore;
	id _recencyRank;
	id _recencyRankInSameDomain;
	id _recencyRankInSiriRequest;
	id _requestMatchSignalSet;
	id _speechAlternativeRanks;
	id _srrScore;
	id _thirdPartyAppBundleId;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEContactSignalSet)
@interface INFERENCESchemaINFERENCEDisambiguationPromptContext : NSObject {
	id _anonymizedEntitiesPresenteds;
	id _anonymizedEntitySelected;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEDisambiguationPromptContext)
@interface INFERENCESchemaINFERENCEEuclidDebugMetrics : NSObject {
	id _euclidEntityTypeMatcheds;
	id _euclidScoreStatistics;
	id _euclidTrialParameters;
	id _has;
	id _isLmePresent;
	id _matchedTemplateIds;
	id _numRowsVectorDb;
	id _templateId;
	id _tokenWiseAsrConfidences;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEEuclidDebugMetrics)
@interface INFERENCESchemaINFERENCEEuclidScoreStatistics : NSObject {
	id _has;
	id _maxScore;
	id _meanScore;
	id _medianScore;
	id _minScore;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEEuclidScoreStatistics)
@interface INFERENCESchemaINFERENCEEuclidServiceMetrics : NSObject {
	id _has;
	id _isAsrE3Invoked;
	id _numEuclidCandidates;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEEuclidServiceMetrics)
@interface INFERENCESchemaINFERENCEEuclidTrialParameters : NSObject {
	id _euclidAsrConfidenceThreshold;
	id _euclidModelVersion;
	id _euclidScoreThreshold;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEEuclidTrialParameters)
@interface INFERENCESchemaINFERENCELongRunningTaskInfo : NSObject {
	id _durationInMs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCELongRunningTaskInfo)
@interface INFERENCESchemaINFERENCEMusicAppSelectionGroundTruthGenerated : NSObject {
	id _inferenceMusicTrainingDependentSignals;
	id _inferenceMusicTrainingIndependentSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEMusicAppSelectionGroundTruthGenerated)
@interface INFERENCESchemaINFERENCEMusicTrainingDependentSignals : NSObject {
	id _commonForegroundBundleApp;
	id _compoundActiveBundleScore;
	id _compoundMediaTypeBundleScore;
	id _entitySearchBundleRecencyS;
	id _entitySearchBundleScore;
	id _entitySearchBundleScoreRemote;
	id _has;
	id _isAppFirstParty;
	id _isBoltEnabled;
	id _isClientForegroundActiveBundle;
	id _isCommonForegroundApp;
	id _isDisambiguationSelectedApp;
	id _isForegroundBundle;
	id _isModelPredictedApp;
	id _isNowPlayingBundle;
	id _isNowPlayingBundlePSE1;
	id _isNowPlayingBundlePSE2;
	id _isNowPlayingLastBundle;
	id _isRawLastNowPlaying;
	id _isRawLastNowPlayingBoolean;
	id _isRawLastNowPlayingCoreDuet;
	id _isRawMediaCategoryAudiobookSignal;
	id _isRawMediaCategoryMusicSignal;
	id _isRawMediaCategoryPodcastSignal;
	id _isRawMediaCategoryRadioSignal;
	id _isRawMediaCategoryVideoSignal;
	id _isRawNowPlayingBundle;
	id _isRequestedApp;
	id _isSupportedFlag;
	id _isSupportedUnicornMatchFlag;
	id _isUnicornFlag;
	id _nowPlayingBundleCount;
	id _nowPlayingBundleRecencyS;
	id _nowPlayingBundleScore;
	id _nowPlayingUsage14Days;
	id _nowPlayingUsage1Day;
	id _nowPlayingUsage7Days;
	id _rawEntitySearchRecency;
	id _rawLastNowPlayingRecency;
	id _rawMediaTypeUsageSignalBook;
	id _rawMediaTypeUsageSignalMusic;
	id _rawMediaTypeUsageSignalMusicWithoutRadio;
	id _rawMediaTypeUsageSignalPodcast;
	id _rawMediaTypeUsageSignalRadio;
	id _rawMediaTypeUsageSignalVideo;
	id _rawNowPlaying10Minutes;
	id _rawNowPlaying1Day;
	id _rawNowPlaying1Hour;
	id _rawNowPlaying28Days;
	id _rawNowPlaying2Minutes;
	id _rawNowPlaying6Hours;
	id _rawNowPlaying7Days;
	id _rawNowPlayingBundleScore;
	id _rawNowPlayingCountCoreDuet10Min;
	id _rawNowPlayingCountCoreDuet1Day;
	id _rawNowPlayingCountCoreDuet1Hr;
	id _rawNowPlayingCountCoreDuet28Day;
	id _rawNowPlayingCountCoreDuet2Min;
	id _rawNowPlayingCountCoreDuet6Hr;
	id _rawNowPlayingCountCoreDuet7Day;
	id _rawNowPlayingRecencyCD;
	id _rawNowPlayingTotal;
	id _subscriptionStatus;
	id _usageScoreBooks;
	id _usageScoreBooksRemote;
	id _usageScoreMusic;
	id _usageScoreMusicRemote;
	id _usageScoreMusicWithoutRadio;
	id _usageScoreMusicWithoutRadioRemote;
	id _usageScorePodcasts;
	id _usageScorePodcastsRemote;
	id _usageScoreRadio;
	id _usageScoreRadioRemote;
	id _vq21Score;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEMusicTrainingDependentSignals)
@interface INFERENCESchemaINFERENCEMusicTrainingIndependentSignals : NSObject {
	id _appSelectionUses;
	id _clientDayOfWeek;
	id _commonForegroundAppRecency;
	id _foregroundBundleRecencyS;
	id _has;
	id _isClientDaylight;
	id _isClientNavigating;
	id _isClientWorkout;
	id _isContentFree;
	id _isMediaAlbumPresent;
	id _isMediaArtistPresent;
	id _isMediaGenrePresent;
	id _isMediaMoodPresent;
	id _isMediaNamePresent;
	id _isMediaReleaseDatePresent;
	id _isPireneRequest;
	id _isUserRecognized;
	id _mediaParsecCategory;
	id _mediaType;
	id _modelVersion;
	id _nowPlayingLastBundleRecencyS;
	id _nowPlayingState;
	id _rawClientHourOfDay;
	id _rawLanguage;
	id _rawLocale;
	id _rawNowPlayingState;
	id _rawRegion;
	id _resolutionType;
	id _serverSearchResultsMediaType;
	id _sirikitResponseCode;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEMusicTrainingIndependentSignals)
@interface INFERENCESchemaINFERENCENotebookAppSelectionGroundTruthGenerated : NSObject {
	id _inferenceNotebookAppSelectionTrainingAppDependentSignals;
	id _inferenceNotebookAppSelectionTrainingAppIndependentSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCENotebookAppSelectionGroundTruthGenerated)
@interface INFERENCESchemaINFERENCENotebookAppSelectionTrainingDependentSignals : NSObject {
	id _commonDependent;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCENotebookAppSelectionTrainingDependentSignals)
@interface INFERENCESchemaINFERENCENotebookAppSelectionTrainingIndependentSignals : NSObject {
	id _commonIndependent;
	id _has;
	id _isNotebookGroupPresent;
	id _isNotebookPayloadPresent;
	id _isNotebookTitlePresent;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCENotebookAppSelectionTrainingIndependentSignals)
@interface INFERENCESchemaINFERENCEPervasiveEntityResolutionChoiceDependentSignals : NSObject {
	id _choice;
	id _frequencyPercentage;
	id _has;
	id _isModelPredictedChoice;
	id _isUserSelectedChoice;
	id _lastContiguousCount;
	id _locationAffinity156Kilometers;
	id _locationAffinity2500Meters;
	id _locationAffinity300Meters;
	id _locationFrequencyCount156Kilometers;
	id _locationFrequencyCount2500Meters;
	id _locationFrequencyCount300Meters;
	id _recencyRank;
	id _recencySeconds;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEPervasiveEntityResolutionChoiceDependentSignals)
@interface INFERENCESchemaINFERENCEPervasiveEntityResolutionCommonSignals : NSObject {
	id _calendarDayOfWeek;
	id _calendarHourOfDay;
	id _calendarMonthOfYear;
	id _calendarWeekOfMonth;
	id _choicesCount;
	id _deviceMotionState;
	id _disambiguationReason;
	id _has;
	id _historicalDataCount;
	id _isCarPlay;
	id _isClientDaylight;
	id _isClientNavigating;
	id _isDeviceLockStatus;
	id _modelVersion;
	id _rawCountry;
	id _rawLanguage;
	id _rawLocale;
	id _rawRequestDeviceCategory;
	id _rawStateOrProvince;
	id _timestampSec;
	id _trialTreatmentId;
	id _usecase;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEPervasiveEntityResolutionCommonSignals)
@interface INFERENCESchemaINFERENCEPervasiveEntityResolutionGroundTruthGenerated : NSObject {
	id _choiceDependentSignals;
	id _commonSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEPervasiveEntityResolutionGroundTruthGenerated)
@interface INFERENCESchemaINFERENCEPotentialRetryContactInteractionContext : NSObject {
	id _has;
	id _interactionDurationInSecBucket;
	id _isExactMatchPriorSiriContactDisplayName;
	id _isExactMatchPriorSiriContactFamilyName;
	id _isExactMatchPriorSiriContactGivenName;
	id _isExactMatchPriorSiriContactHandleValue;
	id _isExactMatchPriorSiriContactId;
	id _potentialRetryIntervalInSecBucket;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEPotentialRetryContactInteractionContext)
@interface INFERENCESchemaINFERENCEPrivatizedHistoryStats : NSObject {
	id _frequencies;
	id _has;
	id _recency;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEPrivatizedHistoryStats)
@interface INFERENCESchemaINFERENCEPromptContext : NSObject {
	id _confirmationPromptContext;
	id _disambiguationPromptContext;
	id _has;
	id _tag;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEPromptContext)
@interface INFERENCESchemaINFERENCEQueryUserPromptSelectedInfoGenerated : NSObject {
	id _anonymizedSelectedEntityIdentifier;
	id _confirmationResolution;
	id _disambiguationResolution;
	id _originalResolutionContextId;
	id _queryId;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEQueryUserPromptSelectedInfoGenerated)
@interface INFERENCESchemaINFERENCERequestMatchSignalSet : NSObject {
	id _areAllPrimaryContactTokensInQuery;
	id _areAllQueryTokensInContact;
	id _has;
	id _isFamilyNameMatch;
	id _isGivenNameMatch;
	id _isHandleQueryLabelNameMatch;
	id _isHandleQueryMatch;
	id _isMiddleNameMatch;
	id _isNamePrefixMatch;
	id _isNameSuffixMatch;
	id _isNicknameMatch;
	id _isOrganizationNameMatch;
	id _isWeakOrganizationMatch;
	id _numPrimaryTokens;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCERequestMatchSignalSet)
@interface INFERENCESchemaINFERENCEResolutionQueryInfoGenerated : NSObject {
	id _anonymizedRecommendedEntityIdentifiers;
	id _forcePromptType;
	id _has;
	id _originalResolutionContextId;
	id _queryId;
	id _recommenderModelVersion;
	id _resolutionState;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEResolutionQueryInfoGenerated)
@interface INFERENCESchemaINFERENCEResolutionRequestContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEResolutionRequestContext)
@interface INFERENCESchemaINFERENCEResolutionRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEResolutionRequestEnded)
@interface INFERENCESchemaINFERENCEResolutionRequestFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEResolutionRequestFailed)
@interface INFERENCESchemaINFERENCEResolutionRequestStarted : NSObject {
	id _has;
	id _resolverConfig;
	id _slotType;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEResolutionRequestStarted)
@interface INFERENCESchemaINFERENCEResolverConfig : NSObject {
	id _contactConfig;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEResolverConfig)
@interface INFERENCESchemaINFERENCESimpleTaskInfoGenerated : NSObject {
	id _has;
	id _isExecuted;
	id _isSuccess;
	id _isSuccessfulDirectExecution;
	id _originalResolutionContextId;
	id _taskSpecificInfo;
	id _taskSuccessType;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCESimpleTaskInfoGenerated)
@interface INFERENCESchemaINFERENCESmartEnoughAppSelectionExecutionPathReported : NSObject {
	id _executionPath;
	id _has;
	id _projectIntent;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCESmartEnoughAppSelectionExecutionPathReported)
@interface INFERENCESchemaINFERENCESpeechAlternativeRanks : NSObject {
	id _familyNameRank;
	id _fullNameRank;
	id _givenNameRank;
	id _has;
	id _isError;
	id _middleNameRank;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCESpeechAlternativeRanks)
@interface INFERENCESchemaINFERENCETaskSpecificInfo : NSObject {
	id _longRunningTaskInfo;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCETaskSpecificInfo)
@interface INFERENCESchemaINFERENCETrialEnrollment : NSObject {
	id _deploymentId;
	id _experimentId;
	id _has;
	id _rolloutId;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCETrialEnrollment)
@interface INFERENCESchemaINFERENCEVideoPlayOnThirdPartyAppDependentSignals : NSObject {
	id _entityAbsoluteCount10Min;
	id _entityAbsoluteCount14Day;
	id _entityAbsoluteCount1Day;
	id _entityAbsoluteCount1Hr;
	id _entityAbsoluteCount28Day;
	id _entityAbsoluteCount2Min;
	id _entityAbsoluteCount6Hr;
	id _entityAbsoluteCount7Day;
	id _entityPartialAppCount10Min;
	id _entityPartialAppCount1Day;
	id _entityPartialAppCount1Hr;
	id _entityPartialAppCount28Day;
	id _entityPartialAppCount2Min;
	id _entityPartialAppCount6Hr;
	id _entityPartialAppCount7Day;
	id _entityPartialSiriCount10Min;
	id _entityPartialSiriCount1Day;
	id _entityPartialSiriCount1Hr;
	id _entityPartialSiriCount28Day;
	id _entityPartialSiriCount2Min;
	id _entityPartialSiriCount6Hr;
	id _entityPartialSiriCount7Day;
	id _entityRecency;
	id _has;
	id _isForegroundApp;
	id _isLastForegroundApp;
	id _isLastNowPlayingApp;
	id _isNowPlayingApp;
	id _isSelectedApp;
	id _mediaUserContextNumberOfLibraryItems;
	id _mediaUserContextSubscriptionStatus;
	id _nowPlayingAbsoluteCount10Min;
	id _nowPlayingAbsoluteCount14Day;
	id _nowPlayingAbsoluteCount1Day;
	id _nowPlayingAbsoluteCount1Hr;
	id _nowPlayingAbsoluteCount28Day;
	id _nowPlayingAbsoluteCount2Min;
	id _nowPlayingAbsoluteCount6Hr;
	id _nowPlayingAbsoluteCount7Day;
	id _relativeAppUsage14Day;
	id _relativeAppUsage1Day;
	id _relativeAppUsage7Day;
	id _spotlightRelativeCount;
	id _supportedMediaCategories;
	id _timeSinceLastForegroundAppEndInSec;
	id _timeSinceLastForegroundAppStartInSec;
	id _timeSinceLastNowPlayingAppEndInSec;
	id _timeSinceLastNowPlayingAppStartInSec;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEVideoPlayOnThirdPartyAppDependentSignals)
@interface INFERENCESchemaINFERENCEVideoPlayOnThirdPartyAppGroundTruthGenerated : NSObject {
	id _dependentSignals;
	id _independentSignal;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEVideoPlayOnThirdPartyAppGroundTruthGenerated)
@interface INFERENCESchemaINFERENCEVideoPlayOnThirdPartyAppIndependentSignals : NSObject {
	id _bucketedDeviceMotionState;
	id _clientHourOfDay;
	id _clientLanguage;
	id _clientLocale;
	id _clientRegion;
	id _deviceClass;
	id _deviceMotionState;
	id _has;
	id _intentType;
	id _isDeviceLockStatus;
	id _nowPlayingState;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEVideoPlayOnThirdPartyAppIndependentSignals)
@interface INFERENCESchemaINFERENCEVideoSmartAppSelectionDisambiguationDependentSignals : NSObject {
	id _disambiguationAppOrdinal;
	id _has;
	id _isDisambiguatedApp;
	id _modelAppConfidence;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEVideoSmartAppSelectionDisambiguationDependentSignals)
@interface INFERENCESchemaINFERENCEVideoSmartAppSelectionDisambiguationIndependentSignals : NSObject {
	id _disambiguationAppsOrder;
	id _disambiguationReasons;
	id _has;
	id _modelVersion;
	id _numDisambiguationApps;
	id _trialDeploymentId;
	id _trialTreatmentId;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEVideoSmartAppSelectionDisambiguationIndependentSignals)
@interface INFERENCESchemaINFERENCEVideoSmartAppSelectionDisambiguationSignalsGenerated : NSObject {
	id _dependentSignals;
	id _independentSignal;
	id _playOnThirdPartyAppSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEVideoSmartAppSelectionDisambiguationSignalsGenerated)
@interface INFERENCESchemaINFERENCEWorkoutsAppSelectionGroundTruthGenerated : NSObject {
	id _inferenceWorkoutsAppSelectionTrainingDependentSignals;
	id _inferenceWorkoutsAppSelectionTrainingIndependentSignals;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEWorkoutsAppSelectionGroundTruthGenerated)
@interface INFERENCESchemaINFERENCEWorkoutsAppSelectionTrainingDependentSignals : NSObject {
	id _commonDependent;
	id _has;
	id _isIndoorWorkout;
	id _workoutType;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEWorkoutsAppSelectionTrainingDependentSignals)
@interface INFERENCESchemaINFERENCEWorkoutsAppSelectionTrainingIndependentSignals : NSObject {
	id _commonIndependent;
	id _deviceMotionState;
	id _has;
	id _isDeviceLockStatus;
	id _isIndoorWorkout;
	id _isMobileDataOn;
	id _isWifiOn;
	id _nowPlayingState;
	id _workoutType;
}
@end
STUBGEN_CLASS_IMPL(INFERENCESchemaINFERENCEWorkoutsAppSelectionTrainingIndependentSignals)
@interface JRSchemaHistoricalLocationContext : NSObject {
	id _anonymizedLocationNameId;
	id _anonymizedLocationTypeId;
	id _bucketedDistance;
	id _has;
	id _logOfTimeElapsedInSeconds;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaHistoricalLocationContext)
@interface JRSchemaIntervalUntilStartTime : NSObject {
	id _candidateBooleanMasks;
	id _candidateTimeIntervalMatrixs;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaIntervalUntilStartTime)
@interface JRSchemaJRAction : NSObject {
	id _actions;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRAction)
@interface JRSchemaJRActionCandidateTuple : NSObject {
	id _candidateIds;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRActionCandidateTuple)
@interface JRSchemaJRAnonymizedHistoryAndContext : NSObject {
	id _tuples;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRAnonymizedHistoryAndContext)
@interface JRSchemaJRAnonymizedHistoryAndContextTuple : NSObject {
	id _candidateIds;
	id _contextSimilarityScore;
	id _has;
	id _uflScore;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRAnonymizedHistoryAndContextTuple)
@interface JRSchemaJRCandidateBooleanMask : NSObject {
	id _isApplicableToCandidates;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRCandidateBooleanMask)
@interface JRSchemaJRCandidateRiskLevel : NSObject {
	id _riskLevels;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRCandidateRiskLevel)
@interface JRSchemaJRCandidateSearchToolRank : NSObject {
	id _searchToolRanks;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRCandidateSearchToolRank)
@interface JRSchemaJRCandidateTimeIntervalMatrix : NSObject {
	id _logOfIntervalUntilStartTimeInSeconds;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRCandidateTimeIntervalMatrix)
@interface JRSchemaJRClientEvent : NSObject {
	id _eventMetadata;
	id _jrExperimentTriggered;
	id _jrInferenceContext;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRClientEvent)
@interface JRSchemaJRClientEventMetadata : NSObject {
	id _jrId;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRClientEventMetadata)
@interface JRSchemaJREntitySimilarityRow : NSObject {
	id _candidateA;
	id _candidateB;
	id _has;
	id _similarityScore;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJREntitySimilarityRow)
@interface JRSchemaJREntitySimilarityScores : NSObject {
	id _rows;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJREntitySimilarityScores)
@interface JRSchemaJRExperimentTriggered : NSObject {
	id _allocations;
	id _codepathId;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRExperimentTriggered)
@interface JRSchemaJRInferenceContext : NSObject {
	id _ended;
	id _failed;
	id _started;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRInferenceContext)
@interface JRSchemaJRInferenceEnded : NSObject {
	id _alreadyPrompteds;
	id _bucketedDistances;
	id _callerComponents;
	id _candidateHistoryCounts;
	id _candidateRisks;
	id _has;
	id _intervalUntilStartTimes;
	id _jrEntitySimilarityScores;
	id _loudnessLevel;
	id _modelInputShapes;
	id _modelOutputs;
	id _parameterSubTypes;
	id _parameterTypes;
	id _riskProfile;
	id _scores;
	id _searchToolRanks;
	id _signalToNoiseRatio;
	id _trialConfirmationRate;
	id _trialDisambiguationRate;
	id _tupleHistoryCounts;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRInferenceEnded)
@interface JRSchemaJRInferenceFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRInferenceFailed)
@interface JRSchemaJRInferenceStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRInferenceStarted)
@interface JRSchemaJRModelDiagnosticsSignals : NSObject {
	id _modelDiagnosticSignals;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRModelDiagnosticsSignals)
@interface JRSchemaJRModelInputShapes : NSObject {
	id _candidateInteractionsShapes;
	id _candidateTuplesShapes;
	id _deviceContextShapes;
	id _similarityScoresShapes;
	id _tupleInteractionsAlignmentShapes;
	id _tupleInteractionsCandidatesShapes;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRModelInputShapes)
@interface JRSchemaJRModelOutputs : NSObject {
	id _action;
	id _candidates;
	id _didJRForcePrompt;
	id _has;
	id _jrAnonymizedHistoryAndContext;
	id _modelDiagnosticSignals;
	id _ranking;
	id _shadowAction;
	id _shadowCandidates;
	id _userHistorys;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRModelOutputs)
@interface JRSchemaJRTokenConfidence : NSObject {
	id _asrScores;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaJRTokenConfidence)
@interface JRSchemaRanking : NSObject {
	id _rankingCandidateMatrix;
	id _rankingMatrices;
	id _rankingScoreMatrix;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRanking)
@interface JRSchemaRankingCandidateMatrix : NSObject {
	id _candidateTuples;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRankingCandidateMatrix)
@interface JRSchemaRankingCandidateTuple : NSObject {
	id _candidateIds;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRankingCandidateTuple)
@interface JRSchemaRankingMatrix : NSObject {
	id _tuples;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRankingMatrix)
@interface JRSchemaRankingScoreMatrix : NSObject {
	id _scoreTuples;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRankingScoreMatrix)
@interface JRSchemaRankingScoreTuple : NSObject {
	id _scores;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRankingScoreTuple)
@interface JRSchemaRankingTuple : NSObject {
	id _scores;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRankingTuple)
@interface JRSchemaRiskProfile : NSObject {
	id _tuples;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRiskProfile)
@interface JRSchemaRiskTuple : NSObject {
	id _risks;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaRiskTuple)
@interface JRSchemaSegmentedCandidateCount : NSObject {
	id _candidateId;
	id _count;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaSegmentedCandidateCount)
@interface JRSchemaSegmentedTupleCount : NSObject {
	id _count;
	id _has;
	id _tupleCandidates;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaSegmentedTupleCount)
@interface JRSchemaUserHistory : NSObject {
	id _has;
	id _historicalContexts;
	id _historicalFeedback;
	id _historicalLocationContexts;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(JRSchemaUserHistory)
@interface LCServiceApplicationConfiguration : NSObject {
	id _applicationParameters;
	id _blacklistedCategories;
	id _bundleIdentifier;
	id _categories;
}
@end
STUBGEN_CLASS_IMPL(LCServiceApplicationConfiguration)
@interface LCServiceBlackListedField : NSObject {
	id _fullyQualifiedPath;
}
@end
STUBGEN_CLASS_IMPL(LCServiceBlackListedField)
@interface LCServiceBlacklistedFields : NSObject {
	id _blackListedFields;
}
@end
STUBGEN_CLASS_IMPL(LCServiceBlacklistedFields)
@interface LCServiceCategoryConfiguration : NSObject {
	id _blacklist;
	id _categoryParameters;
	id _eventType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(LCServiceCategoryConfiguration)
@interface LCServiceConfigurationRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LCServiceConfigurationRequest)
@interface LCServiceConfigurationResponse : NSObject {
	id _configuration;
}
@end
STUBGEN_CLASS_IMPL(LCServiceConfigurationResponse)
@interface LCServiceLoggingConfiguration : NSObject {
	id _applications;
	id _blacklistedBundleIdentifiers;
	id _configurationVersion;
	id _defaultParameters;
	id _denyListedCategories;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(LCServiceLoggingConfiguration)
@interface LCServiceLoggingParameters : NSObject {
	id _entropy;
	id _has;
	id _messageSizeQuotaInBytes;
	id _optOutOfCompression;
	id _overrideIntoSamplePopulation;
	id _qos;
	id _realtimeSamplingRate;
	id _totalDiskSizeQuotaInBytes;
	id _uploadEndpointURL;
	id _uploadSamplingRate;
}
@end
STUBGEN_CLASS_IMPL(LCServiceLoggingParameters)
@interface LRSchemaLRClientEvent : NSObject {
	id _redactionSummaryReported;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRClientEvent)
@interface LRSchemaLRComponentIdentifierRedactionSignal : NSObject {
	id _componentId;
	id _has;
	id _redactConnectedEvents;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRComponentIdentifierRedactionSignal)
@interface LRSchemaLRPreprocessorInfo : NSObject {
	id _bootSessionUUIDChanged;
	id _has;
	id _preProcessorTriggerReason;
	id _preProcessorTriggerTimeNanosecondsSinceBoot;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRPreprocessorInfo)
@interface LRSchemaLRRedactionSignal : NSObject {
	id _componentId;
	id _has;
	id _isEntireClockAffected;
	id _sensitivityState;
	id _signalTimeNanosecondsSinceBoot;
	id _timeSpan;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRRedactionSignal)
@interface LRSchemaLRRedactionSummaryReported : NSObject {
	id _has;
	id _hasRedactedEvents;
	id _messageCreationTimeSince1970;
	id _preProcessorInfo;
	id _redactionSignals;
	id _redactionWindows;
	id _summaryCreationTimeSince1970;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRRedactionSummaryReported)
@interface LRSchemaLRTimespanRedactionSignal : NSObject {
	id _endTimeInNs;
	id _has;
	id _startTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRTimespanRedactionSignal)
@interface LRSchemaLRWindow : NSObject {
	id _activeRedactionPolicies;
	id _endTimeInNs;
	id _has;
	id _startTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(LRSchemaLRWindow)
@interface LTSchemaASRSpeechTranslationEvent : NSObject {
	id _has;
	id _latencyFinalResultMs;
	id _numAudioPacket;
	id _requestID;
	id _selectedLocale;
	id _timeToFinalResultMs;
	id _timeToFirstPartialMs;
	id _timeToReceiveFirstAudioPacket;
	id _timeToSendFinishAudio;
	id _timeToSendFirstAudioPacket;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaASRSpeechTranslationEvent)
@interface LTSchemaBatchTranslationEvent : NSObject {
	id _batchSeqNo;
	id _error;
	id _has;
	id _numParagraphFailures;
	id _numberOfParagraphs;
	id _requestID;
	id _responseTimeMs;
	id _sessionID;
	id _systemLocale;
	id _task;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaBatchTranslationEvent)
@interface LTSchemaDisambiguationSpeechTranslationEvent : NSObject {
	id _requestID;
	id _senseID;
	id _sourceLocale;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaDisambiguationSpeechTranslationEvent)
@interface LTSchemaError : NSObject {
	id _code;
	id _domain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaError)
@interface LTSchemaLIDSpeechTranslationEvent : NSObject {
	id _alternateLocale;
	id _has;
	id _requestID;
	id _responseTimeMs;
	id _selectedLocale;
	id _speechElapsedTime;
	id _userSelectedLocale;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaLIDSpeechTranslationEvent)
@interface LTSchemaLocaleConfidence : NSObject {
	id _confidence;
	id _has;
	id _locale;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaLocaleConfidence)
@interface LTSchemaMTClientEvent : NSObject {
	id _asrSpeechTranslationEvent;
	id _batchTranslationEvent;
	id _disambiguationSpeechTranslationEvent;
	id _lidSpeechTranslationEvent;
	id _mtSpeechTranslationEvent;
	id _safariFeedbackEvent;
	id _speechTranslationEvent;
	id _ttsspeechTranslationEvent;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaMTClientEvent)
@interface LTSchemaMTSpeechTranslationEvent : NSObject {
	id _has;
	id _requestID;
	id _responseTimeMs;
	id _selectedLocale;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaMTSpeechTranslationEvent)
@interface LTSchemaSafariFeedbackEvent : NSObject {
	id _sessionID;
	id _task;
	id _userFeedbackContentSource;
	id _userFeedbackContentTarget;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaSafariFeedbackEvent)
@interface LTSchemaSpeechTranslationEvent : NSObject {
	id _error;
	id _has;
	id _inRestrictedMode;
	id _isAutomaticLID;
	id _mobileAssetConfigVersion;
	id _requestID;
	id _sessionID;
	id _status;
	id _task;
	id _timeToCancel;
	id _timeToFirstPartialDisplayed;
	id _timeToRecordingDialogDismissed;
	id _timeToShowTranslationCard;
	id _uiMode;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaSpeechTranslationEvent)
@interface LTSchemaTTSSpeechTranslationEvent : NSObject {
	id _has;
	id _playbackBeginTimeMs;
	id _requestID;
	id _responseTimeMs;
	id _selectedLocale;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaTTSSpeechTranslationEvent)
@interface LTSchemaTask : NSObject {
	id _bundleIdentifier;
	id _deviceOS;
	id _deviceType;
	id _osVersion;
	id _sourceLanguage;
	id _targetLanguage;
	id _translationTask;
}
@end
STUBGEN_CLASS_IMPL(LTSchemaTask)
@interface MHSchemaFirstPassChannelSelectionScore : NSObject {
	id _channelString;
	id _firstPassScore;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaFirstPassChannelSelectionScore)
@interface MHSchemaMHASRAudioConfigureStarted : NSObject {
	id _audioCodec;
	id _audioSkippedNumSamples;
	id _audioSkippedTimeInNs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHASRAudioConfigureStarted)
@interface MHSchemaMHAcousticFalseTriggerMitigationEvaluationContext : NSObject {
	id _failed;
	id _scoreGenerated;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAcousticFalseTriggerMitigationEvaluationContext)
@interface MHSchemaMHAcousticFalseTriggerMitigationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAcousticFalseTriggerMitigationFailed)
@interface MHSchemaMHAcousticFalseTriggerMitigationScoreGenerated : NSObject {
	id _audioDurationInNs;
	id _has;
	id _score;
	id _threshold;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAcousticFalseTriggerMitigationScoreGenerated)
@interface MHSchemaMHAcousticFalseTriggerMitigationStarted : NSObject {
	id _has;
	id _mitigationType;
	id _modelVersion;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAcousticFalseTriggerMitigationStarted)
@interface MHSchemaMHAdMatchingEnded : NSObject {
	id _adBlockerDismissalType;
	id _adBlockerSource;
	id _adName;
	id _has;
	id _shazamScore;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAdMatchingEnded)
@interface MHSchemaMHAdMatchingFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAdMatchingFailed)
@interface MHSchemaMHAdMatchingStarted : NSObject {
	id _modelVersion;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAdMatchingStarted)
@interface MHSchemaMHAdaptiveSiriVolumeTTSVolumeQueried : NSObject {
	id _backgroundNoiseActivityLevel;
	id _backgroundNoiseLevel;
	id _has;
	id _invocationType;
	id _isMediaPlaybackOn;
	id _isPermanentOffsetEnabled;
	id _musicLoudnessLevel;
	id _permanentOffsetFactor;
	id _speakerDistance;
	id _speakerSpeechLevel;
	id _ttsVolume;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAdaptiveSiriVolumeTTSVolumeQueried)
@interface MHSchemaMHAdaptiveSiriVolumeUserIntentDetected : NSObject {
	id _has;
	id _isPermanentOffsetEnabled;
	id _permanentOffsetFactor;
	id _userIntentType;
	id _userIntentVolume;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAdaptiveSiriVolumeUserIntentDetected)
@interface MHSchemaMHApplicationPlaybackAttempted : NSObject {
	id _appBundleName;
	id _appBundleVersion;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHApplicationPlaybackAttempted)
@interface MHSchemaMHAssistantDaemonAudioBluetoothInfo : NSObject {
	id _bluetoothAudioDeviceCategory;
	id _has;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioBluetoothInfo)
@interface MHSchemaMHAssistantDaemonAudioConfigureContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioConfigureContext)
@interface MHSchemaMHAssistantDaemonAudioConfigureEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioConfigureEnded)
@interface MHSchemaMHAssistantDaemonAudioConfigureStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioConfigureStarted)
@interface MHSchemaMHAssistantDaemonAudioFanInfo : NSObject {
	id _currentSpeed;
	id _fanId;
	id _has;
	id _targetSpeed;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioFanInfo)
@interface MHSchemaMHAssistantDaemonAudioFetchRouteContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioFetchRouteContext)
@interface MHSchemaMHAssistantDaemonAudioFetchRouteEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioFetchRouteEnded)
@interface MHSchemaMHAssistantDaemonAudioFetchRouteStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioFetchRouteStarted)
@interface MHSchemaMHAssistantDaemonAudioInitContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioInitContext)
@interface MHSchemaMHAssistantDaemonAudioInitEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioInitEnded)
@interface MHSchemaMHAssistantDaemonAudioInitStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioInitStarted)
@interface MHSchemaMHAssistantDaemonAudioLateBufferDetected : NSObject {
	id _bufferReceiptTimeOffsetInNs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioLateBufferDetected)
@interface MHSchemaMHAssistantDaemonAudioPrepareContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioPrepareContext)
@interface MHSchemaMHAssistantDaemonAudioPrepareEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioPrepareEnded)
@interface MHSchemaMHAssistantDaemonAudioPrepareStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioPrepareStarted)
@interface MHSchemaMHAssistantDaemonAudioPrewarmContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioPrewarmContext)
@interface MHSchemaMHAssistantDaemonAudioPrewarmEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioPrewarmEnded)
@interface MHSchemaMHAssistantDaemonAudioPrewarmStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioPrewarmStarted)
@interface MHSchemaMHAssistantDaemonAudioRecordinFirstBufferReceipt : NSObject {
	id _firstBufferReceiptTimeOffsetInNs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordinFirstBufferReceipt)
@interface MHSchemaMHAssistantDaemonAudioRecordingContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingContext)
@interface MHSchemaMHAssistantDaemonAudioRecordingEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingEnded)
@interface MHSchemaMHAssistantDaemonAudioRecordingFailed : NSObject {
	id _audioInterfaceProductId;
	id _audioInterfaceVendorId;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingFailed)
@interface MHSchemaMHAssistantDaemonAudioRecordingFailureInsufficientPriority : NSObject {
	id _activeSessionDisplayIds;
	id _audioSessionCategory;
	id _audioSessionMode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingFailureInsufficientPriority)
@interface MHSchemaMHAssistantDaemonAudioRecordingFirstBufferContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingFirstBufferContext)
@interface MHSchemaMHAssistantDaemonAudioRecordingFirstBufferStart : NSObject {
	id _audioInterfaceProductName;
	id _audioInterfaceVendorId;
	id _firstBufferStartTimeOffsetInNs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingFirstBufferStart)
@interface MHSchemaMHAssistantDaemonAudioRecordingInterruptionContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingInterruptionContext)
@interface MHSchemaMHAssistantDaemonAudioRecordingInterruptionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingInterruptionEnded)
@interface MHSchemaMHAssistantDaemonAudioRecordingInterruptionStarted : NSObject {
	id _avAudioSessionInterruptionType;
	id _avAudioSessionInterruptorName;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingInterruptionStarted)
@interface MHSchemaMHAssistantDaemonAudioRecordingInterruptionStartedTier1 : NSObject {
	id _activeSessionDisplayIds;
	id _audioSessionCategory;
	id _audioSessionMode;
	id _has;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingInterruptionStartedTier1)
@interface MHSchemaMHAssistantDaemonAudioRecordingLastBufferContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingLastBufferContext)
@interface MHSchemaMHAssistantDaemonAudioRecordingLastBufferReceipt : NSObject {
	id _has;
	id _lastAudioRecordBufferReceiptTimeOffsetInNs;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingLastBufferReceipt)
@interface MHSchemaMHAssistantDaemonAudioRecordingLastBufferStart : NSObject {
	id _has;
	id _lastAudioRecordBufferStartTimeOffsetInNs;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingLastBufferStart)
@interface MHSchemaMHAssistantDaemonAudioRecordingMissedBufferDetected : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingMissedBufferDetected)
@interface MHSchemaMHAssistantDaemonAudioRecordingStarted : NSObject {
	id _audioInputRoute;
	id _audioInterfaceProductId;
	id _audioInterfaceVendorId;
	id _has;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioRecordingStarted)
@interface MHSchemaMHAssistantDaemonAudioSessionSetActiveContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioSessionSetActiveContext)
@interface MHSchemaMHAssistantDaemonAudioSessionSetActiveEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioSessionSetActiveEnded)
@interface MHSchemaMHAssistantDaemonAudioSessionSetActiveStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioSessionSetActiveStarted)
@interface MHSchemaMHAssistantDaemonAudioSessionSetInactiveContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioSessionSetInactiveContext)
@interface MHSchemaMHAssistantDaemonAudioSessionSetInactiveEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioSessionSetInactiveEnded)
@interface MHSchemaMHAssistantDaemonAudioSessionSetInactiveStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioSessionSetInactiveStarted)
@interface MHSchemaMHAssistantDaemonAudioStartRecordingContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioStartRecordingContext)
@interface MHSchemaMHAssistantDaemonAudioStartRecordingEnded : NSObject {
	id _activeSessionDisplayIds;
	id _fanInfos;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioStartRecordingEnded)
@interface MHSchemaMHAssistantDaemonAudioStartRecordingStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioStartRecordingStarted)
@interface MHSchemaMHAssistantDaemonAudioStopRecordingContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioStopRecordingContext)
@interface MHSchemaMHAssistantDaemonAudioStopRecordingEnded : NSObject {
	id _fanInfos;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioStopRecordingEnded)
@interface MHSchemaMHAssistantDaemonAudioStopRecordingeStarted : NSObject {
	id _has;
	id _stopReason;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioStopRecordingeStarted)
@interface MHSchemaMHAssistantDaemonAudioTwoShotTransitionContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioTwoShotTransitionContext)
@interface MHSchemaMHAssistantDaemonAudioTwoShotTransitionEnded : NSObject {
	id _has;
	id _suppresedAlert;
	id _timedOut;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioTwoShotTransitionEnded)
@interface MHSchemaMHAssistantDaemonAudioTwoShotTransitionStarted : NSObject {
	id _has;
	id _promptType;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAssistantDaemonAudioTwoShotTransitionStarted)
@interface MHSchemaMHAttendingContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAttendingContext)
@interface MHSchemaMHAttendingEnded : NSObject {
	id _endReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAttendingEnded)
@interface MHSchemaMHAttendingStarted : NSObject {
	id _has;
	id _startReason;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAttendingStarted)
@interface MHSchemaMHAudioDucked : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHAudioDucked)
@interface MHSchemaMHCarplayLanguageMismatch : NSObject {
	id _carHeadUnitSelectedLocale;
	id _carplayTriggerMode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHCarplayLanguageMismatch)
@interface MHSchemaMHClientEvent : NSObject {
	id _acousticFalseTriggerMitigationEvaluationContext;
	id _adaptiveSiriVolumeTTSVolumeQueried;
	id _adaptiveSiriVolumeUserIntentDetected;
	id _adblockerContext;
	id _applicationPlaybackAttempted;
	id _asrAudioConfigureStarted;
	id _assistantDaemonAudioBluetoothInfo;
	id _assistantDaemonAudioConfigureContext;
	id _assistantDaemonAudioFetchRouteContext;
	id _assistantDaemonAudioInitContext;
	id _assistantDaemonAudioLateBufferDetected;
	id _assistantDaemonAudioPrepareContext;
	id _assistantDaemonAudioPrewarmContext;
	id _assistantDaemonAudioRecordingContext;
	id _assistantDaemonAudioRecordingFailureInsufficientPriority;
	id _assistantDaemonAudioRecordingFirstBufferContext;
	id _assistantDaemonAudioRecordingInterruptionContext;
	id _assistantDaemonAudioRecordingInterruptionStartedTier1;
	id _assistantDaemonAudioRecordingLastBufferContext;
	id _assistantDaemonAudioRecordingMissedBufferDetected;
	id _assistantDaemonAudioSessionSetActiveContext;
	id _assistantDaemonAudioSessionSetInactiveContext;
	id _assistantDaemonAudioStartRecordingContext;
	id _assistantDaemonAudioStopRecordingContext;
	id _assistantDaemonAudioTwoShotTransitionContext;
	id _attendingContext;
	id _audioDucked;
	id _audioRecordingFailed;
	id _carPlayLangaugeMismatched;
	id _coreSpeechPreprocessorCompleted;
	id _crownPressed;
	id _darwinConnectedDeviceWakeContext;
	id _endpointDelayContext;
	id _endpointDetected;
	id _endpointLatencyInfoReported;
	id _endpointerAccessibleContext;
	id _endpointerUsed;
	id _eventMetadata;
	id _finalMitigationRecommendation;
	id _latticeFalseTriggerMitigationEvaluationContext;
	id _mhId;
	id _odldFalseTriggerMitigated;
	id _onDeviceEndpointerContext;
	id _rtsFalseRejectDetected;
	id _rtsFirstPassPolicyTriggered;
	id _rtsSecondPassPolicyDecisionMade;
	id _rtsTriggered;
	id _serverEndpointerContext;
	id _siriDirectedSpeechDetectionFailed;
	id _siriLaunchRequestContext;
	id _speakerFalseTriggerMitigated;
	id _speakerIdEnrollmentDataReportedTier1;
	id _speakerIdModelOneSessionReportedTier1;
	id _speakerIdModelSelectedClockSessionInfoTier1;
	id _speechDetectorContext;
	id _speechStopDetected;
	id _stoppedListeningForSpeechContinuation;
	id _trpCreated;
	id _unintendedResponseSuppressionExecutionContext;
	id _userEngagementModelContext;
	id _userSpeakingContext;
	id _voiceProfileICloudSyncFinished;
	id _voiceProfileOnboarded;
	id _voiceTriggerContext;
	id _voiceTriggerRePrompted;
	id _voiceTriggerRejectDetected;
	id _voiceTriggerTwoShotDetected;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHClientEvent)
@interface MHSchemaMHClientEventMetadata : NSObject {
	id _mhId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHClientEventMetadata)
@interface MHSchemaMHCoreSpeechPreprocessorCompleted : NSObject {
	id _aboveNinetyFivepcOfMax;
	id _absMaxVal;
	id _beepLocation;
	id _beepPower;
	id _has;
	id _initialContinousZeros;
	id _maxContinousZeros;
	id _midSegmentContinousZeros;
	id _numTotalInputSamples;
	id _numTotalOutputSamples;
	id _originalPower;
	id _signalPower;
	id _statsComputed;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHCoreSpeechPreprocessorCompleted)
@interface MHSchemaMHCoreSpeechZeroFilterRunPair : NSObject {
	id _has;
	id _zeroRunLength;
	id _zeroRunStartingSample;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHCoreSpeechZeroFilterRunPair)
@interface MHSchemaMHCrownPressed : NSObject {
	id _has;
	id _isAlwaysOnMicAudioUsed;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHCrownPressed)
@interface MHSchemaMHDarwinConnectedDeviceWakeContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHDarwinConnectedDeviceWakeContext)
@interface MHSchemaMHDarwinConnectedDeviceWakeEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHDarwinConnectedDeviceWakeEnded)
@interface MHSchemaMHDarwinConnectedDeviceWakeFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHDarwinConnectedDeviceWakeFailed)
@interface MHSchemaMHDarwinConnectedDeviceWakeStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHDarwinConnectedDeviceWakeStarted)
@interface MHSchemaMHEndpointDelayContext : NSObject {
	id _endpointDelayInNs;
	id _endpointDelayInNsV2;
	id _endpointModelDelayInNs;
	id _has;
	id _speakingEndInNs;
	id _speakingStartInNs;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointDelayContext)
@interface MHSchemaMHEndpointDetected : NSObject {
	id _asrFeatureLatencyDistribution;
	id _audioSkippedDurationInNs;
	id _derivedBufferTimeFromHistoricalAudio;
	id _endpointAudioDurationInNs;
	id _endpointFeaturesAtEndpoint;
	id _endpointModelConfigVersion;
	id _endpointResetPositionInNs;
	id _endpointedBufferTimeInNs;
	id _endpointerDecisionLagInNs;
	id _endpointerScore;
	id _endpointerThreshold;
	id _endpointerType;
	id _extraDelayInNs;
	id _firstBufferTimeInNs;
	id _has;
	id _timeoutMetadata;
	id _trpDetectionType;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointDetected)
@interface MHSchemaMHEndpointFeaturesAtEndpoint : NSObject {
	id _acousticEndpointerScore;
	id _clientSilenceFramesCountInNs;
	id _clientSilenceProbability;
	id _endOfSentenceLikelihood;
	id _has;
	id _rcEndOfSentenceLikelihood;
	id _rcServerFeaturesLatency;
	id _rcTrailingSilenceDuration;
	id _rcWordCount;
	id _serverFeaturesLatencyInNs;
	id _silencePosterior;
	id _silencePosteriorFrameCountInNs;
	id _trailingSilenceDurationInNs;
	id _wordCount;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointFeaturesAtEndpoint)
@interface MHSchemaMHEndpointLatencyInfoReported : NSObject {
	id _coreSpeechTrailingPacketLatency;
	id _coreSpeechTrailingPacketLatencyInfo;
	id _firstPacketLatencyInNs;
	id _has;
	id _trailingPacketLatency;
	id _trailingPacketLatencyInfo;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointLatencyInfoReported)
@interface MHSchemaMHEndpointerAccessibleContext : NSObject {
	id _accessibleEndpointerLevel;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointerAccessibleContext)
@interface MHSchemaMHEndpointerTimeoutMetadata : NSObject {
	id _has;
	id _isTimeout;
	id _timeoutThresholdInNs;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointerTimeoutMetadata)
@interface MHSchemaMHEndpointerUsed : NSObject {
	id _endpointer;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHEndpointerUsed)
@interface MHSchemaMHLatticeFalseTriggerMitigationEnded : NSObject {
	id _has;
	id _score;
	id _threshold;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHLatticeFalseTriggerMitigationEnded)
@interface MHSchemaMHLatticeFalseTriggerMitigationEvaluationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHLatticeFalseTriggerMitigationEvaluationContext)
@interface MHSchemaMHLatticeFalseTriggerMitigationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHLatticeFalseTriggerMitigationFailed)
@interface MHSchemaMHLatticeFalseTriggerMitigationStarted : NSObject {
	id _modelVersion;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHLatticeFalseTriggerMitigationStarted)
@interface MHSchemaMHMitigationDecisionRecommended : NSObject {
	id _has;
	id _isMitigationRecommended;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHMitigationDecisionRecommended)
@interface MHSchemaMHOdldFalseTriggerMitigated : NSObject {
	id _anchorRequestId;
	id _anchorSocialScore;
	id _conversationalOdldScore;
	id _errorCode;
	id _errorMessage;
	id _has;
	id _modelVersion;
	id _odldScore;
	id _odldScoreThreshold;
	id _previousRequestId;
	id _socialScore;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHOdldFalseTriggerMitigated)
@interface MHSchemaMHOnDeviceEndpointerContext : NSObject {
	id _enabled;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHOnDeviceEndpointerContext)
@interface MHSchemaMHRTSFalseRejectDetected : NSObject {
	id _assetVersion;
	id _audioModelVersion;
	id _gestureModelVersion;
	id _has;
	id _policyModelVersion;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHRTSFalseRejectDetected)
@interface MHSchemaMHRaiseToSpeakFirstPassPolicyTriggered : NSObject {
	id _firstPassTriggerScore;
	id _has;
	id _isReplayModeEnabled;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHRaiseToSpeakFirstPassPolicyTriggered)
@interface MHSchemaMHRaiseToSpeakSecondPassPolicyDecisionMade : NSObject {
	id _has;
	id _isReplayModeEnabled;
	id _isSecondPassTriggered;
	id _processedAudioDurationInMs;
	id _speakingProbability;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHRaiseToSpeakSecondPassPolicyDecisionMade)
@interface MHSchemaMHRaiseToSpeakTriggered : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHRaiseToSpeakTriggered)
@interface MHSchemaMHSelfTriggerSuppressionSession : NSObject {
	id _audioSource;
	id _has;
	id _isBluetoothSpeakerActive;
	id _isBuiltInSpeakerActive;
	id _numSelfTriggersDetectedInSession;
	id _sessionDurationInSeconds;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSelfTriggerSuppressionSession)
@interface MHSchemaMHServerEndpointerContext : NSObject {
	id _enabled;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHServerEndpointerContext)
@interface MHSchemaMHSiriDirectedSpeechDetectionFailed : NSObject {
	id _errorCode;
	id _errorMessage;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSiriDirectedSpeechDetectionFailed)
@interface MHSchemaMHSiriLaunchRequestContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSiriLaunchRequestContext)
@interface MHSchemaMHSiriLaunchRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSiriLaunchRequestEnded)
@interface MHSchemaMHSiriLaunchRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSiriLaunchRequestStarted)
@interface MHSchemaMHSpeakerFalseTriggerMitigated : NSObject {
	id _errorCode;
	id _errorMessage;
	id _has;
	id _modelVersion;
	id _processedAudioDurationInNs;
	id _speakerMatchScore;
	id _thresholdScore;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeakerFalseTriggerMitigated)
@interface MHSchemaMHSpeakerIdDataCollectionEnrollmentDataReportedTier1 : NSObject {
	id _deviceType;
	id _enrollmentDataDedupeHashBytes;
	id _enrollmentUtterances;
	id _productVersion;
	id _siriInputLocale;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeakerIdDataCollectionEnrollmentDataReportedTier1)
@interface MHSchemaMHSpeakerIdDataCollectionEnrollmentUtterance : NSObject {
	id _approximateGenerationTimeStamp;
	id _enrollmentDonationId;
	id _has;
	id _triggerPhrase;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeakerIdDataCollectionEnrollmentUtterance)
@interface MHSchemaMHSpeakerIdDataCollectionSampleSessionReportedTier1 : NSObject {
	id _clockSessionInfo;
	id _enrollmentData;
	id _systemBuild;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeakerIdDataCollectionSampleSessionReportedTier1)
@interface MHSchemaMHSpeakerIdDataCollectionSelectedClockSessionInfoTier1 : NSObject {
	id _approximateSessionTimeStamp;
	id _clockIdentifier;
	id _has;
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeakerIdDataCollectionSelectedClockSessionInfoTier1)
@interface MHSchemaMHSpeechDetectorContext : NSObject {
	id _ended;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeechDetectorContext)
@interface MHSchemaMHSpeechDetectorEnded : NSObject {
	id _amountOfSpeechDetectedInMs;
	id _has;
	id _previousRequestId;
	id _startSpeechDetectionThresholdInMs;
	id _timeSinceLastAcceptedRequestInNs;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeechDetectorEnded)
@interface MHSchemaMHSpeechStopDetected : NSObject {
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHSpeechStopDetected)
@interface MHSchemaMHStatisticDistributionInfo : NSObject {
	id _avg;
	id _has;
	id _max;
	id _median;
	id _min;
	id _num;
	id _p95;
	id _std;
	id _warmup;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHStatisticDistributionInfo)
@interface MHSchemaMHStoppedListeningForSpeechContinuation : NSObject {
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHStoppedListeningForSpeechContinuation)
@interface MHSchemaMHTRPCreated : NSObject {
	id _resultCandidateId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHTRPCreated)
@interface MHSchemaMHTrailingPacketLatencyInfo : NSObject {
	id _avg;
	id _has;
	id _max;
	id _median;
	id _min;
	id _num;
	id _p95;
	id _std;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHTrailingPacketLatencyInfo)
@interface MHSchemaMHUnintendedResponseSuppressionEnded : NSObject {
	id _has;
	id _mitigationAssetVersion;
	id _modelVersion;
	id _score;
	id _speakerIDThreshold;
	id _speakerIdScoreThreshold;
	id _threshold;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUnintendedResponseSuppressionEnded)
@interface MHSchemaMHUnintendedResponseSuppressionEvaluationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUnintendedResponseSuppressionEvaluationContext)
@interface MHSchemaMHUnintendedResponseSuppressionFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUnintendedResponseSuppressionFailed)
@interface MHSchemaMHUnintendedResponseSuppressionStarted : NSObject {
	id _aftmScore;
	id _has;
	id _lrnnScore;
	id _numAsrRecords;
	id _numTokensTopPath;
	id _trailingSilenceDurationInNs;
	id _uemScore;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUnintendedResponseSuppressionStarted)
@interface MHSchemaMHUserEngagementAccumulatedAggregationStats : NSObject {
	id _aggregationStartTimestamp;
	id _aggregationStats;
	id _cohortType;
	id _has;
	id _intendedRequestRatio;
	id _numberOfDaysAggregation;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserEngagementAccumulatedAggregationStats)
@interface MHSchemaMHUserEngagementAggregatedStats : NSObject {
	id _has;
	id _intendedRequestCount;
	id _intendedRequestRatio;
	id _mitigationType;
	id _modelVersion;
	id _requestCount;
	id _triggeredMechanismRequestRatio;
	id _unintendedRequestCount;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserEngagementAggregatedStats)
@interface MHSchemaMHUserEngagementFalseTriggerMitigationEvaluationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserEngagementFalseTriggerMitigationEvaluationContext)
@interface MHSchemaMHUserEngagementFalseTriggerMitigationFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserEngagementFalseTriggerMitigationFailed)
@interface MHSchemaMHUserEngagementFalseTriggerMitigationScoreGenerated : NSObject {
	id _has;
	id _uemScore;
	id _uemThreshold;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserEngagementFalseTriggerMitigationScoreGenerated)
@interface MHSchemaMHUserEngagementFalseTriggerMitigationStarted : NSObject {
	id _accumulatedAggregationStats;
	id _has;
	id _modelVersion;
	id _uiWaitTimeInSeconds;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserEngagementFalseTriggerMitigationStarted)
@interface MHSchemaMHUserSpeakingContext : NSObject {
	id _ended;
	id _startedOrChanged;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserSpeakingContext)
@interface MHSchemaMHUserSpeakingEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserSpeakingEnded)
@interface MHSchemaMHUserSpeakingStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHUserSpeakingStarted)
@interface MHSchemaMHVoiceAdBlockerContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceAdBlockerContext)
@interface MHSchemaMHVoiceProfileConfusionScore : NSObject {
	id _has;
	id _homeMemberUserId;
	id _similarityScore;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceProfileConfusionScore)
@interface MHSchemaMHVoiceProfileConfusionScoresForEnrollmentUtterance : NSObject {
	id _enrollmentUtteranceNumber;
	id _has;
	id _voiceProfileConfusionScores;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceProfileConfusionScoresForEnrollmentUtterance)
@interface MHSchemaMHVoiceProfileICloudSyncFinished : NSObject {
	id _enrollmentId;
	id _has;
	id _isVoiceProfileSyncSuccess;
	id _locale;
	id _voiceProfileSyncFailureReason;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceProfileICloudSyncFinished)
@interface MHSchemaMHVoiceProfileOnboarded : NSObject {
	id _confusionScoresForEnrollmentUtterances;
	id _has;
	id _voiceProfilePitchInHz;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceProfileOnboarded)
@interface MHSchemaMHVoiceTriggerContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerContext)
@interface MHSchemaMHVoiceTriggerEventInfo : NSObject {
	id _activeChannel;
	id _analyzerPrependingSamples;
	id _analyzerTrailingSamples;
	id _audioProviderUUID;
	id _biometricClue;
	id _captureFilePath;
	id _clientStartSampleCount;
	id _configDataHash;
	id _configPath;
	id _configVersion;
	id _cumulativeDowntimeInSec;
	id _cumulativeUptimeInSec;
	id _deltaTimeInNsFromlastPHSReject;
	id _deviceHandheld;
	id _didAudioStall;
	id _didWakeAP;
	id _displayWakeTimeOffsetInNs;
	id _downtimeInSec;
	id _effectiveThreshold;
	id _enhancedCarplayTriggerMode;
	id _extraSamplesAtStart;
	id _hardwareSamplerate;
	id _has;
	id _hostPowerStateAtTrigger;
	id _isBargeIn;
	id _isContinuous;
	id _isHSJSTriggerFromAlwaysOnMicBuffer;
	id _isMaximized;
	id _isMediaPlaying;
	id _isSecondChance;
	id _isTriggerEvent;
	id _isWakeFromSleep;
	id _lastConsecutivePHSRejects;
	id _lastConsecutiveVTRejects;
	id _lastDisplayWakeTimeOffsetInNs;
	id _mediaVolume;
	id _neptuneDetectionApiScore;
	id _onBatteryPower;
	id _recognizerScaleFactor;
	id _recognizerScore;
	id _recognizerThresholdOffset;
	id _recognizerWaitTimeInNs;
	id _remoteMicVADMyriadThreshold;
	id _remoteMicVADScore;
	id _remoteMicVADThreshold;
	id _satBeingTrained;
	id _satNumTrainingUtterances;
	id _satScore;
	id _satThreshold;
	id _satTriggered;
	id _secondPassAnalyerEndSampleCount;
	id _secondPassAnalyerStartSampleCount;
	id _secondPassAssetLoadCompleteTimeInNs;
	id _secondPassAssetLoadStartTimeInNs;
	id _secondPassAssetQueryCompleteTimeInNs;
	id _secondPassAssetQueryStartTimeInNs;
	id _secondPassAudioStreamReadyTimeInNs;
	id _secondPassAudioStreamStartTimeInNs;
	id _secondPassCheckerModelKeywordDetectionEndTimeInNs;
	id _secondPassCheckerModelKeywordDetectionStartTimeInNs;
	id _secondPassFirstAudioPacketReceptionTimeInNs;
	id _secondPassLastAudioPacketReceptionTimeInNs;
	id _shadowMicScore;
	id _shadowMicScoreThresholdForVAD;
	id _siriIsActiveOrOtherAssertion;
	id _tdSpeakerRecognizerCombinationWeight;
	id _tdSpeakerRecognizerCombinedScore;
	id _tdSpeakerRecognizerCombinedThreshold;
	id _tdSpeakerRecognizerScore;
	id _threshold;
	id _totalSampleCount;
	id _totalSamplesAtEndOfCapture;
	id _totalSamplesAtTriggerEnd;
	id _totalSamplesAtTriggerStart;
	id _triggerDurationInNs;
	id _triggerEndNs;
	id _triggerEndSampleCount;
	id _triggerEndTime;
	id _triggerEndTimeOffsetInNs;
	id _triggerExplicitSatScore;
	id _triggerExplicitTDSRSatScore;
	id _triggerFireNs;
	id _triggerFireSampleCount;
	id _triggerFireTimeOffsetInNs;
	id _triggerFiredTime;
	id _triggerPhrase;
	id _triggerScore;
	id _triggerStartNs;
	id _triggerStartSampleCount;
	id _triggerStartTime;
	id _triggerStartTimeOffsetInNs;
	id _twoShotAudibleFeedbackDelayInNs;
	id _uptimeInSec;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerEventInfo)
@interface MHSchemaMHVoiceTriggerFirstPassDailyMetadata : NSObject {
	id _configVersion;
	id _hardwareSampleRate;
	id _has;
	id _mitigationAssetVersion;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerFirstPassDailyMetadata)
@interface MHSchemaMHVoiceTriggerFirstPassStatistic : NSObject {
	id _firstPassPeakScoreHS;
	id _firstPassPeakScoreJS;
	id _firstPassTriggerSource;
	id _has;
	id _invocationTypeId;
	id _keywordThresholdHS;
	id _keywordThresholdJS;
	id _mitigationScore;
	id _recognizerScoreHS;
	id _recognizerScoreJS;
	id _repetitionSimilarityScore;
	id _secondsSinceEpoch;
	id _tdSpeakerRecognizerCombinedScore;
	id _tdSpeakerRecognizerCombinedThresholdHS;
	id _tdSpeakerRecognizerCombinedThresholdJS;
	id _triggerScoreHS;
	id _triggerScoreJS;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerFirstPassStatistic)
@interface MHSchemaMHVoiceTriggerRePrompted : NSObject {
	id _has;
	id _isRePrompted;
	id _lastWhenRePrompted;
	id _siriSpeechID;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerRePrompted)
@interface MHSchemaMHVoiceTriggerRejectDetected : NSObject {
	id _checkerHSRejectBeforeActivationCount;
	id _checkerHSRejectBeforeActivationScores;
	id _checkerHSRejectBeforeActivationTimeDiffInNs;
	id _checkerHSThreshold;
	id _checkerJSRejectBeforeActivationCount;
	id _checkerJSRejectBeforeActivationScores;
	id _checkerJSRejectBeforeActivationTimeDiffInNs;
	id _checkerJSThreshold;
	id _has;
	id _phsRejectBeforeActivationCount;
	id _phsRejectBeforeActivationScores;
	id _phsRejectBeforeActivationTimeDiffInNs;
	id _phsThreshold;
	id _pjsThreshold;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerRejectDetected)
@interface MHSchemaMHVoiceTriggerSecondPassCancelled : NSObject {
	id _voiceTriggerEventInfo;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerSecondPassCancelled)
@interface MHSchemaMHVoiceTriggerSecondPassRejected : NSObject {
	id _has;
	id _reason;
	id _voiceTriggerEventInfo;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerSecondPassRejected)
@interface MHSchemaMHVoiceTriggerSecondPassStarted : NSObject {
	id _channelSelectionScores;
	id _earlyDetectFiredTime;
	id _earlyDetectFiredTimeOffsetInNs;
	id _firstPassChannelSelectionDelayNs;
	id _firstPassDetectedChannel;
	id _firstPassEndSampleCount;
	id _firstPassFireSampleCount;
	id _firstPassInfoDispatchTimeInNs;
	id _firstPassInfoReceptionTimeInNs;
	id _firstPassMasterChannelScoreBoost;
	id _firstPassOnsetChannel;
	id _firstPassOnsetScore;
	id _firstPassPrimaryChannelScoreBoost;
	id _firstPassScore;
	id _firstPassStartSampleCount;
	id _firstPassTriggerSource;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerSecondPassStarted)
@interface MHSchemaMHVoiceTriggerSecondPassTriggered : NSObject {
	id _voiceTriggerEventInfo;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerSecondPassTriggered)
@interface MHSchemaMHVoiceTriggerTwoShotDetected : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MHSchemaMHVoiceTriggerTwoShotDetected)
@interface MTSchemaMTASRStateUpdated : NSObject {
	id _asrState;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTASRStateUpdated)
@interface MTSchemaMTApiInvocationMetadata : NSObject {
	id _localePair;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTApiInvocationMetadata)
@interface MTSchemaMTAppBackgroundedTier1 : NSObject {
	id _localePair;
	id _translationPayload;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTAppBackgroundedTier1)
@interface MTSchemaMTAppInvocationMetadata : NSObject {
	id _audioChannel;
	id _autoTranslateSessionId;
	id _conversationTabView;
	id _displayMode;
	id _has;
	id _isGenderAlternativeEnabled;
	id _isPlayTranslationsEnabled;
	id _localePair;
	id _tabName;
	id _tabSessionId;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTAppInvocationMetadata)
@interface MTSchemaMTAppNextButtonTappedTier1 : NSObject {
	id _localePair;
	id _translationPayload;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTAppNextButtonTappedTier1)
@interface MTSchemaMTAppTextBoxDismissedTier1 : NSObject {
	id _localePair;
	id _translationPayload;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTAppTextBoxDismissedTier1)
@interface MTSchemaMTAppTimedOutTier1 : NSObject {
	id _localePair;
	id _translationPayload;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTAppTimedOutTier1)
@interface MTSchemaMTBatchRequestCancelled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTBatchRequestCancelled)
@interface MTSchemaMTBatchRequestContext : NSObject {
	id _cancelled;
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTBatchRequestContext)
@interface MTSchemaMTBatchRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTBatchRequestEnded)
@interface MTSchemaMTBatchRequestFailed : NSObject {
	id _error;
	id _has;
	id _numParagraphFailures;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTBatchRequestFailed)
@interface MTSchemaMTBatchRequestStarted : NSObject {
	id _has;
	id _numParagraphs;
	id _sequenceNumber;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTBatchRequestStarted)
@interface MTSchemaMTClientEventMetadata : NSObject {
	id _mtId;
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTClientEventMetadata)
@interface MTSchemaMTClientEventV2 : NSObject {
	id _appBackgrounded;
	id _appNextButtonTapped;
	id _appTextBoxDismissed;
	id _appTimedOut;
	id _asrStateUpdated;
	id _batchRequestContext;
	id _eventMetadata;
	id _frameworkRequestResponseReceived;
	id _frameworkRequestSent;
	id _invocationContext;
	id _invocationStartedTier1;
	id _languageDisambiguationUISelected;
	id _languageDisambiguationUIShown;
	id _languageIdentificationCompleted;
	id _localePairResolved;
	id _translationTTSPlayed;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTClientEventV2)
@interface MTSchemaMTError : NSObject {
	id _errorCode;
	id _errorDomain;
	id _errorMessage;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTError)
@interface MTSchemaMTFrameworkRequestResponseReceived : NSObject {
	id _frameworkRequestId;
	id _has;
	id _numSentences;
	id _requestRoute;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTFrameworkRequestResponseReceived)
@interface MTSchemaMTFrameworkRequestSent : NSObject {
	id _frameworkRequestId;
	id _has;
	id _qssSessionId;
	id _requestRoute;
	id _requestSize;
	id _requestType;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTFrameworkRequestSent)
@interface MTSchemaMTInvocationCancelled : NSObject {
	id _exists;
	id _has;
	id _localePair;
	id _qssSessionId;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTInvocationCancelled)
@interface MTSchemaMTInvocationContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTInvocationContext)
@interface MTSchemaMTInvocationEnded : NSObject {
	id _exists;
	id _has;
	id _localePair;
	id _qssSessionId;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTInvocationEnded)
@interface MTSchemaMTInvocationFailed : NSObject {
	id _error;
	id _localePair;
	id _qssSessionId;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTInvocationFailed)
@interface MTSchemaMTInvocationStarted : NSObject {
	id _apiInvocationMetadata;
	id _appInvocationMetadata;
	id _displayMode;
	id _has;
	id _inputSource;
	id _invocationType;
	id _isExplicitLanguageFilterEnabled;
	id _isLanguageIdentificationEnabled;
	id _isOnDeviceTranslation;
	id _linkId;
	id _mobileAssetConfigVersion;
	id _qssSessionId;
	id _task;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTInvocationStarted)
@interface MTSchemaMTInvocationStartedTier1 : NSObject {
	id _appBundleId;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTInvocationStartedTier1)
@interface MTSchemaMTLanguageDisambiguationUISelected : NSObject {
	id _has;
	id _locale;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTLanguageDisambiguationUISelected)
@interface MTSchemaMTLanguageDisambiguationUIShown : NSObject {
	id _locales;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTLanguageDisambiguationUIShown)
@interface MTSchemaMTLanguageIdentificationCompleted : NSObject {
	id _has;
	id _inputSource;
	id _lidConfidences;
	id _topLocale;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTLanguageIdentificationCompleted)
@interface MTSchemaMTLanguageIdentificationConfidence : NSObject {
	id _confidenceInThousands;
	id _has;
	id _locale;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTLanguageIdentificationConfidence)
@interface MTSchemaMTLocalePair : NSObject {
	id _has;
	id _sourceLocale;
	id _targetLocale;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTLocalePair)
@interface MTSchemaMTLocalePairResolved : NSObject {
	id _localePair;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTLocalePairResolved)
@interface MTSchemaMTTranslationTTSPlayed : NSObject {
	id _audioChannel;
	id _has;
	id _isAutoplayTranslation;
	id _playbackSpeed;
	id _sourceOrTarget;
}
@end
STUBGEN_CLASS_IMPL(MTSchemaMTTranslationTTSPlayed)
@interface MWTSchemaMWTCheckpointReported : NSObject {
	id _has;
	id _stepType;
}
@end
STUBGEN_CLASS_IMPL(MWTSchemaMWTCheckpointReported)
@interface MWTSchemaMWTClientEvent : NSObject {
	id _eventMetadata;
	id _mwtCheckpointReported;
	id _mwtMusicMetadataReported;
	id _mwtVMCpuStatsReported;
}
@end
STUBGEN_CLASS_IMPL(MWTSchemaMWTClientEvent)
@interface MWTSchemaMWTEventMetadata : NSObject {
	id _mwtId;
	id _requestId;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(MWTSchemaMWTEventMetadata)
@interface MWTSchemaMWTMusicMetadataReported : NSObject {
	id _assetEndPoint;
	id _assetLocation;
	id _assetSource;
	id _audioQueueType;
	id _cmInitialStartupItemCreationToLtluDurationInMs;
	id _cmInitialStartupItemCreationToReadyToPlayDurationInMs;
	id _contentConnectionTlsHandshakeDurationInMs;
	id _contentFirstSegmentDurationInMs;
	id _endPointType;
	id _errorResolutionType;
	id _formatBitDepth;
	id _formatBitrate;
	id _formatChannels;
	id _formatCodec;
	id _formatLayout;
	id _formatLayoutValue;
	id _formatSampleRate;
	id _formatTier;
	id _has;
	id _hasBagWaitTime;
	id _hasLeaseWaitTime;
	id _hasLookupWaitTime;
	id _hasMediaRedownloadWaitTime;
	id _hasSubscriptionAssetLoadWaitTime;
	id _hasSuzeLeaseWaitTime;
	id _isAccountDataReady;
	id _isAutoPlay;
	id _isDelegatedPlayback;
	id _isFirstPlayAfterAppLaunch;
	id _isHlsKeysReady;
	id _isInterruptingPlayback;
	id _isLeaseReady;
	id _isMiniSinfAvailable;
	id _isNonDefaultUser;
	id _isOfflineKeyReady;
	id _isOnlineKeyReady;
	id _isPrimaryUser;
	id _isRemoteSetQueue;
	id _isSharePlayPlayback;
	id _isShuffled;
	id _isStoreBagReady;
	id _isSuzeLease;
	id _masterPlaylistConnectionTlsHandshakeDurationInMs;
	id _masterPlaylistRequestDurationInMs;
	id _musicDomain;
	id _networkConnectionType;
	id _numberOfSpeakers;
	id _prefetchedMetadataSource;
	id _queueSize;
	id _queueType;
	id _routeConfiguration;
	id _routeType;
	id _streamingContentType;
	id _subPlaylistConnectionTlsHandshakeDurationInMs;
	id _subPlaylistRequestDurationInMs;
	id _subscriptionType;
	id _wasMediaLibraryDatabaseUpgraded;
}
@end
STUBGEN_CLASS_IMPL(MWTSchemaMWTMusicMetadataReported)
@interface MWTSchemaMWTVMCPUStatsReported : NSObject {
	id _compressions;
	id _cpuTicksIdle;
	id _cpuTicksNice;
	id _cpuTicksSystem;
	id _cpuTicksUser;
	id _decompressions;
	id _faults;
	id _has;
	id _pageins;
	id _snapshotStage;
}
@end
STUBGEN_CLASS_IMPL(MWTSchemaMWTVMCPUStatsReported)
@interface NETSchemaNETBluetoothDevice : NSObject {
	id _has;
	id _index;
	id _rssi;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETBluetoothDevice)
@interface NETSchemaNETClientEvent : NSObject {
	id _debugNetworkConnectionStatePreparationSnapshotCaptured;
	id _debugNetworkConnectionStateReadySnapshotCaptured;
	id _debugSessionConnectionSnapshotCaptured;
	id _eventMetadata;
	id _networkConnectionStatePreparationSnapshotCaptured;
	id _networkConnectionStateReadySnapshotCaptured;
	id _peerConnectionFailed;
	id _sessionConnectionFailed;
	id _sessionConnectionHttpHeaderCreated;
	id _sessionConnectionSnapshotCaptured;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETClientEvent)
@interface NETSchemaNETClientEventMetadata : NSObject {
	id _has;
	id _netId;
	id _networkConnectionId;
	id _provider;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETClientEventMetadata)
@interface NETSchemaNETDebugNetworkConnectionStatePreparationSnapshotCaptured : NSObject {
	id _connectionInfo;
	id _has;
	id _hasIpv4;
	id _hasIpv6;
	id _isConstrained;
	id _isExpensive;
	id _pathGateways;
	id _pathInterfaces;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugNetworkConnectionStatePreparationSnapshotCaptured)
@interface NETSchemaNETDebugNetworkConnectionStateReadySnapshotCaptured : NSObject {
	id _connectionEstablishmentProtocols;
	id _durationInMs;
	id _has;
	id _proxyConfiguration;
	id _resolutions;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugNetworkConnectionStateReadySnapshotCaptured)
@interface NETSchemaNETDebugNetworkInterface : NSObject {
	id _bytesReceived;
	id _bytesRetransmitted;
	id _bytesSent;
	id _bytesUnacked;
	id _duplicateBytesReceived;
	id _has;
	id _networkInterface;
	id _outOfOrderBytesReceived;
	id _packetsReceived;
	id _packetsSent;
	id _rttBest;
	id _rttCurrent;
	id _rttSmoothed;
	id _rttVariance;
	id _sendBandwidth;
	id _sendBufferBytes;
	id _subflowSwitchCount;
	id _synRetransmits;
	id _tfoSynDataAcked;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugNetworkInterface)
@interface NETSchemaNETDebugSessionConnectionNetwork : NSObject {
	id _connectedSubflowCount;
	id _has;
	id _openTimeInMs;
	id _signalStrengthBars;
	id _wiFiPhyMode;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugSessionConnectionNetwork)
@interface NETSchemaNETDebugSessionConnectionPingInfo : NSObject {
	id _has;
	id _meanPingInMs;
	id _pingCount;
	id _unacknowledgedPingCount;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugSessionConnectionPingInfo)
@interface NETSchemaNETDebugSessionConnectionQuality : NSObject {
	id _has;
	id _symptomsCellularHistorical;
	id _symptomsCellularInstant;
	id _symptomsWiFiHistorical;
	id _symptomsWiFiInstant;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugSessionConnectionQuality)
@interface NETSchemaNETDebugSessionConnectionSnapshotCaptured : NSObject {
	id _has;
	id _network;
	id _networkInterfaces;
	id _pingInfo;
	id _quality;
	id _sequenceNumber;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETDebugSessionConnectionSnapshotCaptured)
@interface NETSchemaNETEndpoint : NSObject {
	id _has;
	id _port;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETEndpoint)
@interface NETSchemaNETError : NSObject {
	id _description;
	id _domain;
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETError)
@interface NETSchemaNETEstablishmentResolution : NSObject {
	id _duration;
	id _endpointCount;
	id _has;
	id _preferredEndpoint;
	id _resolutionSource;
	id _successfulEndpoint;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETEstablishmentResolution)
@interface NETSchemaNETHandShakeProtocol : NSObject {
	id _handShakeDuration;
	id _handShakeRTT;
	id _has;
	id _protocol;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETHandShakeProtocol)
@interface NETSchemaNETNetworkConnectionStatePreparationSnapshotCaptured : NSObject {
	id _has;
	id _hasDNS;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETNetworkConnectionStatePreparationSnapshotCaptured)
@interface NETSchemaNETNetworkConnectionStateReadySnapshotCaptured : NSObject {
	id _connectionEstablishmentAttemptDelay;
	id _connectionEstablishmentPreviousAttemptCount;
	id _connectionInfo;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETNetworkConnectionStateReadySnapshotCaptured)
@interface NETSchemaNETNetworkInterface : NSObject {
	id _connectionType;
	id _has;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETNetworkInterface)
@interface NETSchemaNETPathInterface : NSObject {
	id _has;
	id _index;
	id _name;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETPathInterface)
@interface NETSchemaNETPeerConnectionFailed : NSObject {
	id _connectedBtDevices;
	id _has;
	id _hasDevice;
	id _isCloudConnected;
	id _isConnected;
	id _isNearby;
	id _isPreferringBtClassic;
	id _timeSinceLastNearbyChangeInSeconds;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETPeerConnectionFailed)
@interface NETSchemaNETProxyConfiguration : NSObject {
	id _has;
	id _isProxyConfigured;
	id _usingConfiguredProxy;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETProxyConfiguration)
@interface NETSchemaNETSessionConnectionFailed : NSObject {
	id _connectionMode;
	id _connectionType;
	id _error;
	id _has;
	id _isDormant;
	id _isWwanPreferred;
	id _networkSessionState;
	id _policyId;
	id _sendBufferSize;
	id _sessionType;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETSessionConnectionFailed)
@interface NETSchemaNETSessionConnectionHttpHeaderCreated : NSObject {
	id _aceHost;
	id _userAgent;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETSessionConnectionHttpHeaderCreated)
@interface NETSchemaNETSessionConnectionNetwork : NSObject {
	id _attempCount;
	id _carrierName;
	id _clearChannelAssessmentScore;
	id _connectionEstablishmentTime;
	id _connectionMethod;
	id _connectionStartToEstablishmentTime;
	id _connectionStartToTLSHandshake;
	id _dnsResolutionTime;
	id _firstByteTime;
	id _has;
	id _isCaptive;
	id _primarySubflowInterfaceName;
	id _rssi;
	id _snr;
	id _startToDNSResolution;
	id _tlsHandshakeTime;
	id _tlsVersion;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETSessionConnectionNetwork)
@interface NETSchemaNETSessionConnectionSnapshotCaptured : NSObject {
	id _has;
	id _network;
	id _networkInterfaces;
	id _provider;
	id _sequenceNumber;
	id _snapshotTriggerReason;
}
@end
STUBGEN_CLASS_IMPL(NETSchemaNETSessionConnectionSnapshotCaptured)
@interface NLGSchemaNLGClientEvent : NSObject {
	id _eventMetadata;
	id _scoredDialogSelected;
}
@end
STUBGEN_CLASS_IMPL(NLGSchemaNLGClientEvent)
@interface NLGSchemaNLGClientEventMetadata : NSObject {
	id _nlgId;
}
@end
STUBGEN_CLASS_IMPL(NLGSchemaNLGClientEventMetadata)
@interface NLGSchemaNLGDialogCandidateStatistics : NSObject {
	id _count;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLGSchemaNLGDialogCandidateStatistics)
@interface NLGSchemaNLGDialogScorer : NSObject {
	id _dialogScorerType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLGSchemaNLGDialogScorer)
@interface NLGSchemaNLGScoredDialog : NSObject {
	id _catFamily;
	id _catIdentifier;
	id _has;
	id _score;
	id _scoredDialogIdentifier;
}
@end
STUBGEN_CLASS_IMPL(NLGSchemaNLGScoredDialog)
@interface NLGSchemaNLGScoredDialogSelected : NSObject {
	id _dialogCandidateStatistics;
	id _dialogScorer;
	id _selectedScoredDialog;
}
@end
STUBGEN_CLASS_IMPL(NLGSchemaNLGScoredDialogSelected)
@interface NLRouterSchemaHeuristicsHandleEndedData : NSObject {
	id _has;
	id _linkId;
	id _triggeredHeuristic;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaHeuristicsHandleEndedData)
@interface NLRouterSchemaNLRouterBridgeHandleContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterBridgeHandleContext)
@interface NLRouterSchemaNLRouterBridgeHandleEnded : NSObject {
	id _routingDecision;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterBridgeHandleEnded)
@interface NLRouterSchemaNLRouterBridgeHandleFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _routingDecision;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterBridgeHandleFailed)
@interface NLRouterSchemaNLRouterBridgeHandleStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterBridgeHandleStarted)
@interface NLRouterSchemaNLRouterBridgeRoutingDecision : NSObject {
	id _has;
	id _routerDecisionType;
	id _routingDecisionSource;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterBridgeRoutingDecision)
@interface NLRouterSchemaNLRouterClientEvent : NSObject {
	id _eventMetadata;
	id _nLRouterInvalidDecisionEmitted;
	id _nlRouterBridgeHandleContext;
	id _nlRouterHandleContext;
	id _nlRouterPromptGenerated;
	id _nlRouterPromptGenerationSignalsCaptured;
	id _nlRouterSubComponentHandleContext;
	id _nlRouterSubComponentSetupContext;
	id _nlRouterSubComponentTriggeredHeuristicRuleTier1;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterClientEvent)
@interface NLRouterSchemaNLRouterClientEventMetadata : NSObject {
	id _nlRouterId;
	id _requestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterClientEventMetadata)
@interface NLRouterSchemaNLRouterDecisionGenAIMetadata : NSObject {
	id _correctionOutcome;
	id _genAIAppIntent;
	id _has;
	id _isExplicit;
	id _requestedGenAIAgent;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterDecisionGenAIMetadata)
@interface NLRouterSchemaNLRouterHandleContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterHandleContext)
@interface NLRouterSchemaNLRouterHandleEnded : NSObject {
	id _genAIMetadata;
	id _has;
	id _overrideMetadata;
	id _rewrittenUtteranceCount;
	id _routingDecisionSource;
	id _routingDecisionType;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterHandleEnded)
@interface NLRouterSchemaNLRouterHandleFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterHandleFailed)
@interface NLRouterSchemaNLRouterHandleStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterHandleStarted)
@interface NLRouterSchemaNLRouterInvalidDecisionEmitted : NSObject {
	id _has;
	id _isSuppressed;
	id _nlRouterInvalidDecisionReason;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterInvalidDecisionEmitted)
@interface NLRouterSchemaNLRouterOverrideMetadata : NSObject {
	id _overrideId;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterOverrideMetadata)
@interface NLRouterSchemaNLRouterPromptComponent : NSObject {
	id _componentType;
	id _has;
	id _sizeInTokens;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterPromptComponent)
@interface NLRouterSchemaNLRouterPromptGenerated : NSObject {
	id _components;
	id _droppedComponents;
	id _estimatedSizeInTokens;
	id _has;
	id _totalSizeInTokens;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterPromptGenerated)
@interface NLRouterSchemaNLRouterPromptGenerationSignalsCaptured : NSObject {
	id _has;
	id _isAppFocused;
	id _isMailAppFocused;
	id _isMediaFocused;
	id _isMediaRichAppFocused;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterPromptGenerationSignalsCaptured)
@interface NLRouterSchemaNLRouterSubComponentHandleContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentHandleContext)
@interface NLRouterSchemaNLRouterSubComponentHandleEnded : NSObject {
	id _exists;
	id _has;
	id _nlRouterSubComponentHandleEndedData;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentHandleEnded)
@interface NLRouterSchemaNLRouterSubComponentHandleEndedData : NSObject {
	id _heuristicsHandleEndedData;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentHandleEndedData)
@interface NLRouterSchemaNLRouterSubComponentHandleFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentHandleFailed)
@interface NLRouterSchemaNLRouterSubComponentHandleStarted : NSObject {
	id _assetVersion;
	id _has;
	id _nlRouterSubComponent;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentHandleStarted)
@interface NLRouterSchemaNLRouterSubComponentSetupContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentSetupContext)
@interface NLRouterSchemaNLRouterSubComponentSetupEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentSetupEnded)
@interface NLRouterSchemaNLRouterSubComponentSetupFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentSetupFailed)
@interface NLRouterSchemaNLRouterSubComponentSetupStarted : NSObject {
	id _assetVersion;
	id _has;
	id _nlRouterSubComponent;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentSetupStarted)
@interface NLRouterSchemaNLRouterSubComponentTriggeredHeuristicRuleTier1 : NSObject {
	id _linkId;
	id _triggeredHeuristicRule;
}
@end
STUBGEN_CLASS_IMPL(NLRouterSchemaNLRouterSubComponentTriggeredHeuristicRuleTier1)
@interface NLXSchemaCDMAllServicesSetupContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesSetupContext)
@interface NLXSchemaCDMAllServicesSetupEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesSetupEnded)
@interface NLXSchemaCDMAllServicesSetupFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesSetupFailed)
@interface NLXSchemaCDMAllServicesSetupStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesSetupStarted)
@interface NLXSchemaCDMAllServicesWarmupContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesWarmupContext)
@interface NLXSchemaCDMAllServicesWarmupEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesWarmupEnded)
@interface NLXSchemaCDMAllServicesWarmupFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesWarmupFailed)
@interface NLXSchemaCDMAllServicesWarmupStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAllServicesWarmupStarted)
@interface NLXSchemaCDMAssetSetupContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAssetSetupContext)
@interface NLXSchemaCDMAssetSetupEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAssetSetupEnded)
@interface NLXSchemaCDMAssetSetupFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAssetSetupFailed)
@interface NLXSchemaCDMAssetSetupStarted : NSObject {
	id _services;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAssetSetupStarted)
@interface NLXSchemaCDMAssetsReported : NSObject {
	id _assets;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMAssetsReported)
@interface NLXSchemaCDMClientSetupContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientSetupContext)
@interface NLXSchemaCDMClientSetupEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientSetupEnded)
@interface NLXSchemaCDMClientSetupFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientSetupFailed)
@interface NLXSchemaCDMClientSetupStarted : NSObject {
	id _exists;
	id _has;
	id _memoryPressure;
	id _performWarmupOperations;
	id _serviceGraphName;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientSetupStarted)
@interface NLXSchemaCDMClientWarmupContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientWarmupContext)
@interface NLXSchemaCDMClientWarmupEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientWarmupEnded)
@interface NLXSchemaCDMClientWarmupFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientWarmupFailed)
@interface NLXSchemaCDMClientWarmupStarted : NSObject {
	id _has;
	id _serviceGraphName;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMClientWarmupStarted)
@interface NLXSchemaCDMContextUpdateEnded : NSObject {
	id _contextId;
	id _reformedTurnInputBundles;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMContextUpdateEnded)
@interface NLXSchemaCDMCorrectionOutcome : NSObject {
	id _correctionType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMCorrectionOutcome)
@interface NLXSchemaCDMDelegatedUserDialogAct : NSObject {
	id _asrHypothesisIndex;
	id _contextMatcherSpanCount;
	id _externalParserId;
	id _has;
	id _linkId;
	id _mentionResolverSpanCount;
	id _rewriteType;
	id _siriVocabularySpanCount;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMDelegatedUserDialogAct)
@interface NLXSchemaCDMDelegatedUserDialogActTier1 : NSObject {
	id _linkId;
	id _rewrittenUtterance;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMDelegatedUserDialogActTier1)
@interface NLXSchemaCDMEntityCandidate : NSObject {
	id _entity;
	id _has;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMEntityCandidate)
@interface NLXSchemaCDMInternalSpanData : NSObject {
	id _contextualSpanData;
	id _mentionDetectorSpanData;
	id _mentionResolverSpanData;
	id _plumSpanData;
	id _siriVocabularySpanData;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMInternalSpanData)
@interface NLXSchemaCDMInternalSpanDataTier1 : NSObject {
	id _siriVocabularySpanData;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMInternalSpanDataTier1)
@interface NLXSchemaCDMLanguageVariantResult : NSObject {
	id _cdmParser;
	id _multilingualVariants;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMLanguageVariantResult)
@interface NLXSchemaCDMMatchingSpan : NSObject {
	id _endTokenIndex;
	id _has;
	id _internalSpanData;
	id _label;
	id _linkId;
	id _matcherNames;
	id _startTokenIndex;
	id _usoGraph;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMMatchingSpan)
@interface NLXSchemaCDMMatchingSpanEnded : NSObject {
	id _contextId;
	id _linkId;
	id _matchingSpans;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMMatchingSpanEnded)
@interface NLXSchemaCDMMatchingSpanEndedTier1 : NSObject {
	id _linkId;
	id _matchingSpans;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMMatchingSpanEndedTier1)
@interface NLXSchemaCDMMatchingSpanTier1 : NSObject {
	id _input;
	id _internalSpanData;
	id _linkId;
	id _semanticValue;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMMatchingSpanTier1)
@interface NLXSchemaCDMMultilingualVariant : NSObject {
	id _has;
	id _languageVariantConfidenceScore;
	id _languageVariantName;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMMultilingualVariant)
@interface NLXSchemaCDMNLContext : NSObject {
	id _activeTasks;
	id _executedTasks;
	id _salientEntities;
	id _systemDialogActs;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMNLContext)
@interface NLXSchemaCDMParser : NSObject {
	id _algorithm;
	id _has;
	id _parserId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMParser)
@interface NLXSchemaCDMReformedTurnInputBundle : NSObject {
	id _currentTurn;
	id _has;
	id _previousTurnsSkip;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMReformedTurnInputBundle)
@interface NLXSchemaCDMRepetitionResult : NSObject {
	id _asrHypothesisIndex;
	id _has;
	id _repetitionType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMRepetitionResult)
@interface NLXSchemaCDMRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMRequestContext)
@interface NLXSchemaCDMRequestEnded : NSObject {
	id _languageVariantClassifierResult;
	id _parses;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMRequestEnded)
@interface NLXSchemaCDMRequestFailed : NSObject {
	id _code;
	id _errorCode;
	id _errorDomain;
	id _has;
	id _originalCode;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMRequestFailed)
@interface NLXSchemaCDMRequestStarted : NSObject {
	id _currentTurnInput;
	id _has;
	id _loggableSharedUserId;
	id _serviceGraphName;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMRequestStarted)
@interface NLXSchemaCDMServiceContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceContext)
@interface NLXSchemaCDMServiceEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceEnded)
@interface NLXSchemaCDMServiceFailed : NSObject {
	id _code;
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceFailed)
@interface NLXSchemaCDMServiceHandleMetric : NSObject {
	id _endLogicalTimestampInNs;
	id _errorCode;
	id _failureReason;
	id _has;
	id _serviceName;
	id _startLogicalTimestampInNs;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceHandleMetric)
@interface NLXSchemaCDMServiceHandleMetricsReported : NSObject {
	id _handleMetrics;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceHandleMetricsReported)
@interface NLXSchemaCDMServiceSetupMetric : NSObject {
	id _endLogicalTimestampInNs;
	id _errorCode;
	id _failureReason;
	id _has;
	id _serviceType;
	id _startLogicalTimestampInNs;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceSetupMetric)
@interface NLXSchemaCDMServiceSetupMetricsReported : NSObject {
	id _setupMetrics;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceSetupMetricsReported)
@interface NLXSchemaCDMServiceStarted : NSObject {
	id _has;
	id _serviceName;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMServiceStarted)
@interface NLXSchemaCDMSetupLink : NSObject {
	id _siriClientSetupLink;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSetupLink)
@interface NLXSchemaCDMSetupMissingAssetsDetected : NSObject {
	id _contextId;
	id _servicesMissingAssets;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSetupMissingAssetsDetected)
@interface NLXSchemaCDMSingleServiceSetupAttemptContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceSetupAttemptContext)
@interface NLXSchemaCDMSingleServiceSetupAttemptEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceSetupAttemptEnded)
@interface NLXSchemaCDMSingleServiceSetupAttemptFailed : NSObject {
	id _errorCode;
	id _has;
	id _reason;
	id _retryNumber;
	id _serviceType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceSetupAttemptFailed)
@interface NLXSchemaCDMSingleServiceSetupAttemptStarted : NSObject {
	id _has;
	id _retryNumber;
	id _serviceType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceSetupAttemptStarted)
@interface NLXSchemaCDMSingleServiceWarmupAttemptContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceWarmupAttemptContext)
@interface NLXSchemaCDMSingleServiceWarmupAttemptEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceWarmupAttemptEnded)
@interface NLXSchemaCDMSingleServiceWarmupAttemptFailed : NSObject {
	id _errorCode;
	id _has;
	id _reason;
	id _retryNumber;
	id _serviceType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceWarmupAttemptFailed)
@interface NLXSchemaCDMSingleServiceWarmupAttemptStarted : NSObject {
	id _has;
	id _retryNumber;
	id _serviceType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSingleServiceWarmupAttemptStarted)
@interface NLXSchemaCDMSiriClientSetupLink : NSObject {
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSiriClientSetupLink)
@interface NLXSchemaCDMSiriVocabularySpanData : NSObject {
	id _has;
	id _matchScore;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSiriVocabularySpanData)
@interface NLXSchemaCDMSiriVocabularySpanDataTier1 : NSObject {
	id _has;
	id _priorOrdinality;
	id _priorScore;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSiriVocabularySpanDataTier1)
@interface NLXSchemaCDMSpanMatcherContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSpanMatcherContext)
@interface NLXSchemaCDMSpanMatcherEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSpanMatcherEnded)
@interface NLXSchemaCDMSpanMatcherStarted : NSObject {
	id _has;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSpanMatcherStarted)
@interface NLXSchemaCDMSystemDialogAct : NSObject {
	id _gaveOptions;
	id _id;
	id _informed;
	id _linkId;
	id _offered;
	id _prompted;
	id _reportedFailure;
	id _reportedSuccess;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemDialogAct)
@interface NLXSchemaCDMSystemDialogActTier1 : NSObject {
	id _linkId;
	id _renderedText;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemDialogActTier1)
@interface NLXSchemaCDMSystemGaveOptions : NSObject {
	id _choices;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemGaveOptions)
@interface NLXSchemaCDMSystemInformed : NSObject {
	id _entities;
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemInformed)
@interface NLXSchemaCDMSystemOffered : NSObject {
	id _offeredAct;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemOffered)
@interface NLXSchemaCDMSystemPrompted : NSObject {
	id _target;
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemPrompted)
@interface NLXSchemaCDMSystemReportedFailure : NSObject {
	id _reason;
	id _task;
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemReportedFailure)
@interface NLXSchemaCDMSystemReportedSuccess : NSObject {
	id _task;
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMSystemReportedSuccess)
@interface NLXSchemaCDMTask : NSObject {
	id _has;
	id _score;
	id _task;
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMTask)
@interface NLXSchemaCDMToken : NSObject {
	id _begin;
	id _cleanValue;
	id _end;
	id _has;
	id _isSignificant;
	id _isWhitespace;
	id _nonWhitespaceTokenIndex;
	id _normalizedValues;
	id _tokenIndex;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMToken)
@interface NLXSchemaCDMTokenChain : NSObject {
	id _asrHypothesisId;
	id _tokens;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMTokenChain)
@interface NLXSchemaCDMTokenizationEnded : NSObject {
	id _contextId;
	id _has;
	id _inputType;
	id _tokenChains;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMTokenizationEnded)
@interface NLXSchemaCDMTurnContext : NSObject {
	id _legacyNlContext;
	id _nlContext;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMTurnContext)
@interface NLXSchemaCDMTurnInput : NSObject {
	id _asrHypothesisIds;
	id _has;
	id _isTapToEdit;
	id _turnContext;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMTurnInput)
@interface NLXSchemaCDMUserAccepted : NSObject {
	id _offerId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserAccepted)
@interface NLXSchemaCDMUserAcknowledged : NSObject {
	id _systemDialogActId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserAcknowledged)
@interface NLXSchemaCDMUserCancelled : NSObject {
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserCancelled)
@interface NLXSchemaCDMUserDialogAct : NSObject {
	id _accepted;
	id _acknowledged;
	id _alignment;
	id _cancelled;
	id _delegated;
	id _reference;
	id _rejected;
	id _userStatedTask;
	id _wantedToPause;
	id _wantedToProceed;
	id _wantedToRepeat;
	id _wantedToUndo;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserDialogAct)
@interface NLXSchemaCDMUserParse : NSObject {
	id _comparableProbability;
	id _correctionOutcome;
	id _has;
	id _id;
	id _parser;
	id _probability;
	id _repetitionResult;
	id _userDialogActs;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserParse)
@interface NLXSchemaCDMUserRejected : NSObject {
	id _offerId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserRejected)
@interface NLXSchemaCDMUserStatedTask : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserStatedTask)
@interface NLXSchemaCDMUserWantedToPause : NSObject {
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserWantedToPause)
@interface NLXSchemaCDMUserWantedToProceed : NSObject {
	id _taskId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserWantedToProceed)
@interface NLXSchemaCDMUserWantedToRepeat : NSObject {
	id _systemDialogActId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserWantedToRepeat)
@interface NLXSchemaCDMUserWantedToUndo : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUserWantedToUndo)
@interface NLXSchemaCDMUsoGraphTier1 : NSObject {
	id _usoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMUsoGraphTier1)
@interface NLXSchemaCDMXPCEventProcessingContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMXPCEventProcessingContext)
@interface NLXSchemaCDMXPCEventProcessingEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMXPCEventProcessingEnded)
@interface NLXSchemaCDMXPCEventProcessingFailed : NSObject {
	id _errorCode;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMXPCEventProcessingFailed)
@interface NLXSchemaCDMXPCEventProcessingStarted : NSObject {
	id _has;
	id _processingType;
	id _serviceName;
	id _xpcSystemEventType;
	id _xpcType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaCDMXPCEventProcessingStarted)
@interface NLXSchemaContextualSpanData : NSObject {
	id _has;
	id _isSurroundingTextMatched;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaContextualSpanData)
@interface NLXSchemaMARRSContextualSpanMatcherEnded : NSObject {
	id _contextualSpans;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSContextualSpanMatcherEnded)
@interface NLXSchemaMARRSContextualSpanMatcherEndedTier1 : NSObject {
	id _contextualSpansTier1s;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSContextualSpanMatcherEndedTier1)
@interface NLXSchemaMARRSMentionDetectorEnded : NSObject {
	id _linkId;
	id _mentionDetectorSpans;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSMentionDetectorEnded)
@interface NLXSchemaMARRSMentionDetectorEndedTier1 : NSObject {
	id _linkId;
	id _mentionDetectorSpansTier1s;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSMentionDetectorEndedTier1)
@interface NLXSchemaMARRSMentionResolverEnded : NSObject {
	id _linkId;
	id _mentionResolverSpans;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSMentionResolverEnded)
@interface NLXSchemaMARRSMentionResolverEndedTier1 : NSObject {
	id _linkId;
	id _mentionResolverSpansTier1s;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSMentionResolverEndedTier1)
@interface NLXSchemaMARRSQueryRewriteContext : NSObject {
	id _ended;
	id _evaluated;
	id _failed;
	id _started;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSQueryRewriteContext)
@interface NLXSchemaMARRSQueryRewriteEvaluated : NSObject {
	id _linkId;
	id _queryRewriteHypotheses;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSQueryRewriteEvaluated)
@interface NLXSchemaMARRSQueryRewriteEvaluatedTier1 : NSObject {
	id _linkId;
	id _rewrittenUserUtterances;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSQueryRewriteEvaluatedTier1)
@interface NLXSchemaMARRSQueryRewriteFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSQueryRewriteFailed)
@interface NLXSchemaMARRSQueryRewriteHypothesis : NSObject {
	id _confidence;
	id _has;
	id _rewriteType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSQueryRewriteHypothesis)
@interface NLXSchemaMARRSQueryRewriteStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSQueryRewriteStarted)
@interface NLXSchemaMARRSRepetitionDetectionContext : NSObject {
	id _ended;
	id _evaluated;
	id _failed;
	id _started;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSRepetitionDetectionContext)
@interface NLXSchemaMARRSRepetitionDetectionEvaluated : NSObject {
	id _fullRepetitionConfidence;
	id _has;
	id _noRepetitionConfidence;
	id _partialRepetitionConfidence;
	id _repetitionType;
	id _ruleType;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSRepetitionDetectionEvaluated)
@interface NLXSchemaMARRSRepetitionDetectionFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSRepetitionDetectionFailed)
@interface NLXSchemaMARRSRepetitionDetectionStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMARRSRepetitionDetectionStarted)
@interface NLXSchemaMILAssetAcquisitionContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMILAssetAcquisitionContext)
@interface NLXSchemaMILAssetAcquisitionEnded : NSObject {
	id _acquisitionType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMILAssetAcquisitionEnded)
@interface NLXSchemaMILAssetAcquisitionFailed : NSObject {
	id _acquisitionType;
	id _errorCode;
	id _errorMessage;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMILAssetAcquisitionFailed)
@interface NLXSchemaMILAssetAcquisitionStarted : NSObject {
	id _has;
	id _model;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMILAssetAcquisitionStarted)
@interface NLXSchemaMentionDetectorSpanData : NSObject {
	id _has;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMentionDetectorSpanData)
@interface NLXSchemaMentionResolverSpanData : NSObject {
	id _has;
	id _jointScore;
	id _modelScore;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaMentionResolverSpanData)
@interface NLXSchemaNLXClientEvent : NSObject {
	id _cdmAllServicesSetupContext;
	id _cdmAllServicesWarmupContext;
	id _cdmAssetSetupContext;
	id _cdmAssetsReported;
	id _cdmClientSetupContext;
	id _cdmClientWarmupContext;
	id _cdmContextUpdateEnded;
	id _cdmDelegatedUserDialogActTier1;
	id _cdmMatchingSpanEnded;
	id _cdmMatchingSpanEndedTier1;
	id _cdmMatchingSpanTier1;
	id _cdmRequestContext;
	id _cdmServiceContext;
	id _cdmServiceHandleMetricsReported;
	id _cdmServiceSetupMetricsReported;
	id _cdmSetupLink;
	id _cdmSetupMissingAssetsDetected;
	id _cdmSingleServiceSetupAttemptContext;
	id _cdmSingleServiceSetupAttemptFailed;
	id _cdmSingleServiceWarmupAttemptContext;
	id _cdmSingleServiceWarmupAttemptFailed;
	id _cdmSpanMatcherContext;
	id _cdmSystemDialogActTier1;
	id _cdmTokenizationEnded;
	id _cdmUsoGraphTier1;
	id _cdmXpcEventProcessingContext;
	id _eventMetadata;
	id _marrsContextualSpanMatcherEnded;
	id _marrsContextualSpanMatcherEndedTier1;
	id _marrsMentionDetectorEnded;
	id _marrsMentionDetectorEndedTier1;
	id _marrsMentionResolverEnded;
	id _marrsMentionResolverEndedTier1;
	id _marrsQueryRewriteContext;
	id _marrsQueryRewriteEvaluatedTier1;
	id _marrsRepetitionDetectionContext;
	id _milAssetAcquisitionContext;
	id _nlxCurareContext;
	id _nlxDeviceFixedContext;
	id _nlxLegacyNLContextTier1;
	id _ssuBackgroundRequestContext;
	id _ssuUserRequestContext;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaNLXClientEvent)
@interface NLXSchemaNLXClientEventMetadata : NSObject {
	id _componentInvocationSource;
	id _has;
	id _nlId;
	id _requestId;
	id _resultCandidateId;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaNLXClientEventMetadata)
@interface NLXSchemaNLXCurareContext : NSObject {
	id _curareId;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaNLXCurareContext)
@interface NLXSchemaNLXDeviceFixedContext : NSObject {
	id _has;
	id _isTestEvent;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaNLXDeviceFixedContext)
@interface NLXSchemaNLXLegacyNLContext : NSObject {
	id _has;
	id _isDictationPrompt;
	id _isListenAfterSpeaking;
	id _isStrictPrompt;
	id _legacyContextSource;
	id _linkId;
	id _previousDomainName;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaNLXLegacyNLContext)
@interface NLXSchemaNLXLegacyNLContextTier1 : NSObject {
	id _linkId;
	id _renderedTexts;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaNLXLegacyNLContextTier1)
@interface NLXSchemaPLUMSpanData : NSObject {
	id _has;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaPLUMSpanData)
@interface NLXSchemaSSUBackgroundUpdateAppCategoryInfo : NSObject {
	id _cacheAction;
	id _categoryType;
	id _has;
	id _numAppExamplesNegative;
	id _numAppExamplesPositive;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUBackgroundUpdateAppCategoryInfo)
@interface NLXSchemaSSUBackgroundUpdateAppInfo : NSObject {
	id _appBundleIdSaltedHash;
	id _categoryInfos;
	id _has;
	id _numCacheFilesRemoved;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUBackgroundUpdateAppInfo)
@interface NLXSchemaSSUBackgroundUpdateContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUBackgroundUpdateContext)
@interface NLXSchemaSSUBackgroundUpdateEnded : NSObject {
	id _appInfos;
	id _modelEncoderLocale;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUBackgroundUpdateEnded)
@interface NLXSchemaSSUBackgroundUpdateFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUBackgroundUpdateFailed)
@interface NLXSchemaSSUBackgroundUpdateStarted : NSObject {
	id _backgroundUpdateType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUBackgroundUpdateStarted)
@interface NLXSchemaSSUUserRequestCacheEntryInfo : NSObject {
	id _categoryType;
	id _closestNegativeExampleScore;
	id _closestPositiveExampleScore;
	id _has;
	id _matchInfo;
	id _numEncodingSimilarityScoreComparisons;
	id _triggerReason;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUUserRequestCacheEntryInfo)
@interface NLXSchemaSSUUserRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUUserRequestContext)
@interface NLXSchemaSSUUserRequestEnded : NSObject {
	id _triggeredCacheEntryInfos;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUUserRequestEnded)
@interface NLXSchemaSSUUserRequestFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUUserRequestFailed)
@interface NLXSchemaSSUUserRequestMatchInfo : NSObject {
	id _has;
	id _matchingUtteranceCandidateType;
	id _numEntities;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUUserRequestMatchInfo)
@interface NLXSchemaSSUUserRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(NLXSchemaSSUUserRequestStarted)
@interface ODBATCHSiriSchemaODBATCHClientEvent : NSObject {
	id _eventMetadata;
	id _odbatchDataReported;
	id _turnRestatementScoresReported;
}
@end
STUBGEN_CLASS_IMPL(ODBATCHSiriSchemaODBATCHClientEvent)
@interface ODBATCHSiriSchemaODBATCHClientEventMetadata : NSObject {
	id _aggregationInterval;
	id _eventTimestampInMsSince1970;
	id _has;
	id _odbatchId;
}
@end
STUBGEN_CLASS_IMPL(ODBATCHSiriSchemaODBATCHClientEventMetadata)
@interface ODBATCHSiriSchemaODBATCHDataReported : NSObject {
	id _daysWithTwoAssistantSpeechRequestsPerWeek;
	id _daysWithTwoValidAssistantTurnsPerWeek;
	id _has;
	id _originalClockId;
}
@end
STUBGEN_CLASS_IMPL(ODBATCHSiriSchemaODBATCHDataReported)
@interface ODBATCHSiriSchemaODBATCHTurnRestatementScore : NSObject {
	id _currentTurnId;
	id _has;
	id _isCrossDevice;
	id _nextTurnId;
	id _semanticSimilarityScore;
	id _utteranceRestatementScore;
}
@end
STUBGEN_CLASS_IMPL(ODBATCHSiriSchemaODBATCHTurnRestatementScore)
@interface ODBATCHSiriSchemaODBATCHTurnRestatementScoresReported : NSObject {
	id _turnRestatementScores;
}
@end
STUBGEN_CLASS_IMPL(ODBATCHSiriSchemaODBATCHTurnRestatementScoresReported)
@interface ODDSiriSchemaODDAdaptiveVolumeProperties : NSObject {
	id _adaptiveVolume;
	id _has;
	id _isAdaptiveVolumeEnabled;
	id _isPermanentOffsetEnabled;
	id _permanentOffsetFactor;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAdaptiveVolumeProperties)
@interface ODDSiriSchemaODDAnnounceProperties : NSObject {
	id _carPlayStatus;
	id _has;
	id _isAnnounceCallsEnabled;
	id _isAnnounceNotificationsEnabled;
	id _isCarPlayMuted;
	id _isEnabledForHeadphones;
	id _isProximityCardSeen;
	id _isReplyWithoutConfirmationEnabled;
	id _isSpokenNotificationsControlCenterModuleEnabled;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAnnounceProperties)
@interface ODDSiriSchemaODDAppleIntelligenceProperties : NSObject {
	id _chatGPTAccountType;
	id _genAIAccountType;
	id _genAIAgentsEnableds;
	id _has;
	id _isAppleIntelligenceAvailable;
	id _isAppleIntelligenceEnabled;
	id _isAppleIntelligenceHardwareCapable;
	id _isChatGPTConfirmationAlwaysRequired;
	id _isChatGPTEnabled;
	id _isChatGPTSetUpPrompts;
	id _isGenAIConfirmationAlwaysRequired;
	id _isGenAISetUpPrompts;
	id _isRecordAppleIntelligenceActivity;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAppleIntelligenceProperties)
@interface ODDSiriSchemaODDAssetAvailabilityFromBootDigest : NSObject {
	id _dimensions;
	id _tuples;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetAvailabilityFromBootDigest)
@interface ODDSiriSchemaODDAssetAvailabilityFromBootDigestReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetAvailabilityFromBootDigestReported)
@interface ODDSiriSchemaODDAssetAvailabilityFromBootDimensions : NSObject {
	id _assetSetId;
	id _assetSetName;
	id _assistantDimensions;
	id _buildInstallationTimestampInSecondsSince1970;
	id _has;
	id _previousSystemBuild;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetAvailabilityFromBootDimensions)
@interface ODDSiriSchemaODDAssetAvailabilityFromBootTuples : NSObject {
	id _bootToAssetDeliveryInMs;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetAvailabilityFromBootTuples)
@interface ODDSiriSchemaODDAssetSetStatusDigest : NSObject {
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetSetStatusDigest)
@interface ODDSiriSchemaODDAssetSetStatusDigestReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetSetStatusDigestReported)
@interface ODDSiriSchemaODDAssetSetStatusDimensions : NSObject {
	id _assetSetStatus;
	id _assetSetStatusEventTimestampInSecondsSince1970;
	id _assistantDimensions;
	id _buildInstallationTimestampInSecondsSince1970;
	id _clientProcessAssetAvailabilityStatus;
	id _has;
	id _previousSystemBuild;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssetSetStatusDimensions)
@interface ODDSiriSchemaODDAssistantCarPlayCounts : NSObject {
	id _carPlayConnectionsInTheLast24Hours;
	id _has;
	id _turnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantCarPlayCounts)
@interface ODDSiriSchemaODDAssistantCarPlayDigest : NSObject {
	id _counts;
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantCarPlayDigest)
@interface ODDSiriSchemaODDAssistantCarPlayDigestReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantCarPlayDigestReported)
@interface ODDSiriSchemaODDAssistantCarPlayDimensions : NSObject {
	id _assistantDimensions;
	id _carPlayConnection;
	id _directAction;
	id _enhancedVoiceTriggerMode;
	id _has;
	id _vehicleManufacturer;
	id _vehicleModel;
	id _vehicleName;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantCarPlayDimensions)
@interface ODDSiriSchemaODDAssistantCounts : NSObject {
	id _reliabilityCounts;
	id _taskCounts;
	id _turnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantCounts)
@interface ODDSiriSchemaODDAssistantDeviceDigestsReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantDeviceDigestsReported)
@interface ODDSiriSchemaODDAssistantDiagnosticAndUsageOptInDigest : NSObject {
	id _appTaskCounts;
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantDiagnosticAndUsageOptInDigest)
@interface ODDSiriSchemaODDAssistantDiagnosticAndUsageOptInDigestsReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantDiagnosticAndUsageOptInDigestsReported)
@interface ODDSiriSchemaODDAssistantDigest : NSObject {
	id _counts;
	id _dimensions;
	id _turnIds;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantDigest)
@interface ODDSiriSchemaODDAssistantDimensions : NSObject {
	id _asrLocation;
	id _audioInterfaceProductId;
	id _audioInterfaceVendorId;
	id _dataSharingOptInStatus;
	id _has;
	id _invocationSource;
	id _isIntelligenceEngineRequest;
	id _nlLocation;
	id _responseCategory;
	id _routings;
	id _siriInputLocale;
	id _subDomain;
	id _systemBuild;
	id _viewInterface;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantDimensions)
@interface ODDSiriSchemaODDAssistantExperimentCounts : NSObject {
	id _reliabilityCounts;
	id _sessionCounts;
	id _taskCounts;
	id _turnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantExperimentCounts)
@interface ODDSiriSchemaODDAssistantExperimentDigest : NSObject {
	id _counts;
	id _dimensions;
	id _tuples;
	id _turnIds;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantExperimentDigest)
@interface ODDSiriSchemaODDAssistantExperimentDigestsReported : NSObject {
	id _digestType;
	id _digests;
	id _experimentFixedDimensions;
	id _fixedDimensions;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantExperimentDigestsReported)
@interface ODDSiriSchemaODDAssistantExperimentDimensions : NSObject {
	id _assistantDimensions;
	id _codePathId;
	id _experimentAllocationStatus;
	id _has;
	id _isFirstTriggerOrAfterFirstTrigger;
	id _isTriggered;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantExperimentDimensions)
@interface ODDSiriSchemaODDAssistantExperimentTuples : NSObject {
	id _endpointDelayInMs;
	id _launchTimeInMs;
	id _siriResponseTimeInMs;
	id _timeToFirstWordInMs;
	id _timeToUufrInMs;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantExperimentTuples)
@interface ODDSiriSchemaODDAssistantProperties : NSObject {
	id _appleIntelligence;
	id _has;
	id _homeKit;
	id _inputLocale;
	id _isAssistantEnabled;
	id _isPreciseLocationEnabled;
	id _listenFor;
	id _locationAccessPermission;
	id _numSiriShortcutsEnabled;
	id _optIn;
	id _voice;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantProperties)
@interface ODDSiriSchemaODDAssistantThirdPartyGenAICounts : NSObject {
	id _turnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantThirdPartyGenAICounts)
@interface ODDSiriSchemaODDAssistantThirdPartyGenAIDigest : NSObject {
	id _counts;
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantThirdPartyGenAIDigest)
@interface ODDSiriSchemaODDAssistantThirdPartyGenAIDigestReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantThirdPartyGenAIDigestReported)
@interface ODDSiriSchemaODDAssistantThirdPartyGenAIDimensions : NSObject {
	id _assistantDimensions;
	id _has;
	id _isExplicitGenAIRequest;
	id _requestStatus;
	id _requestType;
	id _thirdPartyGenAIAgent;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAssistantThirdPartyGenAIDimensions)
@interface ODDSiriSchemaODDAttentionInvocationCounts : NSObject {
	id _checkerNearMissBeforeAcceptCount;
	id _checkerRejectBeforeActivationCount;
	id _falseWakeWithNoTriggerPhraseCount;
	id _falseWakeWithSpeechNoMatchCount;
	id _falseWakeWithTTMMitigationCount;
	id _has;
	id _ncAcceptPostNcMitigationCount;
	id _phsRejectBeforeActivationCount;
	id _spkidAcceptPostSpkidMitigationCount;
	id _ttmAcceptPostTtmMitigationCount;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAttentionInvocationCounts)
@interface ODDSiriSchemaODDAttentionInvocationDeviceDigestsReported : NSObject {
	id _attentionInvocationFixedDimensions;
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAttentionInvocationDeviceDigestsReported)
@interface ODDSiriSchemaODDAttentionInvocationDigest : NSObject {
	id _counts;
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAttentionInvocationDigest)
@interface ODDSiriSchemaODDAttentionInvocationDimensions : NSObject {
	id _ageOfProfileInMonths;
	id _dataSharingOptInStatus;
	id _enrollmentPitchEstimation;
	id _has;
	id _invocationSource;
	id _mitigationAssetVersion;
	id _siriInputLocale;
	id _systemBuild;
	id _triggerPhrase;
	id _voiceTriggerAssetVersion;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAttentionInvocationDimensions)
@interface ODDSiriSchemaODDAttentionInvocationFixedDimensions : NSObject {
	id _ageOfProfileInMonths;
	id _dataSharingOptInStatus;
	id _enrollmentPitchEstimation;
	id _enrollmentUtteranceCount;
	id _fixedDimensions;
	id _has;
	id _jsEnrollmentUtteranceCount;
	id _lowEnrollmentSpeakerSimilarityScoreCounts;
	id _siriInputLocale;
	id _snrOfEnrollmentUtterances;
	id _systemBuild;
	id _werEnrollmentUtterances;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAttentionInvocationFixedDimensions)
@interface ODDSiriSchemaODDAutoSendMessageProperties : NSObject {
	id _has;
	id _isAutomaticallySendMessagesEnabled;
	id _isEnabledForCarPlay;
	id _isEnabledForHeadphones;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDAutoSendMessageProperties)
@interface ODDSiriSchemaODDBluetoothCarCounts : NSObject {
	id _bluetoothCarConnectionsInTheLast24Hours;
	id _has;
	id _siriInBTCarTurnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDBluetoothCarCounts)
@interface ODDSiriSchemaODDBluetoothCarDigest : NSObject {
	id _counts;
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDBluetoothCarDigest)
@interface ODDSiriSchemaODDBluetoothCarDigestReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDBluetoothCarDigestReported)
@interface ODDSiriSchemaODDBluetoothCarDimensions : NSObject {
	id _assistantDimensions;
	id _vehicleManufacturer;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDBluetoothCarDimensions)
@interface ODDSiriSchemaODDCarPlayProperties : NSObject {
	id _has;
	id _isShowAppsBehindSiriEnabledOnCarPlay;
	id _isSiriCapableDigitalCarKeyAvailable;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDCarPlayProperties)
@interface ODDSiriSchemaODDClientEventMetadata : NSObject {
	id _aggregationInterval;
	id _deviceAggregationId;
	id _eventOrigin;
	id _eventTimestampInMsSince1970;
	id _has;
	id _isLongLivedIDUploadDisabled;
	id _oddId;
	id _userAggregationId;
	id _userAggregationIdExpirationTimestampMs;
	id _userAggregationIdRotationTimestampMs;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDClientEventMetadata)
@interface ODDSiriSchemaODDClientProcessAssetAvailabilityStatus : NSObject {
	id _gmsAssetAvailabilityStatus;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDClientProcessAssetAvailabilityStatus)
@interface ODDSiriSchemaODDDeviceAndUsageAppTaskCounts : NSObject {
	id _cancelledSiriAppTaskCount;
	id _completedSiriAppTaskCount;
	id _completedUIAppTaskCount;
	id _failedSiriAppTaskCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDeviceAndUsageAppTaskCounts)
@interface ODDSiriSchemaODDDeviceAndUsageDynamicDimensions : NSObject {
	id _appTaskType;
	id _audioInterface;
	id _has;
	id _siriInputLocale;
	id _taskAppBundleId;
	id _viewInterface;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDeviceAndUsageDynamicDimensions)
@interface ODDSiriSchemaODDDeviceCohort : NSObject {
	id _cohortDataAvailabilityState;
	id _cohortInterval;
	id _cohortType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDeviceCohort)
@interface ODDSiriSchemaODDDeviceCohortsReported : NSObject {
	id _cohorts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDeviceCohortsReported)
@interface ODDSiriSchemaODDDeviceSegment : NSObject {
	id _has;
	id _segmentDataAvailabilityState;
	id _segmentType;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDeviceSegment)
@interface ODDSiriSchemaODDDeviceSegmentsReported : NSObject {
	id _segments;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDeviceSegmentsReported)
@interface ODDSiriSchemaODDDictationCounts : NSObject {
	id _turnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationCounts)
@interface ODDSiriSchemaODDDictationDeviceDigestsReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationDeviceDigestsReported)
@interface ODDSiriSchemaODDDictationDigest : NSObject {
	id _counts;
	id _dimensions;
	id _turnIds;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationDigest)
@interface ODDSiriSchemaODDDictationDimensions : NSObject {
	id _asrLocation;
	id _audioInterfaceProductId;
	id _audioInterfaceVendorId;
	id _dataSharingOptInStatus;
	id _dictationLocale;
	id _has;
	id _invocationSource;
	id _systemBuild;
	id _viewInterface;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationDimensions)
@interface ODDSiriSchemaODDDictationExperimentCounts : NSObject {
	id _reliabilityCounts;
	id _taskCounts;
	id _turnCounts;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationExperimentCounts)
@interface ODDSiriSchemaODDDictationExperimentDigest : NSObject {
	id _counts;
	id _dimensions;
	id _tuples;
	id _turnIds;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationExperimentDigest)
@interface ODDSiriSchemaODDDictationExperimentDigestsReported : NSObject {
	id _digestType;
	id _digests;
	id _experimentFixedDimensions;
	id _fixedDimensions;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationExperimentDigestsReported)
@interface ODDSiriSchemaODDDictationExperimentDimensions : NSObject {
	id _codePathId;
	id _dictationDimensions;
	id _experimentAllocationStatus;
	id _has;
	id _isFirstTriggerOrAfterFirstTrigger;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationExperimentDimensions)
@interface ODDSiriSchemaODDDictationExperimentTuples : NSObject {
	id _endpointDelayInMs;
	id _launchTimeInMs;
	id _siriResponseTimeInMs;
	id _timeToFirstWordInMs;
	id _timeToUufrInMs;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationExperimentTuples)
@interface ODDSiriSchemaODDDictationProperties : NSObject {
	id _enabledDictationLocales;
	id _has;
	id _isAutoPunctuationEnabled;
	id _isDictationEnabled;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDDictationProperties)
@interface ODDSiriSchemaODDExecutionMetadataReported : NSObject {
	id _executionStatus;
	id _extensionName;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDExecutionMetadataReported)
@interface ODDSiriSchemaODDExperimentFixedDimensions : NSObject {
	id _deploymentId;
	id _experimentId;
	id _has;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDExperimentFixedDimensions)
@interface ODDSiriSchemaODDFixedDimensions : NSObject {
	id _deviceType;
	id _has;
	id _programCode;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDFixedDimensions)
@interface ODDSiriSchemaODDGeneralProperties : NSObject {
	id _UTCOffset;
	id _assetSetStatus;
	id _buildInstallationTimestampInSecondsSince1970;
	id _dataCollectionId;
	id _deviceOS;
	id _deviceType;
	id _has;
	id _isStoreDemoMode;
	id _modelNumber;
	id _storefrontId;
	id _systemLocale;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDGeneralProperties)
@interface ODDSiriSchemaODDGmsAssetAvailabilityStatus : NSObject {
	id _has;
	id _statusMessage;
	id _timestampInSecondsSince1970;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDGmsAssetAvailabilityStatus)
@interface ODDSiriSchemaODDHeadGestureProperties : NSObject {
	id _acceptProceedGesture;
	id _declineDismissGesture;
	id _has;
	id _headGesturesEnabled;
	id _headGesturesSupported;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDHeadGestureProperties)
@interface ODDSiriSchemaODDHomeKitProperties : NSObject {
	id _has;
	id _hasHomekitHome;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDHomeKitProperties)
@interface ODDSiriSchemaODDHomePodProperties : NSObject {
	id _adaptiveVolume;
	id _has;
	id _isPersonalDomainsEnabled;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDHomePodProperties)
@interface ODDSiriSchemaODDIntelligenceFeatureAvailabilityStatusChangesReported : NSObject {
	id _availabilityStatus;
	id _eventType;
	id _fixedDimensions;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDIntelligenceFeatureAvailabilityStatusChangesReported)
@interface ODDSiriSchemaODDIntelligenceFeatureReportingAvailabilityStatus : NSObject {
	id _appleIntelligenceLocale;
	id _assistantDimensions;
	id _buddyStatus;
	id _buildVersionPriorToSoftwareUpdate;
	id _currentMode;
	id _currentStatus;
	id _downloadState;
	id _has;
	id _hasModelCatalogSubscriptionHashChangedFromLastStatus;
	id _invocationsCountWhileNotAvailable;
	id _isAppleIntelligenceAllowedThroughWaitlist;
	id _isAppleIntelligenceEligible;
	id _isAppleIntelligenceToggled;
	id _lastMobileAssetDownloadAttemptErrorUnderlyingCode;
	id _lastMobileAssetDownloadAttemptErrorUnderlyingDomain;
	id _mode;
	id _previousStatus;
	id _sampledErrorAsset;
	id _subscriptionDownloadStatus;
	id _timeSinceLastAppleIntelligenceToggleInSeconds;
	id _timeSinceLastAvailabilityChangeInSeconds;
	id _timeSinceLastBootInSeconds;
	id _timeSinceLastEligibleChangeInSeconds;
	id _timeSinceLastMobileAssetDownloadAttemptInSeconds;
	id _timeSinceLastMobileAssetDownloadErrorInSeconds;
	id _timeSinceLastModelCatalogSubscriptionHashChangeInSeconds;
	id _timeSinceLastSoftwareUpdateInSeconds;
	id _timeSinceLastStatusChangeInSeconds;
	id _timeSinceLastWaitlistChangeInSeconds;
	id _timeSinceSampledErrorInSeconds;
	id _timeSinceSubscriptionDownloadStatusCompleteInSeconds;
	id _useCase;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDIntelligenceFeatureReportingAvailabilityStatus)
@interface ODDSiriSchemaODDMAErrorsDigest : NSObject {
	id _has;
	id _maErrorsDimensions;
	id _maFailureCount;
	id _maSuccessCount;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDMAErrorsDigest)
@interface ODDSiriSchemaODDMAErrorsDimensions : NSObject {
	id _AssetSpecifier;
	id _AssetType;
	id _AssetVersion;
	id _IsDiscretionary;
	id _IsMAAutoAsset;
	id _IsUserPriority;
	id _Result;
	id _has;
	id _networkAccessType;
	id _operationFailureReason;
	id _operationResult;
	id _operationType;
	id _subSystemName;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDMAErrorsDimensions)
@interface ODDSiriSchemaODDMANetworkAccessTypes : NSObject {
	id _cellularAccessRequest;
	id _cellularAccessResponse;
	id _constrainedNetworkAccessRequest;
	id _constrainedNetworkAccessResponse;
	id _expensiveNetworkAccessRequest;
	id _expensiveNetworkAccessResponse;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDMANetworkAccessTypes)
@interface ODDSiriSchemaODDMobileAssetErrorsReported : NSObject {
	id _fixedDimensions;
	id _has;
	id _maErrorsDigests;
	id _maEventType;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDMobileAssetErrorsReported)
@interface ODDSiriSchemaODDMultiUserSetupStatus : NSObject {
	id _has;
	id _numGuestsAccepted;
	id _numParticipantsWithTrust;
	id _numUsersWhoSyncedRecognizeMyVoice;
	id _numUsersWithLocationServicesEnabled;
	id _numUsersWithMatchingSiriLanguage;
	id _numUsersWithPersonalRequestsEnabled;
	id _numUsersWithRecognizeMyVoiceEnabled;
	id _numUsersWithSiriCloudSyncEnabled;
	id _numVoiceProfilesAvailable;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDMultiUserSetupStatus)
@interface ODDSiriSchemaODDMultiUserState : NSObject {
	id _enrolledUsers;
	id _multiUserSetupStatus;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDMultiUserState)
@interface ODDSiriSchemaODDOptInProperties : NSObject {
	id _dataSharingOptInStatus;
	id _gradingOptInStateChanges;
	id _has;
	id _isMteUploadEnabled;
	id _isServerUserDataSyncEnabled;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDOptInProperties)
@interface ODDSiriSchemaODDReliabilityCounts : NSObject {
	id _clientErrorCount;
	id _failureResponseCount;
	id _fatalResponseCount;
	id _has;
	id _reliabilityRequestCount;
	id _reliabilityTurnCount;
	id _siriUnavailableResponseCount;
	id _undesiredResponseCount;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDReliabilityCounts)
@interface ODDSiriSchemaODDRequestsWithoutAssetsCounts : NSObject {
	id _has;
	id _requestsMissingAssetsCount;
	id _requestsRequiringAssetsCount;
	id _requestsWithFailuresCount;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDRequestsWithoutAssetsCounts)
@interface ODDSiriSchemaODDRequestsWithoutAssetsDigest : NSObject {
	id _counts;
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDRequestsWithoutAssetsDigest)
@interface ODDSiriSchemaODDRequestsWithoutAssetsDigestReported : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDRequestsWithoutAssetsDigestReported)
@interface ODDSiriSchemaODDRequestsWithoutAssetsDimensions : NSObject {
	id _assetFailureReasons;
	id _assetSetId;
	id _assetSetName;
	id _assistantDimensions;
	id _buildInstallationTimestampInSecondsSince1970;
	id _has;
	id _previousSystemBuild;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDRequestsWithoutAssetsDimensions)
@interface ODDSiriSchemaODDSessionCounts : NSObject {
	id _has;
	id _usdxSessionCount;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDSessionCounts)
@interface ODDSiriSchemaODDSiriAccountInformation : NSObject {
	id _assistantId;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDSiriAccountInformation)
@interface ODDSiriSchemaODDSiriClientEvent : NSObject {
	id _assetAvailabilityFromBootDigestReported;
	id _assetSetStatusDigestReported;
	id _assistantCarPlayDigestReported;
	id _assistantDeviceDigestReported;
	id _assistantDiagnosticAndUsageOptInDigestReported;
	id _assistantExperimentDigestReported;
	id _assistantThirdPartyGenAIDigestReported;
	id _attentionInvocationDigestsReported;
	id _bluetoothCarDigestReported;
	id _deviceCohortsReported;
	id _deviceSegmentsReported;
	id _dictationDeviceDigestReported;
	id _dictationExperimentDigestsReported;
	id _eventMetadata;
	id _executionMetadataReported;
	id _iOSDevicePropertiesReported;
	id _intelligenceFeatureAvailabilityStatusChangesReported;
	id _macOSDevicePropertiesReported;
	id _mobileAssetErrorsReported;
	id _requestsWithoutAssetsDigestReported;
	id _siriAccountInformation;
	id _tvOSDevicePropertiesReported;
	id _visionOSDevicePropertiesReported;
	id _watchOSDevicePropertiesReported;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDSiriClientEvent)
@interface ODDSiriSchemaODDSiriInCallProperties : NSObject {
	id _has;
	id _heySiriHangupEnablementState;
	id _siriInCallEnablementState;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDSiriInCallProperties)
@interface ODDSiriSchemaODDTaskCounts : NSObject {
	id _flowTasksCompleted;
	id _flowTasksStarted;
	id _has;
	id _siriTasksCompleted;
	id _siriTasksStarted;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDTaskCounts)
@interface ODDSiriSchemaODDTimeInterval : NSObject {
	id _has;
	id _numberOfSeconds;
	id _startTimestampInSecondsSince1970;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDTimeInterval)
@interface ODDSiriSchemaODDTurnCounts : NSObject {
	id _has;
	id _totalTurnCount;
	id _validTurnCount;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDTurnCounts)
@interface ODDSiriSchemaODDUserPersonalization : NSObject {
	id _activeSubscriptions;
	id _has;
	id _isPersonalDomainRequestsEnabled;
	id _voiceSettings;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDUserPersonalization)
@interface ODDSiriSchemaODDVoiceProperties : NSObject {
	id _accent;
	id _gender;
	id _has;
	id _installedVoices;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDVoiceProperties)
@interface ODDSiriSchemaODDiOSAccessibilityProperties : NSObject {
	id _has;
	id _isAlwaysListenForHeySiriEnabled;
	id _isAtypicalSpeechEnabled;
	id _isShowAppsBehindSiriEnabled;
	id _isTypeToSiriEnabled;
	id _isVoiceOverEnabled;
	id _siriPauseTimeState;
	id _siriSpeechRate;
	id _voiceFeedback;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDiOSAccessibilityProperties)
@interface ODDSiriSchemaODDiOSAssistantProperties : NSObject {
	id _accessibility;
	id _activeSubscriptions;
	id _announce;
	id _autoSendMessage;
	id _carPlay;
	id _has;
	id _headGestures;
	id _isAllowSiriWhenLockedEnabled;
	id _isPressSideButtonForSiriEnabled;
	id _response;
	id _siriInCall;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDiOSAssistantProperties)
@interface ODDSiriSchemaODDiOSDevicePropertiesReported : NSObject {
	id _assistant;
	id _dictation;
	id _general;
	id _iOSAssistant;
	id _iOSGeneral;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDiOSDevicePropertiesReported)
@interface ODDSiriSchemaODDiOSGeneralProperties : NSObject {
	id _has;
	id _hasPairedAppleWatch;
	id _hasTvOSDeviceInHome;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDiOSGeneralProperties)
@interface ODDSiriSchemaODDiOSResponseProperties : NSObject {
	id _has;
	id _isAlwaysShowSiriCaptionsEnabled;
	id _isAlwaysShowSpeechEnabled;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDiOSResponseProperties)
@interface ODDSiriSchemaODDmacOSAssistantProperties : NSObject {
	id _has;
	id _headGestures;
	id _isExternalMicrophoneHSEnabled;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDmacOSAssistantProperties)
@interface ODDSiriSchemaODDmacOSDevicePropertiesReported : NSObject {
	id _assistant;
	id _dictation;
	id _general;
	id _macOSAssistant;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDmacOSDevicePropertiesReported)
@interface ODDSiriSchemaODDtvOSAssistantProperties : NSObject {
	id _homePodProperties;
	id _multiUserState;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDtvOSAssistantProperties)
@interface ODDSiriSchemaODDtvOSDevicePropertiesReported : NSObject {
	id _assistant;
	id _dictation;
	id _general;
	id _tvOSAssistant;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDtvOSDevicePropertiesReported)
@interface ODDSiriSchemaODDvisionOSDevicePropertiesReported : NSObject {
	id _assistant;
	id _dictation;
	id _general;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDvisionOSDevicePropertiesReported)
@interface ODDSiriSchemaODDwatchOSAssistantProperties : NSObject {
	id _has;
	id _headGestures;
	id _isRaiseToSpeakEnabled;
	id _isSiriTryItCompleted;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDwatchOSAssistantProperties)
@interface ODDSiriSchemaODDwatchOSDevicePropertiesReported : NSObject {
	id _assistant;
	id _dictation;
	id _general;
	id _watchOSAssistant;
}
@end
STUBGEN_CLASS_IMPL(ODDSiriSchemaODDwatchOSDevicePropertiesReported)
@interface ODFUNNELSiriSchemaODFUNNELClientEventMetadata : NSObject {
	id _aggregationInterval;
	id _deviceAggregationId;
	id _eventTimestampInMsSince1970;
	id _has;
	id _odfunnelId;
	id _userAggregationIdExpirationTimestampMs;
	id _userAggregationIdRotationTimestampMs;
}
@end
STUBGEN_CLASS_IMPL(ODFUNNELSiriSchemaODFUNNELClientEventMetadata)
@interface ODFUNNELSiriSchemaODFUNNELCoreDimensions : NSObject {
	id _has;
	id _siriInputLocale;
	id _systemBuild;
	id _viewInterface;
}
@end
STUBGEN_CLASS_IMPL(ODFUNNELSiriSchemaODFUNNELCoreDimensions)
@interface ODFUNNELSiriSchemaODFUNNELSiriClientEvent : NSObject {
	id _eventMetadata;
	id _voiceTriggerEnrollmentFunnelReported;
}
@end
STUBGEN_CLASS_IMPL(ODFUNNELSiriSchemaODFUNNELSiriClientEvent)
@interface ODFUNNELSiriSchemaODFUNNELVoiceTriggerEnrollmentDigest : NSObject {
	id _dimensions;
}
@end
STUBGEN_CLASS_IMPL(ODFUNNELSiriSchemaODFUNNELVoiceTriggerEnrollmentDigest)
@interface ODFUNNELSiriSchemaODFUNNELVoiceTriggerEnrollmentDimensions : NSObject {
	id _coreDimensions;
	id _enrollmentMode;
	id _enrollmentOutcome;
	id _has;
	id _pageNumberCompleted;
	id _trainingOutcome;
	id _voiceTriggerType;
}
@end
STUBGEN_CLASS_IMPL(ODFUNNELSiriSchemaODFUNNELVoiceTriggerEnrollmentDimensions)
@interface ODFUNNELSiriSchemaODFUNNELVoiceTriggerEnrollmentFunnel : NSObject {
	id _digests;
	id _fixedDimensions;
}
@end
STUBGEN_CLASS_IMPL(ODFUNNELSiriSchemaODFUNNELVoiceTriggerEnrollmentFunnel)
@interface ODMSiriSchemaODMDynamicDimensions : NSObject {
	id _audioInterface;
	id _has;
	id _siriInputLocale;
	id _taskAppBundleId;
	id _taskType;
	id _viewMode;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMDynamicDimensions)
@interface ODMSiriSchemaODMDynamicDimensionsAll : NSObject {
	id _audioInterface;
	id _has;
	id _product;
	id _siriAsrLocation;
	id _siriDataSharingOptInStatus;
	id _siriInputLocale;
	id _siriNlLocation;
	id _viewMode;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMDynamicDimensionsAll)
@interface ODMSiriSchemaODMSiriAggregationDimensions : NSObject {
	id _aggregationIntervalInDays;
	id _aggregationIntervalStartTimestampInSecondsSince2001;
	id _has;
	id _siriInputLocale;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriAggregationDimensions)
@interface ODMSiriSchemaODMSiriAggregationInterval : NSObject {
	id _aggregationIntervalInDays;
	id _aggregationIntervalStartTimestampInSecondsSince2001;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriAggregationInterval)
@interface ODMSiriSchemaODMSiriClientEvent : NSObject {
	id _countsReported;
	id _countsReportedAll;
	id _eventMetadata;
	id _taskCountsReported;
	id _turnRestatementScoresReported;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriClientEvent)
@interface ODMSiriSchemaODMSiriCounts : NSObject {
	id _dimensions;
	id _taskCounts;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriCounts)
@interface ODMSiriSchemaODMSiriCountsAll : NSObject {
	id _dimensions;
	id _requestCounts;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriCountsAll)
@interface ODMSiriSchemaODMSiriCountsReported : NSObject {
	id _aggregationInterval;
	id _siriCounts;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriCountsReported)
@interface ODMSiriSchemaODMSiriCountsReportedAll : NSObject {
	id _aggregationInterval;
	id _segments;
	id _siriCountsAlls;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriCountsReportedAll)
@interface ODMSiriSchemaODMSiriEventMetadata : NSObject {
	id _odmId;
	id _pluginVersion;
	id _trialExperimentIdentifiers;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriEventMetadata)
@interface ODMSiriSchemaODMSiriRequestCounts : NSObject {
	id _allRequestCount;
	id _has;
	id _userRequestCount;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriRequestCounts)
@interface ODMSiriSchemaODMSiriTaskCounts : NSObject {
	id _cancelledSiriTaskCount;
	id _completedSiriTaskCount;
	id _completedUITaskCount;
	id _failedSiriTaskCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriTaskCounts)
@interface ODMSiriSchemaODMSiriTaskCountsReported : NSObject {
	id _cancelledSiriTaskCount;
	id _completedSiriTaskCount;
	id _completedUITaskCount;
	id _dimensions;
	id _failedSiriTaskCount;
	id _has;
	id _taskType;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriTaskCountsReported)
@interface ODMSiriSchemaODMSiriTurnRestatementScore : NSObject {
	id _currentTurnId;
	id _has;
	id _isUserRequest;
	id _nextTurnId;
	id _phoneticRestatementScore;
	id _utteranceRestatementScore;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriTurnRestatementScore)
@interface ODMSiriSchemaODMSiriTurnRestatementScoresReported : NSObject {
	id _siriTurnRestatementScores;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMSiriTurnRestatementScoresReported)
@interface ODMSiriSchemaODMTrialExperimentIdentifiers : NSObject {
	id _deploymentId;
	id _experimentId;
	id _has;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(ODMSiriSchemaODMTrialExperimentIdentifiers)
@interface ODSAMPLESiriSchemaODSAMPLEClientEvent : NSObject {
	id _eventMetadata;
	id _speakerIdModelDeviceSelected;
	id _speakerIdModelSampleManifestReported;
	id _speakerIdModelSampleReported;
	id _speakerIdSampleToRequestMap;
}
@end
STUBGEN_CLASS_IMPL(ODSAMPLESiriSchemaODSAMPLEClientEvent)
@interface ODSAMPLESiriSchemaODSAMPLEClientEventMetadata : NSObject {
	id _odsampleId;
}
@end
STUBGEN_CLASS_IMPL(ODSAMPLESiriSchemaODSAMPLEClientEventMetadata)
@interface ODSAMPLESiriSchemaODSAMPLESpeakerIdModelDeviceSelected : NSObject {
	id _has;
	id _isDeviceSelected;
}
@end
STUBGEN_CLASS_IMPL(ODSAMPLESiriSchemaODSAMPLESpeakerIdModelDeviceSelected)
@interface ODSAMPLESiriSchemaODSAMPLESpeakerIdModelSampleManifestReported : NSObject {
	id _collectionStatus;
	id _has;
	id _odsampleIds;
	id _userSamplingId;
}
@end
STUBGEN_CLASS_IMPL(ODSAMPLESiriSchemaODSAMPLESpeakerIdModelSampleManifestReported)
@interface ODSAMPLESiriSchemaODSAMPLESpeakerIdModelSampleReported : NSObject {
	id _asrTask;
	id _audioCodec;
	id _audioId;
	id _audioInterfaceVendorId;
	id _audioSkippedNumSamples;
	id _audioSource;
	id _deviceType;
	id _firstPartyAudioInterfaceProductId;
	id _has;
	id _invocationSource;
	id _isDeviceHandHeld;
	id _isEnrollmentSample;
	id _isMediaPlaying;
	id _isPersonalRequest;
	id _isPersonalizedRequest;
	id _isWakeFromSleep;
	id _location;
	id _motionActivity;
	id _orchCancelledReason;
	id _postItn1Best;
	id _preItn1Best;
	id _responseId;
	id _siriInputLocale;
	id _startDatestampInDaysSince1970;
	id _subDomain;
	id _systemBuild;
	id _triggerPhrase;
}
@end
STUBGEN_CLASS_IMPL(ODSAMPLESiriSchemaODSAMPLESpeakerIdModelSampleReported)
@interface ODSAMPLESiriSchemaODSAMPLESpeakerIdSampleToRequestMap : NSObject {
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(ODSAMPLESiriSchemaODSAMPLESpeakerIdSampleToRequestMap)
@interface OPTINSchemaOPTINClientEvent : NSObject {
	id _inconsistentStateDetected;
}
@end
STUBGEN_CLASS_IMPL(OPTINSchemaOPTINClientEvent)
@interface OPTINSchemaOPTINInconsistentStateDetected : NSObject {
	id _has;
	id _inconsistencyCondition;
	id _inconsistencyTrigger;
}
@end
STUBGEN_CLASS_IMPL(OPTINSchemaOPTINInconsistentStateDetected)
@interface OPTINSchemaOPTINStatePropagationEvent : NSObject {
	id _has;
	id _hashedHomeKitAccessoryId;
	id _optInState;
	id _propagationState;
}
@end
STUBGEN_CLASS_IMPL(OPTINSchemaOPTINStatePropagationEvent)
@interface ORCHSchemaNLRouterRewrittenUtteranceTier1 : NSObject {
	id _has;
	id _subRequestId;
	id _utteranceIndex;
	id _utteranceText;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaNLRouterRewrittenUtteranceTier1)
@interface ORCHSchemaORCHASRBridgeContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHASRBridgeContext)
@interface ORCHSchemaORCHASRCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHASRCallEnded)
@interface ORCHSchemaORCHASRCallFailed : NSObject {
	id _error;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHASRCallFailed)
@interface ORCHSchemaORCHASRCallStarted : NSObject {
	id _has;
	id _taskType;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHASRCallStarted)
@interface ORCHSchemaORCHAceCommandContext : NSObject {
	id _aceId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAceCommandContext)
@interface ORCHSchemaORCHAceCommandEnded : NSObject {
	id _aceCommandType;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAceCommandEnded)
@interface ORCHSchemaORCHAceCommandFailed : NSObject {
	id _aceCommandType;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAceCommandFailed)
@interface ORCHSchemaORCHAceCommandStarted : NSObject {
	id _aceCommandName;
	id _aceCommandType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAceCommandStarted)
@interface ORCHSchemaORCHAssetSetsReported : NSObject {
	id _uafAssetSets;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAssetSetsReported)
@interface ORCHSchemaORCHAssetsReported : NSObject {
	id _assets;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAssetsReported)
@interface ORCHSchemaORCHAssistantDaemonLaunchMetadataReported : NSObject {
	id _assistantDaemonLoadedTimestampInNs;
	id _assistantDaemonSpawnTimestampInNs;
	id _has;
	id _isFirstRequest;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAssistantDaemonLaunchMetadataReported)
@interface ORCHSchemaORCHAudioTopologyReported : NSObject {
	id _audioTopology;
	id _has;
	id _isLeader;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHAudioTopologyReported)
@interface ORCHSchemaORCHCDMBridgeContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCDMBridgeContext)
@interface ORCHSchemaORCHCDMRequestEnded : NSObject {
	id _delegatedUserDialogAct;
	id _has;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCDMRequestEnded)
@interface ORCHSchemaORCHCDMRequestFailed : NSObject {
	id _exists;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCDMRequestFailed)
@interface ORCHSchemaORCHCDMRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCDMRequestStarted)
@interface ORCHSchemaORCHCandidateRequestCancelled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCandidateRequestCancelled)
@interface ORCHSchemaORCHCandidateRequestContext : NSObject {
	id _cancelled;
	id _started;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCandidateRequestContext)
@interface ORCHSchemaORCHCandidateRequestStarted : NSObject {
	id _has;
	id _requestType;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHCandidateRequestStarted)
@interface ORCHSchemaORCHClientEvent : NSObject {
	id _aceCommandContext;
	id _asrBridgeContext;
	id _assetSetsReported;
	id _assistantdLaunchMetadataReported;
	id _audioTopologyReported;
	id _availableAssets;
	id _candidateRequestContext;
	id _cdmBridgeContext;
	id _contextSubmissionMessage;
	id _eventMetadata;
	id _executeOnRemoteRequestContext;
	id _executionBridgeContext;
	id _flowOutputSubmitted;
	id _identityBridgeRequestContext;
	id _intelligenceFlowQuerySent;
	id _intelligenceFlowRequestContext;
	id _multiUserResultCandidate;
	id _multiUserResultSelected;
	id _muxBridgeContext;
	id _nlRouterBridgeContext;
	id _nlRouterBridgeSubComponentContext;
	id _nlv3ServerFallbackDeprecated;
	id _orchDeviceDynamicContext;
	id _pommesBridgeContext;
	id _powerContextPolicyReported;
	id _requestContext;
	id _requestMitigated;
	id _resourceUtilizationMetadata;
	id _resultCandidate;
	id _resultSelected;
	id _routerRewrittenUtterance;
	id _serverExecutionValuesReported;
	id _serverFallbackContext;
	id _shimToolContext;
	id _subRequestContext;
	id _subRequestFallback;
	id _trpCandidateCreated;
	id _trpCandidateReceived;
	id _trpFinalized;
	id _uiActivationContext;
	id _unsupportedLanguageDetected;
	id _userSessionState;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHClientEvent)
@interface ORCHSchemaORCHClientEventMetadata : NSObject {
	id _requestId;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHClientEventMetadata)
@interface ORCHSchemaORCHConversationContextSubmitted : NSObject {
	id _contextUpdateError;
	id _contextUpdateReceived;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHConversationContextSubmitted)
@interface ORCHSchemaORCHDeviceDynamicContext : NSObject {
	id _acceptProceedGesture;
	id _bluetoothState;
	id _declineDismissGesture;
	id _flashlightLevel;
	id _genAIAgentsEnableds;
	id _has;
	id _headGesturesEnabled;
	id _headGesturesSupported;
	id _isChatGPTEnabled;
	id _isSoundAnalysisEnabled;
	id _isWifiEnabled;
	id _motionActivity;
	id _thermalState;
	id _timeSinceAssistantDaemonStartedInMs;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHDeviceDynamicContext)
@interface ORCHSchemaORCHError : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHError)
@interface ORCHSchemaORCHExecuteOnRemoteRequestContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecuteOnRemoteRequestContext)
@interface ORCHSchemaORCHExecuteOnRemoteRequestEnded : NSObject {
	id _aceCommandType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecuteOnRemoteRequestEnded)
@interface ORCHSchemaORCHExecuteOnRemoteRequestFailed : NSObject {
	id _aceCommandType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecuteOnRemoteRequestFailed)
@interface ORCHSchemaORCHExecuteOnRemoteRequestStarted : NSObject {
	id _aceCommandName;
	id _aceCommandType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecuteOnRemoteRequestStarted)
@interface ORCHSchemaORCHExecutionBridgeContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecutionBridgeContext)
@interface ORCHSchemaORCHExecutionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecutionEnded)
@interface ORCHSchemaORCHExecutionFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _errorString;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecutionFailed)
@interface ORCHSchemaORCHExecutionRequestReceived : NSObject {
	id _commandSource;
	id _executionForRSKE;
	id _has;
	id _preExecutionDecision;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHExecutionRequestReceived)
@interface ORCHSchemaORCHFlowOutputSubmitted : NSObject {
	id _aceCommandId;
	id _aceViewIds;
	id _flowCommandReceived;
	id _flowCommandResponseError;
	id _flowOutputSubmissionId;
	id _has;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHFlowOutputSubmitted)
@interface ORCHSchemaORCHIFFlowError : NSObject {
	id _has;
	id _ifflowErrorCode;
	id _underLyingError;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIFFlowError)
@interface ORCHSchemaORCHIdentityBridgeRequestContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIdentityBridgeRequestContext)
@interface ORCHSchemaORCHIdentityBridgeRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIdentityBridgeRequestEnded)
@interface ORCHSchemaORCHIdentityBridgeRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIdentityBridgeRequestStarted)
@interface ORCHSchemaORCHIntelligenceFlowQuerySent : NSObject {
	id _plannerQueryId;
	id _subRequestId;
	id _traceId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIntelligenceFlowQuerySent)
@interface ORCHSchemaORCHIntelligenceFlowRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _subRequestId;
	id _traceId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIntelligenceFlowRequestContext)
@interface ORCHSchemaORCHIntelligenceFlowRequestEnded : NSObject {
	id _has;
	id _shimAction;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIntelligenceFlowRequestEnded)
@interface ORCHSchemaORCHIntelligenceFlowRequestFailed : NSObject {
	id _has;
	id _ifflowError;
	id _isSiriXFallback;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIntelligenceFlowRequestFailed)
@interface ORCHSchemaORCHIntelligenceFlowRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIntelligenceFlowRequestStarted)
@interface ORCHSchemaORCHIntelligenceFlowSubRequestFallback : NSObject {
	id _fallbackSubRequestId;
	id _originSubRequestId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHIntelligenceFlowSubRequestFallback)
@interface ORCHSchemaORCHMUXBridgeContext : NSObject {
	id _ended;
	id _ephemeralToAggregationIdentifierMap;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMUXBridgeContext)
@interface ORCHSchemaORCHMUXEphemeralToAggregationIdentifierMap : NSObject {
	id _deviceAggregationId;
	id _has;
	id _userAggregationId;
	id _userAggregationIdExpirationTimestampMs;
	id _userAggregationIdRotationTimestampMs;
	id _userEphemeralId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMUXEphemeralToAggregationIdentifierMap)
@interface ORCHSchemaORCHMUXEphemeralToAggregationIdentifierMapContext : NSObject {
	id _selectedUser;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMUXEphemeralToAggregationIdentifierMapContext)
@interface ORCHSchemaORCHMUXRequestEnded : NSObject {
	id _ORCHUserIdentityClassification;
	id _has;
	id _isMultiUser;
	id _isOutsider;
	id _isSelectedUserPartOfMultipleHomes;
	id _nlRerunLatencyInMs;
	id _nlRerunTimeInMs;
	id _selectedSharedUserId;
	id _selectedUserEphemeralId;
	id _selectedloggableUserIdHash;
	id _userScores;
	id _voiceIdAssetVersion;
	id _voiceIdClassification;
	id _voiceIdScores;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMUXRequestEnded)
@interface ORCHSchemaORCHMUXRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMUXRequestStarted)
@interface ORCHSchemaORCHMUXUserSessionState : NSObject {
	id _accessLevel;
	id _has;
	id _isEndOfRequest;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMUXUserSessionState)
@interface ORCHSchemaORCHMemoryUsageMetadata : NSObject {
	id _has;
	id _maxRSS;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMemoryUsageMetadata)
@interface ORCHSchemaORCHMultiUserResultCandidateReceived : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMultiUserResultCandidateReceived)
@interface ORCHSchemaORCHMultiUserResultCandidateSelected : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMultiUserResultCandidateSelected)
@interface ORCHSchemaORCHMultiUserScore : NSObject {
	id _has;
	id _loggableSharedUserId;
	id _loggableUserIdHash;
	id _score;
	id _userEphemeralId;
	id _userScoreIdHash;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHMultiUserScore)
@interface ORCHSchemaORCHNLClassicDeprecationFlags : NSObject {
	id _has;
	id _isDomainServerFallbackDisabled;
	id _isNLServerFallbackDisabled;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLClassicDeprecationFlags)
@interface ORCHSchemaORCHNLRouterBridgeContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeContext)
@interface ORCHSchemaORCHNLRouterBridgeEnded : NSObject {
	id _routingDecision;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeEnded)
@interface ORCHSchemaORCHNLRouterBridgeFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _routingDecision;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeFailed)
@interface ORCHSchemaORCHNLRouterBridgeRoutingDecision : NSObject {
	id _has;
	id _routerDecisionType;
	id _routingDecisionSource;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeRoutingDecision)
@interface ORCHSchemaORCHNLRouterBridgeStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeStarted)
@interface ORCHSchemaORCHNLRouterBridgeSubComponentContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeSubComponentContext)
@interface ORCHSchemaORCHNLRouterBridgeSubComponentEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeSubComponentEnded)
@interface ORCHSchemaORCHNLRouterBridgeSubComponentFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeSubComponentFailed)
@interface ORCHSchemaORCHNLRouterBridgeSubComponentStarted : NSObject {
	id _has;
	id _nlRouterSubComponent;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterBridgeSubComponentStarted)
@interface ORCHSchemaORCHNLRouterDecisionGenAIMetadata : NSObject {
	id _genAIAppIntent;
	id _has;
	id _isExplicit;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLRouterDecisionGenAIMetadata)
@interface ORCHSchemaORCHNLV3ServerFallbackDeprecated : NSObject {
	id _fallbackReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHNLV3ServerFallbackDeprecated)
@interface ORCHSchemaORCHPommesBridgeContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPommesBridgeContext)
@interface ORCHSchemaORCHPommesRequestEnded : NSObject {
	id _has;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPommesRequestEnded)
@interface ORCHSchemaORCHPommesRequestFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPommesRequestFailed)
@interface ORCHSchemaORCHPommesRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPommesRequestStarted)
@interface ORCHSchemaORCHPommesRequestUnableToHandle : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPommesRequestUnableToHandle)
@interface ORCHSchemaORCHPowerContextPolicies : NSObject {
	id _asrAssistantPolicy;
	id _asrDictationPolicy;
	id _has;
	id _ttsPolicy;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPowerContextPolicies)
@interface ORCHSchemaORCHPowerContextPolicyReported : NSObject {
	id _powerContextPolicies;
	id _visionPowerState;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHPowerContextPolicyReported)
@interface ORCHSchemaORCHRequestCancelled : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHRequestCancelled)
@interface ORCHSchemaORCHRequestContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHRequestContext)
@interface ORCHSchemaORCHRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHRequestEnded)
@interface ORCHSchemaORCHRequestFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _orchErrorCode;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHRequestFailed)
@interface ORCHSchemaORCHRequestMitigated : NSObject {
	id _has;
	id _mitigationSource;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHRequestMitigated)
@interface ORCHSchemaORCHRequestStarted : NSObject {
	id _has;
	id _isAssistantEngineRequest;
	id _nlv3DeprecationFlags;
	id _orchestratorSessionId;
	id _requestType;
	id _siriAsrMode;
	id _siriNlMode;
	id _siriUODEnabled;
	id _siriUODMode;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHRequestStarted)
@interface ORCHSchemaORCHResourceUtilizationMetadata : NSObject {
	id _memoryUsageMetadata;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHResourceUtilizationMetadata)
@interface ORCHSchemaORCHResultCandidateReceived : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHResultCandidateReceived)
@interface ORCHSchemaORCHResultSelected : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHResultSelected)
@interface ORCHSchemaORCHServerExecutionValuesReported : NSObject {
	id _serverExecutedDomain;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHServerExecutionValuesReported)
@interface ORCHSchemaORCHServerFallbackContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHServerFallbackContext)
@interface ORCHSchemaORCHServerFallbackFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHServerFallbackFailed)
@interface ORCHSchemaORCHServerFallbackInitiated : NSObject {
	id _fallbackReason;
	id _has;
	id _missingAssets;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHServerFallbackInitiated)
@interface ORCHSchemaORCHServerFallbackResponseReceived : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHServerFallbackResponseReceived)
@interface ORCHSchemaORCHShimToolContext : NSObject {
	id _clientTraceId;
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHShimToolContext)
@interface ORCHSchemaORCHShimToolEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHShimToolEnded)
@interface ORCHSchemaORCHShimToolFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHShimToolFailed)
@interface ORCHSchemaORCHShimToolStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHShimToolStarted)
@interface ORCHSchemaORCHSubRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHSubRequestContext)
@interface ORCHSchemaORCHSubRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHSubRequestEnded)
@interface ORCHSchemaORCHSubRequestFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHSubRequestFailed)
@interface ORCHSchemaORCHSubRequestStarted : NSObject {
	id _genAIMetadata;
	id _has;
	id _subRequestType;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHSubRequestStarted)
@interface ORCHSchemaORCHTRPCandidateCreated : NSObject {
	id _rootTrpId;
	id _userTrpIds;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHTRPCandidateCreated)
@interface ORCHSchemaORCHTRPCandidateReceived : NSObject {
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHTRPCandidateReceived)
@interface ORCHSchemaORCHTRPFinalized : NSObject {
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHTRPFinalized)
@interface ORCHSchemaORCHUIActivationContext : NSObject {
	id _ended;
	id _startedOrChanged;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHUIActivationContext)
@interface ORCHSchemaORCHUIActivationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHUIActivationEnded)
@interface ORCHSchemaORCHUIActivationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHUIActivationStarted)
@interface ORCHSchemaORCHUnsupportedLanguageDetected : NSObject {
	id _has;
	id _languageDetected;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHUnsupportedLanguageDetected)
@interface ORCHSchemaORCHVisionPowerState : NSObject {
	id _blackboardUseCaseProfile;
	id _has;
	id _thermalMitigationLevel;
}
@end
STUBGEN_CLASS_IMPL(ORCHSchemaORCHVisionPowerState)
@interface PEGASUSSchemaPEGASUSAMPPersonalizationLoggingInfo : NSObject {
	id _has;
	id _isPersonalizationEligible;
	id _isPersonalizedSession;
	id _isPersonalizedSessionAffected;
	id _personalizedItemInfos;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAMPPersonalizationLoggingInfo)
@interface PEGASUSSchemaPEGASUSAMPSafetyLoggingInfo : NSObject {
	id _has;
	id _hasSafetyMessage;
	id _isSearchNoResults;
	id _modelVersion;
	id _pegasusSafetyScores;
	id _pegasusSafetyStatus;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAMPSafetyLoggingInfo)
@interface PEGASUSSchemaPEGASUSAlignmentOffset : NSObject {
	id _endCharacterIdx;
	id _has;
	id _startCharacterIdx;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAlignmentOffset)
@interface PEGASUSSchemaPEGASUSAlternateQuerySuggestion : NSObject {
	id _alternateQuerySuggestionCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAlternateQuerySuggestion)
@interface PEGASUSSchemaPEGASUSAlternateQuerySuggestionCandidateTier1 : NSObject {
	id _alternateQuerySuggestionType;
	id _has;
	id _text;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAlternateQuerySuggestionCandidateTier1)
@interface PEGASUSSchemaPEGASUSAlternateQuerySuggestionTier1 : NSObject {
	id _alternateQuerySuggestionCandidateTier1s;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAlternateQuerySuggestionTier1)
@interface PEGASUSSchemaPEGASUSAsrCorrectionInfo : NSObject {
	id _asrHypothesesInfos;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAsrCorrectionInfo)
@interface PEGASUSSchemaPEGASUSAsrHypothesisIdx : NSObject {
	id _has;
	id _originalAsrInterpretationIdx;
	id _sourceAuxIdx;
	id _sourceAuxKey;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAsrHypothesisIdx)
@interface PEGASUSSchemaPEGASUSAsrHypothesisInfo : NSObject {
	id _corrections;
	id _has;
	id _idx;
	id _postItnUtterance;
	id _score;
	id _selectedAsAlternateSuggestion;
	id _selectedAsPrimaryResponse;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAsrHypothesisInfo)
@interface PEGASUSSchemaPEGASUSAudioExecution : NSObject {
	id _audioPlaybackSignal;
	id _audioQueueStateInfo;
	id _audioUnderstanding;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioExecution)
@interface PEGASUSSchemaPEGASUSAudioExecutionTier1 : NSObject {
	id _audioInternalSignals;
	id _audioLaunchId;
	id _audioQueueStateInfoTier1;
	id _audioType;
	id _audioUnderstandingTier1;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioExecutionTier1)
@interface PEGASUSSchemaPEGASUSAudioPlaybackSignal : NSObject {
	id _audioPlaybackQueueLocation;
	id _audioPlaybackSpeed;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioPlaybackSignal)
@interface PEGASUSSchemaPEGASUSAudioQueueStateInfo : NSObject {
	id _audioEntitySource;
	id _audioNowPlayingQueueCount;
	id _audioNowPlayingQueueIndex;
	id _audioQueueStateItem;
	id _audioState;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioQueueStateInfo)
@interface PEGASUSSchemaPEGASUSAudioQueueStateInfoTier1 : NSObject {
	id _audioQueueStateItemTier1;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioQueueStateInfoTier1)
@interface PEGASUSSchemaPEGASUSAudioQueueStateItem : NSObject {
	id _audioQueueStateItemType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioQueueStateItem)
@interface PEGASUSSchemaPEGASUSAudioQueueStateItemTier1 : NSObject {
	id _audioAlbum;
	id _audioArtist;
	id _audioClientId;
	id _audioTitle;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioQueueStateItemTier1)
@interface PEGASUSSchemaPEGASUSAudioUnderstanding : NSObject {
	id _audioAttributes;
	id _audioDecade;
	id _audioVerb;
	id _has;
	id _requestedMediaType;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioUnderstanding)
@interface PEGASUSSchemaPEGASUSAudioUnderstandingTier1 : NSObject {
	id _audioAppName;
	id _audioArtist;
	id _audioEntity;
	id _audioEntityOriginalValue;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSAudioUnderstandingTier1)
@interface PEGASUSSchemaPEGASUSCirAlerts : NSObject {
	id _cirAlert;
	id _cirAlertContext;
	id _cirAlertDictionaryOverKgBoost;
	id _cirAlertDomainFallback;
	id _cirAlertEmergencyOverride;
	id _cirAlertKgWaBoost;
	id _cirAlertKgWaBoostQa;
	id _cirAlertKgWaBoostWebPost;
	id _cirAlertKgWaBoostWebPre;
	id _cirAlertMapsKgSwap;
	id _cirAlertMediaPodcastOverride;
	id _cirAlertProfaneFilter;
	id _cirAlertRespectIsFollowUpHeuristicFlag;
	id _cirAlertRespectMultiTurnResolvedRankingFlag;
	id _cirAlertRespectScoreOverrides;
	id _cirAlertVerblessQueriesKgBoost;
	id _cirAlertVideoMediaBoost;
	id _cirAlertWaBoost;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSCirAlerts)
@interface PEGASUSSchemaPEGASUSCorrectionInfo : NSObject {
	id _alignmentOffset;
	id _correction;
	id _has;
	id _original;
	id _score;
	id _sourceAuxKey;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSCorrectionInfo)
@interface PEGASUSSchemaPEGASUSCrossIntentRankerResponse : NSObject {
	id _cirAlerts;
	id _cirFallbackTriggered;
	id _cirPireneConfidenceDebug;
	id _crossDomainRankerScoreKeepers;
	id _crossIntentRankerScoreKeepers;
	id _domainCards;
	id _has;
	id _sortedScore;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSCrossIntentRankerResponse)
@interface PEGASUSSchemaPEGASUSDeviceExpertExecutionTier1 : NSObject {
	id _has;
	id _isLlmGeneratedAnswer;
	id _qnaId;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSDeviceExpertExecutionTier1)
@interface PEGASUSSchemaPEGASUSDomainCards : NSObject {
	id _ampMusicCount;
	id _ampVideoCount;
	id _appsCount;
	id _clockCount;
	id _conversionsCount;
	id _dictionaryCount;
	id _edutainmentCount;
	id _flightsCount;
	id _has;
	id _kgCount;
	id _kgcnCount;
	id _mapsCount;
	id _mathCount;
	id _mediaCount;
	id _moviesCount;
	id _newsCount;
	id _precomputedWebanswersCount;
	id _sportsCount;
	id _stocksCount;
	id _tvCount;
	id _videoCount;
	id _weatherCount;
	id _webCount;
	id _webImagesCount;
	id _webVideoCount;
	id _writingsCount;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSDomainCards)
@interface PEGASUSSchemaPEGASUSEntityInfo : NSObject {
	id _confidence;
	id _entityId;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSEntityInfo)
@interface PEGASUSSchemaPEGASUSInfoDomainMultistepAndMultiturnExecutionReported : NSObject {
	id _multistepGatingExecution;
	id _multistepSubSearchExecution;
	id _multistepSubSearchExecutions;
	id _multiturnExecution;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSInfoDomainMultistepAndMultiturnExecutionReported)
@interface PEGASUSSchemaPEGASUSIntent : NSObject {
	id _confidence;
	id _has;
	id _intentCategory;
	id _linkId;
	id _name;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSIntent)
@interface PEGASUSSchemaPEGASUSIntentArg : NSObject {
	id _attributeType;
	id _entity;
	id _key;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSIntentArg)
@interface PEGASUSSchemaPEGASUSIntentTier1 : NSObject {
	id _intentArgs;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSIntentTier1)
@interface PEGASUSSchemaPEGASUSKGQAClaimTier1 : NSObject {
	id _entityId;
	id _propId;
	id _qualifiers;
	id _references;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSKGQAClaimTier1)
@interface PEGASUSSchemaPEGASUSKGQAExecution : NSObject {
	id _attributes;
	id _has;
	id _isDisputedResponse;
	id _isWebExtractedFact;
	id _kgQAUsecase;
	id _nlgKey;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSKGQAExecution)
@interface PEGASUSSchemaPEGASUSKGQAExecutionTier1 : NSObject {
	id _answerId;
	id _claims;
	id _primaryEntities;
	id _secondaryEntities;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSKGQAExecutionTier1)
@interface PEGASUSSchemaPEGASUSKGQAQualifierTier1 : NSObject {
	id _propId;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSKGQAQualifierTier1)
@interface PEGASUSSchemaPEGASUSKGQAReference : NSObject {
	id _pipeline;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSKGQAReference)
@interface PEGASUSSchemaPEGASUSMapsEntity : NSObject {
	id _addressId;
	id _mapsFeatureId;
	id _muid;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMapsEntity)
@interface PEGASUSSchemaPEGASUSMapsExecution : NSObject {
	id _has;
	id _isProxySearchResult;
	id _isSearchAlongRouteRequest;
	id _isSpellCorrected;
	id _mapsFeature;
	id _mapsQueryLabel;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMapsExecution)
@interface PEGASUSSchemaPEGASUSMapsExecutionTier1 : NSObject {
	id _mapsEntities;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMapsExecutionTier1)
@interface PEGASUSSchemaPEGASUSMultiTurnListSelectionUnderstandingTier1 : NSObject {
	id _followupQuery;
	id _recommendations;
	id _results;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMultiTurnListSelectionUnderstandingTier1)
@interface PEGASUSSchemaPEGASUSMultistepGatingExecution : NSObject {
	id _domains;
	id _has;
	id _loopbackDepth;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMultistepGatingExecution)
@interface PEGASUSSchemaPEGASUSMultistepSubSearchExecution : NSObject {
	id _has;
	id _hasAugmentedQuery;
	id _hasNextSteps;
	id _loopbackDepth;
	id _parentDomain;
	id _searchType;
	id _subSearchDomains;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMultistepSubSearchExecution)
@interface PEGASUSSchemaPEGASUSMultiturnExecution : NSObject {
	id _has;
	id _isRewrite;
	id _triggerError;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSMultiturnExecution)
@interface PEGASUSSchemaPEGASUSPersonalizedItemInfo : NSObject {
	id _has;
	id _isPersonalized;
	id _personalizationArtistAffinity;
	id _personalizationCosineSimilarity;
	id _personalizationPafFrequency;
	id _personalizationRankingScore;
	id _positionWithoutPersonalization;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSPersonalizedItemInfo)
@interface PEGASUSSchemaPEGASUSRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRequestContext)
@interface PEGASUSSchemaPEGASUSRequestEnded : NSObject {
	id _alternateQuerySuggestion;
	id _alternateQuerySuggestionTier1;
	id _audioExecution;
	id _crossIntentRankerResponse;
	id _edge;
	id _exists;
	id _has;
	id _intent;
	id _isFollowupResponse;
	id _isHandOffExecution;
	id _isSnippetAnswerSeeking;
	id _kgQAExecution;
	id _linkId;
	id _mapsExecution;
	id _otherProviders;
	id _primaryProvider;
	id _productArea;
	id _queryConfidenceScore;
	id _sportsExecution;
	id _videoExecution;
	id _webAnswerExecution;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRequestEnded)
@interface PEGASUSSchemaPEGASUSRequestEndedTier1 : NSObject {
	id _alternateQuerySuggestionTier1;
	id _audioExecutionTier1;
	id _deviceExpertExecutionTier1;
	id _intentTier1;
	id _kgQAExecutionTier1;
	id _linkId;
	id _mapsExecutionTier1;
	id _sportsExecutionTier1;
	id _videoExecutionTier1;
	id _webAnswerExecutionTier1;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRequestEndedTier1)
@interface PEGASUSSchemaPEGASUSRequestFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRequestFailed)
@interface PEGASUSSchemaPEGASUSRequestStarted : NSObject {
	id _exists;
	id _has;
	id _requestType;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRequestStarted)
@interface PEGASUSSchemaPEGASUSRewrittenUtterance : NSObject {
	id _has;
	id _isUsed;
	id _rewriteType;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRewrittenUtterance)
@interface PEGASUSSchemaPEGASUSRewrittenUtteranceTier1 : NSObject {
	id _rewrittenUtterance;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRewrittenUtteranceTier1)
@interface PEGASUSSchemaPEGASUSRewrittenUtterancesReported : NSObject {
	id _has;
	id _linkId;
	id _rewrittenUtterancesMetadatas;
	id _wasRewrittenUtteranceUsed;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRewrittenUtterancesReported)
@interface PEGASUSSchemaPEGASUSRewrittenUtterancesReportedTier1 : NSObject {
	id _linkId;
	id _rewrittenUtterances;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSRewrittenUtterancesReportedTier1)
@interface PEGASUSSchemaPEGASUSSafetyScore : NSObject {
	id _has;
	id _score;
	id _scoreClass;
	id _scoreLabel;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSSafetyScore)
@interface PEGASUSSchemaPEGASUSServerEvent : NSObject {
	id _eventMetadata;
	id _pegasusAmpPersonalizationLoggingInfo;
	id _pegasusAmpSafetyLoggingInfo;
	id _pegasusAsrCorrectionInfo;
	id _pegasusInfoDomainMultistepAndMultiturnExecutionReported;
	id _pegasusRequestContext;
	id _pegasusRequestEndedTier1;
	id _pegasusRewrittenUtterancesReported;
	id _pegasusRewrittenUtterancesReportedTier1;
	id _pegasusUtteranceUnderstandingReported;
	id _pegasusUtteranceUnderstandingReportedTier1;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSServerEvent)
@interface PEGASUSSchemaPEGASUSServerEventMetadata : NSObject {
	id _pegasusId;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSServerEventMetadata)
@interface PEGASUSSchemaPEGASUSSortedScore : NSObject {
	id _sortedScoreBoosted;
	id _sortedScoreFinal;
	id _sortedScoreKnockOut;
	id _sortedScoreModelFinal;
	id _sortedScoreStage2;
	id _sortedScorelinearCombiner;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSSortedScore)
@interface PEGASUSSchemaPEGASUSSportsExecution : NSObject {
	id _has;
	id _isDisambiguation;
	id _isLiveScoreRequest;
	id _isMachineUtterance;
	id _isSnippetNextCardRequest;
	id _isSportsWatchFaceRequest;
	id _sportsUsecase;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSSportsExecution)
@interface PEGASUSSchemaPEGASUSSportsExecutionTier1 : NSObject {
	id _athleteEntities;
	id _eventEntities;
	id _leagues;
	id _sportNames;
	id _teamEntities;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSSportsExecutionTier1)
@interface PEGASUSSchemaPEGASUSUtteranceUnderstandingReported : NSObject {
	id _linkId;
	id _topKGSAIntentsMetadatas;
	id _topU2IntentsMetadatas;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSUtteranceUnderstandingReported)
@interface PEGASUSSchemaPEGASUSUtteranceUnderstandingReportedTier1 : NSObject {
	id _linkId;
	id _multiTurnListSelectionUnderstanding;
	id _topKGSAIntents;
	id _topU2Intents;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSUtteranceUnderstandingReportedTier1)
@interface PEGASUSSchemaPEGASUSVideoExecution : NSObject {
	id _videoExperienceProperty;
	id _videoInteraction;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSVideoExecution)
@interface PEGASUSSchemaPEGASUSVideoExecutionTier1 : NSObject {
	id _has;
	id _isNlsResult;
	id _resultEntityIds;
	id _videoTitle;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSVideoExecutionTier1)
@interface PEGASUSSchemaPEGASUSVideoExperienceProperty : NSObject {
	id _has;
	id _isForegroundAppAvailable;
	id _isRecommendationRequest;
	id _isThirdPartyRequest;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSVideoExperienceProperty)
@interface PEGASUSSchemaPEGASUSVideoInteraction : NSObject {
	id _clientComponentName;
	id _clientInteractionVideoVerb;
	id _dialogId;
	id _has;
	id _interactionType;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSVideoInteraction)
@interface PEGASUSSchemaPEGASUSWebAnswerCitationInfoTier1 : NSObject {
	id _citationIndices;
	id _subText;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSWebAnswerCitationInfoTier1)
@interface PEGASUSSchemaPEGASUSWebAnswerCitationTier1 : NSObject {
	id _citedText;
	id _enrichedUrl;
	id _readableAttribution;
	id _sourceDomain;
	id _thumbnail;
	id _url;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSWebAnswerCitationTier1)
@interface PEGASUSSchemaPEGASUSWebAnswerExecution : NSObject {
	id _allowListType;
	id _answerClass;
	id _answerType;
	id _contentAgeInSeconds;
	id _fuzzyMatchType;
	id _has;
	id _numCallouts;
	id _numHighlights;
	id _numLinkedCallouts;
	id _quality;
	id _subDomain;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSWebAnswerExecution)
@interface PEGASUSSchemaPEGASUSWebAnswerExecutionTier1 : NSObject {
	id _answerId;
	id _entityUrl;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSWebAnswerExecutionTier1)
@interface PEGASUSSchemaPEGASUSWebAnswerThumbnailTier1 : NSObject {
	id _favIcon;
	id _imageUrl;
	id _touchIcon;
}
@end
STUBGEN_CLASS_IMPL(PEGASUSSchemaPEGASUSWebAnswerThumbnailTier1)
@interface PETSchemaPET1Key : NSObject {
	id _key;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPET1Key)
@interface PETSchemaPETAggregatedMessage : NSObject {
	id _count;
	id _distribution;
	id _has;
	id _key;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPETAggregatedMessage)
@interface PETSchemaPETAggregationKey : NSObject {
	id _bucket;
	id _datestamp;
	id _has;
	id _raw_message;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPETAggregationKey)
@interface PETSchemaPETDistribution : NSObject {
	id _has;
	id _max;
	id _mean;
	id _min;
	id _variance;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPETDistribution)
@interface PETSchemaPETMetadata : NSObject {
	id _build;
	id _config_version;
	id _country;
	id _device;
	id _has;
	id _is_config_enabled;
	id _is_gm;
	id _is_internal;
	id _is_internal_carry;
	id _is_seed;
	id _is_testing_data;
	id _is_trial_upload;
	id _language;
	id _message_group;
	id _msg_type;
	id _platform;
	id _pseudo_device_id;
	id _upload_time;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPETMetadata)
@interface PETSchemaPETRawMessage : NSObject {
	id _has;
	id _name;
	id _raw_bytes;
	id _type_id;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPETRawMessage)
@interface PETSchemaPETUpload : NSObject {
	id _aggregated_messages;
	id _compressed_data;
	id _compressed_messages;
	id _has;
	id _is_compressed;
	id _metadata;
	id _trial_messages;
	id _unaggregated_messages;
}
@end
STUBGEN_CLASS_IMPL(PETSchemaPETUpload)
@interface PFAAnyEventTypeStatistics : NSObject {
	id _anyEventType;
	id _eventStatistics;
	id _has;
	id _messageCount;
}
@end
STUBGEN_CLASS_IMPL(PFAAnyEventTypeStatistics)
@interface PFAClockEnvelopeStatistics : NSObject {
	id _has;
	id _messageCount;
	id _totalBytes;
}
@end
STUBGEN_CLASS_IMPL(PFAClockEnvelopeStatistics)
@interface PFAEventStatistics : NSObject {
	id _has;
	id _messageCount;
	id _ordinal;
}
@end
STUBGEN_CLASS_IMPL(PFAEventStatistics)
@interface PFAIngestExtensionStatistics : NSObject {
	id _bundleId;
	id _has;
	id _messageCount;
	id _missingTimestampCount;
	id _result;
}
@end
STUBGEN_CLASS_IMPL(PFAIngestExtensionStatistics)
@interface PFAIngestionExtensionStreamStatistics : NSObject {
	id _has;
	id _postProcessingCount;
	id _preProcessingCount;
	id _streamId;
}
@end
STUBGEN_CLASS_IMPL(PFAIngestionExtensionStreamStatistics)
@interface PFAPFAClientEvent : NSObject {
	id _eventMetadata;
	id _ingestionExtensionStreamStatistics;
	id _orchestratorResultsStatsReported;
	id _preprocessorExecutionContext;
	id _preprocessorSessionEndStatsReported;
	id _preprocessorSessionStartStatsReported;
	id _repackagingExecution;
}
@end
STUBGEN_CLASS_IMPL(PFAPFAClientEvent)
@interface PFAPFADeviceDimensions : NSObject {
	id _deviceType;
	id _has;
	id _programCode;
	id _systemBuild;
}
@end
STUBGEN_CLASS_IMPL(PFAPFADeviceDimensions)
@interface PFAPFAEventMetadata : NSObject {
	id _deviceDimensions;
	id _eventTimestampInMsSince1970;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PFAPFAEventMetadata)
@interface PFAPreprocessorExecutionContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorExecutionContext)
@interface PFAPreprocessorExecutionEnded : NSObject {
	id _preprocessorExecutionMetrics;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorExecutionEnded)
@interface PFAPreprocessorExecutionFailed : NSObject {
	id _failedAtStep;
	id _has;
	id _preprocessorExecutionMetrics;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorExecutionFailed)
@interface PFAPreprocessorExecutionMetrics : NSObject {
	id _executionTimeInNs;
	id _has;
	id _processedMessageCount;
	id _stagedMessageCount;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorExecutionMetrics)
@interface PFAPreprocessorExecutionStarted : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorExecutionStarted)
@interface PFAPreprocessorOrchestratorResultsStatsReported : NSObject {
	id _contextId;
	id _orchestratorStatistics;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorOrchestratorResultsStatsReported)
@interface PFAPreprocessorSessionEndStatsReported : NSObject {
	id _offDeviceClockStatistics;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorSessionEndStatsReported)
@interface PFAPreprocessorSessionStartStatsReported : NSObject {
	id _anyEventTypeStatistics;
	id _clockIdentifier;
	id _has;
	id _messageCount;
}
@end
STUBGEN_CLASS_IMPL(PFAPreprocessorSessionStartStatsReported)
@interface PFAProcessedClockStatistics : NSObject {
	id _clockIdentifier;
	id _has;
	id _messageCount;
	id _publishedEventStatistics;
	id _redactedEventStatistics;
}
@end
STUBGEN_CLASS_IMPL(PFAProcessedClockStatistics)
@interface PFARepackagingExecution : NSObject {
	id _clockIdentifier;
	id _envelopeStatistics;
	id _result;
}
@end
STUBGEN_CLASS_IMPL(PFARepackagingExecution)
@interface PFARepackagingExecutionFBFFailure : NSObject {
	id _flErrorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PFARepackagingExecutionFBFFailure)
@interface PFARepackagingExecutionFailure : NSObject {
	id _fbfFailure;
	id _sandboxError;
}
@end
STUBGEN_CLASS_IMPL(PFARepackagingExecutionFailure)
@interface PFARepackagingExecutionResult : NSObject {
	id _failure;
	id _has;
	id _samplingResult;
	id _success;
}
@end
STUBGEN_CLASS_IMPL(PFARepackagingExecutionResult)
@interface PFARepackagingExecutionSandboxError : NSObject {
	id _errorNumber;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PFARepackagingExecutionSandboxError)
@interface PGSchemaPGClientEvent : NSObject {
	id _eventMetadata;
	id _pgGeneratePlanContext;
	id _pgModelInferenceContext;
	id _pgOverridesRequestContext;
	id _pgPrescribedPlanRequestContext;
	id _pgPromptResponseTier1;
	id _pgPromptTier1;
	id _pgRequestContext;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGClientEvent)
@interface PGSchemaPGClientEventMetadata : NSObject {
	id _has;
	id _ifRequestId;
	id _planCycleId;
	id _postingSpanId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGClientEventMetadata)
@interface PGSchemaPGGeneratePlanContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGGeneratePlanContext)
@interface PGSchemaPGGeneratePlanEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGGeneratePlanEnded)
@interface PGSchemaPGGeneratePlanFailed : NSObject {
	id _criticalError;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGGeneratePlanFailed)
@interface PGSchemaPGGeneratePlanStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGGeneratePlanStarted)
@interface PGSchemaPGModelInferenceContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGModelInferenceContext)
@interface PGSchemaPGModelInferenceEnded : NSObject {
	id _linkId;
	id _modelIdentifier;
	id _transcriptEventId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGModelInferenceEnded)
@interface PGSchemaPGModelInferenceFailed : NSObject {
	id _criticalError;
	id _modelIdentifier;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGModelInferenceFailed)
@interface PGSchemaPGModelInferenceStarted : NSObject {
	id _has;
	id _linkId;
	id _modelInterface;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGModelInferenceStarted)
@interface PGSchemaPGOverridesEnded : NSObject {
	id _assetVersion;
	id _overridesMatched;
	id _transcriptEventId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGOverridesEnded)
@interface PGSchemaPGOverridesFailed : NSObject {
	id _assetVersion;
	id _criticalError;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGOverridesFailed)
@interface PGSchemaPGOverridesMatchMetadata : NSObject {
	id _has;
	id _isMatched;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGOverridesMatchMetadata)
@interface PGSchemaPGOverridesRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGOverridesRequestContext)
@interface PGSchemaPGOverridesStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGOverridesStarted)
@interface PGSchemaPGPrescribedPlanEnded : NSObject {
	id _transcriptEventId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGPrescribedPlanEnded)
@interface PGSchemaPGPrescribedPlanFailed : NSObject {
	id _criticalError;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGPrescribedPlanFailed)
@interface PGSchemaPGPrescribedPlanRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGPrescribedPlanRequestContext)
@interface PGSchemaPGPrescribedPlanStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGPrescribedPlanStarted)
@interface PGSchemaPGPromptResponseTier1 : NSObject {
	id _grammar;
	id _linkId;
	id _promptResponse;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGPromptResponseTier1)
@interface PGSchemaPGPromptTier1 : NSObject {
	id _grammar;
	id _linkId;
	id _prompt;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGPromptTier1)
@interface PGSchemaPGRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGRequestContext)
@interface PGSchemaPGRequestEnded : NSObject {
	id _has;
	id _linkId;
	id _reason;
	id _transcriptEventId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGRequestEnded)
@interface PGSchemaPGRequestFailed : NSObject {
	id _criticalError;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGRequestFailed)
@interface PGSchemaPGRequestStarted : NSObject {
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(PGSchemaPGRequestStarted)
@interface PLATFORMProvisionalConnectecedComponentIdentifier : NSObject {
	id _component;
	id _uuid;
}
@end
STUBGEN_CLASS_IMPL(PLATFORMProvisionalConnectecedComponentIdentifier)
@interface PLATFORMProvisionalConnectedComponents : NSObject {
	id _componentIds;
	id _representativeId;
}
@end
STUBGEN_CLASS_IMPL(PLATFORMProvisionalConnectedComponents)
@interface PLATFORMProvisionalConnectedComponentsByClock : NSObject {
	id _connectedComponents;
}
@end
STUBGEN_CLASS_IMPL(PLATFORMProvisionalConnectedComponentsByClock)
@interface PLATFORMProvisionalConnectedComponentsWrapper : NSObject {
	id _clockIdentifier;
	id _msg;
}
@end
STUBGEN_CLASS_IMPL(PLATFORMProvisionalConnectedComponentsWrapper)
@interface PLUSSchemaPLUSChangeDataCaptureMetadata : NSObject {
	id _has;
	id _operationType;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSChangeDataCaptureMetadata)
@interface PLUSSchemaPLUSClientEvent : NSObject {
	id _contactGroundTruthGenerated;
	id _contactSuggesterQueryContext;
	id _contactSuggesterRequestMetadataReported;
	id _contactSuggesterSuggestionMetadataReported;
	id _contactSuggestionAccuracySignalReported;
	id _contactSuggestionGenerated;
	id _contactSuggestionHeartbeatReported;
	id _contactSuggestionOutcomeReported;
	id _contactSuggestionRemoved;
	id _eventMetadata;
	id _inferencePluginInvocationContext;
	id _mediaEvaluationSummaryReported;
	id _mediaGroundTruthGenerated;
	id _patternSequenceGenerated;
	id _phoneCallMetadataExtracted;
	id _plusSuggesterMetadataReported;
	id _plusSuggesterQueried;
	id _plusSuggesterSuggestionMetadataReported;
	id _plusSuggesterSuggestionRedundancyReported;
	id _sendMessageMetadataExtracted;
	id _suggestionGenerated;
	id _suggestionOutcomeReported;
	id _tmdcGroundTruthGenerated;
	id _usoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSClientEvent)
@interface PLUSSchemaPLUSClientEventMetadata : NSObject {
	id _plusId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSClientEventMetadata)
@interface PLUSSchemaPLUSContactGroundTruth : NSObject {
	id _contactSuggestionUsedBySiri;
	id _groundTruthId;
	id _groundTruthSource;
	id _has;
	id _hasSiriResolvedContactForEntity;
	id _siriResolvedAndPlusInferredContactComparison;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactGroundTruth)
@interface PLUSSchemaPLUSContactGroundTruthGenerated : NSObject {
	id _groundTruth;
	id _originalPlusId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactGroundTruthGenerated)
@interface PLUSSchemaPLUSContactGroundTruthSourceSummary : NSObject {
	id _count;
	id _has;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactGroundTruthSourceSummary)
@interface PLUSSchemaPLUSContactSuggesterQueryContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggesterQueryContext)
@interface PLUSSchemaPLUSContactSuggesterQueryFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggesterQueryFailed)
@interface PLUSSchemaPLUSContactSuggesterQueryResponseReceived : NSObject {
	id _has;
	id _hasMatchingResults;
	id _results;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggesterQueryResponseReceived)
@interface PLUSSchemaPLUSContactSuggesterQueryStarted : NSObject {
	id _domain;
	id _has;
	id _usoPersonQuery;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggesterQueryStarted)
@interface PLUSSchemaPLUSContactSuggesterRequestMetadataReported : NSObject {
	id _has;
	id _isForcePromptUsed;
	id _isPlusContactSuggesterEnabled;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggesterRequestMetadataReported)
@interface PLUSSchemaPLUSContactSuggesterSuggestionMetadataReported : NSObject {
	id _has;
	id _isDuplicateSuggestion;
	id _isSuggestionPresentInModelOutput;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggesterSuggestionMetadataReported)
@interface PLUSSchemaPLUSContactSuggestion : NSObject {
	id _confidence;
	id _contributingGroundTruths;
	id _has;
	id _source;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestion)
@interface PLUSSchemaPLUSContactSuggestionAccuracySignalReported : NSObject {
	id _accuracySignal;
	id _originalPlusId;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestionAccuracySignalReported)
@interface PLUSSchemaPLUSContactSuggestionGenerated : NSObject {
	id _generatedSuggestion;
	id _has;
	id _isSuggestionUpdated;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestionGenerated)
@interface PLUSSchemaPLUSContactSuggestionHeartbeatReported : NSObject {
	id _suggestionSummaries;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestionHeartbeatReported)
@interface PLUSSchemaPLUSContactSuggestionOutcomeReported : NSObject {
	id _contactSuggestionOutcome;
	id _contactSuggestionRedundancyState;
	id _has;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestionOutcomeReported)
@interface PLUSSchemaPLUSContactSuggestionRemoved : NSObject {
	id _has;
	id _reason;
	id _removedSuggestion;
	id _usageSummary;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestionRemoved)
@interface PLUSSchemaPLUSContactSuggestionUsageSummary : NSObject {
	id _abandonmentCount;
	id _activationCount;
	id _averageTimeBetweenActivationsInMs;
	id _confirmationSelectedCount;
	id _disambiguationSelectedCount;
	id _domain;
	id _has;
	id _presentationCount;
	id _suggestionGenerationTimeSince1970InMs;
	id _timeUntilFirstActivationInMs;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSContactSuggestionUsageSummary)
@interface PLUSSchemaPLUSDomainConfiguredState : NSObject {
	id _mediaState;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSDomainConfiguredState)
@interface PLUSSchemaPLUSInferencePluginCompleted : NSObject {
	id _has;
	id _numberOfContactSuggestionsGenerated;
	id _numberOfContactSuggestionsRemoved;
	id _numberOfContactSuggestionsUpdated;
	id _numberOfConversationsReviewed;
	id _numberOfGroundTruthsGenerated;
	id _numberOfTurnsReviewed;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSInferencePluginCompleted)
@interface PLUSSchemaPLUSInferencePluginFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSInferencePluginFailed)
@interface PLUSSchemaPLUSInferencePluginInvocationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSInferencePluginInvocationContext)
@interface PLUSSchemaPLUSInferencePluginStartedOrChanged : NSObject {
	id _has;
	id _triggerReason;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSInferencePluginStartedOrChanged)
@interface PLUSSchemaPLUSMediaCandidateEntity : NSObject {
	id _confidence;
	id _entityAdamId;
	id _entityFeedbackHistorys;
	id _has;
	id _nominated;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaCandidateEntity)
@interface PLUSSchemaPLUSMediaConfiguredState : NSObject {
	id _has;
	id _shadowLogging;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaConfiguredState)
@interface PLUSSchemaPLUSMediaContributingGroundTruth : NSObject {
	id _entityFeedbackType;
	id _has;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaContributingGroundTruth)
@interface PLUSSchemaPLUSMediaEvaluationSummaryReported : NSObject {
	id _configuredState;
	id _groundTruthSummaries;
	id _has;
	id _originalRequestId;
	id _playUserFeedback;
	id _resultCandidateId;
	id _suggestionEvaluation;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaEvaluationSummaryReported)
@interface PLUSSchemaPLUSMediaGroundTruth : NSObject {
	id _groundTruthId;
	id _groundTruthSource;
	id _has;
	id _inferredMediaEntityAdamId;
	id _inferredMediaEntitylocality;
	id _selectedMediaEntityAdamId;
	id _selectedMediaEntitylocality;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaGroundTruth)
@interface PLUSSchemaPLUSMediaGroundTruthGenerated : NSObject {
	id _groundTruth;
	id _originalRequestId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaGroundTruthGenerated)
@interface PLUSSchemaPLUSMediaGroundTruthSummary : NSObject {
	id _groundTruthCount;
	id _has;
	id _mediaEntityCount;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaGroundTruthSummary)
@interface PLUSSchemaPLUSMediaSuggestion : NSObject {
	id _contributingGroundTruths;
	id _has;
	id _locality;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaSuggestion)
@interface PLUSSchemaPLUSMediaSuggestionEvaluation : NSObject {
	id _entitySummaries;
	id _inferredMediaEntityAdamId;
	id _pommesAlternativeEntityIds;
	id _pommesSelectedMediaEntityAdamId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaSuggestionEvaluation)
@interface PLUSSchemaPLUSMediaSuggestionOutcome : NSObject {
	id _has;
	id _mediaSuggestionFeedback;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaSuggestionOutcome)
@interface PLUSSchemaPLUSMediaSuggestionSource : NSObject {
	id _has;
	id _sourceType;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSMediaSuggestionSource)
@interface PLUSSchemaPLUSPhoneCallMetadataExtracted : NSObject {
	id _followupNameSimilarity;
	id _has;
	id _hasSiriInitiatedCall;
	id _hasSiriResolvedContact;
	id _hasUserMadeFollowupCallWithinDetectionWindow;
	id _hasUserMadeFollowupCallWithinEvaluationWindow;
	id _isSameCallCapabilityForFollowup;
	id _isSameCallRouteForSiriAndFollowup;
	id _originalPlusId;
	id _siriAndFollowupContactComparison;
	id _siriCallDuration;
	id _siriCallTimeToHangup;
	id _userTimeToFollowup;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSPhoneCallMetadataExtracted)
@interface PLUSSchemaPLUSRECTIFIPatternConstraint : NSObject {
	id _constraintType;
	id _constraintValue;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSRECTIFIPatternConstraint)
@interface PLUSSchemaPLUSRECTIFIPatternItem : NSObject {
	id _cdmMatchingSpanLabel;
	id _has;
	id _itemDomainName;
	id _itemPayload;
	id _itemSource;
	id _itemType;
	id _relativeTimestampInMs;
	id _uufrSaidDialogIdentifier;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSRECTIFIPatternItem)
@interface PLUSSchemaPLUSRECTIFIPatternSequenceGenerated : NSObject {
	id _constraints;
	id _has;
	id _numberOfRequestsReviewed;
	id _numberOfUniqueRequestsReviewed;
	id _originalRequestId;
	id _patternId;
	id _sequences;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSRECTIFIPatternSequenceGenerated)
@interface PLUSSchemaPLUSSendMessageMetadataExtracted : NSObject {
	id _has;
	id _initialSendMessageRequestHasPayload;
	id _initialSendMessageRequestNumberOfContacts;
	id _numberOfTimesMessageContactChanged;
	id _numberOfTimesMessagePayloadChanged;
	id _originalPlusId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSendMessageMetadataExtracted)
@interface PLUSSchemaPLUSSuggesterDomainSuggestionMetadata : NSObject {
	id _mediaMetadata;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggesterDomainSuggestionMetadata)
@interface PLUSSchemaPLUSSuggesterMediaSuggestionMetadata : NSObject {
	id _clientTreatment;
	id _has;
	id _locality;
	id _serverTreatment;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggesterMediaSuggestionMetadata)
@interface PLUSSchemaPLUSSuggesterMetadataReported : NSObject {
	id _domainConfiguredState;
	id _has;
	id _isSuggesterEnabled;
	id _originalRequestId;
	id _suggestionDomainMetadata;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggesterMetadataReported)
@interface PLUSSchemaPLUSSuggesterQueried : NSObject {
	id _has;
	id _matchedResults;
	id _matchedResultsPopulated;
	id _originalRequestId;
	id _suggestionDomainMetadata;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggesterQueried)
@interface PLUSSchemaPLUSSuggesterSuggestionMetadataReported : NSObject {
	id _domainSuggestionMetadata;
	id _has;
	id _originalRequestId;
	id _suggestionDomainMetadata;
	id _suggestionLinkId;
	id _suggestionNoveltyState;
	id _suggestionSurfaced;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggesterSuggestionMetadataReported)
@interface PLUSSchemaPLUSSuggesterSuggestionRedundancyReported : NSObject {
	id _has;
	id _originalRequestId;
	id _suggestionDomainMetadata;
	id _suggestionLinkId;
	id _suggestionRedundancyState;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggesterSuggestionRedundancyReported)
@interface PLUSSchemaPLUSSuggestion : NSObject {
	id _suggestionMetadata;
	id _suggestionValue;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestion)
@interface PLUSSchemaPLUSSuggestionAccuracySignal : NSObject {
	id _has;
	id _signalSource;
	id _signalType;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionAccuracySignal)
@interface PLUSSchemaPLUSSuggestionDomainMetadata : NSObject {
	id _has;
	id _suggestionGenerationDomain;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionDomainMetadata)
@interface PLUSSchemaPLUSSuggestionDomainOutcome : NSObject {
	id _mediaOutcome;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionDomainOutcome)
@interface PLUSSchemaPLUSSuggestionGenerated : NSObject {
	id _generatedSuggestion;
	id _suggestionChangeDataCaptureMetadata;
	id _suggestionDomainMetadata;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionGenerated)
@interface PLUSSchemaPLUSSuggestionMatchResult : NSObject {
	id _generatedSuggestion;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionMatchResult)
@interface PLUSSchemaPLUSSuggestionMetadata : NSObject {
	id _has;
	id _surfacedBeforeStatus;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionMetadata)
@interface PLUSSchemaPLUSSuggestionOutcomeReported : NSObject {
	id _domainOutcome;
	id _has;
	id _originalRequestId;
	id _suggestionDomainMetadata;
	id _suggestionLinkId;
	id _suggestionOutcome;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionOutcomeReported)
@interface PLUSSchemaPLUSSuggestionValue : NSObject {
	id _mediaSuggestion;
	id _universalSuggestion;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSSuggestionValue)
@interface PLUSSchemaPLUSTMDCCorrectedPronunciationTier1 : NSObject {
	id _firstNamePhonemes;
	id _lastNamePhonemes;
	id _nicknamePhonemes;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSTMDCCorrectedPronunciationTier1)
@interface PLUSSchemaPLUSTMDCGroundTruth : NSObject {
	id _asrPostItnLinkId;
	id _asrRawRecognitionLinkId;
	id _correctedPronunciation;
	id _groundTruthId;
	id _has;
	id _isCorrectionEligible;
	id _isTTSMispronounced;
	id _isTmdcPluginEnabled;
	id _phonemesToPhonemesDistance;
	id _selfLogSource;
	id _siriCurrentPronunciation;
	id _ttsCurrentPhonemes;
	id _ttsSuggestedPhonemes;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSTMDCGroundTruth)
@interface PLUSSchemaPLUSTMDCGroundTruthGenerated : NSObject {
	id _groundTruth;
	id _originalPlusId;
	id _originalRequestId;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSTMDCGroundTruthGenerated)
@interface PLUSSchemaPLUSTMDCSiriCurrentPronunciationTier1 : NSObject {
	id _has;
	id _phonemes;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSTMDCSiriCurrentPronunciationTier1)
@interface PLUSSchemaPLUSUSOGraphTier1 : NSObject {
	id _usoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSUSOGraphTier1)
@interface PLUSSchemaPLUSUniversalSuggestion : NSObject {
	id _confidence;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PLUSSchemaPLUSUniversalSuggestion)
@interface PNRODSchemaPNRError : NSObject {
	id _code;
	id _domain;
	id _has;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRError)
@interface PNRODSchemaPNRODClientEvent : NSObject {
	id _eventMetadata;
	id _pnrodIntelligenceFlowActionGrainSummary;
	id _pnrodIntelligenceFlowPlannerGrainSummary;
	id _pnrodIntelligenceFlowRequestGrainSummary;
	id _pnrodIntelligenceFlowResponseGenerationComponentSummary;
	id _pnrodIntelligenceFlowSessionSummary;
	id _pnrodPNRODIntelligenceFlowPlannerComponentSummary;
	id _pnrodSiriTurnGrainSummary;
	id _pnronIntelligenceFlowExecutorComponentSummary;
	id _pnronScheduleDebugSummary;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODClientEvent)
@interface PNRODSchemaPNRODClientEventMetadata : NSObject {
	id _pnrodId;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODClientEventMetadata)
@interface PNRODSchemaPNRODExecutor : NSObject {
	id _executorAppIntentHandleTime;
	id _executorAppIntentQueryHandleTime;
	id _executorId;
	id _executorSearchToolQueryType;
	id _failureInfo;
	id _has;
	id _identifierQueryTime;
	id _personQueryTime;
	id _planCycleId;
	id _searchToolQueryTime;
	id _stringQueryEntityMatcherTime;
	id _stringQueryEntityTime;
	id _stringQueryLocationTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODExecutor)
@interface PNRODSchemaPNRODFailureInfo : NSObject {
	id _error;
	id _failureSubType;
	id _failureType;
	id _has;
	id _underUnderlyingError;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODFailureInfo)
@interface PNRODSchemaPNRODIntelligenceFlowActionGrainSummary : NSObject {
	id _actionId;
	id _appEntityQueryResponseTime;
	id _bundleId;
	id _clientRequestId;
	id _executionTime;
	id _failureInfo;
	id _has;
	id _numActionsCreated;
	id _numQueriesCreated;
	id _planId;
	id _rawQueryEventId;
	id _statementId;
	id _status;
	id _toolId;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowActionGrainSummary)
@interface PNRODSchemaPNRODIntelligenceFlowExecutorComponentSummary : NSObject {
	id _actionId;
	id _appState;
	id _clientRequestId;
	id _executionTime;
	id _executorId;
	id _failureInfo;
	id _has;
	id _isAppForeground;
	id _planId;
	id _pqaMetrics;
	id _rawQueryEventId;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowExecutorComponentSummary)
@interface PNRODSchemaPNRODIntelligenceFlowPlannerComponentSummary : NSObject {
	id _clientRequestId;
	id _failureInfo;
	id _fullPlannerInferenceInvocationSource;
	id _fullPlannerModelInferenceCallTime;
	id _fullPlannerServiceHandleTime;
	id _has;
	id _modelAssetVersion;
	id _planId;
	id _planOverridesServiceHandleTime;
	id _planResolverServiceHandleTime;
	id _queryDecorationContextRetrievalDuration;
	id _queryDecorationSpanRetrievalDuration;
	id _queryDecorationToolRetrievalDuration;
	id _queryDecorationTotalCollectInputsDuration;
	id _queryDecorationTotalRankingDuration;
	id _queryDecorationTupleBuildingDuration;
	id _queryDecorationTupleRankingDuration;
	id _rawQueryEventId;
	id _responseGenerationServiceHandleTime;
	id _standardPlannerGeneratePlanTime;
	id _standardPlannerMakePlanTime;
	id _standardPlannerPrescribedPlanGeneratorTime;
	id _standardPlannerQueryDecorationTime;
	id _wasPlanOverridden;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowPlannerComponentSummary)
@interface PNRODSchemaPNRODIntelligenceFlowPlannerGrainSummary : NSObject {
	id _actionResolverRequestToLastResolverEventTime;
	id _clientRequestId;
	id _failureInfo;
	id _has;
	id _lastQueryDecorationEventToPlanCreatedTime;
	id _lastResolverEventToResponseGeneratedTime;
	id _numActionResolverRequests;
	id _numClientActionsCreated;
	id _numPlansCreated;
	id _numQueriesCreated;
	id _numQueriesExecuted;
	id _numStatementsEvaluated;
	id _numStatementsEvaluatedFromPlanner;
	id _numSystemPromptsResolved;
	id _planCreatedToActionResolverRequestTime;
	id _planCreatedToLastResolverEventTime;
	id _planId;
	id _plannerGrainStage;
	id _plannerResponseTime;
	id _rawQueryEventId;
	id _resolverTotalQueryTime;
	id _startToActionResolverRequestTime;
	id _startToContextRetrievedTime;
	id _startToEntitySpanMatchedTime;
	id _startToLastQueryDecorationEventTime;
	id _startToLastResolverEventTime;
	id _startToPlanCreatedTime;
	id _startToToolsRetrievedTime;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowPlannerGrainSummary)
@interface PNRODSchemaPNRODIntelligenceFlowRequestGrainSummary : NSObject {
	id _bundleIds;
	id _clientRequestId;
	id _clientSessionId;
	id _executionTime;
	id _failureInfo;
	id _has;
	id _numActionsCreated;
	id _numPlansCreated;
	id _numPlansCreatedForResponse;
	id _numQueriesCreated;
	id _numResponseGenerationRequests;
	id _numStatementsEvaluated;
	id _numStatementsEvaluatedFromPlanner;
	id _numSystemPromptsResolved;
	id _numSystemResponsesGenerated;
	id _planGenerationTime;
	id _planningTime;
	id _queryDecorationTime;
	id _queryTime;
	id _rawQueryEventId;
	id _rawSessionId;
	id _requestFeatureTags;
	id _requestResponseTime;
	id _responsePreparationTime;
	id _status;
	id _toolIds;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowRequestGrainSummary)
@interface PNRODSchemaPNRODIntelligenceFlowResponseGenerationComponentSummary : NSObject {
	id _clientRequestId;
	id _failureInfo;
	id _has;
	id _planId;
	id _rawQueryEventId;
	id _responseCATHydrationTime;
	id _responseCatalogueRetrievalTime;
	id _responseGenerationTime;
	id _responseHallucinationInferenceTime;
	id _responseInferenceLocation;
	id _responseInputValidationTime;
	id _responseIsFallback;
	id _responseIsStaticDialogueProvided;
	id _responseIsValidInput;
	id _responseMobileAssetVersion;
	id _responseModelInferenceTime;
	id _responseOverridesTime;
	id _responsePreparationTime;
	id _responseSafetyInferenceTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowResponseGenerationComponentSummary)
@interface PNRODSchemaPNRODIntelligenceFlowSessionSummary : NSObject {
	id _clientSessionId;
	id _failureInfo;
	id _fullPlannerServiceSetupTime;
	id _planOverridesServiceSetupTime;
	id _planResolverServiceSetupTime;
	id _queryDecorationServiceSetupTime;
	id _rawSessionId;
	id _responseGenerationServiceSetupTime;
	id _standardPlannerSetupTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODIntelligenceFlowSessionSummary)
@interface PNRODSchemaPNRODMetricDuration : NSObject {
	id _endEventIndex;
	id _has;
	id _metricValue;
	id _startEventIndex;
	id _startTimestamp;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODMetricDuration)
@interface PNRODSchemaPNRODPQAMetrics : NSObject {
	id _answerSynthesisTime;
	id _llmQUTotalTime;
	id _overallTime;
	id _searchToolId;
	id _spotlightTotalTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODPQAMetrics)
@interface PNRODSchemaPNRODPlanGeneration : NSObject {
	id _failureInfo;
	id _has;
	id _pgFullPlannerHandleTime;
	id _pgFullPlannerPostInferenceTime;
	id _pgFullPlannerPreInferenceTime;
	id _pgModelIdentifier;
	id _pgModelInferenceTime;
	id _pgModelInterface;
	id _pgOverridesAssetVersion;
	id _pgOverridesMatched;
	id _pgOverridesTime;
	id _pgPlanGenTotalTime;
	id _pgPrescribedPlanTime;
	id _planCycleId;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODPlanGeneration)
@interface PNRODSchemaPNRODPlanResolution : NSObject {
	id _actionStatementId;
	id _failureInfo;
	id _has;
	id _planCycleId;
	id _prId;
	id _prTotalHandleTime;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODPlanResolution)
@interface PNRODSchemaPNRODQueryDecoration : NSObject {
	id _failureInfo;
	id _has;
	id _queryDecorationContextRetrievalTime;
	id _queryDecorationFetchDynamicEnumerationTime;
	id _queryDecorationFullPlannerBlockingTime;
	id _queryDecorationHandleTime;
	id _queryDecorationID;
	id _queryDecorationInputCollectionTime;
	id _queryDecorationOutputBuildingTime;
	id _queryDecorationRankingTime;
	id _queryDecorationSource;
	id _queryDecorationSpanRetrievalTime;
	id _queryDecorationToolRetrievalContextTime;
	id _queryDecorationToolRetrievalTime;
	id _queryDecorationTupleBuildingTime;
	id _queryDecorationTupleRankingTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODQueryDecoration)
@interface PNRODSchemaPNRODResponseGeneration : NSObject {
	id _failureInfo;
	id _has;
	id _responseGenerationCacheManagerTime;
	id _responseGenerationCatalogTime;
	id _responseGenerationGMSCallTime;
	id _responseGenerationHallucinationDetectionTime;
	id _responseGenerationHandleTime;
	id _responseGenerationID;
	id _responseGenerationInferenceTime;
	id _responseGenerationOverrideTime;
	id _responseGenerationType;
	id _responseGenerationValidationTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODResponseGeneration)
@interface PNRODSchemaPNRODScheduleDebugSummary : NSObject {
	id _dataSourceIndex;
	id _delayFromLastBiomeBookmarkInSecond;
	id _eventTimestampInMsSince1970;
	id _failureReasonIndex;
	id _has;
	id _numRequestsRead;
	id _numRequestsWrite;
	id _processingTimeInSecond;
	id _processingWaitTimeInSecond;
	id _scheduleId;
	id _workerIndex;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODScheduleDebugSummary)
@interface PNRODSchemaPNRODSearch : NSObject {
	id _answerSynthesisTime;
	id _failureInfo;
	id _postSearchTime;
	id _preSearchTime;
	id _searchGlobalSearchTime;
	id _searchHallucinationTime;
	id _searchStartToGlobalSearchEnd;
	id _searchStartToSpotlightEnd;
	id _searchToolId;
	id _searchTotalHandleTime;
	id _spotlightTotalTime;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODSearch)
@interface PNRODSchemaPNRODSiriTurnGrainSummary : NSObject {
	id _epd;
	id _executors;
	id _failureInfo;
	id _has;
	id _hasAssistantPerformanceData;
	id _hasDictationPerformanceData;
	id _hasReliabilityData;
	id _launch;
	id _planGenerations;
	id _planResolutions;
	id _queryDecorations;
	id _responseGenerations;
	id _searchs;
	id _srt;
	id _status;
	id _ttaie;
	id _ttfw;
	id _turnid;
	id _uufr;
}
@end
STUBGEN_CLASS_IMPL(PNRODSchemaPNRODSiriTurnGrainSummary)
@interface POMMESSchemaPOMMESCacheEntry : NSObject {
	id _has;
	id _origin;
	id _pegasusDomain;
	id _sizeInBytes;
	id _timeToLiveInSeconds;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheEntry)
@interface POMMESSchemaPOMMESCacheInvalidationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheInvalidationContext)
@interface POMMESSchemaPOMMESCacheInvalidationEnded : NSObject {
	id _has;
	id _numberOfCacheKeysInvalidated;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheInvalidationEnded)
@interface POMMESSchemaPOMMESCacheInvalidationFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheInvalidationFailed)
@interface POMMESSchemaPOMMESCacheInvalidationStarted : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheInvalidationStarted)
@interface POMMESSchemaPOMMESCacheLookupContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheLookupContext)
@interface POMMESSchemaPOMMESCacheLookupEnded : NSObject {
	id _has;
	id _result;
	id _resultDomain;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheLookupEnded)
@interface POMMESSchemaPOMMESCacheLookupFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheLookupFailed)
@interface POMMESSchemaPOMMESCacheLookupStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheLookupStarted)
@interface POMMESSchemaPOMMESCacheMaintenanceContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheMaintenanceContext)
@interface POMMESSchemaPOMMESCacheMaintenanceEnded : NSObject {
	id _has;
	id _numberOfEntriesUpdated;
	id _reason;
	id _timeSinceMaintenanceStartedInSeconds;
	id _totalCacheEntries;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheMaintenanceEnded)
@interface POMMESSchemaPOMMESCacheMaintenanceFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheMaintenanceFailed)
@interface POMMESSchemaPOMMESCacheMaintenanceStarted : NSObject {
	id _has;
	id _timeSinceLastMaintenanceInSeconds;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheMaintenanceStarted)
@interface POMMESSchemaPOMMESCacheStoringContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheStoringContext)
@interface POMMESSchemaPOMMESCacheStoringEnded : NSObject {
	id _has;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheStoringEnded)
@interface POMMESSchemaPOMMESCacheStoringFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheStoringFailed)
@interface POMMESSchemaPOMMESCacheStoringStarted : NSObject {
	id _entry;
	id _has;
	id _resultDomain;
	id _resultSizeInBytes;
	id _timeToLiveInSeconds;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESCacheStoringStarted)
@interface POMMESSchemaPOMMESClientConversationMetadata : NSObject {
	id _has;
	id _hasDisplayHints;
	id _hasPromptContext;
	id _onDeviceMetadata;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESClientConversationMetadata)
@interface POMMESSchemaPOMMESClientEvent : NSObject {
	id _cacheInvalidationContext;
	id _cacheLookupContext;
	id _cacheMaintenanceContext;
	id _cacheStoringContext;
	id _eventMetadata;
	id _onDeviceIndexSearchContext;
	id _pegasusKitRequestContext;
	id _pegasusRequestContext;
	id _performanceReported;
	id _pommesKnowledgeFallbackConfirmationOutcomeReceived;
	id _pommesKnowledgeFallbackContext;
	id _pommesKnowledgeFallbackOffered;
	id _pommesKnowledgeFallbackTurnOffAlwaysPromptConfirmationShown;
	id _pommesKnowledgeFallbackTurnOffAlwaysPromptOutcomeReceived;
	id _pommesPegasusRequestGeoAppResolutionReported;
	id _pommesRequestContext;
	id _pommesSearchRequestClassifierExecuted;
	id _pommesServiceClassifierScoreReported;
	id _profileResolutionRequestContext;
	id _resourceDownloadContext;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESClientEvent)
@interface POMMESSchemaPOMMESClientEventMetadata : NSObject {
	id _has;
	id _originProcess;
	id _pommesId;
	id _requestId;
	id _resultCandidateId;
	id _searchToolGlobalSearchResultId;
	id _searchToolId;
	id _subRequestId;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESClientEventMetadata)
@interface POMMESSchemaPOMMESDebugPerformanceReported : NSObject {
	id _performanceMeasurements;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESDebugPerformanceReported)
@interface POMMESSchemaPOMMESDeviceState : NSObject {
	id _companionName;
	id _has;
	id _isCarDoNotDisturbModeEnabled;
	id _isCarPlayEnabled;
	id _isEyesFreeEnabled;
	id _isLockedWithPasscode;
	id _isMultiUserDevice;
	id _isTextToSpeechEnabled;
	id _isVoiceTriggerEnabled;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESDeviceState)
@interface POMMESSchemaPOMMESFunctionPerformanceProfile : NSObject {
	id _callingFunction;
	id _durationInMs;
	id _fileId;
	id _has;
	id _lineNumber;
	id _measurementLabel;
	id _startTimeIntervalSince2001InMs;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESFunctionPerformanceProfile)
@interface POMMESSchemaPOMMESKnowledgeFallbackConfirmationOutcomeReceived : NSObject {
	id _confirmationOutcome;
	id _has;
	id _pommesSessionId;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESKnowledgeFallbackConfirmationOutcomeReceived)
@interface POMMESSchemaPOMMESKnowledgeFallbackContext : NSObject {
	id _has;
	id _isKnowledgeFallbackOffered;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESKnowledgeFallbackContext)
@interface POMMESSchemaPOMMESKnowledgeFallbackOffered : NSObject {
	id _has;
	id _isKnowledgeFallbackConfirmationShown;
	id _offeredAgent;
	id _pommesSessionId;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESKnowledgeFallbackOffered)
@interface POMMESSchemaPOMMESKnowledgeFallbackTurnOffAlwaysPromptConfirmationShown : NSObject {
	id _pommesSessionId;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESKnowledgeFallbackTurnOffAlwaysPromptConfirmationShown)
@interface POMMESSchemaPOMMESKnowledgeFallbackTurnOffAlwaysPromptOutcomeReceived : NSObject {
	id _confirmationOutcome;
	id _has;
	id _pommesSessionId;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESKnowledgeFallbackTurnOffAlwaysPromptOutcomeReceived)
@interface POMMESSchemaPOMMESOnDeviceIndexSearchContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESOnDeviceIndexSearchContext)
@interface POMMESSchemaPOMMESOnDeviceIndexSearchEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESOnDeviceIndexSearchEnded)
@interface POMMESSchemaPOMMESOnDeviceIndexSearchFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESOnDeviceIndexSearchFailed)
@interface POMMESSchemaPOMMESOnDeviceIndexSearchStarted : NSObject {
	id _has;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESOnDeviceIndexSearchStarted)
@interface POMMESSchemaPOMMESOnDeviceMetadata : NSObject {
	id _onScreenAppBundleIdDomain;
	id _onScreenUriDomain;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESOnDeviceMetadata)
@interface POMMESSchemaPOMMESPegasusKitNetworkTimingData : NSObject {
	id _has;
	id _requestEndOffsetInMS;
	id _requestStartOffsetInMS;
	id _responseEndOffsetInMS;
	id _responseStartOffsetInMS;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusKitNetworkTimingData)
@interface POMMESSchemaPOMMESPegasusKitPegasusRequest : NSObject {
	id _compressedRequestSizeInKB;
	id _has;
	id _pegasusRequestArguments;
	id _rawRequestSizeInKB;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusKitPegasusRequest)
@interface POMMESSchemaPOMMESPegasusKitPegasusRequestContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusKitPegasusRequestContext)
@interface POMMESSchemaPOMMESPegasusKitPegasusResponse : NSObject {
	id _compressedResponseSizeInKB;
	id _has;
	id _rawResponseSizeInKB;
	id _timingData;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusKitPegasusResponse)
@interface POMMESSchemaPOMMESPegasusQueryMetadata : NSObject {
	id _has;
	id _hasCountryCode;
	id _hasLatitude;
	id _hasLongitude;
	id _hasSiriLocale;
	id _hasStorefront;
	id _heySiriEnabled;
	id _installedAppsSignatureLength;
	id _isNavigationMode;
	id _locationAgeInSeconds;
	id _locationPreciseStatus;
	id _locationSource;
	id _measurementSystem;
	id _storefrontValue;
	id _temperatureScale;
	id _uiScale;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusQueryMetadata)
@interface POMMESSchemaPOMMESPegasusRequestArguments : NSObject {
	id _clientConversationMetadata;
	id _conversationContextBytesLength;
	id _featureFlag;
	id _has;
	id _isDataOnlyRequest;
	id _personalDomainFallback;
	id _queries;
	id _queryMetadata;
	id _siriPegasusMetadata;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestArguments)
@interface POMMESSchemaPOMMESPegasusRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestContext)
@interface POMMESSchemaPOMMESPegasusRequestEnded : NSObject {
	id _clientDriven;
	id _confidenceScore;
	id _has;
	id _isRewrittenUtteranceUsed;
	id _kfedLatency;
	id _payloadSizeInKB;
	id _pegasusDomain;
	id _requestArguments;
	id _serverDriven;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestEnded)
@interface POMMESSchemaPOMMESPegasusRequestFailed : NSObject {
	id _errorCode;
	id _has;
	id _reason;
	id _requestArguments;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestFailed)
@interface POMMESSchemaPOMMESPegasusRequestGeoAppResolutionReported : NSObject {
	id _geoAppResolutionType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestGeoAppResolutionReported)
@interface POMMESSchemaPOMMESPegasusRequestKfedLatency : NSObject {
	id _banyanLatencyInMs;
	id _has;
	id _overallLatencyInMs;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestKfedLatency)
@interface POMMESSchemaPOMMESPegasusRequestStarted : NSObject {
	id _has;
	id _payloadSizeInKB;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusRequestStarted)
@interface POMMESSchemaPOMMESPegasusResponseClientDrivenContext : NSObject {
	id _has;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusResponseClientDrivenContext)
@interface POMMESSchemaPOMMESPegasusResponseServerDrivenContext : NSObject {
	id _catIds;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusResponseServerDrivenContext)
@interface POMMESSchemaPOMMESPegasusSearchQuery : NSObject {
	id _ampUserState;
	id _has;
	id _hasAudioQueueStateInfo;
	id _hasRewrittenUtterances;
	id _userSpans;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusSearchQuery)
@interface POMMESSchemaPOMMESPegasusSearchQueryAmpUserState : NSObject {
	id _has;
	id _hasAmpSubscriptionStatus;
	id _hasItunesSubscriptionStatus;
	id _hasSharedUserId;
	id _hasUserToken;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusSearchQueryAmpUserState)
@interface POMMESSchemaPOMMESPegasusSearchQueryUserSpan : NSObject {
	id _label;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESPegasusSearchQueryUserSpan)
@interface POMMESSchemaPOMMESProfileSliceResolutionRequestContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESProfileSliceResolutionRequestContext)
@interface POMMESSchemaPOMMESProfileSliceResolutionRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESProfileSliceResolutionRequestEnded)
@interface POMMESSchemaPOMMESProfileSliceResolutionRequestFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESProfileSliceResolutionRequestFailed)
@interface POMMESSchemaPOMMESProfileSliceResolutionRequestStarted : NSObject {
	id _has;
	id _sliceLabel;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESProfileSliceResolutionRequestStarted)
@interface POMMESSchemaPOMMESRequestContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESRequestContext)
@interface POMMESSchemaPOMMESRequestEnded : NSObject {
	id _has;
	id _isHandledByPreflight;
	id _pommesSearchReason;
	id _preflightClientHandlerIdentifier;
	id _result;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESRequestEnded)
@interface POMMESSchemaPOMMESRequestFailed : NSObject {
	id _has;
	id _pommesSearchReason;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESRequestFailed)
@interface POMMESSchemaPOMMESRequestResult : NSObject {
	id _has;
	id _isFromResponseCache;
	id _isLowConfidenceKnowledgeResult;
	id _isQueryDirectQuestion;
	id _pegasusDomain;
	id _pegasusPromptType;
	id _pommesConfidenceScore;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESRequestResult)
@interface POMMESSchemaPOMMESRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESRequestStarted)
@interface POMMESSchemaPOMMESRequestUnableToHandle : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESRequestUnableToHandle)
@interface POMMESSchemaPOMMESResourceDownloadContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESResourceDownloadContext)
@interface POMMESSchemaPOMMESResourceDownloadEnded : NSObject {
	id _has;
	id _resourceDownloadSizeInBytes;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESResourceDownloadEnded)
@interface POMMESSchemaPOMMESResourceDownloadFailed : NSObject {
	id _errorCode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESResourceDownloadFailed)
@interface POMMESSchemaPOMMESResourceDownloadStarted : NSObject {
	id _has;
	id _resourceType;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESResourceDownloadStarted)
@interface POMMESSchemaPOMMESSearchRequestClassifierExecuted : NSObject {
	id _has;
	id _isPegasusSearchPerformed;
	id _mitigationResponseDecision;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESSearchRequestClassifierExecuted)
@interface POMMESSchemaPOMMESServiceClassifierScoreReported : NSObject {
	id _classifierLabel;
	id _has;
	id _score;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESServiceClassifierScoreReported)
@interface POMMESSchemaPOMMESSiriPegasusMetadata : NSObject {
	id _deviceState;
	id _has;
	id _interactionType;
	id _isCarplay;
	id _isExplicitContentAllowed;
	id _isInRestrictedSharingMode;
	id _isWebContentDisabled;
	id _movieRestriction;
	id _tvRestriction;
}
@end
STUBGEN_CLASS_IMPL(POMMESSchemaPOMMESSiriPegasusMetadata)
@interface PRSiriSchemaPRClientEvent : NSObject {
	id _eventMetadata;
	id _jrCallContext;
	id _requestContext;
	id _rgRequestContext;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRClientEvent)
@interface PRSiriSchemaPRClientEventMetadata : NSObject {
	id _has;
	id _ifRequestId;
	id _pgId;
	id _postingSpanId;
	id _prId;
	id _spanId;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRClientEventMetadata)
@interface PRSiriSchemaPRJointResolverCallContext : NSObject {
	id _actionStatementId;
	id _ended;
	id _failed;
	id _has;
	id _planEventId;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRJointResolverCallContext)
@interface PRSiriSchemaPRJointResolverCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRJointResolverCallEnded)
@interface PRSiriSchemaPRJointResolverCallFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRJointResolverCallFailed)
@interface PRSiriSchemaPRJointResolverCallStarted : NSObject {
	id _callType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRJointResolverCallStarted)
@interface PRSiriSchemaPRRequestContext : NSObject {
	id _actionStatementId;
	id _ended;
	id _failed;
	id _has;
	id _planEventId;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRRequestContext)
@interface PRSiriSchemaPRRequestEnded : NSObject {
	id _eventName;
	id _has;
	id _transcriptEventId;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRRequestEnded)
@interface PRSiriSchemaPRRequestFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRRequestFailed)
@interface PRSiriSchemaPRRequestStarted : NSObject {
	id _actionStatementId;
	id _has;
	id _originTaskStatementId;
	id _planCycleId;
	id _statementId;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRRequestStarted)
@interface PRSiriSchemaPRResponseGenerationRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRResponseGenerationRequestContext)
@interface PRSiriSchemaPRResponseGenerationRequestEnded : NSObject {
	id _transcriptEventId;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRResponseGenerationRequestEnded)
@interface PRSiriSchemaPRResponseGenerationRequestFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRResponseGenerationRequestFailed)
@interface PRSiriSchemaPRResponseGenerationRequestStart : NSObject {
	id _actionStatementIds;
}
@end
STUBGEN_CLASS_IMPL(PRSiriSchemaPRResponseGenerationRequestStart)
@interface PSESchemaPSEAlarm : NSObject {
	id _followUpType;
	id _has;
	id _isSiriResultUseful;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEAlarm)
@interface PSESchemaPSEAlarmSignalGenerated : NSObject {
	id _alarmSignal;
	id _commonSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEAlarmSignalGenerated)
@interface PSESchemaPSEAppIntentInteractionEngagement : NSObject {
	id _appIntentName;
	id _followUpActionType;
	id _followUpEntityComparison;
	id _has;
	id _isFirstPartyApp;
	id _isSiriResultUseful;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEAppIntentInteractionEngagement)
@interface PSESchemaPSEAppIntentSignalGenerated : NSObject {
	id _commonSignal;
	id _engagementSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEAppIntentSignalGenerated)
@interface PSESchemaPSECall : NSObject {
	id _callDurationInSeconds;
	id _contactFirstNamePhoneticScore;
	id _contactFullNamePhoneticScore;
	id _contactLastNamePhoneticScore;
	id _contactMatch;
	id _disconnectedReason;
	id _has;
	id _hasUserInitiatedFollowup;
	id _recentCallStatus;
	id _timeToEstablishInSeconds;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSECall)
@interface PSESchemaPSECallSignalGenerated : NSObject {
	id _callSignal;
	id _commonSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSECallSignalGenerated)
@interface PSESchemaPSEClientEvent : NSObject {
	id _alarmSignalGenerated;
	id _appIntentSignalGenerated;
	id _callSignalGenerated;
	id _eventMetadata;
	id _genericSignalGenerated;
	id _homeFollowupSignalGenerated;
	id _mapsSignalGenerated;
	id _mediaSignalGenerated;
	id _messageSignalGenerated;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEClientEvent)
@interface PSESchemaPSEClientEventMetadata : NSObject {
	id _has;
	id _originalLastRequestId;
	id _pseId;
	id _siriEngagementTaskSuccess;
	id _taskId;
	id _triggerOrigin;
	id _uiSessionId;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEClientEventMetadata)
@interface PSESchemaPSECommonSignal : NSObject {
	id _action;
	id _appFollowup;
	id _appLaunchReason;
	id _appLaunchTimeInSecondsSince2001;
	id _domain;
	id _eventDonationTimeInSecondsSince2001;
	id _has;
	id _hasUserInitiatedFollowup;
	id _isDonatedBySiri;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSECommonSignal)
@interface PSESchemaPSEGenericSignalGenerated : NSObject {
	id _commonSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEGenericSignalGenerated)
@interface PSESchemaPSEHomeFollowUp : NSObject {
	id _followUpAccessoryType;
	id _followUpDayOfWeek;
	id _followUpDurationSinceSiriRequestInSeconds;
	id _followUpHourOfDay;
	id _followUpSource;
	id _followUpType;
	id _has;
	id _isFollowUpInSameContainerAsSiriRequest;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEHomeFollowUp)
@interface PSESchemaPSEHomeFollowupSignalGenerated : NSObject {
	id _commonSignal;
	id _homeFollowUpSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEHomeFollowupSignalGenerated)
@interface PSESchemaPSEMaps : NSObject {
	id _followup;
	id _has;
	id _isSiriResultUseful;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMaps)
@interface PSESchemaPSEMapsSignalGenerated : NSObject {
	id _commonSignal;
	id _mapsSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMapsSignalGenerated)
@interface PSESchemaPSEMapsUserFollowup : NSObject {
	id _followupType;
	id _has;
	id _mapsAction;
	id _mapsActionType;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMapsUserFollowup)
@interface PSESchemaPSEMedia : NSObject {
	id _has;
	id _lastMediaUserFollowupAction;
	id _mediaContentDurationBucket;
	id _playDurationInSeconds;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMedia)
@interface PSESchemaPSEMediaEntitySimilarity : NSObject {
	id _has;
	id _isSameMediaAlbum;
	id _isSameMediaArtist;
	id _isSameMediaItem;
	id _isSameMediaTitle;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMediaEntitySimilarity)
@interface PSESchemaPSEMediaSignalGenerated : NSObject {
	id _commonSignal;
	id _mediaSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMediaSignalGenerated)
@interface PSESchemaPSEMediaUserFollowupAction : NSObject {
	id _has;
	id _isAirPlay;
	id _isFirstPartyAppUsedForFollowup;
	id _isSameAppUsed;
	id _isSubscriber;
	id _mediaContentDurationBucket;
	id _mediaEntitySimilarity;
	id _mediaType;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMediaUserFollowupAction)
@interface PSESchemaPSEMessage : NSObject {
	id _contactFirstNamePhoneticScore;
	id _contactFullNamePhoneticScore;
	id _contactLastNamePhoneticScore;
	id _contactMatch;
	id _has;
	id _hasUserInitiatedFollowup;
	id _messageUserFollowupAction;
	id _userFollowupEventDonationTimeInSecondsSince2001;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMessage)
@interface PSESchemaPSEMessageSignalGenerated : NSObject {
	id _commonSignal;
	id _messageSignal;
}
@end
STUBGEN_CLASS_IMPL(PSESchemaPSEMessageSignalGenerated)
@interface QDSchemaQDAppPreLaunchTriggered : NSObject {
	id _has;
	id _isPreLaunchExecuted;
	id _isPredictionCorrect;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDAppPreLaunchTriggered)
@interface QDSchemaQDClientEvent : NSObject {
	id _appPreLaunchTriggered;
	id _collectionContext;
	id _contextStatementIdsReported;
	id _entitiesCollected;
	id _entitiesRanked;
	id _eventMetadata;
	id _subComponentContext;
	id _toolboxSizeReported;
	id _tuplesGenerated;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDClientEvent)
@interface QDSchemaQDClientEventMetadata : NSObject {
	id _qdId;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDClientEventMetadata)
@interface QDSchemaQDCollectionCompleted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDCollectionCompleted)
@interface QDSchemaQDCollectionContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDCollectionContext)
@interface QDSchemaQDCollectionFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDCollectionFailed)
@interface QDSchemaQDCollectionStarted : NSObject {
	id _callers;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDCollectionStarted)
@interface QDSchemaQDContextStatementIdsReported : NSObject {
	id _contextStatementIds;
	id _contextualEntityStatementIds;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDContextStatementIdsReported)
@interface QDSchemaQDEntitiesCollected : NSObject {
	id _contexts;
	id _requiredContexts;
	id _retrievedTools;
	id _spanMatchedEntities;
	id _utteranceContexts;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDEntitiesCollected)
@interface QDSchemaQDEntitiesRanked : NSObject {
	id _retrievedTools;
	id _spanMatchedEntities;
	id _utteranceContexts;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDEntitiesRanked)
@interface QDSchemaQDEntityMatch : NSObject {
	id _endIndex;
	id _has;
	id _matchScore;
	id _matcher;
	id _matchingTransforms;
	id _originAppBundleId;
	id _startIndex;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDEntityMatch)
@interface QDSchemaQDEntityType : NSObject {
	id _bundleId;
	id _nameOfTypedValue;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDEntityType)
@interface QDSchemaQDRetrievedContextStatement : NSObject {
	id _contextType;
	id _has;
	id _sessionScopedUniqueId;
	id _valueType;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDRetrievedContextStatement)
@interface QDSchemaQDRetrievedTool : NSObject {
	id _has;
	id _selectionCriteria;
	id _sessionScopedUniqueId;
	id _similarityScore;
	id _subType;
	id _toolDefinition;
	id _toolId;
	id _toolSource;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDRetrievedTool)
@interface QDSchemaQDSpanMatchedEntity : NSObject {
	id _dataProtectionClass;
	id _has;
	id _matches;
	id _sessionScopedUniqueId;
	id _valueType;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDSpanMatchedEntity)
@interface QDSchemaQDSubComponentContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDSubComponentContext)
@interface QDSchemaQDSubComponentEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDSubComponentEnded)
@interface QDSchemaQDSubComponentFailed : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDSubComponentFailed)
@interface QDSchemaQDSubComponentStarted : NSObject {
	id _has;
	id _subComponent;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDSubComponentStarted)
@interface QDSchemaQDToolDefinition : NSObject {
	id _description;
	id _output;
	id _parameters;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDToolDefinition)
@interface QDSchemaQDToolOutputDefinition : NSObject {
	id _entityType;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDToolOutputDefinition)
@interface QDSchemaQDToolParameterDefinition : NSObject {
	id _description;
	id _entityType;
	id _key;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDToolParameterDefinition)
@interface QDSchemaQDToolSource : NSObject {
	id _contexualMatches;
	id _spanMatches;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDToolSource)
@interface QDSchemaQDToolboxSizeReported : NSObject {
	id _has;
	id _totalToolCount;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDToolboxSizeReported)
@interface QDSchemaQDTuplesGenerated : NSObject {
	id _has;
	id _maximumTupleWidth;
	id _numberOfTuples;
	id _wasToolTupleLimitReached;
}
@end
STUBGEN_CLASS_IMPL(QDSchemaQDTuplesGenerated)
@interface READSchemaREADClientEvent : NSObject {
	id _eventMetadata;
	id _playbackSessionContext;
	id _readThisRequestContext;
	id _readsThisRequestPreprocessingContext;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADClientEvent)
@interface READSchemaREADClientEventMetadata : NSObject {
	id _readId;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADClientEventMetadata)
@interface READSchemaREADPlaybackSessionContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADPlaybackSessionContext)
@interface READSchemaREADPlaybackSessionEnded : NSObject {
	id _has;
	id _playedAudioDuration;
	id _totalDuration;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADPlaybackSessionEnded)
@interface READSchemaREADPlaybackSessionFailed : NSObject {
	id _errorCodes;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADPlaybackSessionFailed)
@interface READSchemaREADPlaybackSessionStartedOrChanged : NSObject {
	id _audioInterface;
	id _customerPerceivedLatency;
	id _has;
	id _playbackStateChange;
	id _volume;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADPlaybackSessionStartedOrChanged)
@interface READSchemaREADRequestContext : NSObject {
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADRequestContext)
@interface READSchemaREADRequestPreprocessingContext : NSObject {
	id _ended;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADRequestPreprocessingContext)
@interface READSchemaREADRequestPreprocessingEnded : NSObject {
	id _articleTextLength;
	id _estimatedDuration;
	id _has;
	id _utteranceCount;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADRequestPreprocessingEnded)
@interface READSchemaREADRequestStarted : NSObject {
	id _has;
	id _trigger;
}
@end
STUBGEN_CLASS_IMPL(READSchemaREADRequestStarted)
@interface RFGSchemaRFGClientEvent : NSObject {
	id _eventMetadata;
	id _visualResponseShownLink;
	id _visualResponseShownTier1;
}
@end
STUBGEN_CLASS_IMPL(RFGSchemaRFGClientEvent)
@interface RFSchemaRFClientEvent : NSObject {
	id _componentShown;
	id _eventMetadata;
	id _interactionPerformed;
	id _patternExecuted;
	id _rfGradingDialogReportedTier1;
	id _snippetRenderingContext;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFClientEvent)
@interface RFSchemaRFClientEventMetadata : NSObject {
	id _aceViewId;
	id _requestId;
	id _subRequestId;
	id _turnId;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFClientEventMetadata)
@interface RFSchemaRFComponentShown : NSObject {
	id _component;
	id _componentIndex;
	id _componentName;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFComponentShown)
@interface RFSchemaRFGClientEventMetadata : NSObject {
	id _rfId;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFGClientEventMetadata)
@interface RFSchemaRFGVisualResponseShownLink : NSObject {
	id _turnId;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFGVisualResponseShownLink)
@interface RFSchemaRFGVisualResponseShownTier1 : NSObject {
	id _patternId;
	id _responseModel;
	id _responseViewId;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFGVisualResponseShownTier1)
@interface RFSchemaRFGradingDialogLineTier1 : NSObject {
	id _dialogId;
	id _displayedDialog;
	id _has;
	id _isApprovedForGrading;
	id _spokenDialog;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFGradingDialogLineTier1)
@interface RFSchemaRFGradingDialogReportedTier1 : NSObject {
	id _dialogLines;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFGradingDialogReportedTier1)
@interface RFSchemaRFInteractionPerformed : NSObject {
	id _actionName;
	id _commandType;
	id _componentIndex;
	id _componentName;
	id _has;
	id _userInteraction;
	id _visualComponent;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFInteractionPerformed)
@interface RFSchemaRFPatternExecuted : NSObject {
	id _has;
	id _mode;
	id _pattern;
	id _patternId;
	id _responseViewId;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFPatternExecuted)
@interface RFSchemaRFSnippetRenderingCancelled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFSnippetRenderingCancelled)
@interface RFSchemaRFSnippetRenderingContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFSnippetRenderingContext)
@interface RFSchemaRFSnippetRenderingEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFSnippetRenderingEnded)
@interface RFSchemaRFSnippetRenderingFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFSnippetRenderingFailed)
@interface RFSchemaRFSnippetRenderingStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RFSchemaRFSnippetRenderingStarted)
@interface RGSiriSchemaRGCacheManagerCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCacheManagerCallContext)
@interface RGSiriSchemaRGCacheManagerCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCacheManagerCallEnded)
@interface RGSiriSchemaRGCacheManagerCallFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCacheManagerCallFailed)
@interface RGSiriSchemaRGCacheManagerCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCacheManagerCallStarted)
@interface RGSiriSchemaRGCatalogContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCatalogContext)
@interface RGSiriSchemaRGCatalogEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCatalogEnded)
@interface RGSiriSchemaRGCatalogFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCatalogFailed)
@interface RGSiriSchemaRGCatalogStarted : NSObject {
	id _exists;
	id _has;
	id _responseCatalogMobileAssetVersion;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGCatalogStarted)
@interface RGSiriSchemaRGClientEvent : NSObject {
	id _RGCacheManagerCallContext;
	id _RGGMSCallContext;
	id _catalogContext;
	id _eventMetadata;
	id _hallucinationDetectionContext;
	id _inferenceContext;
	id _overrideContext;
	id _requestContext;
	id _requestEndedTier1;
	id _validationContext;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGClientEvent)
@interface RGSiriSchemaRGClientEventMetadata : NSObject {
	id _has;
	id _ifRequestId;
	id _postingSpanId;
	id _rgId;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGClientEventMetadata)
@interface RGSiriSchemaRGError : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGError)
@interface RGSiriSchemaRGGMSCallContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
	id _traceId;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGGMSCallContext)
@interface RGSiriSchemaRGGMSCallEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGGMSCallEnded)
@interface RGSiriSchemaRGGMSCallFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGGMSCallFailed)
@interface RGSiriSchemaRGGMSCallStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGGMSCallStarted)
@interface RGSiriSchemaRGHallucinationDetectionContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGHallucinationDetectionContext)
@interface RGSiriSchemaRGHallucinationDetectionEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGHallucinationDetectionEnded)
@interface RGSiriSchemaRGHallucinationDetectionFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGHallucinationDetectionFailed)
@interface RGSiriSchemaRGHallucinationDetectionStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGHallucinationDetectionStarted)
@interface RGSiriSchemaRGInferenceContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGInferenceContext)
@interface RGSiriSchemaRGInferenceEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGInferenceEnded)
@interface RGSiriSchemaRGInferenceFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGInferenceFailed)
@interface RGSiriSchemaRGInferenceStarted : NSObject {
	id _modelVersion;
	id _promptVersion;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGInferenceStarted)
@interface RGSiriSchemaRGOverrideContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGOverrideContext)
@interface RGSiriSchemaRGOverrideEnded : NSObject {
	id _has;
	id _overrideId;
	id _overrideType;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGOverrideEnded)
@interface RGSiriSchemaRGOverrideFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGOverrideFailed)
@interface RGSiriSchemaRGOverrideStarted : NSObject {
	id _exists;
	id _has;
	id _overridesMobileAssetVersion;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGOverrideStarted)
@interface RGSiriSchemaRGRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGRequestContext)
@interface RGSiriSchemaRGRequestEnded : NSObject {
	id _characterCount;
	id _fallbackReason;
	id _has;
	id _linkId;
	id _responseSource;
	id _transcriptEventId;
	id _wordCount;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGRequestEnded)
@interface RGSiriSchemaRGRequestEndedTier1 : NSObject {
	id _catId;
	id _displayString;
	id _linkId;
	id _spokenString;
	id _staticDialogId;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGRequestEndedTier1)
@interface RGSiriSchemaRGRequestFailed : NSObject {
	id _error;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGRequestFailed)
@interface RGSiriSchemaRGRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGRequestStarted)
@interface RGSiriSchemaRGValidationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGValidationContext)
@interface RGSiriSchemaRGValidationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGValidationEnded)
@interface RGSiriSchemaRGValidationFailed : NSObject {
	id _error;
	id _fatalError;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGValidationFailed)
@interface RGSiriSchemaRGValidationStarted : NSObject {
	id _exists;
	id _has;
	id _validationsMobileAssetVersion;
}
@end
STUBGEN_CLASS_IMPL(RGSiriSchemaRGValidationStarted)
@interface RRSchemaRRAnnotatedEntity : NSObject {
	id _annotations;
	id _group;
	id _has;
	id _hasReference;
	id _saliencyComputedAtTimestampInSeconds;
	id _saliencyScore;
	id _swiftClassName;
	id _usoGraph;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRAnnotatedEntity)
@interface RRSchemaRRAnnotation : NSObject {
	id _annotationAddedTimestampInSeconds;
	id _has;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRAnnotation)
@interface RRSchemaRRClientEvent : NSObject {
	id _entityPoolResolveContext;
	id _entityPoolReturned;
	id _eventMetadata;
	id _pullerContext;
	id _rrUsoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRClientEvent)
@interface RRSchemaRRClientEventMetadata : NSObject {
	id _requestId;
	id _rrID;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRClientEventMetadata)
@interface RRSchemaRREntityPoolResolveContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRREntityPoolResolveContext)
@interface RRSchemaRREntityPoolResolveEnded : NSObject {
	id _has;
	id _outcome;
	id _queryResults;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRREntityPoolResolveEnded)
@interface RRSchemaRREntityPoolResolveFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRREntityPoolResolveFailed)
@interface RRSchemaRREntityPoolResolveStarted : NSObject {
	id _usoQuery;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRREntityPoolResolveStarted)
@interface RRSchemaRREntityPoolReturned : NSObject {
	id _candidateEntities;
	id _entityCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRREntityPoolReturned)
@interface RRSchemaRRGroupIdentifier : NSObject {
	id _groupId;
	id _has;
	id _seq;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRGroupIdentifier)
@interface RRSchemaRRPullerContext : NSObject {
	id _ended;
	id _failed;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRPullerContext)
@interface RRSchemaRRPullerEnded : NSObject {
	id _entityCount;
	id _has;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRPullerEnded)
@interface RRSchemaRRPullerFailed : NSObject {
	id _has;
	id _isTimeout;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRPullerFailed)
@interface RRSchemaRRUsoGraphTier1 : NSObject {
	id _usoGraphTier1;
}
@end
STUBGEN_CLASS_IMPL(RRSchemaRRUsoGraphTier1)
@interface RSSSchemaRSSClientEvent : NSObject {
	id _companionSyncPluginSyncObjectAcquisitionStarted;
	id _companionSyncPluginSyncRequested;
	id _companionSyncUploadStarted;
	id _eventMetadata;
	id _syncDataDonationFailed;
	id _syncDataDownloadContext;
	id _syncDataUpdatedNotificationReceived;
	id _syncTokenFetchRequestReceived;
	id _syncTokenReceived;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSClientEvent)
@interface RSSSchemaRSSClientEventMetadata : NSObject {
	id _rssId;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSClientEventMetadata)
@interface RSSSchemaRSSSiriVocabSyncCompanionSyncPluginSyncObjectAcquisitionStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncCompanionSyncPluginSyncObjectAcquisitionStarted)
@interface RSSSchemaRSSSiriVocabSyncCompanionSyncPluginSyncRequested : NSObject {
	id _has;
	id _syncData;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncCompanionSyncPluginSyncRequested)
@interface RSSSchemaRSSSiriVocabSyncCompanionSyncUploadStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncCompanionSyncUploadStarted)
@interface RSSSchemaRSSSiriVocabSyncDataDonationFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncDataDonationFailed)
@interface RSSSchemaRSSSiriVocabSyncDataDownloadContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncDataDownloadContext)
@interface RSSSchemaRSSSiriVocabSyncDataDownloadEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncDataDownloadEnded)
@interface RSSSchemaRSSSiriVocabSyncDataDownloadFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncDataDownloadFailed)
@interface RSSSchemaRSSSiriVocabSyncDataDownloadTriggered : NSObject {
	id _has;
	id _syncData;
	id _trigger;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncDataDownloadTriggered)
@interface RSSSchemaRSSSiriVocabSyncDataUpdatedNotificationReceived : NSObject {
	id _has;
	id _syncDataUpdateNotificationLatencyInMs;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncDataUpdatedNotificationReceived)
@interface RSSSchemaRSSSiriVocabSyncTokenFetchRequestReceived : NSObject {
	id _has;
	id _syncTokenFetchRequestTransferLatencyInMs;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncTokenFetchRequestReceived)
@interface RSSSchemaRSSSiriVocabSyncTokenReceived : NSObject {
	id _has;
	id _reason;
	id _syncTokenTransferLatencyInMs;
}
@end
STUBGEN_CLASS_IMPL(RSSSchemaRSSSiriVocabSyncTokenReceived)
@interface RTSSchemaRTSAccelerationData : NSObject {
	id _has;
	id _xAcceleration;
	id _yAcceleration;
	id _zAcceleration;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSAccelerationData)
@interface RTSSchemaRTSClientEvent : NSObject {
	id _eventMetadata;
	id _rtsFalseRejectDetected;
	id _rtsFirstPassPolicyTriggered;
	id _rtsMotionData;
	id _rtsSecondPassPolicyDecisionMade;
	id _rtsTriggered;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSClientEvent)
@interface RTSSchemaRTSClientEventMetadata : NSObject {
	id _rtsSessionId;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSClientEventMetadata)
@interface RTSSchemaRTSFalseRejectDetected : NSObject {
	id _assetVersion;
	id _audioModelVersion;
	id _gestureModelVersion;
	id _has;
	id _policyModelVersion;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSFalseRejectDetected)
@interface RTSSchemaRTSFirstPassPolicyTriggered : NSObject {
	id _firstPassTriggerScore;
	id _has;
	id _isReplayModeEnabled;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSFirstPassPolicyTriggered)
@interface RTSSchemaRTSMotionData : NSObject {
	id _accelerationDatas;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSMotionData)
@interface RTSSchemaRTSSecondPassPolicyDecisionMade : NSObject {
	id _has;
	id _isReplayModeEnabled;
	id _isSecondPassTriggered;
	id _processedAudioDurationInMs;
	id _speakingProbability;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSSecondPassPolicyDecisionMade)
@interface RTSSchemaRTSTriggered : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(RTSSchemaRTSTriggered)
@interface SADSchemaSADAvailableAssetDailyStatus : NSObject {
	id _assetSetStatus;
	id _has;
	id _namespaceStatus;
	id _statusReason;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADAvailableAssetDailyStatus)
@interface SADSchemaSADClientEvent : NSObject {
	id _availableAssetDailyStatus;
	id _immediateDownloadTriggered;
	id _intelligenceFeatureAvailabilityChangeStatus;
	id _intelligenceFeatureAvailabilityDetailedStatus;
	id _uodAssetsPrepared;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADClientEvent)
@interface SADSchemaSADImmediateDownloadTriggered : NSObject {
	id _existingAssets;
	id _has;
	id _locale;
	id _retryCount;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADImmediateDownloadTriggered)
@interface SADSchemaSADIntelligenceFeatureAvailabilityChangeStatus : NSObject {
	id _currentMode;
	id _currentSubscriptionHash;
	id _has;
	id _isAppleIntelligenceAllowedThroughWaitlist;
	id _isAppleIntelligenceEligible;
	id _isAppleIntelligenceToggled;
	id _newStatus;
	id _prevStatus;
	id _previousSubscriptionHash;
	id _timeSinceLastAppleIntelligenceToggleInSeconds;
	id _timeSinceLastAvailabilityChangeInSeconds;
	id _timeSinceLastBootInSeconds;
	id _timeSinceLastEligibleChangeInSeconds;
	id _timeSinceLastStatusChangeInSeconds;
	id _timeSinceLastSubscriptionHashChangeInSeconds;
	id _timeSinceLastWaitlistChangeInSeconds;
	id _useCaseID;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADIntelligenceFeatureAvailabilityChangeStatus)
@interface SADSchemaSADIntelligenceFeatureAvailabilityDetailedStatus : NSObject {
	id _buddyStatus;
	id _buildVersionPriorToSoftwareUpdate;
	id _countPSUSAssets;
	id _countRequiredAssets;
	id _currentMode;
	id _currentSubscriptionHash;
	id _downloadState;
	id _errorCount;
	id _failingSubsystemOperations;
	id _has;
	id _invocationsCountWhileNotAvailable;
	id _lastMobileAssetDownloadAttemptErrorAsset;
	id _lastMobileAssetDownloadAttemptErrorCode;
	id _lastMobileAssetDownloadAttemptErrorDomain;
	id _lastMobileAssetDownloadAttemptErrorUnderlyingCode;
	id _lastMobileAssetDownloadAttemptErrorUnderlyingDomain;
	id _locale;
	id _mode;
	id _sampledErrorAsset;
	id _sampledErrorCode;
	id _sampledErrorDomain;
	id _sampledErrorHash;
	id _sampledErrorUnderlyingCode;
	id _sampledErrorUnderlyingDomain;
	id _sampledSubsystemOperation;
	id _status;
	id _subscriptionDownloadStatus;
	id _timeSinceLastAppleIntelligenceToggleInSeconds;
	id _timeSinceLastBootInSeconds;
	id _timeSinceLastMobileAssetDownloadAttemptInSeconds;
	id _timeSinceLastMobileAssetDownloadErrorInSeconds;
	id _timeSinceLastSoftwareUpdateInSeconds;
	id _timeSinceLastSubscriptionHashChangeInSeconds;
	id _timeSinceSampledErrorInSeconds;
	id _timeSinceSubscriptionDownloadStatusCompleteInSeconds;
	id _useCaseID;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADIntelligenceFeatureAvailabilityDetailedStatus)
@interface SADSchemaSADTrialNamespaceStatus : NSObject {
	id _assets;
	id _has;
	id _namespaceCompatabilityVersion;
	id _rollout;
	id _trialNamespace;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADTrialNamespaceStatus)
@interface SADSchemaSADTrialRollout : NSObject {
	id _deployment;
	id _factorPack;
	id _has;
	id _rolloutId;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADTrialRollout)
@interface SADSchemaSADUODAssetsPrepared : NSObject {
	id _elapsedSeconds;
	id _has;
	id _locale;
}
@end
STUBGEN_CLASS_IMPL(SADSchemaSADUODAssetsPrepared)
@interface SCSchemaSCCheckCorrectionResponse : NSObject {
	id _candidateCount;
	id _has;
	id _results;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCCheckCorrectionResponse)
@interface SCSchemaSCCheckCorrectionResult : NSObject {
	id _correctedAttribute;
	id _correctionType;
	id _has;
	id _incomingEntities;
	id _referredEntities;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCCheckCorrectionResult)
@interface SCSchemaSCCheckUndoResponse : NSObject {
	id _has;
	id _reason;
	id _undoType;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCCheckUndoResponse)
@interface SCSchemaSCClientEvent : NSObject {
	id _correctionChecked;
	id _eventMetadata;
	id _undoChecked;
	id _undoSet;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCClientEvent)
@interface SCSchemaSCClientEventMetadata : NSObject {
	id _requestId;
	id _scId;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCClientEventMetadata)
@interface SCSchemaSCCorrectionChecked : NSObject {
	id _checkCorrectionResponse;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCCorrectionChecked)
@interface SCSchemaSCSetUndoArgs : NSObject {
	id _directInvocationId;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCSetUndoArgs)
@interface SCSchemaSCUndoChecked : NSObject {
	id _checkUndoResponse;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCUndoChecked)
@interface SCSchemaSCUndoSet : NSObject {
	id _setUndoArgs;
}
@end
STUBGEN_CLASS_IMPL(SCSchemaSCUndoSet)
@interface SICSchemaSICClientEvent : NSObject {
	id _eventMetadata;
	id _siriInCallInvocationContext;
}
@end
STUBGEN_CLASS_IMPL(SICSchemaSICClientEvent)
@interface SICSchemaSICClientEventMetadata : NSObject {
	id _requestId;
	id _sicId;
}
@end
STUBGEN_CLASS_IMPL(SICSchemaSICClientEventMetadata)
@interface SICSchemaSICInvocationCancelled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SICSchemaSICInvocationCancelled)
@interface SICSchemaSICInvocationContext : NSObject {
	id _cancelled;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SICSchemaSICInvocationContext)
@interface SICSchemaSICInvocationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SICSchemaSICInvocationEnded)
@interface SICSchemaSICInvocationStarted : NSObject {
	id _callAppType;
	id _callState;
	id _callType;
	id _has;
	id _isMuted;
	id _participantCountBucket;
}
@end
STUBGEN_CLASS_IMPL(SICSchemaSICInvocationStarted)
@interface SIComponentIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SIComponentIdentifier)
@interface SILogicalTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SILogicalTimestamp)
@interface SILogicalTimestampInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SILogicalTimestampInternal)
@interface SIOrderedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SIOrderedEvent)
@interface SIOrderedEventInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SIOrderedEventInternal)
@interface SIRISETUPSchemaSIRISETUPClientEvent : NSObject {
	id _enrollmentUICompleted;
	id _enrollmentUIStarted;
	id _enrollmentUIUtteranceTrainingAttempted;
	id _enrollmentUtteranceCompleted;
	id _enrollmentUtteranceDetected;
	id _enrollmentZeroDetectionCompleted;
	id _eventMetadata;
	id _sessionSummary;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPClientEvent)
@interface SIRISETUPSchemaSIRISETUPClientEventMetadata : NSObject {
	id _siriSetupId;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPClientEventMetadata)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentDigitalZeroDetectionCompleted : NSObject {
	id _didTriggerFirstPass;
	id _has;
	id _isMaxNumContinuousZerosOverThreshold;
	id _locale;
	id _maxNumAllowedContinuousZeros;
	id _maxNumContinuousZeros;
	id _pageNumber;
	id _phraseId;
	id _speechStartPointDetected;
	id _stageStatus;
	id _twoPassRecognizerUsed;
	id _vtAssetConfigVersion;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentDigitalZeroDetectionCompleted)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentPageAttempts : NSObject {
	id _has;
	id _numAttempts;
	id _pageNumber;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentPageAttempts)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentSessionSummary : NSObject {
	id _has;
	id _lastCompletedPage;
	id _lastOpenedPageNumber;
	id _pageAttempts;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentSessionSummary)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentUICompleted : NSObject {
	id _enrollmentMode;
	id _enrollmentOutcome;
	id _has;
	id _locale;
	id _pageNumber;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentUICompleted)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentUIStarted : NSObject {
	id _enrollmentMode;
	id _has;
	id _locale;
	id _voiceTriggerType;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentUIStarted)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentUIUtteranceTrainingAttempted : NSObject {
	id _enrollmentMode;
	id _has;
	id _isRetry;
	id _locale;
	id _pageNumber;
	id _trainingOutcome;
	id _wasAudioHintNeeded;
	id _wasAudioHintSpokenSuccessfully;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentUIUtteranceTrainingAttempted)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentUtteranceCompleted : NSObject {
	id _endSampleCount;
	id _has;
	id _hasSpeechDetected;
	id _pageNumber;
	id _phraseId;
	id _startSampleCount;
	id _topScoreForUtterance;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentUtteranceCompleted)
@interface SIRISETUPSchemaSIRISETUPPHSEnrollmentUtteranceDetected : NSObject {
	id _audioId;
	id _enrollmentDate;
	id _has;
	id _pageNumber;
	id _siriInputLocale;
	id _triggerPhrase;
	id _utteranceEnrollSuccess;
}
@end
STUBGEN_CLASS_IMPL(SIRISETUPSchemaSIRISETUPPHSEnrollmentUtteranceDetected)
@interface SISchemaABClientEvent : NSObject {
	id _allocationChanged;
	id _assetRetrievalStatusChanged;
	id _clientFeatureTriggered;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABClientEvent)
@interface SISchemaABClientEventMetadata : NSObject {
	id _has;
	id _siriDeviceId;
	id _speechId;
	id _timeIntervalSince1970;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABClientEventMetadata)
@interface SISchemaABExperimentAllocation : NSObject {
	id _deploymentId;
	id _experimentId;
	id _has;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABExperimentAllocation)
@interface SISchemaABExperimentAllocationChanged : NSObject {
	id _allocations;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABExperimentAllocationChanged)
@interface SISchemaABExperimentAssetRetrievalStatusChanged : NSObject {
	id _assetId;
	id _experimentId;
	id _has;
	id _retrievalStatusCode;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABExperimentAssetRetrievalStatusChanged)
@interface SISchemaABExperimentClientFeatureTriggered : NSObject {
	id _experimentId;
	id _turnId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABExperimentClientFeatureTriggered)
@interface SISchemaABExperimentServerFeatureTriggered : NSObject {
	id _experimentId;
	id _turnId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABExperimentServerFeatureTriggered)
@interface SISchemaABServerEvent : NSObject {
	id _eventMetadata;
	id _serverFeatureTriggered;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABServerEvent)
@interface SISchemaABSeverEventMetadata : NSObject {
	id _has;
	id _siriDeviceId;
	id _speechId;
	id _timestampNs;
}
@end
STUBGEN_CLASS_IMPL(SISchemaABSeverEventMetadata)
@interface SISchemaAcousticProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISchemaAcousticProfile)
@interface SISchemaActiveAudioDevice : NSObject {
	id _productIdentifier;
	id _vendorIdentifier;
}
@end
STUBGEN_CLASS_IMPL(SISchemaActiveAudioDevice)
@interface SISchemaActiveStatus : NSObject {
	id _audioDevicesActiveWithin24Hours;
	id _carBluetoothHeadUnitsActiveWithinLast24Hours;
	id _carPlayActiveWithin24Hours;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaActiveStatus)
@interface SISchemaAdaptiveVolumeUserPreferences : NSObject {
	id _has;
	id _isPermanentOffsetEnabled;
	id _mostRecentIntent;
	id _permanentOffsetFactor;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAdaptiveVolumeUserPreferences)
@interface SISchemaAggregatedMetrics : NSObject {
	id _selfTriggerSuppression;
	id _voiceTrigger;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAggregatedMetrics)
@interface SISchemaAnnounceCarPlayBannerTapped : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAnnounceCarPlayBannerTapped)
@interface SISchemaAnnounceCarPlayGlyphSettingToggled : NSObject {
	id _announcementsMuted;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAnnounceCarPlayGlyphSettingToggled)
@interface SISchemaAnnounceEnabledStatus : NSObject {
	id _announceCallsEnabled;
	id _announceMessagesEnabled;
	id _announceNotifications;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAnnounceEnabledStatus)
@interface SISchemaAnnounceNotifications : NSObject {
	id _carPlayStatus;
	id _has;
	id _isCarPlayMuted;
	id _isEnabled;
	id _isEnabledForHeadphones;
	id _proxCardSeen;
	id _replyWithoutConfirmation;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAnnounceNotifications)
@interface SISchemaAnyEvent : NSObject {
	id _anyEventType;
	id _has;
	id _payload;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAnyEvent)
@interface SISchemaAsset : NSObject {
	id _assetLocale;
	id _assetName;
	id _assetVersion;
	id _has;
	id _trialNamespace;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAsset)
@interface SISchemaAudioFirstBufferRecorded : NSObject {
	id _audioInputRoute;
	id _hardwareInterfaceVendorID;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAudioFirstBufferRecorded)
@interface SISchemaAudioStopRecording : NSObject {
	id _endpointType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAudioStopRecording)
@interface SISchemaAudioStopRecordingStarted : NSObject {
	id _has;
	id _stopReasonMajor;
	id _stopReasonMinor;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAudioStopRecordingStarted)
@interface SISchemaAutoPunctuationEdit : NSObject {
	id _correctedPunctuation;
	id _recognizedPunctuation;
}
@end
STUBGEN_CLASS_IMPL(SISchemaAutoPunctuationEdit)
@interface SISchemaBluetoothCarInvocationContext : NSObject {
	id _has;
	id _route;
}
@end
STUBGEN_CLASS_IMPL(SISchemaBluetoothCarInvocationContext)
@interface SISchemaBluetoothCarPreferredAudioRouteChanged : NSObject {
	id _after;
	id _before;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaBluetoothCarPreferredAudioRouteChanged)
@interface SISchemaCarBluetoothHeadUnit : NSObject {
	id _carMake;
	id _carModel;
	id _carYear;
	id _has;
	id _headUnitProductId;
	id _headUnitVendorId;
	id _organizationallyUniqueId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaCarBluetoothHeadUnit)
@interface SISchemaCarPlayHeadUnitContext : NSObject {
	id _vehicleManufacturer;
	id _vehicleModel;
	id _vehicleName;
}
@end
STUBGEN_CLASS_IMPL(SISchemaCarPlayHeadUnitContext)
@interface SISchemaCarPlayInvocationContext : NSObject {
	id _bundleID;
	id _carPlayConnection;
	id _directAction;
	id _enhancedVoiceTriggerMode;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaCarPlayInvocationContext)
@interface SISchemaCardSectionKeyboardInvocationContext : NSObject {
	id _existingText;
	id _has;
	id _keyboardLocale;
	id _keyboardPresented;
}
@end
STUBGEN_CLASS_IMPL(SISchemaCardSectionKeyboardInvocationContext)
@interface SISchemaCasinoRelationship : NSObject {
	id _casinoFromType;
	id _has;
	id _viewIDFrom;
	id _viewIDTo;
}
@end
STUBGEN_CLASS_IMPL(SISchemaCasinoRelationship)
@interface SISchemaClientEvent : NSObject {
	id _announceCarPlayBannerTapped;
	id _announceCarPlayGlyphSettingToggled;
	id _audioFirstBufferRecorded;
	id _audioStopRecording;
	id _audioStopRecordingStarted;
	id _carPlayHeadUnitContext;
	id _casinoRelationship;
	id _clientConversationTrace;
	id _clientFlow;
	id _deviceDynamicContext;
	id _deviceFixedContext;
	id _deviceLockStateChanged;
	id _dialogOutput;
	id _dictationAlternativeSelected;
	id _dictationAlternativesSelected;
	id _dictationAlternativesViewed;
	id _dictationContentEdited;
	id _dictationContext;
	id _dictationEndPointCancel;
	id _dictationEndPointStop;
	id _dictationTranscriptionMetadata;
	id _engagedAccessoryContext;
	id _eventMetadata;
	id _hostPlatformViewAppearContext;
	id _hostPlatformViewDisappearContext;
	id _intercomMessageRecorded;
	id _invocation;
	id _keyboardDismissed;
	id _location;
	id _pnrFatalError;
	id _pnrSpeechRecognitionSourceContext;
	id _pnrTextToSpeechRequestReceived;
	id _preferredAudioRouteChanged;
	id _punchOut;
	id _siriCue;
	id _speechTranscription;
	id _textToSpeechBegin;
	id _textToSpeechEnd;
	id _transcriptShown;
	id _transcriptTapped;
	id _transportMetadata;
	id _turnMTERequest;
	id _typingRequestTrace;
	id _ueiDictationAlternativeTextPairsSelected;
	id _ueiDictationContentEditedTier1;
	id _ueiDictationEnablementPromptShown;
	id _ueiDictationEuclidAlternativesEvent;
	id _ueiDictationEuclidAlternativesEventTier1;
	id _ueiDictationEuclidSpeechAlternativesSelected;
	id _ueiDictationEuclidSpeechAlternativesSelectedTier1;
	id _ueiDictationInputModeSwitchContext;
	id _ueiDictationPartialResultUpdated;
	id _ueiDictationToolTipDisplayContext;
	id _ueiDictationTranscriptionTokenized;
	id _ueiDictationVoiceCommandDisambiguationAction;
	id _ueiDictationVoiceCommandExecuted;
	id _ueiDictationVoiceCommandKeyboardAction;
	id _ueiDictationVoiceCommandUndoTapAction;
	id _ueiInvocationTier1;
	id _ueiLaunchContext;
	id _ueiRequestCategorization;
	id _ueiSiriCarCommandContext;
	id _ueiSiriWasUnavailable;
	id _ueiUIRenderingContext;
	id _ueiUUFRReady;
	id _ueiUserBargeInDetected;
	id _ueiUserSpeakingContext;
	id _ueiVisionSnippetDismissed;
	id _uiStateTransition;
	id _userViewRegionInteraction;
	id _uufrCompletion;
	id _uufrFatalError;
	id _uufrPresented;
	id _uufrSaid;
	id _uufrSelected;
	id _uufrShown;
	id _uufrShownTier1;
}
@end
STUBGEN_CLASS_IMPL(SISchemaClientEvent)
@interface SISchemaClientEventMetadata : NSObject {
	id _eventGeneratedRelativeToBootTimeTimestampNs;
	id _eventGeneratedTimestampRefId;
	id _has;
	id _siriDeviceID;
	id _turnID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaClientEventMetadata)
@interface SISchemaClientFlow : NSObject {
	id _clientFlowPayload;
}
@end
STUBGEN_CLASS_IMPL(SISchemaClientFlow)
@interface SISchemaClientTransportEventMetadata : NSObject {
	id _arrivedServerPod;
	id _eventTransmittedRelativeToBootTimeTimestampNs;
	id _eventTransmittedTimestampRefId;
	id _has;
	id _serverArrivedTimestampNs;
}
@end
STUBGEN_CLASS_IMPL(SISchemaClientTransportEventMetadata)
@interface SISchemaCommonEventMetadata : NSObject {
	id _emitTimestamp;
	id _eventId;
	id _has;
	id _testFingerprint;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(SISchemaCommonEventMetadata)
@interface SISchemaComponentIdentifier : NSObject {
	id _component;
	id _has;
	id _uuid;
}
@end
STUBGEN_CLASS_IMPL(SISchemaComponentIdentifier)
@interface SISchemaConversationTrace : NSObject {
	id _previousTurnID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaConversationTrace)
@interface SISchemaDailyDeviceStatus : NSObject {
	id _activeStatus;
	id _aggregatedMetrics;
	id _assistantRecordPublishTimestampMs;
	id _availableDeviceStorageInMB;
	id _clientDeviceSamplingTimestampMs;
	id _deviceBuild;
	id _deviceCapacityInGB;
	id _deviceOs;
	id _deviceType;
	id _enabledDictationLocales;
	id _enabledStatus;
	id _has;
	id _installedVoices;
	id _linkedAccessoryStates;
	id _locale;
	id _modelNumber;
	id _multiUserSetup;
	id _multiUserState;
	id _personalization;
	id _queuedAtTimestampHourInMs;
	id _regionInfo;
	id _sharedUserId;
	id _siriDeviceID;
	id _siriInputLocale;
	id _siriSpeechID;
	id _spokenNotificationsControlCenterModuleEnabled;
	id _spokenNotificationsWhitelistSettings;
	id _spokenNotificationsproxCardSeen;
	id _storeCountryCode;
	id _storefrontId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDailyDeviceStatus)
@interface SISchemaDeviceDynamicContext : NSObject {
	id _countryCode;
	id _has;
	id _location;
	id _timeIntervalSince1970;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDeviceDynamicContext)
@interface SISchemaDeviceFixedContext : NSObject {
	id _deviceType;
	id _has;
	id _isSatellitePaired;
	id _siriDeviceID;
	id _siriInputLanguage;
	id _siriUISettings;
	id _siriVoiceLanguage;
	id _speechID;
	id _systemBuild;
	id _systemLocale;
	id _voiceSettings;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDeviceFixedContext)
@interface SISchemaDeviceLockStateChanged : NSObject {
	id _has;
	id _isDeviceLocked;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDeviceLockStateChanged)
@interface SISchemaDialogOutput : NSObject {
	id _displayedDialogOutput;
	id _spokenDialogOutput;
	id _viewID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDialogOutput)
@interface SISchemaDictationAlternativeSelected : NSObject {
	id _alternativeListPosition;
	id _alternativesLocale;
	id _countOfAlternativesAvailable;
	id _countOfWordsReplaced;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationAlternativeSelected)
@interface SISchemaDictationAlternativesPresent : NSObject {
	id _alternativesLocale;
	id _countOfWordsUnderlined;
	id _has;
	id _multilingualIsLowConfidence;
	id _numberOfUnderlines;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationAlternativesPresent)
@interface SISchemaDictationAlternativesViewed : NSObject {
	id _alternativesLocale;
	id _countOfAlternativesAvailable;
	id _countOfWordsUnderlined;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationAlternativesViewed)
@interface SISchemaDictationContentEdited : NSObject {
	id _autoPunctuationEdits;
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationContentEdited)
@interface SISchemaDictationContext : NSObject {
	id _bundleId;
	id _dictationLocale;
	id _dictationLocalesEnableds;
	id _keyboardLanguage;
	id _keyboardLocale;
	id _keyboardLocalesEnableds;
	id _siriSelectedLocale;
	id _textInputSessionId;
	id _userSelectedLocale;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationContext)
@interface SISchemaDictationEndPointCancel : NSObject {
	id _dictationEndPointType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationEndPointCancel)
@interface SISchemaDictationEndPointStop : NSObject {
	id _dictationEndPointType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationEndPointStop)
@interface SISchemaDictationTranscriptionMetadata : NSObject {
	id _dictationAlternativesPresent;
	id _dictationModel;
	id _dictationModelVersion;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaDictationTranscriptionMetadata)
@interface SISchemaEnabledStatus : NSObject {
	id _adaptiveVolumeUserPreferences;
	id _announceEnabledStatus;
	id _assistantEnabled;
	id _assistantOnLockscreen;
	id _dataSharingOptInStatus;
	id _dictationEnabled;
	id _gradingOptInStateChanges;
	id _hardwareButtonEnabled;
	id _has;
	id _hasHomekitHome;
	id _heySiriEnabled;
	id _hsHangupEnablementState;
	id _isAdaptiveVolumeEnabled;
	id _isAlwaysListenForHeySiriEnabled;
	id _isAlwaysShowSiriCaptionsEnabled;
	id _isAlwaysShowSpeechEnabled;
	id _isAutoPunctuationEnabled;
	id _isHSHangupEnabled;
	id _isMteUploadEnabled;
	id _isPreciseLocationEnabled;
	id _isRemoteDarwinHeySiriEnabled;
	id _isServerUserDataSyncEnabled;
	id _isShowAppsBehindSiriEnabled;
	id _isShowAppsBehindSiriEnabledOnCarPlay;
	id _isSiriCapableDigitalCarKeyAvailable;
	id _isSiriInCallEnabled;
	id _isVoiceOverEnabled;
	id _locationAccessPermission;
	id _raiseToSpeakEnabled;
	id _sendWithoutConfirmation;
	id _shortcutsAvailable;
	id _siriInCallEnablementState;
	id _siriPauseTimeState;
	id _siriSpeechRate;
	id _siriVoiceTriggerSettings;
	id _spokenNotificationsEnabled;
	id _typeToSiriEnabled;
	id _voiceFeedback;
}
@end
STUBGEN_CLASS_IMPL(SISchemaEnabledStatus)
@interface SISchemaEngagedAccessoryContext : NSObject {
	id _accessoryBrand;
	id _accessoryId;
	id _accessoryModel;
	id _has;
	id _homeKitAccessoryType;
	id _isAudioPlaybackCapable;
	id _isThirdPartyMusicEnabled;
}
@end
STUBGEN_CLASS_IMPL(SISchemaEngagedAccessoryContext)
@interface SISchemaEnrolledUserState : NSObject {
	id _personalization;
	id _siriLinkedSpeechID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaEnrolledUserState)
@interface SISchemaEuclidConfusionPair : NSObject {
	id _correctedToken;
	id _recognizedToken;
	id _suggestedTokens;
}
@end
STUBGEN_CLASS_IMPL(SISchemaEuclidConfusionPair)
@interface SISchemaGradingOptInStateChange : NSObject {
	id _epochEventTimestampInSeconds;
	id _has;
	id _newOptInState;
	id _prevOptInState;
	id _reason;
	id _source;
	id _systemBuild;
}
@end
STUBGEN_CLASS_IMPL(SISchemaGradingOptInStateChange)
@interface SISchemaGridCardSection : NSObject {
	id _cardSource;
	id _has;
	id _resultIdentifiers;
}
@end
STUBGEN_CLASS_IMPL(SISchemaGridCardSection)
@interface SISchemaHardwareButtonInvocationContext : NSObject {
	id _hardwareButtonActivationThresholdInSec;
	id _hardwareButtonLongPressBehavior;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaHardwareButtonInvocationContext)
@interface SISchemaHardwareInterfaceIdentifier : NSObject {
	id _interfaceProductID;
	id _interfaceVendorID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaHardwareInterfaceIdentifier)
@interface SISchemaHomeKitAccessoryResponse : NSObject {
	id _has;
	id _homeKitAccessoryType;
	id _numAccessoriesCompleted;
	id _numAccessoriesNotCompleted;
}
@end
STUBGEN_CLASS_IMPL(SISchemaHomeKitAccessoryResponse)
@interface SISchemaIFError : NSObject {
	id _code;
	id _domain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaIFError)
@interface SISchemaIFOutcomeSuccess : NSObject {
	id _didShowInAppResult;
	id _followUpActionBundleId;
	id _has;
	id _shouldOpen;
}
@end
STUBGEN_CLASS_IMPL(SISchemaIFOutcomeSuccess)
@interface SISchemaIFOutcomeToolDisambiguation : NSObject {
	id _assistantSchemaKind;
}
@end
STUBGEN_CLASS_IMPL(SISchemaIFOutcomeToolDisambiguation)
@interface SISchemaISOLocale : NSObject {
	id _countryCode;
	id _has;
	id _languageCode;
}
@end
STUBGEN_CLASS_IMPL(SISchemaISOLocale)
@interface SISchemaIngestEnvironment : NSObject {
	id _buildVariant;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaIngestEnvironment)
@interface SISchemaInstrumentationMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISchemaInstrumentationMessage)
@interface SISchemaIntercomMessageRecorded : NSObject {
	id _disambiguationRequired;
	id _durationInMs;
	id _has;
	id _intercomTarget;
	id _isReply;
}
@end
STUBGEN_CLASS_IMPL(SISchemaIntercomMessageRecorded)
@interface SISchemaInvocation : NSObject {
	id _bluetoothCarInvocationContext;
	id _carPlayInvocationContext;
	id _cardInvocationContext;
	id _hardwareButtonInvocationContext;
	id _has;
	id _invocationAction;
	id _invocationSource;
	id _isDeviceLocked;
	id _keyboardInvocationContext;
	id _linkId;
	id _tapToEditContext;
	id _tvRemoteInvocationContext;
	id _typeToSiriContext;
	id _viewContainer;
}
@end
STUBGEN_CLASS_IMPL(SISchemaInvocation)
@interface SISchemaKeyboardDismissed : NSObject {
	id _editDistance;
	id _emojiUsed;
	id _has;
	id _keyboardLocale;
	id _keyboardUsed;
	id _lengthInChars;
	id _lengthInWords;
	id _numCharsAdded;
	id _numCharsDeleted;
}
@end
STUBGEN_CLASS_IMPL(SISchemaKeyboardDismissed)
@interface SISchemaLanguageProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISchemaLanguageProfile)
@interface SISchemaLinkedAccessoryState : NSObject {
	id _accessoryId;
	id _gradingOptInStateChanges;
}
@end
STUBGEN_CLASS_IMPL(SISchemaLinkedAccessoryState)
@interface SISchemaLocaleIdentifier : NSObject {
	id _countryCode;
	id _languageCode;
}
@end
STUBGEN_CLASS_IMPL(SISchemaLocaleIdentifier)
@interface SISchemaLocation : NSObject {
	id _has;
	id _horizontalAccuracyInMeters;
	id _latitude;
	id _longitude;
}
@end
STUBGEN_CLASS_IMPL(SISchemaLocation)
@interface SISchemaLogicalTimestamp : NSObject {
	id _clockIdentifier;
	id _has;
	id _timestampInNanoseconds;
}
@end
STUBGEN_CLASS_IMPL(SISchemaLogicalTimestamp)
@interface SISchemaMultiUserSetup : NSObject {
	id _has;
	id _numGuestsAccepted;
	id _numParticipantsWithTrust;
	id _numUsersWhoSyncedRecognizeMyVoice;
	id _numUsersWithLocationServicesEnabled;
	id _numUsersWithMatchingSiriLanguage;
	id _numUsersWithPersonalRequestsEnabled;
	id _numUsersWithRecognizeMyVoiceEnabled;
	id _numUsersWithSiriCloudSyncEnabled;
	id _numVoiceProfilesAvailable;
}
@end
STUBGEN_CLASS_IMPL(SISchemaMultiUserSetup)
@interface SISchemaMultiUserState : NSObject {
	id _enrolledUsers;
}
@end
STUBGEN_CLASS_IMPL(SISchemaMultiUserState)
@interface SISchemaOpaqueClientEvent : NSObject {
	id _anyEventPayload;
	id _componentId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaOpaqueClientEvent)
@interface SISchemaOrderedAnyEvent : NSObject {
	id _event;
	id _metadata;
}
@end
STUBGEN_CLASS_IMPL(SISchemaOrderedAnyEvent)
@interface SISchemaPNRFatalError : NSObject {
	id _error;
	id _underUnderlyingError;
	id _underlyingError;
}
@end
STUBGEN_CLASS_IMPL(SISchemaPNRFatalError)
@interface SISchemaPNRFatalErrorInfo : NSObject {
	id _errorCode;
	id _errorDomain;
}
@end
STUBGEN_CLASS_IMPL(SISchemaPNRFatalErrorInfo)
@interface SISchemaPNRSpeechRecognitionSourceContext : NSObject {
	id _has;
	id _speechRecognitionSource;
}
@end
STUBGEN_CLASS_IMPL(SISchemaPNRSpeechRecognitionSourceContext)
@interface SISchemaPNRTextToSpeechRequestReceived : NSObject {
	id _has;
	id _isSynthesisCached;
	id _isWarmStart;
	id _sourceOfTTS;
	id _speechError;
	id _voiceAssetKey;
	id _voiceResourceAssetKey;
}
@end
STUBGEN_CLASS_IMPL(SISchemaPNRTextToSpeechRequestReceived)
@interface SISchemaPersonalization : NSObject {
	id _appleMusicSubscriber;
	id _has;
	id _personalDomainsSetup;
	id _voiceSettings;
}
@end
STUBGEN_CLASS_IMPL(SISchemaPersonalization)
@interface SISchemaProvisionalEvent : NSObject {
	id _anyEvent;
	id _has;
	id _typeId;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(SISchemaProvisionalEvent)
@interface SISchemaPunchOut : NSObject {
	id _aceID;
	id _appID;
	id _has;
	id _isPunchoutToHomeScreen;
	id _punchOutUI;
	id _urlScheme;
	id _viewContainer;
	id _viewElementID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaPunchOut)
@interface SISchemaRawSpeechProfileData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISchemaRawSpeechProfileData)
@interface SISchemaRedactableString : NSObject {
	id _redactionState;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(SISchemaRedactableString)
@interface SISchemaRequestLink : NSObject {
	id _source;
	id _target;
}
@end
STUBGEN_CLASS_IMPL(SISchemaRequestLink)
@interface SISchemaRequestLinkInfo : NSObject {
	id _component;
	id _has;
	id _uuid;
}
@end
STUBGEN_CLASS_IMPL(SISchemaRequestLinkInfo)
@interface SISchemaSelfTriggerSuppressionMetrics : NSObject {
	id _durationSelfTriggerSuppressionWasActiveInSeconds;
	id _has;
	id _numSelfTriggersDetected;
	id _selfTriggerSuppressionSessions;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSelfTriggerSuppressionMetrics)
@interface SISchemaSendWithoutConfirmation : NSObject {
	id _has;
	id _isEnabled;
	id _isEnabledForCarPlay;
	id _isEnabledForHeadphones;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSendWithoutConfirmation)
@interface SISchemaServerEvent : NSObject {
	id _eventMetadata;
	id _serverConversationTrace;
	id _serverDeviceFixedContext;
	id _serverGeneratedDismissal;
	id _speechResultSelected;
	id _turnInteraction;
	id _userSpeechDuration;
}
@end
STUBGEN_CLASS_IMPL(SISchemaServerEvent)
@interface SISchemaServerEventMetadata : NSObject {
	id _has;
	id _serverPod;
	id _siriDeviceID;
	id _timestampNs;
	id _turnID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaServerEventMetadata)
@interface SISchemaServerGeneratedDismissal : NSObject {
	id _has;
	id _serverGeneratedDismissalReason;
}
@end
STUBGEN_CLASS_IMPL(SISchemaServerGeneratedDismissal)
@interface SISchemaSiriCue : NSObject {
	id _has;
	id _siriCueType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSiriCue)
@interface SISchemaSiriResponseContext : NSObject {
	id _dialogPhase;
	id _has;
	id _presentationType;
	id _siriResponseMode;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSiriResponseContext)
@interface SISchemaSiriUISettings : NSObject {
	id _alwaysBlurBackground;
	id _alwaysShowSiriDialog;
	id _alwaysShowUserSpeechTranscript;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSiriUISettings)
@interface SISchemaSiriVoiceTriggerSettings : NSObject {
	id _has;
	id _isEnrollmentReprompted;
	id _isHeySiriTriggerPhraseEnabled;
	id _isJustSiriTriggerPhraseEnabled;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSiriVoiceTriggerSettings)
@interface SISchemaSpeechResultSelected : NSObject {
	id _has;
	id _resultCandidateId;
	id _source;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSpeechResultSelected)
@interface SISchemaSpeechTranscription : NSObject {
	id _aceID;
	id _has;
	id _speechTranscriptionType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaSpeechTranscription)
@interface SISchemaTRPRequestLink : NSObject {
	id _has;
	id _requestId;
	id _source;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTRPRequestLink)
@interface SISchemaTVRemoteInvocationContext : NSObject {
	id _has;
	id _remoteType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTVRemoteInvocationContext)
@interface SISchemaTapToEditInvocationContext : NSObject {
	id _has;
	id _isTranscriptEdited;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTapToEditInvocationContext)
@interface SISchemaTextToSpeechBegin : NSObject {
	id _aceID;
	id _audioOutputRoute;
	id _hardwareInterfaceVendorID;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTextToSpeechBegin)
@interface SISchemaTextToSpeechEnd : NSObject {
	id _aceID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTextToSpeechEnd)
@interface SISchemaTopLevelUnionType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISchemaTopLevelUnionType)
@interface SISchemaTurnInteraction : NSObject {
	id _interactionId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTurnInteraction)
@interface SISchemaTurnMTERequest : NSObject {
	id _mteRequestId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTurnMTERequest)
@interface SISchemaTypeToSiriInvocationContext : NSObject {
	id _backgroundAppBundleId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTypeToSiriInvocationContext)
@interface SISchemaTypingRequestTrace : NSObject {
	id _keyboardAppearanceBringUpTurnID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaTypingRequestTrace)
@interface SISchemaUEIDictationAlternativeConfusionPairsSelected : NSObject {
	id _alternativeSelections;
	id _has;
	id _numDeletions;
	id _numInsertions;
	id _numSubstitutions;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationAlternativeConfusionPairsSelected)
@interface SISchemaUEIDictationAlternativeTextPairsSelected : NSObject {
	id _alternativeSelections;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationAlternativeTextPairsSelected)
@interface SISchemaUEIDictationContentEditedTier1 : NSObject {
	id _autoPunctuationEdits;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationContentEditedTier1)
@interface SISchemaUEIDictationDiscoveryToolTipDismissed : NSObject {
	id _dismissalReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationDiscoveryToolTipDismissed)
@interface SISchemaUEIDictationDiscoveryToolTipDisplayContext : NSObject {
	id _contextId;
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationDiscoveryToolTipDisplayContext)
@interface SISchemaUEIDictationDiscoveryToolTipShown : NSObject {
	id _has;
	id _hasEmoji;
	id _toolTipShown;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationDiscoveryToolTipShown)
@interface SISchemaUEIDictationEnablementPromptShown : NSObject {
	id _has;
	id _isDictationEnabled;
	id _isLearnMoreButtonClicked;
	id _promptVisibilityDurationInMs;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationEnablementPromptShown)
@interface SISchemaUEIDictationEuclidAlternativesEvent : NSObject {
	id _alternativesIndexSelectedByUser;
	id _eventType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationEuclidAlternativesEvent)
@interface SISchemaUEIDictationEuclidAlternativesEventTier1 : NSObject {
	id _confusionPair;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationEuclidAlternativesEventTier1)
@interface SISchemaUEIDictationEuclidSpeechAlternativesSelected : NSObject {
	id _alternativesIndexSelectedByUser;
	id _has;
	id _speechAlternativesType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationEuclidSpeechAlternativesSelected)
@interface SISchemaUEIDictationEuclidSpeechAlternativesSelectedTier1 : NSObject {
	id _confusionPair;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationEuclidSpeechAlternativesSelectedTier1)
@interface SISchemaUEIDictationInputModeSwitchContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationInputModeSwitchContext)
@interface SISchemaUEIDictationInputModeSwitchEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationInputModeSwitchEnded)
@interface SISchemaUEIDictationInputModeSwitchStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationInputModeSwitchStarted)
@interface SISchemaUEIDictationPartialResultUpdated : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationPartialResultUpdated)
@interface SISchemaUEIDictationTranscriptionTokenized : NSObject {
	id _has;
	id _numTokens;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationTranscriptionTokenized)
@interface SISchemaUEIDictationVoiceCommandDisambiguationAction : NSObject {
	id _disambiguationIndex;
	id _disambiguationType;
	id _has;
	id _totalDisambiguationAlternatives;
	id _voiceCommandId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationVoiceCommandDisambiguationAction)
@interface SISchemaUEIDictationVoiceCommandExecuted : NSObject {
	id _commandExecutionEndTimeInNs;
	id _commandExecutionStartTimeInNs;
	id _commandPayloadCharacterCount;
	id _commandPayloadWordCount;
	id _commandStatus;
	id _commandTargetCharacterCount;
	id _commandTargetWordCount;
	id _commandType;
	id _has;
	id _hasAdjacentEdit;
	id _hasSpelling;
	id _hasTextSelection;
	id _isWfstParseable;
	id _voiceCommandId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationVoiceCommandExecuted)
@interface SISchemaUEIDictationVoiceCommandKeyboardAction : NSObject {
	id _algorithmStatus;
	id _deleted;
	id _has;
	id _insertions;
	id _substituted;
	id _voiceCommandId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationVoiceCommandKeyboardAction)
@interface SISchemaUEIDictationVoiceCommandUndoTapAction : NSObject {
	id _has;
	id _isUndoTapAlternativeSelection;
	id _voiceCommandId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIDictationVoiceCommandUndoTapAction)
@interface SISchemaUEIHostingPlatformViewAppearContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIHostingPlatformViewAppearContext)
@interface SISchemaUEIHostingPlatformViewAppearEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIHostingPlatformViewAppearEnded)
@interface SISchemaUEIHostingPlatformViewAppearStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIHostingPlatformViewAppearStarted)
@interface SISchemaUEIHostingPlatformViewDisappearContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIHostingPlatformViewDisappearContext)
@interface SISchemaUEIHostingPlatformViewDisappearEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIHostingPlatformViewDisappearEnded)
@interface SISchemaUEIHostingPlatformViewDisappearStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIHostingPlatformViewDisappearStarted)
@interface SISchemaUEIInvocationTier1 : NSObject {
	id _linkId;
	id _typedText;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIInvocationTier1)
@interface SISchemaUEILaunchContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEILaunchContext)
@interface SISchemaUEILaunchEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEILaunchEnded)
@interface SISchemaUEILaunchStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEILaunchStarted)
@interface SISchemaUEIRequestCategorization : NSObject {
	id _has;
	id _requestStatus;
	id _requestType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIRequestCategorization)
@interface SISchemaUEISiriCarCommandCancelled : NSObject {
	id _has;
	id _isSiriDigitalCarKeyRequest;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEISiriCarCommandCancelled)
@interface SISchemaUEISiriCarCommandContext : NSObject {
	id _cancelled;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEISiriCarCommandContext)
@interface SISchemaUEISiriCarCommandEnded : NSObject {
	id _has;
	id _isSiriDigitalCarKeyRequest;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEISiriCarCommandEnded)
@interface SISchemaUEISiriCarCommandFailed : NSObject {
	id _has;
	id _isSiriDigitalCarKeyRequest;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEISiriCarCommandFailed)
@interface SISchemaUEISiriCarCommandStarted : NSObject {
	id _carPlayConnection;
	id _has;
	id _isEnhancedSiriEnabled;
	id _isEnhancedSiriRequest;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEISiriCarCommandStarted)
@interface SISchemaUEISiriWasUnavailable : NSObject {
	id _assetTypes;
	id _has;
	id _product;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEISiriWasUnavailable)
@interface SISchemaUEITranscriptShown : NSObject {
	id _has;
	id _transcriptShownReason;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEITranscriptShown)
@interface SISchemaUEITranscriptTapped : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEITranscriptTapped)
@interface SISchemaUEIUIRenderingContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUIRenderingContext)
@interface SISchemaUEIUIRenderingEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUIRenderingEnded)
@interface SISchemaUEIUIRenderingStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUIRenderingStarted)
@interface SISchemaUEIUUFRReady : NSObject {
	id _aceCommandClass;
	id _aceCommandId;
	id _aceViewId;
	id _dialogIdentifiers;
	id _dialogPhase;
	id _exists;
	id _has;
	id _subRequestId;
	id _uufrReadySource;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUUFRReady)
@interface SISchemaUEIUserBargeInDetected : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUserBargeInDetected)
@interface SISchemaUEIUserSpeakingContext : NSObject {
	id _ended;
	id _startedOrChanged;
	id _trpId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUserSpeakingContext)
@interface SISchemaUEIUserSpeakingEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUserSpeakingEnded)
@interface SISchemaUEIUserSpeakingStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIUserSpeakingStarted)
@interface SISchemaUEIVisionSnippetDismissed : NSObject {
	id _has;
	id _reason;
	id _startLocation;
	id _wasMoved;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUEIVisionSnippetDismissed)
@interface SISchemaUIStateDismissed : NSObject {
	id _dismissalReason;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUIStateDismissed)
@interface SISchemaUIStatePresenting : NSObject {
	id _has;
	id _presentationType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUIStatePresenting)
@interface SISchemaUIStateTransition : NSObject {
	id _currentState;
	id _dismissalReason;
	id _dismissed;
	id _has;
	id _presenting;
	id _previousState;
	id _siriPresentationType;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUIStateTransition)
@interface SISchemaUUFRCasinoCardSelected : NSObject {
	id _cardSectionId;
	id _has;
	id _ordinalCardSectionPosition;
	id _snippetAceId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRCasinoCardSelected)
@interface SISchemaUUFRCompletion : NSObject {
	id _completionStatus;
	id _has;
	id _homeKitAccessoryResponses;
	id _siriResponseContext;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRCompletion)
@interface SISchemaUUFRFatalError : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _siriResponseContext;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRFatalError)
@interface SISchemaUUFRPresented : NSObject {
	id _errorCode;
	id _errorDomain;
	id _has;
	id _viewContainer;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRPresented)
@interface SISchemaUUFRSaid : NSObject {
	id _aceViewClass;
	id _aceViewID;
	id _dialogIdentifier;
	id _has;
	id _responseCategory;
	id _siriResponseContext;
	id _sonicResponse;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRSaid)
@interface SISchemaUUFRSelected : NSObject {
	id _casinoCardSelected;
	id _snippetViewSelected;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRSelected)
@interface SISchemaUUFRShown : NSObject {
	id _aceViewClass;
	id _aceViewID;
	id _dialogIdentifier;
	id _gridCardSection;
	id _has;
	id _linkId;
	id _responseCategory;
	id _siriResponseContext;
	id _siriUILocation;
	id _snippetClass;
	id _subRequestId;
	id _viewID;
	id _viewRegionDesignation;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRShown)
@interface SISchemaUUFRShownTier1 : NSObject {
	id _displayedSiriDialogOutput;
	id _linkId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRShownTier1)
@interface SISchemaUUFRSnippetViewSelected : NSObject {
	id _snippetAceId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUFRSnippetViewSelected)
@interface SISchemaUUID : NSObject {
	id _value;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUUID)
@interface SISchemaUserDataContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISchemaUserDataContainer)
@interface SISchemaUserSpeechDuration : NSObject {
	id _durationMs;
	id _has;
	id _resultCandidateId;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUserSpeechDuration)
@interface SISchemaUserViewRegionInteraction : NSObject {
	id _has;
	id _userViewInteraction;
	id _viewRegionDesignation;
}
@end
STUBGEN_CLASS_IMPL(SISchemaUserViewRegionInteraction)
@interface SISchemaVersion : NSObject {
	id _has;
	id _major;
	id _minor;
	id _patch;
	id _prerelease;
}
@end
STUBGEN_CLASS_IMPL(SISchemaVersion)
@interface SISchemaVerticalLayoutCardSectionInvocationContext : NSObject {
	id _resultIdentifier;
}
@end
STUBGEN_CLASS_IMPL(SISchemaVerticalLayoutCardSectionInvocationContext)
@interface SISchemaViewContainer : NSObject {
	id _dialogIdentifier;
	id _dialogPhase;
	id _snippetClass;
	id _viewID;
}
@end
STUBGEN_CLASS_IMPL(SISchemaViewContainer)
@interface SISchemaVoiceSettings : NSObject {
	id _has;
	id _voiceAccent;
	id _voiceAccentV2;
	id _voiceGender;
	id _voiceName;
}
@end
STUBGEN_CLASS_IMPL(SISchemaVoiceSettings)
@interface SISchemaVoiceTriggerMetrics : NSObject {
	id _explicitUtterances;
	id _firstPassMetadata;
	id _firstPassStatistics;
	id _firstPassTriggers;
	id _has;
	id _implicitUtterances;
	id _isJSEnabled;
}
@end
STUBGEN_CLASS_IMPL(SISchemaVoiceTriggerMetrics)
@interface SISensitiveConditionsMessagePolicyResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISensitiveConditionsMessagePolicyResult)
@interface SISensitiveConditionsSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SISensitiveConditionsSet)
@interface SIServiceBatchInfo : NSObject {
	id _batch_id;
	id _batch_type;
	id _device_upload_info;
	id _has;
	id _server_upload_info;
}
@end
STUBGEN_CLASS_IMPL(SIServiceBatchInfo)
@interface SIServiceDeviceUploadInfo : NSObject {
	id _has;
	id _ns_relative_to_boot;
	id _ref_id;
}
@end
STUBGEN_CLASS_IMPL(SIServiceDeviceUploadInfo)
@interface SIServiceInstrumentationBatch : NSObject {
	id _app_id;
	id _batch_info;
	id _events;
}
@end
STUBGEN_CLASS_IMPL(SIServiceInstrumentationBatch)
@interface SIServiceInstrumentationBatchResponse : NSObject {
	id _batch_id;
	id _has;
	id _message;
	id _status_code;
}
@end
STUBGEN_CLASS_IMPL(SIServiceInstrumentationBatchResponse)
@interface SIServiceServerUploadInfo : NSObject {
	id _has;
	id _ns_server_upload_ts;
}
@end
STUBGEN_CLASS_IMPL(SIServiceServerUploadInfo)
@interface SIUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SIUtilities)
@interface SMTSchemaSMTAppLanguageModelAssetCopyContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelAssetCopyContext)
@interface SMTSchemaSMTAppLanguageModelAssetCopyEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelAssetCopyEnded)
@interface SMTSchemaSMTAppLanguageModelAssetCopyFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelAssetCopyFailed)
@interface SMTSchemaSMTAppLanguageModelAssetCopyStarted : NSObject {
	id _appAssetPath;
	id _appBundleId;
	id _has;
	id _locale;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelAssetCopyStarted)
@interface SMTSchemaSMTAppLanguageModelBuildContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelBuildContext)
@interface SMTSchemaSMTAppLanguageModelBuildEnded : NSObject {
	id _artifactFilepath;
	id _assetName;
	id _has;
	id _languageModelFileSizeInBytes;
	id _numCustomPronunciations;
	id _numOutOfVocabulary;
	id _trainingDataSizeInTokens;
	id _trainingTimeInNs;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelBuildEnded)
@interface SMTSchemaSMTAppLanguageModelBuildFailed : NSObject {
	id _assetName;
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelBuildFailed)
@interface SMTSchemaSMTAppLanguageModelBuildStarted : NSObject {
	id _appBundleId;
	id _artifactSizeInBytes;
	id _has;
	id _locale;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelBuildStarted)
@interface SMTSchemaSMTAppLanguageModelProfileRebuildContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelProfileRebuildContext)
@interface SMTSchemaSMTAppLanguageModelProfileRebuildEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelProfileRebuildEnded)
@interface SMTSchemaSMTAppLanguageModelProfileRebuildFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelProfileRebuildFailed)
@interface SMTSchemaSMTAppLanguageModelProfileRebuildStarted : NSObject {
	id _appBundleId;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTAppLanguageModelProfileRebuildStarted)
@interface SMTSchemaSMTClientEvent : NSObject {
	id _appLanguageModelAssetCopyContext;
	id _appLanguageModelBuildContext;
	id _appLanguageModelProfileRebuildContext;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTClientEvent)
@interface SMTSchemaSMTClientEventMetadata : NSObject {
	id _smtId;
}
@end
STUBGEN_CLASS_IMPL(SMTSchemaSMTClientEventMetadata)
@interface SRSTSchemaSRSTClientEvent : NSObject {
	id _eventMetadata;
	id _stateTransitionEvent;
}
@end
STUBGEN_CLASS_IMPL(SRSTSchemaSRSTClientEvent)
@interface SRSTSchemaSRSTClientEventMetadata : NSObject {
	id _sessionId;
	id _srstId;
}
@end
STUBGEN_CLASS_IMPL(SRSTSchemaSRSTClientEventMetadata)
@interface SRSTSchemaSRSTStateTransitionEvent : NSObject {
	id _currentState;
	id _has;
	id _previousState;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(SRSTSchemaSRSTStateTransitionEvent)
@interface SRSchemaSRCheckErrorResponse : NSObject {
	id _has;
	id _predictedErrorType;
	id _selectedRecoveryStrategy;
}
@end
STUBGEN_CLASS_IMPL(SRSchemaSRCheckErrorResponse)
@interface SRSchemaSRClientEvent : NSObject {
	id _errorChecked;
	id _eventMetadata;
}
@end
STUBGEN_CLASS_IMPL(SRSchemaSRClientEvent)
@interface SRSchemaSRClientEventMetadata : NSObject {
	id _requestId;
	id _srId;
	id _subRequestId;
}
@end
STUBGEN_CLASS_IMPL(SRSchemaSRClientEventMetadata)
@interface SRSchemaSRErrorChecked : NSObject {
	id _checkErrorResponse;
}
@end
STUBGEN_CLASS_IMPL(SRSchemaSRErrorChecked)
@interface STSchemaAnswerSythesisHydrationMetric : NSObject {
	id _asHydrationContentType;
	id _asHydrationPerContentTypeTimeInMs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaAnswerSythesisHydrationMetric)
@interface STSchemaDocumentAttributes : NSObject {
	id _bundleId;
	id _documentChunkCount;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaDocumentAttributes)
@interface STSchemaLLMQUPerfMetrics : NSObject {
	id _has;
	id _llmquInferenceDurationInMs;
	id _llmquOverallDurationInMs;
	id _llmquPostProcessFilterDurationInMs;
	id _llmquPreWarmModelDurationInMs;
	id _llmquPromptGenerationDurationInMs;
}
@end
STUBGEN_CLASS_IMPL(STSchemaLLMQUPerfMetrics)
@interface STSchemaLLMQUQueryArguments : NSObject {
	id _has;
	id _isQuestionNeedingAnswer;
	id _linkId;
	id _sortOrder;
}
@end
STUBGEN_CLASS_IMPL(STSchemaLLMQUQueryArguments)
@interface STSchemaQUTokenParseInfo : NSObject {
	id _has;
	id _tokenLength;
}
@end
STUBGEN_CLASS_IMPL(STSchemaQUTokenParseInfo)
@interface STSchemaQueryAttributes : NSObject {
	id _quTokenParseInfos;
}
@end
STUBGEN_CLASS_IMPL(STSchemaQueryAttributes)
@interface STSchemaSTAnswerSynthesisContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisContext)
@interface STSchemaSTAnswerSynthesisDataMetrics : NSObject {
	id _answerSynthesisHydrationMetrics;
	id _has;
	id _numAnswers;
	id _numLLMCalls;
	id _numQueriesTriggered;
	id _pqaModelPromptLength;
	id _promptLength;
	id _responseLength;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisDataMetrics)
@interface STSchemaSTAnswerSynthesisPerfMetrics : NSObject {
	id _answerSynthesisModelInferenceTimeInMs;
	id _answerSynthesisModelPromptGenerationTimeInMs;
	id _answerSynthesisOverallDurationInMs;
	id _answerSynthesisPCCPromptGenerationTimeInMs;
	id _answerSynthesisPostProcessingTimeInMs;
	id _answerSynthesisTotalHydrationTimeInMs;
	id _collateAnswerSynthesisResultDurationInMs;
	id _dataFilteringDurationInMs;
	id _has;
	id _llmInferenceDurationInMs;
	id _llmPreWarmModelDurationInMs;
	id _postProcessFilterDurationInMs;
	id _pqaModelInferenceTimeInMs;
	id _pqaModelPromptGenerationTimeInMs;
	id _promptGenerationDurationInMs;
	id _searchEntityPreProcessDurationInMs;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisPerfMetrics)
@interface STSchemaSTAnswerSynthesisRequestEnded : NSObject {
	id _results;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisRequestEnded)
@interface STSchemaSTAnswerSynthesisRequestFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisRequestFailed)
@interface STSchemaSTAnswerSynthesisRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisRequestStarted)
@interface STSchemaSTAnswerSynthesisResult : NSObject {
	id _dataMetrics;
	id _has;
	id _isContentSearchFallback;
	id _modelNumber;
	id _perfMetrics;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTAnswerSynthesisResult)
@interface STSchemaSTClientEventMetadata : NSObject {
	id _searchToolId;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTClientEventMetadata)
@interface STSchemaSTDisambiguationContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTDisambiguationContext)
@interface STSchemaSTDisambiguationEnded : NSObject {
	id _disambiguationDetected;
	id _has;
	id _isContentSearch;
	id _isOpenQuery;
	id _isQuestionQuery;
	id _numOfResults;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTDisambiguationEnded)
@interface STSchemaSTDisambiguationFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTDisambiguationFailed)
@interface STSchemaSTDisambiguationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTDisambiguationStarted)
@interface STSchemaSTEvent : NSObject {
	id _eventMetadata;
	id _requestEndedTier1;
	id _searchToolHallucinationDetectionContext;
	id _stAnswerSynthesisContext;
	id _stDisambiguationContext;
	id _stGeneralSearchContext;
	id _stGlobalSearchContext;
	id _stLLMQUQueryArgumentsTier1;
	id _stLLMQueryUnderstandingContext;
	id _stSpotlightContext;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTEvent)
@interface STSchemaSTFailureError : NSObject {
	id _code;
	id _domain;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTFailureError)
@interface STSchemaSTGeneralSearchContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGeneralSearchContext)
@interface STSchemaSTGeneralSearchEnded : NSObject {
	id _dialogFallbackReason;
	id _has;
	id _linkId;
	id _responseDialogSource;
	id _results;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGeneralSearchEnded)
@interface STSchemaSTGeneralSearchEndedTier1 : NSObject {
	id _catId;
	id _linkId;
	id _staticDialogId;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGeneralSearchEndedTier1)
@interface STSchemaSTGeneralSearchFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGeneralSearchFailed)
@interface STSchemaSTGeneralSearchResult : NSObject {
	id _bundleId;
	id _generalSearchResultId;
	id _has;
	id _resultType;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGeneralSearchResult)
@interface STSchemaSTGeneralSearchStarted : NSObject {
	id _exists;
	id _has;
	id _preWarmed;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGeneralSearchStarted)
@interface STSchemaSTGlobalSearchContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGlobalSearchContext)
@interface STSchemaSTGlobalSearchRequestEnded : NSObject {
	id _results;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGlobalSearchRequestEnded)
@interface STSchemaSTGlobalSearchRequestFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGlobalSearchRequestFailed)
@interface STSchemaSTGlobalSearchRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGlobalSearchRequestStarted)
@interface STSchemaSTGlobalSearchResult : NSObject {
	id _STGlobalSearchResultId;
	id _has;
	id _requestType;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTGlobalSearchResult)
@interface STSchemaSTHallucinationDetectionContext : NSObject {
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTHallucinationDetectionContext)
@interface STSchemaSTHallucinationDetectionEnded : NSObject {
	id _hallucinationDetectedRules;
	id _hallucinationDetectionLatencyMs;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTHallucinationDetectionEnded)
@interface STSchemaSTHallucinationDetectionFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTHallucinationDetectionFailed)
@interface STSchemaSTHallucinationDetectionStarted : NSObject {
	id _hallucinationDetectionSource;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTHallucinationDetectionStarted)
@interface STSchemaSTLLMQUQueryArgumentsTier1 : NSObject {
	id _eventType;
	id _has;
	id _linkId;
	id _llmquAppEntityStatus;
	id _llmquAppEntityType;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTLLMQUQueryArgumentsTier1)
@interface STSchemaSTLLMQURequestEnded : NSObject {
	id _has;
	id _llmquPerfMetrics;
	id _modelNumber;
	id _queryArguments;
	id _requestLength;
	id _responseLength;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTLLMQURequestEnded)
@interface STSchemaSTLLMQURequestFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTLLMQURequestFailed)
@interface STSchemaSTLLMQURequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTLLMQURequestStarted)
@interface STSchemaSTLLMQueryUnderstandingContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTLLMQueryUnderstandingContext)
@interface STSchemaSTSpotlightContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTSpotlightContext)
@interface STSchemaSTSpotlightRequestEnded : NSObject {
	id _results;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTSpotlightRequestEnded)
@interface STSchemaSTSpotlightRequestFailed : NSObject {
	id _has;
	id _reason;
	id _stError;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTSpotlightRequestFailed)
@interface STSchemaSTSpotlightRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTSpotlightRequestStarted)
@interface STSchemaSTSpotlightResult : NSObject {
	id _bundleId;
	id _documentAttributes;
	id _embeddingSimilarity;
	id _freshness;
	id _has;
	id _keywordMatchScore;
	id _likelihood;
	id _pommesAdjustedL1Score;
	id _pommesCalibratedL1Score;
	id _pommesL1Score;
	id _quTokenParseInfo;
	id _queryAttributes;
	id _retrievalType;
	id _topicality;
	id _topicalityAttributes;
}
@end
STUBGEN_CLASS_IMPL(STSchemaSTSpotlightResult)
@interface STSchemaTopicalityAttributes : NSObject {
	id _calibratedEmbeddingSimilarity;
	id _countAttributeBigramMatch;
	id _countAttributeBigramPrefixMatch;
	id _countAttributeNgramMatch;
	id _countAttributeNgramPrefixMatch;
	id _countAttributeQPQUMatch;
	id _countAttributeQPQUprefixMatch;
	id _countAttributeUnigramMatch;
	id _countAttributeUnigramPrefixMatch;
	id _embeddingModelId;
	id _has;
	id _unCalibratedEmbeddingSimilarity;
}
@end
STUBGEN_CLASS_IMPL(STSchemaTopicalityAttributes)
@interface SUGSchemaSUGAggregateCounts : NSObject {
	id _has;
	id _last28DaysBucket;
	id _lastDayCount;
	id _lastWeekBucket;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGAggregateCounts)
@interface SUGSchemaSUGAutoCompleteQuery : NSObject {
	id _has;
	id _numCharactersInQuery;
	id _numWordsInQuery;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGAutoCompleteQuery)
@interface SUGSchemaSUGAutoCompleteSuggestionMetaData : NSObject {
	id _autoCompleteSuggestionSource;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGAutoCompleteSuggestionMetaData)
@interface SUGSchemaSUGClientEvent : NSObject {
	id _engagementMetricReported;
	id _engagementReported;
	id _eventMetadata;
	id _filteringStepContext;
	id _generationStepContext;
	id _rankingStepContext;
	id _requestContext;
	id _resolutionStepContext;
	id _sugGeneratedTier1;
	id _suggestionsGenerated;
	id _typingWindowEnded;
	id _uiActivity;
	id _uiActivityTier1;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGClientEvent)
@interface SUGSchemaSUGClientEventMetadata : NSObject {
	id _sugId;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGClientEventMetadata)
@interface SUGSchemaSUGEngagementMetricReported : NSObject {
	id _conversionMetricType;
	id _daysBucketType;
	id _has;
	id _hasConversion;
	id _loggingActionId;
	id _numberOfActionsAfter;
	id _numberOfActionsBefore;
	id _numberSuggestionShownBefore;
	id _secondsToConversion;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGEngagementMetricReported)
@interface SUGSchemaSUGEngagementReported : NSObject {
	id _has;
	id _interaction;
	id _performedTimeSince1970InMs;
	id _userStatistics;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGEngagementReported)
@interface SUGSchemaSUGFilteringStepContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGFilteringStepContext)
@interface SUGSchemaSUGFilteringStepEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGFilteringStepEnded)
@interface SUGSchemaSUGFilteringStepStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGFilteringStepStarted)
@interface SUGSchemaSUGGenerationStepContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGGenerationStepContext)
@interface SUGSchemaSUGGenerationStepEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGGenerationStepEnded)
@interface SUGSchemaSUGGenerationStepStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGGenerationStepStarted)
@interface SUGSchemaSUGInteraction : NSObject {
	id _has;
	id _hasOccurredWithinHour;
	id _relatedSuggestionEventSequenceNum;
	id _relatedSuggestionId;
	id _relatedSuggestionsShownCount;
	id _triggerType;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGInteraction)
@interface SUGSchemaSUGRankingStepContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRankingStepContext)
@interface SUGSchemaSUGRankingStepEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRankingStepEnded)
@interface SUGSchemaSUGRankingStepStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRankingStepStarted)
@interface SUGSchemaSUGRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRequestContext)
@interface SUGSchemaSUGRequestEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRequestEnded)
@interface SUGSchemaSUGRequestFailed : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRequestFailed)
@interface SUGSchemaSUGRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGRequestStarted)
@interface SUGSchemaSUGResolutionStepContext : NSObject {
	id _ended;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGResolutionStepContext)
@interface SUGSchemaSUGResolutionStepEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGResolutionStepEnded)
@interface SUGSchemaSUGResolutionStepStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGResolutionStepStarted)
@interface SUGSchemaSUGSiriHelpSignal : NSObject {
	id _depthFromActiveSignal;
	id _has;
	id _signalType;
	id _signalValue;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSiriHelpSignal)
@interface SUGSchemaSUGSuggestion : NSObject {
	id _autoCompleteSuggestionMetaData;
	id _channel;
	id _channelScore;
	id _deliveryVehicle;
	id _finalRank;
	id _finalScore;
	id _goal;
	id _goalSpecificScore;
	id _has;
	id _linkId;
	id _loggingActionId;
	id _numCharactersInSuggestion;
	id _numWordsInSuggestion;
	id _smartSuppressionScore;
	id _subscribedSignal;
	id _suggestionId;
	id _suggestionTier;
	id _suppressionResult;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuggestion)
@interface SUGSchemaSUGSuggestionTier1 : NSObject {
	id _linkId;
	id _suggestionId;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuggestionTier1)
@interface SUGSchemaSUGSuggestionsGenerated : NSObject {
	id _autoCompleteQuery;
	id _generationId;
	id _generationTag;
	id _has;
	id _invocationType;
	id _linkId;
	id _suggestions;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuggestionsGenerated)
@interface SUGSchemaSUGSuggestionsGeneratedTier1 : NSObject {
	id _linkId;
	id _suggestions;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuggestionsGeneratedTier1)
@interface SUGSchemaSUGSuggestionsUIActivity : NSObject {
	id _deliveryVehicle;
	id _has;
	id _linkId;
	id _suggestionIds;
	id _suggestions;
	id _uiActivity;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuggestionsUIActivity)
@interface SUGSchemaSUGSuggestionsUIActivityTier1 : NSObject {
	id _linkId;
	id _suggestions;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuggestionsUIActivityTier1)
@interface SUGSchemaSUGSuppressionResult : NSObject {
	id _has;
	id _suppressionReason;
	id _wasSuppressed;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGSuppressionResult)
@interface SUGSchemaSUGTypingWindowEnded : NSObject {
	id _has;
	id _typingWindowEndReason;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGTypingWindowEnded)
@interface SUGSchemaSUGUserStatistics : NSObject {
	id _has;
	id _isTwoByThreeUser;
	id _totalPreviousSuggestionsShown;
	id _totalSiriHelpRequests;
	id _totalSiriRequests;
	id _totalUniqueSiriEventTypes;
}
@end
STUBGEN_CLASS_IMPL(SUGSchemaSUGUserStatistics)
@interface SUTSchemaTestAssociatedSchemaIdentifier : NSObject {
	id _requestId;
	id _turnID;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestAssociatedSchemaIdentifier)
@interface SUTSchemaTestContext : NSObject {
	id _has;
	id _testName;
	id _testSessionInfo;
	id _testType;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestContext)
@interface SUTSchemaTestExecutionBegin : NSObject {
	id _context;
	id _has;
	id _shouldPersistData;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestExecutionBegin)
@interface SUTSchemaTestExecutionEnd : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestExecutionEnd)
@interface SUTSchemaTestExecutionEvent : NSObject {
	id _metadata;
	id _testAssociatedSchemaIdentifier;
	id _testExecutionBegin;
	id _testExecutionEnd;
	id _testOutcomeRecorded;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestExecutionEvent)
@interface SUTSchemaTestExecutionMetadata : NSObject {
	id _fingerprint;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestExecutionMetadata)
@interface SUTSchemaTestGeneratedRequestId : NSObject {
	id _requestId;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestGeneratedRequestId)
@interface SUTSchemaTestGeneratedTurnID : NSObject {
	id _turnID;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestGeneratedTurnID)
@interface SUTSchemaTestOutcomeRecorded : NSObject {
	id _has;
	id _testOutcome;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestOutcomeRecorded)
@interface SUTSchemaTestSessionInfo : NSObject {
	id _bundleId;
	id _cpuArchitecture;
	id _deviceName;
	id _hardwareModel;
	id _has;
	id _isSimulator;
	id _modelNumber;
	id _productType;
	id _productVersion;
	id _systemBuild;
	id _testSessionInfoItems;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestSessionInfo)
@interface SUTSchemaTestSessionInfoItem : NSObject {
	id _name;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(SUTSchemaTestSessionInfoItem)
@interface SessionSchemaOrderedSessionEvent : NSObject {
	id _event;
	id _has;
	id _logicalEventTimestampInNs;
	id _metadata;
}
@end
STUBGEN_CLASS_IMPL(SessionSchemaOrderedSessionEvent)
@interface SessionSchemaSession : NSObject {
	id _creationTimestampInMsSince1970;
	id _events;
	id _has;
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(SessionSchemaSession)
@interface SessionSchemaSessionId : NSObject {
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(SessionSchemaSessionId)
@interface TTMSchemaTTMClientEvent : NSObject {
	id _eventMetadata;
	id _ttmNeuralCombinerRequestContext;
	id _ttmOverrideRequestContext;
	id _ttmRequestContext;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMClientEvent)
@interface TTMSchemaTTMClientEventMetadata : NSObject {
	id _trpId;
	id _ttmId;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMClientEventMetadata)
@interface TTMSchemaTTMNeuralCombinerRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMNeuralCombinerRequestContext)
@interface TTMSchemaTTMNeuralCombinerRequestEnded : NSObject {
	id _asset;
	id _has;
	id _mitigationAssetVersion;
	id _neuralCombinerThreshold;
	id _results;
	id _speakerIdThreshold;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMNeuralCombinerRequestEnded)
@interface TTMSchemaTTMNeuralCombinerRequestFailed : NSObject {
	id _has;
	id _reason;
	id _tcuId;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMNeuralCombinerRequestFailed)
@interface TTMSchemaTTMNeuralCombinerRequestStarted : NSObject {
	id _exists;
	id _has;
	id _mode;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMNeuralCombinerRequestStarted)
@interface TTMSchemaTTMNeuralCombinerTCUResult : NSObject {
	id _has;
	id _mode;
	id _neuralCombinerScore;
	id _recommendation;
	id _tcuId;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMNeuralCombinerTCUResult)
@interface TTMSchemaTTMOverrideFailure : NSObject {
	id _has;
	id _overrideType;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideFailure)
@interface TTMSchemaTTMOverrideRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideRequestContext)
@interface TTMSchemaTTMOverrideRequestEnded : NSObject {
	id _asset;
	id _results;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideRequestEnded)
@interface TTMSchemaTTMOverrideRequestFailed : NSObject {
	id _has;
	id _reason;
	id _tcuFailures;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideRequestFailed)
@interface TTMSchemaTTMOverrideRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideRequestStarted)
@interface TTMSchemaTTMOverrideResult : NSObject {
	id _has;
	id _overrideType;
	id _recommendation;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideResult)
@interface TTMSchemaTTMOverrideTCUFailure : NSObject {
	id _failures;
	id _tcuId;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideTCUFailure)
@interface TTMSchemaTTMOverrideTCUResult : NSObject {
	id _has;
	id _overrideResults;
	id _overrideType;
	id _recommendation;
	id _tcuId;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMOverrideTCUResult)
@interface TTMSchemaTTMRequestContext : NSObject {
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMRequestContext)
@interface TTMSchemaTTMRequestEnded : NSObject {
	id _results;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMRequestEnded)
@interface TTMSchemaTTMRequestFailed : NSObject {
	id _has;
	id _reason;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMRequestFailed)
@interface TTMSchemaTTMRequestStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMRequestStarted)
@interface TTMSchemaTTMTCUResult : NSObject {
	id _decision;
	id _decisionSource;
	id _has;
	id _tcuId;
}
@end
STUBGEN_CLASS_IMPL(TTMSchemaTTMTCUResult)
@interface TTSSchemaTTSAudioInterface : NSObject {
	id _productId;
	id _vendorId;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSAudioInterface)
@interface TTSSchemaTTSClientEvent : NSObject {
	id _eventMetadata;
	id _requestReceived;
	id _requestReceivedTier1;
	id _speechContext;
	id _synthesisContext;
	id _voiceFallbackOccurred;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSClientEvent)
@interface TTSSchemaTTSClientEventMetadata : NSObject {
	id _aceViewId;
	id _clientId;
	id _requestId;
	id _subRequestId;
	id _ttsId;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSClientEventMetadata)
@interface TTSSchemaTTSClientSpeechContext : NSObject {
	id _cancelled;
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSClientSpeechContext)
@interface TTSSchemaTTSClientSynthesisContext : NSObject {
	id _cancelled;
	id _contextId;
	id _ended;
	id _failed;
	id _startedOrChanged;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSClientSynthesisContext)
@interface TTSSchemaTTSRequestReceived : NSObject {
	id _contextId;
	id _has;
	id _inputTextLength;
	id _linkId;
	id _requestedVoiceContext;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSRequestReceived)
@interface TTSSchemaTTSRequestReceivedTier1 : NSObject {
	id _contextId;
	id _linkId;
	id _textToSynthesize;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSRequestReceivedTier1)
@interface TTSSchemaTTSSpeechCancelled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSpeechCancelled)
@interface TTSSchemaTTSSpeechEnded : NSObject {
	id _errorCodes;
	id _has;
	id _promptCount;
	id _synthesisLatencyInSecond;
	id _synthesisRealTimeFactor;
	id _synthesizedAudioDurationInSecond;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSpeechEnded)
@interface TTSSchemaTTSSpeechFailed : NSObject {
	id _errorCodes;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSpeechFailed)
@interface TTSSchemaTTSSpeechStarted : NSObject {
	id _assetSelectionLatencyInSecond;
	id _audioInterface;
	id _audioOutputRoute;
	id _audioQueueLatencyInSecond;
	id _customerPerceivedLatencyInSecond;
	id _has;
	id _isWarmStart;
	id _llmStylePrompt;
	id _synthesisEffect;
	id _synthesisSource;
	id _thermalLevel;
	id _thermalState;
	id _voiceContext;
	id _volume;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSpeechStarted)
@interface TTSSchemaTTSSynthesisCancelled : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSynthesisCancelled)
@interface TTSSchemaTTSSynthesisEnded : NSObject {
	id _errorCodes;
	id _has;
	id _promptCount;
	id _synthesisLatencyInSecond;
	id _synthesisRealTimeFactor;
	id _synthesizedAudioDurationInSecond;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSynthesisEnded)
@interface TTSSchemaTTSSynthesisFailed : NSObject {
	id _errorCodes;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSynthesisFailed)
@interface TTSSchemaTTSSynthesisStarted : NSObject {
	id _has;
	id _synthesisEffect;
	id _synthesisSource;
	id _thermalLevel;
	id _thermalState;
	id _voiceContext;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSSynthesisStarted)
@interface TTSSchemaTTSVoiceContext : NSObject {
	id _has;
	id _resourceVersion;
	id _voiceFootprint;
	id _voiceName;
	id _voiceType;
	id _voiceVersion;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSVoiceContext)
@interface TTSSchemaTTSVoiceFallbackOccurred : NSObject {
	id _context;
	id _contextId;
	id _voiceSettings;
}
@end
STUBGEN_CLASS_IMPL(TTSSchemaTTSVoiceFallbackOccurred)
@interface UAFSchemaUAFAsset : NSObject {
	id _assetDownloadSizeInBytes;
	id _assetLocale;
	id _assetName;
	id _assetPath;
	id _assetSizeOnDisk;
	id _assetSource;
	id _assetSpecifier;
	id _assetUnarchivedSizeInBytes;
	id _assetVersion;
	id _has;
	id _isAssetPathValid;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAsset)
@interface UAFSchemaUAFAssetDailyStatusWithDeviceProperties : NSObject {
	id _availableAssetDailyStatus;
	id _deviceMetadata;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetDailyStatusWithDeviceProperties)
@interface UAFSchemaUAFAssetMetadata : NSObject {
	id _assetName;
	id _assetSizeInBytes;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetMetadata)
@interface UAFSchemaUAFAssetSet : NSObject {
	id _assetSetId;
	id _assetSetName;
	id _assetType;
	id _assets;
	id _audienceId;
	id _expensiveCellularDownloadRequested;
	id _fromPreSoftwareUpdateStaging;
	id _has;
	id _mobileAssetDownloadErrorCodeFrequencys;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetSet)
@interface UAFSchemaUAFAssetSetStatus : NSObject {
	id _allAssets;
	id _uafAssetSets;
	id _uafAssetSubscriptions;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetSetStatus)
@interface UAFSchemaUAFAssetSetSubscription : NSObject {
	id _assetSetIndices;
	id _assetSetUsages;
	id _subscriptionName;
	id _usageAliases;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetSetSubscription)
@interface UAFSchemaUAFAssetSetUsage : NSObject {
	id _usageName;
	id _usageValue;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetSetUsage)
@interface UAFSchemaUAFAssetSubscriberSubscriptions : NSObject {
	id _subscriberName;
	id _subscriptions;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetSubscriberSubscriptions)
@interface UAFSchemaUAFAssetUsageAlias : NSObject {
	id _aliasName;
	id _aliasValue;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFAssetUsageAlias)
@interface UAFSchemaUAFClientEvent : NSObject {
	id _eventMetadata;
	id _uafAssetDailyStatus;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFClientEvent)
@interface UAFSchemaUAFClientEventMetadata : NSObject {
	id _uafId;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFClientEventMetadata)
@interface UAFSchemaUAFDeviceMetadata : NSObject {
	id _deviceId;
	id _deviceType;
	id _has;
	id _inputLocale;
	id _nanoSecondsSinceLastBoot;
	id _programCode;
	id _systemBuild;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFDeviceMetadata)
@interface UAFSchemaUAFMobileAssetDownloadErrorCodeFrequency : NSObject {
	id _has;
	id _mobileAssetDownloadErrorCode;
	id _timesOccurred;
}
@end
STUBGEN_CLASS_IMPL(UAFSchemaUAFMobileAssetDownloadErrorCodeFrequency)
@interface USOSchemaUSOAsrAlternativeTier1 : NSObject {
	id _alternative;
	id _has;
	id _probability;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOAsrAlternativeTier1)
@interface USOSchemaUSOEdge : NSObject {
	id _fromIndex;
	id _has;
	id _label;
	id _toIndex;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOEdge)
@interface USOSchemaUSOEdgeLabel : NSObject {
	id _baseEdgeLabel;
	id _enumeration;
	id _has;
	id _usoElementId;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOEdgeLabel)
@interface USOSchemaUSOEntityIdentifier : NSObject {
	id _backingAppBundleType;
	id _groupIndex;
	id _has;
	id _identifierNamespace;
	id _interpretationGroup;
	id _nodeIndex;
	id _probability;
	id _sourceNluComponent;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOEntityIdentifier)
@interface USOSchemaUSOEntityIdentifierTier1 : NSObject {
	id _backingAppBundleId;
	id _has;
	id _index;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOEntityIdentifierTier1)
@interface USOSchemaUSOEntitySpan : NSObject {
	id _endIndex;
	id _has;
	id _label;
	id _matchInfo;
	id _nodeIndex;
	id _originAppBundleIdType;
	id _payloadAttachmentInfo;
	id _sourceComponent;
	id _startIndex;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOEntitySpan)
@interface USOSchemaUSOEntitySpanTier1 : NSObject {
	id _alternatives;
	id _has;
	id _index;
	id _originAppId;
	id _originEntityId;
	id _properties;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOEntitySpanTier1)
@interface USOSchemaUSOGraph : NSObject {
	id _alignments;
	id _edges;
	id _identifiers;
	id _linkId;
	id _nodes;
	id _spans;
	id _version;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOGraph)
@interface USOSchemaUSOGraphNodeDataTier1 : NSObject {
	id _linkedUsoEntityIdentifiers;
	id _linkedUsoEntitySpans;
	id _linkedUsoNodeData;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOGraphNodeDataTier1)
@interface USOSchemaUSOGraphTier1 : NSObject {
	id _linkId;
	id _linkedUsoEntityIdentifiers;
	id _linkedUsoGraphNodeDatas;
	id _linkedUsoNodeDatas;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOGraphTier1)
@interface USOSchemaUSOLabel : NSObject {
	id _value;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOLabel)
@interface USOSchemaUSOMatchInfo : NSObject {
	id _editDistance;
	id _has;
	id _matchScore;
	id _matchSignalBitset;
	id _matchedAliasCount;
	id _matchedAliasTypes;
	id _matchedStopWordCount;
	id _matchedTokenCount;
	id _maxAliasCount;
	id _maxStopWordCount;
	id _maxTokenCount;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOMatchInfo)
@interface USOSchemaUSONode : NSObject {
	id _entityLabel;
	id _has;
	id _usoElementId;
	id _usoVerbElementId;
	id _verbLabel;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSONode)
@interface USOSchemaUSONodeDataTier1 : NSObject {
	id _has;
	id _index;
	id _integerPayload;
	id _normalizedStringPayloads;
	id _stringPayload;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSONodeDataTier1)
@interface USOSchemaUSOPayloadAttachmentInfo : NSObject {
	id _attachmentType;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOPayloadAttachmentInfo)
@interface USOSchemaUSOSpanPropertyTier1 : NSObject {
	id _has;
	id _key;
	id _valueFloat;
	id _valueInt;
	id _valueString;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOSpanPropertyTier1)
@interface USOSchemaUSOUtteranceAlignment : NSObject {
	id _asrHypothesisIndex;
	id _has;
	id _nodeIndex;
	id _spans;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOUtteranceAlignment)
@interface USOSchemaUSOUtteranceSpan : NSObject {
	id _endIndex;
	id _endMilliseconds;
	id _endUnicodeScalarIndex;
	id _has;
	id _startIndex;
	id _startMilliseconds;
	id _startUnicodeScalarIndex;
}
@end
STUBGEN_CLASS_IMPL(USOSchemaUSOUtteranceSpan)
@interface USPSchemaUSPClientEvent : NSObject {
	id _eventMetadata;
	id _iterationEnded;
	id _iterationStarted;
	id _loggingInitialized;
	id _loggingReported;
	id _measureEnded;
	id _measureStarted;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPClientEvent)
@interface USPSchemaUSPClientEventMetadata : NSObject {
	id _context;
	id _sutFingerprint;
	id _uspId;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPClientEventMetadata)
@interface USPSchemaUSPIterationEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPIterationEnded)
@interface USPSchemaUSPIterationStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPIterationStarted)
@interface USPSchemaUSPLoggingInitalized : NSObject {
	id _sessionInfoItems;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPLoggingInitalized)
@interface USPSchemaUSPLoggingReported : NSObject {
	id _metrics;
	id _sessionInfoItems;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPLoggingReported)
@interface USPSchemaUSPMeasureEnded : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPMeasureEnded)
@interface USPSchemaUSPMeasureStarted : NSObject {
	id _exists;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPMeasureStarted)
@interface USPSchemaUSPMeasurementContext : NSObject {
	id _contextName;
	id _environment;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPMeasurementContext)
@interface USPSchemaUSPMetric : NSObject {
	id _has;
	id _iterationValues;
	id _name;
	id _unit;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPMetric)
@interface USPSchemaUSPSessionInfoItem : NSObject {
	id _name;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(USPSchemaUSPSessionInfoItem)
