// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// A line ending in a probe id has the value that probe read. The other values are guesses (zero data and
// self-named strings), because the .tbd lists names only.
const CFStringRef stub_s0000 __asm__("_kLDAssetTypeCharacterLanguageModel") = CFSTR("CharacterLanguageModel"); // CLSS-g5
const CFStringRef stub_s0001 __asm__("_kLDAssetTypeContinuousPathModel") = CFSTR("ContinuousPath"); // CLSS-g5
const CFStringRef stub_s0002 __asm__("_kLDAssetTypeDataDetectorHead") = CFSTR("DataDetectorHead"); // CLSS-g5
const CFStringRef stub_s0003 __asm__("_kLDAssetTypeDeltaLexicon") = CFSTR("LexiconDelta"); // CLSS-g5
const CFStringRef stub_s0004 __asm__("_kLDAssetTypeDifferentialPrivacyHuffmanCoder") = CFSTR("DifferentialPrivacyHuffmanCoder"); // CLSS-g5
const CFStringRef stub_s0005 __asm__("_kLDAssetTypeEventDetectionModel") = CFSTR("Events"); // CLSS-g5
const CFStringRef stub_s0006 __asm__("_kLDAssetTypeEventExtractionBERTClassifier") = CFSTR("EventExtractionBERTClassifier"); // CLSS-g5
const CFStringRef stub_s0007 __asm__("_kLDAssetTypeFoundInEventmBERTHead") = CFSTR("FoundInEventmBERTHead"); // CLSS-g5
const CFStringRef stub_s0008 __asm__("_kLDAssetTypeIntentDetectionModel") = CFSTR("Intents"); // CLSS-g5
const CFStringRef stub_s0009 __asm__("_kLDAssetTypeLanguageIdentificationModel") = CFSTR("LanguageIdentification"); // CLSS-g5
const CFStringRef stub_s0010 __asm__("_kLDAssetTypeLanguageModel") = CFSTR("LanguageModel"); // CLSS-g5
const CFStringRef stub_s0011 __asm__("_kLDAssetTypeLemmatizer") = CFSTR("Lemmatizer"); // CLSS-g5
const CFStringRef stub_s0012 __asm__("_kLDAssetTypeLexicon") = CFSTR("Lexicon"); // CLSS-g5
const CFStringRef stub_s0013 __asm__("_kLDAssetTypeMorphemeLexicon") = CFSTR("MorphemeLexicon"); // CLSS-g5
const CFStringRef stub_s0014 __asm__("_kLDAssetTypeMorphologicalAnalyzer") = CFSTR("Morphology"); // CLSS-g5
const CFStringRef stub_s0015 __asm__("_kLDAssetTypeMultilingualLanguageModel") = CFSTR("MultilingualLanguageModel"); // CLSS-g5
const CFStringRef stub_s0016 __asm__("_kLDAssetTypeMultilingualModel") = CFSTR("Multilingual"); // CLSS-g5
const CFStringRef stub_s0017 __asm__("_kLDAssetTypeMultilingualTransliteration") = CFSTR("MultilingualTransliteration"); // CLSS-g5
const CFStringRef stub_s0018 __asm__("_kLDAssetTypeNaturalLanguageSearchModel") = CFSTR("Search"); // CLSS-g5
const CFStringRef stub_s0019 __asm__("_kLDAssetTypePOSTaggingModel") = CFSTR("Tagging"); // CLSS-g5
const CFStringRef stub_s0020 __asm__("_kLDAssetTypePersonExtractionBERTClassifier") = CFSTR("PersonExtractionBERTClassifier"); // CLSS-g5
const CFStringRef stub_s0021 __asm__("_kLDAssetTypePolarityModel") = CFSTR("Polarity"); // CLSS-g5
const CFStringRef stub_s0022 __asm__("_kLDAssetTypeProactiveGrammar") = CFSTR("ProactiveGrammarFST"); // CLSS-g5
const CFStringRef stub_s0023 __asm__("_kLDAssetTypeProactiveStatementGrammar") = CFSTR("ProactiveStatementGrammarFST"); // CLSS-g5
const CFStringRef stub_s0024 __asm__("_kLDAssetTypeQueryParserModel") = CFSTR("QueryParser"); // CLSS-g5
const CFStringRef stub_s0025 __asm__("_kLDAssetTypeSearchQueryLanguageModel") = CFSTR("SearchQueryLanguageModel"); // CLSS-g5
const CFStringRef stub_s0026 __asm__("_kLDAssetTypeSiriLanguageModel") = CFSTR("SiriLanguageModel"); // CLSS-g5
const CFStringRef stub_s0027 __asm__("_kLDAssetTypeSiriLexicon") = CFSTR("SiriLexicon"); // CLSS-g5
const CFStringRef stub_s0028 __asm__("_kLDAssetTypeSiriLexiconDelta") = CFSTR("SiriLexiconDelta"); // CLSS-g5
const CFStringRef stub_s0029 __asm__("_kLDAssetTypeSiriMorphemeLexicon") = CFSTR("SiriMorphemeLexicon"); // CLSS-g5
const CFStringRef stub_s0030 __asm__("_kLDAssetTypeSiriMultilingualLanguageModel") = CFSTR("SiriMultilingualLanguageModel"); // CLSS-g5
const CFStringRef stub_s0031 __asm__("_kLDAssetTypeSpellcheckerData") = CFSTR("Spelling"); // CLSS-g5
const CFStringRef stub_s0032 __asm__("_kLDAssetTypeTokenizationModel") = CFSTR("Tokenization"); // CLSS-g5
const CFStringRef stub_s0033 __asm__("_kLDAssetTypeTransliterationLexicon") = CFSTR("TransliterationLexicon"); // CLSS-g5
const CFStringRef stub_s0034 __asm__("_kLDAssetTypeTransliterationModel") = CFSTR("Transliteration"); // CLSS-g5
