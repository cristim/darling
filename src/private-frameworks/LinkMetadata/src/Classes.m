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

@interface LNAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAction)
@interface LNActionConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfiguration)
@interface LNActionConfigurationCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationCondition)
@interface LNActionConfigurationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationContext)
@interface LNActionConfigurationSwitch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationSwitch)
@interface LNActionConfigurationSwitchCase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationSwitchCase)
@interface LNActionConfigurationWhen : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConfigurationWhen)
@interface LNActionConstraint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionConstraint)
@interface LNActionDeprecationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDeprecationMetadata)
@interface LNActionDescriptionIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionIcon)
@interface LNActionDescriptionIconImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionIconImage)
@interface LNActionDescriptionIconNamed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionIconNamed)
@interface LNActionDescriptionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionDescriptionMetadata)
@interface LNActionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionMetadata)
@interface LNActionParameterMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionParameterMetadata)
@interface LNActionPrediction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionPrediction)
@interface LNActionSideEffect : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionSideEffect)
@interface LNActionSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionSummary)
@interface LNActionSummaryString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNActionSummaryString)
@interface LNAlternativeValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAlternativeValueType)
@interface LNAnyAppValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAnyAppValueType)
@interface LNAnyEntityType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAnyEntityType)
@interface LNAppShortcutNegativePhrase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAppShortcutNegativePhrase)
@interface LNAppShortcutOptionsCollectionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAppShortcutOptionsCollectionMetadata)
@interface LNAppShortcutParameterPresentationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAppShortcutParameterPresentationMetadata)
@interface LNApplicationActionsMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNApplicationActionsMetadata)
@interface LNArrayValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNArrayValueType)
@interface LNAssistantAppEntityMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantAppEntityMetadata)
@interface LNAssistantDefinedSchemaConformance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantDefinedSchemaConformance)
@interface LNAssistantDefinedSchemaValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantDefinedSchemaValueType)
@interface LNAssistantIntentMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantIntentMetadata)
@interface LNAssistantIntentNegativePhrases : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantIntentNegativePhrases)
@interface LNAssistantSuggestionPhrase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantSuggestionPhrase)
@interface LNAssistantSuggestionPhraseMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantSuggestionPhraseMetadata)
@interface LNAssistantSuggestionPhraseParameterMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantSuggestionPhraseParameterMetadata)
@interface LNAssistantSuggestionPhraseQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAssistantSuggestionPhraseQuery)
@interface LNAsyncSequenceReference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAsyncSequenceReference)
@interface LNAsyncSequenceValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAsyncSequenceValueType)
@interface LNAutoShortcutMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAutoShortcutMetadata)
@interface LNAvailabilityAnnotation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNAvailabilityAnnotation)
@interface LNBasicDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNBasicDialog)
@interface LNBuiltInValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNBuiltInValueType)
@interface LNBundleActionsMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNBundleActionsMetadata)
@interface LNBundleMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNBundleMetadata)
@interface LNBundleMetadataGeneratorDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNBundleMetadataGeneratorDescription)
@interface LNCATDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNCATDialog)
@interface LNCodableValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNCodableValue)
@interface LNCodableValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNCodableValueType)
@interface LNComparisonPropertyQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNComparisonPropertyQuery)
@interface LNCompoundPropertyQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNCompoundPropertyQuery)
@interface LNConditionallyEnabledSystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNConditionallyEnabledSystemProtocolMetadata)
@interface LNContentType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNContentType)
@interface LNContentTypeMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNContentTypeMetadata)
@interface LNDaemonRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNDaemonRecord)
@interface LNDeferredLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNDeferredLocalizedString)
@interface LNDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNDialog)
@interface LNDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNDisplayRepresentation)
@interface LNEffectiveBundleIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEffectiveBundleIdentifier)
@interface LNEmptySystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEmptySystemProtocolMetadata)
@interface LNEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntity)
@interface LNEntityIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntityIdentifier)
@interface LNEntityIdentifierValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntityIdentifierValueType)
@interface LNEntityMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntityMetadata)
@interface LNEntityUpdatingSystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntityUpdatingSystemProtocolMetadata)
@interface LNEntityUpdatingTrait : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntityUpdatingTrait)
@interface LNEntityValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEntityValueType)
@interface LNEnumCaseMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEnumCaseMetadata)
@interface LNEnumMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNEnumMetadata)
@interface LNExamplePhraseDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNExamplePhraseDescription)
@interface LNFoundationValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNFoundationValueType)
@interface LNFullyQualifiedActionIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNFullyQualifiedActionIdentifier)
@interface LNISIconImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNISIconImage)
@interface LNImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNImage)
@interface LNIntentCollectionSize : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNIntentCollectionSize)
@interface LNIntentsValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNIntentsValueType)
@interface LNLinkEnumerationValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNLinkEnumerationValueType)
@interface LNLocalizedStringResourceDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNLocalizedStringResourceDialog)
@interface LNMeasurementValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNMeasurementValueType)
@interface LNMessageConversation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNMessageConversation)
@interface LNNLGDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNNLGDialog)
@interface LNNLGRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNNLGRepresentation)
@interface LNNullValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNNullValueType)
@interface LNPackageMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPackageMetadata)
@interface LNParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNParameter)
@interface LNParameterConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNParameterConfiguration)
@interface LNPersistentFileIdentifiableEntitySystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPersistentFileIdentifiableEntitySystemProtocolMetadata)
@interface LNPhotoItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPhotoItem)
@interface LNPhotoItemCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPhotoItemCollection)
@interface LNPlayVideoSystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPlayVideoSystemProtocolMetadata)
@interface LNPrimitiveValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPrimitiveValueType)
@interface LNProperty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNProperty)
@interface LNPropertyMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPropertyMetadata)
@interface LNPropertyQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPropertyQuery)
@interface LNPropertyUpdaterSystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNPropertyUpdaterSystemProtocolMetadata)
@interface LNQueryMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNQueryMetadata)
@interface LNQueryParameterComparatorMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNQueryParameterComparatorMetadata)
@interface LNQueryParameterMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNQueryParameterMetadata)
@interface LNQueryParametersValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNQueryParametersValueType)
@interface LNQuerySortingOptionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNQuerySortingOptionMetadata)
@interface LNRecurrenceRuleBridge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNRecurrenceRuleBridge)
@interface LNRequiredCapabilityMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNRequiredCapabilityMetadata)
@interface LNResolvableInputMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNResolvableInputMetadata)
@interface LNSearchCriteriaValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSearchCriteriaValueType)
@interface LNShowInAppStringSearchResultsSystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNShowInAppStringSearchResultsSystemProtocolMetadata)
@interface LNSpeakableString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSpeakableString)
@interface LNSpeakableStringDialog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSpeakableStringDialog)
@interface LNStaticDeferredLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNStaticDeferredLocalizedString)
@interface LNStringSearchCriteria : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNStringSearchCriteria)
@interface LNStructuredDataRepresentableTypeSystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNStructuredDataRepresentableTypeSystemProtocolMetadata)
@interface LNSymbolConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSymbolConfiguration)
@interface LNSymbolImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSymbolImage)
@interface LNSymbolImageColorSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSymbolImageColorSpecification)
@interface LNSymbolImageColorization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSymbolImageColorization)
@interface LNSymbolImageConfigurationSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSymbolImageConfigurationSpecification)
@interface LNSystemEntityProtocol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSystemEntityProtocol)
@interface LNSystemEntityValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSystemEntityValueType)
@interface LNSystemNamedColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSystemNamedColor)
@interface LNSystemProtocol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSystemProtocol)
@interface LNSystemProtocolParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNSystemProtocolParameter)
@interface LNTargetMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNTargetMetadata)
@interface LNTargetMetadataCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNTargetMetadataCondition)
@interface LNTraitInjectedSystemProtocol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNTraitInjectedSystemProtocol)
@interface LNTypeDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNTypeDisplayRepresentation)
@interface LNUIPluginModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNUIPluginModel)
@interface LNUpdatableEntitySystemProtocolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNUpdatableEntitySystemProtocolMetadata)
@interface LNValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNValue)
@interface LNValueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNValueType)
@interface LNVisibilityMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(LNVisibilityMetadata)
@interface _TtC12LinkMetadata15FrameworkRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12LinkMetadata15FrameworkRecord)
@interface _TtC12LinkMetadata18SchemaLocalization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12LinkMetadata18SchemaLocalization)
@interface swift_DaemonRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(swift_DaemonRecord)
