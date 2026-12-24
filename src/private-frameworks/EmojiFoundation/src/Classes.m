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

@interface EMFAbstractIndexStrategy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFAbstractIndexStrategy)
@interface EMFAnchoredSearchAnchorCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFAnchoredSearchAnchorCollection)
@interface EMFAnchoredSearchAnchorsCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFAnchoredSearchAnchorsCache)
@interface EMFAnchoredSearchAnchorsLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFAnchoredSearchAnchorsLoader)
@interface EMFAnchoredSearchManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFAnchoredSearchManager)
@interface EMFDPRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFDPRecorder)
@interface EMFBiomeEmojiUsageRecorder : EMFDPRecorder {
}
@end
STUBGEN_CLASS_IMPL(EMFBiomeEmojiUsageRecorder)
@interface EMFContextBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFContextBuilder)
@interface EMFContextBuilderLeftHand : EMFContextBuilder {
}
@end
STUBGEN_CLASS_IMPL(EMFContextBuilderLeftHand)
@interface EMFContextBuilderRightHand : EMFContextBuilder {
}
@end
STUBGEN_CLASS_IMPL(EMFContextBuilderRightHand)
@interface EMFDPEmojiUsageRecorder : EMFDPRecorder {
}
@end
STUBGEN_CLASS_IMPL(EMFDPEmojiUsageRecorder)
@interface EMFDPEventDispatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFDPEventDispatcher)
@interface EMFDPReporterMock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFDPReporterMock)
@interface EMFDefaultAutocompleteCandidateProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFDefaultAutocompleteCandidateProvider)
@interface EMFEmojiCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiCategory)
@interface EMFEmojiLocaleData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiLocaleData)
@interface EMFEmojiPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiPreferences)
@interface EMFEmojiPreferencesClient : EMFEmojiPreferences {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiPreferencesClient)
@interface EMFEmojiPreferencesService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiPreferencesService)
@interface EMFEmojiSearchEngine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiSearchEngine)
@interface EMFEmojiStringGenderVariantFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiStringGenderVariantFactory)
@interface EMFEmojiToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFEmojiToken)
@interface EMFIndexLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFIndexLoader)
@interface EMFIndexManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFIndexManager)
@interface EMFIndexStrategyDefault : EMFAbstractIndexStrategy {
}
@end
STUBGEN_CLASS_IMPL(EMFIndexStrategyDefault)
@interface EMFIndexStrategyFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFIndexStrategyFactory)
@interface EMFIndexStrategySingleStemmedIndexOnly : EMFAbstractIndexStrategy {
}
@end
STUBGEN_CLASS_IMPL(EMFIndexStrategySingleStemmedIndexOnly)
@interface EMFInvertedIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFInvertedIndex)
@interface EMFQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQuery)
@interface EMFQueryEvaluator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryEvaluator)
@interface EMFQueryLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryLogger)
@interface EMFQueryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryResult)
@interface EMFQueryResultOverride : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryResultOverride)
@interface EMFQueryResultOverrideList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryResultOverrideList)
@interface EMFQueryResultOverrideListLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryResultOverrideListLoader)
@interface EMFQueryResultSorter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryResultSorter)
@interface EMFQueryUntokenized : EMFQuery {
}
@end
STUBGEN_CLASS_IMPL(EMFQueryUntokenized)
@interface EMFSearchEngineBundleLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFSearchEngineBundleLoader)
@interface EMFStringStemmer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFStringStemmer)
@interface EMFStringUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(EMFStringUtilities)
@interface TESLocaleData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESLocaleData)
@interface TESLocalizedPListLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESLocalizedPListLoader)
@interface TESMatchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESMatchResult)
@interface TESMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESMatcher)
@interface TESMatcherManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESMatcherManager)
@interface TESPatternMatcherBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherBase)
@interface TESPatternMatcherAsterisk : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherAsterisk)
@interface TESPatternMatcherCapitalLetter : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherCapitalLetter)
@interface TESPatternMatcherHyphen : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherHyphen)
@interface TESPatternMatcherLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherLoader)
@interface TESPatternMatcherRepeatedCharacter : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherRepeatedCharacter)
@interface TESPatternMatcherSlash : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherSlash)
@interface TESPatternMatcherTilde : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherTilde)
@interface TESPatternMatcherUnderscore : TESPatternMatcherBase {
}
@end
STUBGEN_CLASS_IMPL(TESPatternMatcherUnderscore)
@interface TESStylePatternLoader : TESLocalizedPListLoader {
}
@end
STUBGEN_CLASS_IMPL(TESStylePatternLoader)
@interface TESTriggerPhraseCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESTriggerPhraseCollection)
@interface TESTriggerPhraseLoader : TESLocalizedPListLoader {
}
@end
STUBGEN_CLASS_IMPL(TESTriggerPhraseLoader)
@interface TESTriggerPhraseMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TESTriggerPhraseMatcher)
