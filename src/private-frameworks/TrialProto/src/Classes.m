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
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolInt32Dictionary)
@interface TRIPBBoolInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolInt64Dictionary)
@interface TRIPBBoolObjectDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolObjectDictionary)
@interface TRIPBBoolUInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolUInt32Dictionary)
@interface TRIPBBoolUInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolUInt64Dictionary)
@interface TRIPBBoolValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBoolValue)
@interface TRIPBBytesValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBBytesValue)
@interface TRIPBCodedInputStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBCodedInputStream)
@interface TRIPBCodedOutputStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBCodedOutputStream)
@interface TRIPBDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDescriptor)
@interface TRIPBDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDescriptorProto)
@interface TRIPBDescriptorProto_ExtensionRange : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDescriptorProto_ExtensionRange)
@interface TRIPBDescriptorProto_ReservedRange : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDescriptorProto_ReservedRange)
@interface TRIPBDescriptorRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDescriptorRoot)
@interface TRIPBDoubleArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDoubleArray)
@interface TRIPBDoubleValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDoubleValue)
@interface TRIPBDuration : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDuration)
@interface TRIPBDurationRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBDurationRoot)
@interface TRIPBEmpty : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEmpty)
@interface TRIPBEmptyRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEmptyRoot)
@interface TRIPBEnum : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnum)
@interface TRIPBEnumArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumArray)
@interface TRIPBEnumDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumDescriptor)
@interface TRIPBEnumDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumDescriptorProto)
@interface TRIPBEnumDescriptorProto_EnumReservedRange : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumDescriptorProto_EnumReservedRange)
@interface TRIPBEnumOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumOptions)
@interface TRIPBEnumValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumValue)
@interface TRIPBEnumValueDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumValueDescriptorProto)
@interface TRIPBEnumValueOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBEnumValueOptions)
@interface TRIPBExtensionDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBExtensionDescriptor)
@interface TRIPBExtensionRangeOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBExtensionRangeOptions)
@interface TRIPBExtensionRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBExtensionRegistry)
@interface TRIPBField : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBField)
@interface TRIPBFieldDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFieldDescriptor)
@interface TRIPBFieldDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFieldDescriptorProto)
@interface TRIPBFieldMask : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFieldMask)
@interface TRIPBFieldMaskRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFieldMaskRoot)
@interface TRIPBFieldOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFieldOptions)
@interface TRIPBFileDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFileDescriptor)
@interface TRIPBFileDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFileDescriptorProto)
@interface TRIPBFileDescriptorSet : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFileDescriptorSet)
@interface TRIPBFileOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFileOptions)
@interface TRIPBFloatArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFloatArray)
@interface TRIPBFloatValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBFloatValue)
@interface TRIPBGeneratedCodeInfo : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBGeneratedCodeInfo)
@interface TRIPBGeneratedCodeInfo_Annotation : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBGeneratedCodeInfo_Annotation)
@interface TRIPBInt32Array : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32Array)
@interface TRIPBInt32BoolDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32BoolDictionary)
@interface TRIPBInt32DoubleDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32DoubleDictionary)
@interface TRIPBInt32EnumDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32EnumDictionary)
@interface TRIPBInt32FloatDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32FloatDictionary)
@interface TRIPBInt32Int32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32Int32Dictionary)
@interface TRIPBInt32Int64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32Int64Dictionary)
@interface TRIPBInt32ObjectDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32ObjectDictionary)
@interface TRIPBInt32UInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32UInt32Dictionary)
@interface TRIPBInt32UInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32UInt64Dictionary)
@interface TRIPBInt32Value : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt32Value)
@interface TRIPBInt64Array : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64Array)
@interface TRIPBInt64BoolDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64BoolDictionary)
@interface TRIPBInt64DoubleDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64DoubleDictionary)
@interface TRIPBInt64EnumDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64EnumDictionary)
@interface TRIPBInt64FloatDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64FloatDictionary)
@interface TRIPBInt64Int32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64Int32Dictionary)
@interface TRIPBInt64Int64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64Int64Dictionary)
@interface TRIPBInt64ObjectDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64ObjectDictionary)
@interface TRIPBInt64UInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64UInt32Dictionary)
@interface TRIPBInt64UInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64UInt64Dictionary)
@interface TRIPBInt64Value : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBInt64Value)
@interface TRIPBListValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBListValue)
@interface TRIPBMessageOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBMessageOptions)
@interface TRIPBMethod : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBMethod)
@interface TRIPBMethodDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBMethodDescriptorProto)
@interface TRIPBMethodOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBMethodOptions)
@interface TRIPBMixin : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBMixin)
@interface TRIPBOneofDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBOneofDescriptor)
@interface TRIPBOneofDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBOneofDescriptorProto)
@interface TRIPBOneofOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBOneofOptions)
@interface TRIPBOption : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBOption)
@interface TRIPBServiceDescriptorProto : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBServiceDescriptorProto)
@interface TRIPBServiceOptions : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBServiceOptions)
@interface TRIPBSourceCodeInfo : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBSourceCodeInfo)
@interface TRIPBSourceCodeInfo_Location : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBSourceCodeInfo_Location)
@interface TRIPBSourceContext : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBSourceContext)
@interface TRIPBSourceContextRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBSourceContextRoot)
@interface TRIPBStringBoolDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringBoolDictionary)
@interface TRIPBStringDoubleDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringDoubleDictionary)
@interface TRIPBStringEnumDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringEnumDictionary)
@interface TRIPBStringFloatDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringFloatDictionary)
@interface TRIPBStringInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringInt32Dictionary)
@interface TRIPBStringInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringInt64Dictionary)
@interface TRIPBStringUInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringUInt32Dictionary)
@interface TRIPBStringUInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringUInt64Dictionary)
@interface TRIPBStringValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStringValue)
@interface TRIPBStruct : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStruct)
@interface TRIPBStructRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBStructRoot)
@interface TRIPBTimestamp : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBTimestamp)
@interface TRIPBTimestampRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBTimestampRoot)
@interface TRIPBType : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBType)
@interface TRIPBTypeRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBTypeRoot)
@interface TRIPBUInt32Array : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32Array)
@interface TRIPBUInt32BoolDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32BoolDictionary)
@interface TRIPBUInt32DoubleDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32DoubleDictionary)
@interface TRIPBUInt32EnumDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32EnumDictionary)
@interface TRIPBUInt32FloatDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32FloatDictionary)
@interface TRIPBUInt32Int32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32Int32Dictionary)
@interface TRIPBUInt32Int64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32Int64Dictionary)
@interface TRIPBUInt32ObjectDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32ObjectDictionary)
@interface TRIPBUInt32UInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32UInt32Dictionary)
@interface TRIPBUInt32UInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32UInt64Dictionary)
@interface TRIPBUInt32Value : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt32Value)
@interface TRIPBUInt64Array : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64Array)
@interface TRIPBUInt64BoolDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64BoolDictionary)
@interface TRIPBUInt64DoubleDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64DoubleDictionary)
@interface TRIPBUInt64EnumDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64EnumDictionary)
@interface TRIPBUInt64FloatDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64FloatDictionary)
@interface TRIPBUInt64Int32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64Int32Dictionary)
@interface TRIPBUInt64Int64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64Int64Dictionary)
@interface TRIPBUInt64ObjectDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64ObjectDictionary)
@interface TRIPBUInt64UInt32Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64UInt32Dictionary)
@interface TRIPBUInt64UInt64Dictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64UInt64Dictionary)
@interface TRIPBUInt64Value : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUInt64Value)
@interface TRIPBUninterpretedOption : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUninterpretedOption)
@interface TRIPBUninterpretedOption_NamePart : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUninterpretedOption_NamePart)
@interface TRIPBUnknownField : NSObject {
	id mutableFixed32List_;
	id mutableFixed64List_;
	id mutableGroupList_;
	id mutableLengthDelimitedList_;
	id mutableVarintList_;
	id number_;
}
@end
STUBGEN_CLASS_IMPL(TRIPBUnknownField)
@interface TRIPBUnknownFieldSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBUnknownFieldSet)
@interface TRIPBValue : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPBValue)
@interface TRIPBWrappersRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPBWrappersRoot)
@interface TRIPlanOutAssignmentLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPlanOutAssignmentLanguage)
@interface TRIPlanOutAssignmentRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPlanOutAssignmentRoot)
@interface TRIPopulation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPopulation)
@interface TRIPredicate : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPredicate)
@interface TRIPredicateExpression : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPredicateExpression)
@interface TRIProject : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIProject)
@interface TRIProvisionalFactorpackMetadata : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIProvisionalFactorpackMetadata)
@interface TRIPushNotification : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIPushNotification)
@interface TRIRolloutAssignment : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutAssignment)
@interface TRIRolloutAssignmentLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutAssignmentLanguage)
@interface TRIRolloutAssignmentLanguage_ExplicitBuckets : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutAssignmentLanguage_ExplicitBuckets)
@interface TRIRolloutDeploymentPushNotification : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutDeploymentPushNotification)
@interface TRISubject : NSObject {
	id _deviceId;
}
@end
STUBGEN_CLASS_IMPL(TRISubject)
@interface TRISystemDimensions : NSObject {
	id _aneVersion;
	id _appleIntelligenceState;
	id _carrierBundleIdentifier;
	id _carrierCountryIsoCode;
	id _deviceClass;
	id _experimentOptOutStatus;
	id _has;
	id _isAutomatedTestDevice;
	id _isBetaUser;
	id _isInternalBuild;
	id _osBuild;
	id _targetedPopulation;
	id _userKeyboardEnabledInputModeIdentifiers;
	id _userSettingsBcp47DeviceLocale;
	id _userSettingsLanguageCode;
	id _userSettingsRegionCode;
	id _versionTag;
}
@end
STUBGEN_CLASS_IMPL(TRISystemDimensions)
@interface TRITrialAssetPurgeFields : NSObject {
	id _has;
	id _purgeabilityLevel;
}
@end
STUBGEN_CLASS_IMPL(TRITrialAssetPurgeFields)
@interface TRITrialCloudKitContainerOriginFields : NSObject {
	id _ckContainer;
	id _ckEnvironment;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TRITrialCloudKitContainerOriginFields)
