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

@interface EARAudioReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARAudioReader)
@interface EARAudioResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARAudioResult)
@interface EARAudioResultsGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARAudioResultsGenerator)
@interface EARCaesuraSilencePosteriorGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARCaesuraSilencePosteriorGenerator)
@interface EARClientSilenceFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARClientSilenceFeatures)
@interface EAREntityCleanup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EAREntityCleanup)
@interface EARKeywordFinder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARKeywordFinder)
@interface EARKeywordFinderResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARKeywordFinderResult)
@interface EARPSRAudioProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARPSRAudioProcessor)
@interface EARSentencePieceModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARSentencePieceModule)
@interface EARSyncPSRAudioProcessor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARSyncPSRAudioProcessor)
@interface EARTokenPronounciations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARTokenPronounciations)
@interface EARVoiceCommandActiveSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARVoiceCommandActiveSet)
@interface EARVoiceCommandArgument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARVoiceCommandArgument)
@interface EARVoiceCommandInterpretation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARVoiceCommandInterpretation)
@interface EARVoiceCommandSpec : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARVoiceCommandSpec)
@interface EARVoiceCommandSuite : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EARVoiceCommandSuite)
@interface EMTAlternative : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTAlternative)
@interface EMTAlternativeDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTAlternativeDescription)
@interface EMTAlternativeSelectionSpan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTAlternativeSelectionSpan)
@interface EMTCompiler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTCompiler)
@interface EMTGenderDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTGenderDescription)
@interface EMTMeaningDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTMeaningDescription)
@interface EMTProjection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTProjection)
@interface EMTResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTResult)
@interface EMTSpan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTSpan)
@interface EMTStablePrefixState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTStablePrefixState)
@interface EMTToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTToken)
@interface EMTTokenizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTTokenizer)
@interface EMTTranslationOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTTranslationOptions)
@interface EMTTranslator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMTTranslator)
@interface _EARAcousticFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARAcousticFeature)
@interface _EARArtifact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARArtifact)
@interface _EARAppLmArtifact : _EARArtifact {
}
@end
STUBGEN_CLASS_IMPL(_EARAppLmArtifact)
@interface _EARAppLmArtifactUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARAppLmArtifactUtils)
@interface _EARLmData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmData)
@interface _EARAppLmData : _EARLmData {
}
@end
STUBGEN_CLASS_IMPL(_EARAppLmData)
@interface _EARAudioAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARAudioAnalytics)
@interface _EARSystemResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSystemResult)
@interface _EARCombinedResult : _EARSystemResult {
}
@end
STUBGEN_CLASS_IMPL(_EARCombinedResult)
@interface _EARCommandTagger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARCommandTagger)
@interface _EARCommandTagging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARCommandTagging)
@interface _EARCommandTaggingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARCommandTaggingResult)
@interface _EARContextualData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARContextualData)
@interface _EARCustomLMBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARCustomLMBuilder)
@interface _EARCustomPronData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARCustomPronData)
@interface _EARDefaultServerEndpointFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARDefaultServerEndpointFeatures)
@interface _EAREditDistance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREditDistance)
@interface _EAREmojiRecognition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREmojiRecognition)
@interface _EAREndpointFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREndpointFeatures)
@interface _EAREndpointer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREndpointer)
@interface _EAREntityTagger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREntityTagger)
@interface _EAREuclid : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREuclid)
@interface _EAREuclidNeighbor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAREuclidNeighbor)
@interface _EARExtractedEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARExtractedEntity)
@interface _EARFeatureFlags : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARFeatureFlags)
@interface _EARFormatter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARFormatter)
@interface _EARFullPayloadCorrector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARFullPayloadCorrector)
@interface _EARGeoLMHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARGeoLMHelper)
@interface _EARInterpolator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARInterpolator)
@interface _EARJitProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARJitProfile)
@interface _EARLMTGlobalNNLM : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLMTGlobalNNLM)
@interface _EARLMTKaldiVocab : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLMTKaldiVocab)
@interface _EARLanguageDetector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetector)
@interface _EARLanguageDetectorAudioBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorAudioBuffer)
@interface _EARLanguageDetectorLoggingInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorLoggingInfo)
@interface _EARLanguageDetectorRequestContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorRequestContext)
@interface _EARLanguageDetectorResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorResult)
@interface _EARLanguageDetectorV2 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorV2)
@interface _EARLanguageDetectorV2LoggingInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorV2LoggingInfo)
@interface _EARLanguageDetectorV2RequestOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorV2RequestOptions)
@interface _EARLanguageDetectorV2Result : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageDetectorV2Result)
@interface _EARLanguageModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLanguageModel)
@interface _EARLatticeMitigatorResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLatticeMitigatorResult)
@interface _EARLmBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmBuilder)
@interface _EARLmEvaluator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmEvaluator)
@interface _EARLmHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmHandle)
@interface _EARLmInterpolator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmInterpolator)
@interface _EARLmLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmLoader)
@interface _EARLmLoader2 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmLoader2)
@interface _EARLmModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLmModel)
@interface _EARLmModel2 : _EARLmHandle {
}
@end
STUBGEN_CLASS_IMPL(_EARLmModel2)
@interface _EARLogHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARLogHelper)
@interface _EARTokenizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARTokenizer)
@interface _EARNLTokenizer : _EARTokenizer {
}
@end
STUBGEN_CLASS_IMPL(_EARNLTokenizer)
@interface _EARNgramLmModel : _EARLmModel {
}
@end
STUBGEN_CLASS_IMPL(_EARNgramLmModel)
@interface _EARNgramLmModel2 : _EARLmModel2 {
}
@end
STUBGEN_CLASS_IMPL(_EARNgramLmModel2)
@interface _EARNnetUtil : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARNnetUtil)
@interface _EAROnDeviceEndpointerInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAROnDeviceEndpointerInfo)
@interface _EAROovToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EAROovToken)
@interface _EARPeopleSuggesterConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPeopleSuggesterConfig)
@interface _EARPerformanceMarkers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPerformanceMarkers)
@interface _EARPhonesetMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPhonesetMapping)
@interface _EARPhoneticMatchBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPhoneticMatchBuilder)
@interface _EARPhoneticMatchData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPhoneticMatchData)
@interface _EARPlsParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPlsParser)
@interface _EARProfiler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARProfiler)
@interface _EARPronunciationRecognition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARPronunciationRecognition)
@interface _EARQuasarTokenizer : _EARTokenizer {
}
@end
STUBGEN_CLASS_IMPL(_EARQuasarTokenizer)
@interface _EARRecognitionMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARRecognitionMetrics)
@interface _EARRelevantTextContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARRelevantTextContext)
@interface _EARResultCombiner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARResultCombiner)
@interface _EARSdapiTokenizer : _EARQuasarTokenizer {
}
@end
STUBGEN_CLASS_IMPL(_EARSdapiTokenizer)
@interface _EARSpeakerCodeInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeakerCodeInfo)
@interface _EARSpeakerCodeReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeakerCodeReader)
@interface _EARSpeakerCodeWriter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeakerCodeWriter)
@interface _EARSpeechMessagesContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechMessagesContext)
@interface _EARSpeechModelInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechModelInfo)
@interface _EARSpeechRecognition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognition)
@interface _EARSpeechRecognitionActiveConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognitionActiveConfiguration)
@interface _EARSpeechRecognitionAudioBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognitionAudioBuffer)
@interface _EARSpeechRecognitionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognitionResult)
@interface _EARSpeechRecognitionResultPackage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognitionResultPackage)
@interface _EARSpeechRecognitionToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognitionToken)
@interface _EARSpeechRecognizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSpeechRecognizer)
@interface _EARSyncResultStreamHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSyncResultStreamHelper)
@interface _EARSyncSpeechRecognizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARSyncSpeechRecognizer)
@interface _EARTextNormalization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARTextNormalization)
@interface _EARTransformUtil : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARTransformUtil)
@interface _EARUserProfileBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARUserProfileBuilder)
@interface _EARUserProfile : _EARUserProfileBuilder {
}
@end
STUBGEN_CLASS_IMPL(_EARUserProfile)
@interface _EARUserProfileConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARUserProfileConfig)
@interface _EARUserProfileContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARUserProfileContainer)
@interface _EARVisualContextEvaluation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARVisualContextEvaluation)
@interface _EARVisualContextMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARVisualContextMetrics)
@interface _EARVoiceCommandDebugInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARVoiceCommandDebugInfo)
@interface _EARWordPart : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARWordPart)
@interface _EARe5mlCompiler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARe5mlCompiler)
@interface _EARmil2BnnsCompiler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_EARmil2BnnsCompiler)
