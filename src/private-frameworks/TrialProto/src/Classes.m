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

@interface TRIPBMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBMessage)
@interface TRIAsset : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIAsset)
@interface TRIAssignment : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIAssignment)
@interface TRIBackgroundMLTaskAssignmentLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIBackgroundMLTaskAssignmentLanguage)
@interface TRIClientExperiment : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIClientExperiment)
@interface TRIClientFactorPack : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIClientFactorPack)
@interface TRIClientRollout : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIClientRollout)
@interface TRIClientSelectedNamespace : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIClientSelectedNamespace)
@interface TRIClientTreatment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClientTreatment)
@interface TRICloudKitSupport : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRICloudKitSupport)
@interface TRICoreMLAssignmentLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRICoreMLAssignmentLanguage)
@interface TRIPBRootObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBRootObject)
@interface TRICoreMlassignmentRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRICoreMlassignmentRoot)
@interface TRICounterfactualLogging : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRICounterfactualLogging)
@interface TRICovariate : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRICovariate)
@interface TRICustomPredicate : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRICustomPredicate)
@interface TRICustomTargetingPredicateLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRICustomTargetingPredicateLanguage)
@interface TRIDenormalizedEvent : NSObject {
	id _metrics;
	id _mlruntimeDimensions;
	id _subject;
	id _systemDimensions;
	id _treatments;
	id _trialSystemTelemetry;
	id _userDimensions;
}
@end
STUBGEN_CLASS_IMPL(TRIDenormalizedEvent)
@interface TRIDeploymentRule : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIDeploymentRule)
@interface TRIEncryptedMessage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIEncryptedMessage)
@interface TRIExperimentRollbackPushNotification : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentRollbackPushNotification)
@interface TRIExperimentUpdatePushNotification : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentUpdatePushNotification)
@interface TRIFactor : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIFactor)
@interface TRIFactorLevel : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIFactorLevel)
@interface TRIFactorLevels : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIFactorLevels)
@interface TRIFactors : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIFactors)
@interface TRIFile : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIFile)
@interface TRIGroupedPredicate : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIGroupedPredicate)
@interface TRILevel : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRILevel)
@interface TRILogContext : NSObject {
	id _deviceLogTime;
	id _deviceTrackingTime;
	id _has;
	id _processEventIndex;
	id _projectId;
	id _trackingId;
}
@end
STUBGEN_CLASS_IMPL(TRILogContext)
@interface TRILogEvent : NSObject {
	id _context;
	id _denormalizedEvent;
	id _logEventId;
}
@end
STUBGEN_CLASS_IMPL(TRILogEvent)
@interface TRILogNamespace : NSObject {
	id _has;
	id _hashData;
	id _hashIncludesDefaults;
	id _latestRolloutId;
	id _name;
	id _rolloutCount;
}
@end
STUBGEN_CLASS_IMPL(TRILogNamespace)
@interface TRILogTime : NSObject {
	id _has;
	id _minutesDstOffset;
	id _secondsFromUtc;
	id _secondsSince1970;
}
@end
STUBGEN_CLASS_IMPL(TRILogTime)
@interface TRILogTreatment : NSObject {
	id _deploymentId;
	id _experimentId;
	id _has;
	id _namespaceIds;
	id _namespaceNames;
	id _namespaces;
	id _treatmentId;
}
@end
STUBGEN_CLASS_IMPL(TRILogTreatment)
@interface TRILowLevelExperimentConfiguration : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRILowLevelExperimentConfiguration)
@interface TRIMLRuntimeDimensions : NSObject {
	id _crashPrefixHash;
	id _pluginId;
	id _underlyingDomainCode;
}
@end
STUBGEN_CLASS_IMPL(TRIMLRuntimeDimensions)
@interface TRIMLRuntimeEvaluation : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIMLRuntimeEvaluation)
@interface TRIMLRuntimeSchedulingPolicy : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIMLRuntimeSchedulingPolicy)
@interface TRIMetric : NSObject {
	id _categoricalValue;
	id _doubleValue;
	id _has;
	id _integerValue;
	id _name;
	id _userDefinedValue;
}
@end
STUBGEN_CLASS_IMPL(TRIMetric)
@interface TRIMlruntimeEvaluationRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIMlruntimeEvaluationRoot)
@interface TRIMobileAssetReference : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIMobileAssetReference)
@interface TRINSExpressionAssignmentLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRINSExpressionAssignmentLanguage)
@interface TRINamespace : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRINamespace)
@interface TRINamespaces : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaces)
@interface TRINotificationProcessingPolicy : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRINotificationProcessingPolicy)
@interface TRIPBAny : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBAny)
@interface TRIPBAnyRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBAnyRoot)
@interface TRIPBApi : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBApi)
@interface TRIPBApiRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBApiRoot)
@interface TRIPBAutocreatedArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBAutocreatedArray)
@interface TRIPBAutocreatedDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBAutocreatedDictionary)
@interface TRIPBBoolArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolArray)
@interface TRIPBBoolBoolDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolBoolDictionary)
@interface TRIPBBoolDoubleDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolDoubleDictionary)
@interface TRIPBBoolEnumDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolEnumDictionary)
@interface TRIPBBoolFloatDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolFloatDictionary)
@interface TRIPBBoolInt32Dictionary : NSObject {