@interface TRITrialDownloadSettingsFields : NSObject {
	id _allowAnyNetworking;
	id _allowBattery;
	id _discretionaryBehavior;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TRITrialDownloadSettingsFields)
@interface TRITrialDownloadStatusFields : NSObject {
	id _has;
	id _status;
}
@end
STUBGEN_CLASS_IMPL(TRITrialDownloadStatusFields)
@interface TRITrialExperimentFields : NSObject {
	id _clientExperimentId;
	id _clientTreatmentId;
}
@end
STUBGEN_CLASS_IMPL(TRITrialExperimentFields)
@interface TRITrialFactorFields : NSObject {
	id _clientFactorPackId;
	id _namespaceName;
}
@end
STUBGEN_CLASS_IMPL(TRITrialFactorFields)
@interface TRITrialMobileAssetOriginFields : NSObject {
	id _has;
	id _isMobileAsset;
}
@end
STUBGEN_CLASS_IMPL(TRITrialMobileAssetOriginFields)
@interface TRITrialOnDemandFactorFields : NSObject {
	id _factorName;
	id _namespaceName;
}
@end
STUBGEN_CLASS_IMPL(TRITrialOnDemandFactorFields)
@interface TRITrialRolloutFields : NSObject {
	id _clientFactorPackSetId;
	id _clientRampId;
	id _clientRolloutId;
	id _clientTargetingRuleGroupOrdinal;
	id _has;
}
@end
STUBGEN_CLASS_IMPL(TRITrialRolloutFields)
@interface TRITrialSystemTelemetry : NSObject {
	id _assetPurgeFields;
	id _clientDeploymentEnv;
	id _clientDeploymentId;
	id _clientProjectId;
	id _clientTeamId;
	id _containerOriginFields;
	id _downloadSettingsFields;
	id _downloadStatusFields;
	id _experimentFields;
	id _factorFields;
	id _has;
	id _mobileAssetOriginFields;
	id _onDemandFactorFields;
	id _prevBcp47DeviceLocale;
	id _prevCarrierBundleIdentifier;
	id _prevCarrierCountryIsoCode;
	id _prevExperimentOptOutStatus;
	id _prevLanguageCode;
	id _prevOsBuild;
	id _prevRegionCode;
	id _rolloutFields;
	id _trialdTaskName;
}
@end
STUBGEN_CLASS_IMPL(TRITrialSystemTelemetry)
@interface TRITriassignmentRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriassignmentRoot)
@interface TRITriclientExperimentRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriclientExperimentRoot)
@interface TRITriclientFactorPackRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriclientFactorPackRoot)
@interface TRITriclientRolloutRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriclientRolloutRoot)
@interface TRITricloudKitEncryptionRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITricloudKitEncryptionRoot)
@interface TRITricloudKitSupportRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITricloudKitSupportRoot)
@interface TRITricounterfactualLoggingRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITricounterfactualLoggingRoot)
@interface TRITrideploymentEnvironmentRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITrideploymentEnvironmentRoot)
@interface TRITrifactorRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITrifactorRoot)
@interface TRITrifactorTypesRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITrifactorTypesRoot)
@interface TRITrinamespaceRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITrinamespaceRoot)
@interface TRITriprojectIdRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriprojectIdRoot)
@interface TRITriprovisionalFactorPackMetadataRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriprovisionalFactorPackMetadataRoot)
@interface TRITripushNotificationRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRITripushNotificationRoot)
@interface TRIUIAssignment : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIUIAssignment)
@interface TRIUIAssignmentLanguage : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIUIAssignmentLanguage)
@interface TRIUIAssignment_ExplicitBuckets : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIUIAssignment_ExplicitBuckets)
@interface TRIUiassignmentRoot : TRIPBRootObject {
}
@end
STUBGEN_CLASS_IMPL(TRIUiassignmentRoot)
@interface TRIUserDimension : NSObject {
	id _name;
	id _value;
}
@end
STUBGEN_CLASS_IMPL(TRIUserDimension)
@interface TRIWKMS : TRIPBMessage {
}
@end
STUBGEN_CLASS_IMPL(TRIWKMS)
