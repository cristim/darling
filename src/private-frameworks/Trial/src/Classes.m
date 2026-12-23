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

@interface TRIActiveExperimentsSysdiagnoseProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIActiveExperimentsSysdiagnoseProvider)
@interface TRIActiveFactorProvidersParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIActiveFactorProvidersParser)
@interface TRIActiveFactorProvidersParserGuardedData : NSObject {
	id hasIssuedWarnings;
	id overrideFactorPackDeploymentMap;
	id plplistGlobal;
	id plplistLocal;
	id targetedExperimentFactorPackDeploymentMap;
	id targetedRolloutDeploymentMap;
}
@end
STUBGEN_CLASS_IMPL(TRIActiveFactorProvidersParserGuardedData)
@interface TRIActiveRolloutsSysdiagnoseProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIActiveRolloutsSysdiagnoseProvider)
@interface TRIAllocationStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatus)
@interface TRIAllocationStatusCursor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatusCursor)
@interface TRIAllocationStatusDefaultProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatusDefaultProvider)
@interface TRIAllocationStatusProviderGuardedData : NSObject {
	id callbackTokens;
}
@end
STUBGEN_CLASS_IMPL(TRIAllocationStatusProviderGuardedData)
@interface TRIAppContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAppContainer)
@interface TRIAssetIdFactorName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIAssetIdFactorName)
@interface TRIBlockBasedSysdiagnoseInfoProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIBlockBasedSysdiagnoseInfoProvider)
@interface TRICCommandRunner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRICCommandRunner)
@interface TRICEnvironmentManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRICEnvironmentManager)
@interface TRICPrinter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRICPrinter)
@interface TRIClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClient)
@interface TRIClientFactorPackStreamingParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClientFactorPackStreamingParser)
@interface TRIClientFactorPackStreamingWriter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClientFactorPackStreamingWriter)
@interface TRIClientGuardedData : NSObject {
	id excessiveStaleFactorUsageTimer;
	id isLazyInitComplete;
	id namespaceCallbacks;
	id namespaceUpdateHandlerTokens;
	id trackingId;
}
@end
STUBGEN_CLASS_IMPL(TRIClientGuardedData)
@interface TRIClientNamespaceMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClientNamespaceMetadata)
@interface TRIClientNamespaceMetadataStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIClientNamespaceMetadataStorage)
@interface TRIDefaultFactorProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIDefaultFactorProvider)
@interface TRIDefaultFactorProviderGuardedData : NSObject {
	id containerIds;
	id factorProviders;
	id namespaceResolver;
}
@end
STUBGEN_CLASS_IMPL(TRIDefaultFactorProviderGuardedData)
@interface TRIDownloadNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIDownloadNotification)
@interface TRIDownloadOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIDownloadOptions)
@interface TRIEntitlement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIEntitlement)
@interface TRIExcessiveStaleFactorsUsageTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIExcessiveStaleFactorsUsageTimer)
@interface TRIExcessiveStaleFactorsUsageTimerGuardedData : NSObject {
	id excessiveStaleFactorsUsageTimer;
}
@end
STUBGEN_CLASS_IMPL(TRIExcessiveStaleFactorsUsageTimerGuardedData)
@interface TRIExperimentAllocationStatus : TRIAllocationStatus {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentAllocationStatus)
@interface TRIExperimentDeployment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentDeployment)
@interface TRIFactorsState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFactorsState)
@interface TRIExperimentFactorsState : TRIFactorsState {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentFactorsState)
@interface TRIExperimentHistoryRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentHistoryRecord)
@interface TRIExperimentHistorySysdiagnoseProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentHistorySysdiagnoseProvider)
@interface TRIExperimentIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIExperimentIdentifiers)
@interface TRIFBBoxedBool : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBBoxedBool)
@interface TRIFBBoxedDouble : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBBoxedDouble)
@interface TRIFBBoxedInt64 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBBoxedInt64)
@interface TRIFBCloudKitAssetRecordAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBCloudKitAssetRecordAsset)
@interface TRIFBCloudKitAssetRecordAssetBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBCloudKitAssetRecordAssetBuilder)
@interface TRIFBCloudKitAssetRecordAssetChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBCloudKitAssetRecordAssetChanges)
@interface TRIFBCloudKitTreatmentRecordAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBCloudKitTreatmentRecordAsset)
@interface TRIFBCloudKitTreatmentRecordAssetBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBCloudKitTreatmentRecordAssetBuilder)
@interface TRIFBCloudKitTreatmentRecordAssetChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBCloudKitTreatmentRecordAssetChanges)
@interface TRIFBFactorLevel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFactorLevel)
@interface TRIFBFactorLevelBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFactorLevelBuilder)
@interface TRIFBFactorLevelChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFactorLevelChanges)
@interface TRIFBFactorMetadataKeyValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFactorMetadataKeyValue)
@interface TRIFBFactorMetadataKeyValueBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFactorMetadataKeyValueBuilder)
@interface TRIFBFactorMetadataKeyValueChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFactorMetadataKeyValueChanges)
@interface TRIFBFastFactorLevels : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFastFactorLevels)
@interface TRIFBFastFactorLevelsBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFastFactorLevelsBuilder)
@interface TRIFBFastFactorLevelsChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBFastFactorLevelsChanges)
@interface TRIFBImmutableBoxedBool : TRIFBBoxedBool {
}
@end
STUBGEN_CLASS_IMPL(TRIFBImmutableBoxedBool)
@interface TRIFBImmutableBoxedDouble : TRIFBBoxedDouble {
}
@end
STUBGEN_CLASS_IMPL(TRIFBImmutableBoxedDouble)
@interface TRIFBImmutableBoxedInt64 : TRIFBBoxedInt64 {
}
@end
STUBGEN_CLASS_IMPL(TRIFBImmutableBoxedInt64)
@interface TRIFBMobileAssetReference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBMobileAssetReference)
@interface TRIFBMobileAssetReferenceBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBMobileAssetReferenceBuilder)
@interface TRIFBMobileAssetReferenceChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBMobileAssetReferenceChanges)
@interface TRIFBMutableBoxedBool : TRIFBBoxedBool {
}
@end
STUBGEN_CLASS_IMPL(TRIFBMutableBoxedBool)
@interface TRIFBMutableBoxedDouble : TRIFBBoxedDouble {
}
@end
STUBGEN_CLASS_IMPL(TRIFBMutableBoxedDouble)
@interface TRIFBMutableBoxedInt64 : TRIFBBoxedInt64 {
}
@end
STUBGEN_CLASS_IMPL(TRIFBMutableBoxedInt64)
@interface TRIFBTrialManagedAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBTrialManagedAsset)
@interface TRIFBTrialManagedAssetBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBTrialManagedAssetBuilder)
@interface TRIFBTrialManagedAssetChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFBTrialManagedAssetChanges)
@interface TRIFPNamespaceFactorProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFPNamespaceFactorProvider)
@interface TRIFactorDownloadValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFactorDownloadValidator)
@interface TRIFactorProviderIdent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFactorProviderIdent)
@interface TRIFactorsStateExperimentIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFactorsStateExperimentIdentifiers)
@interface TRIFileBackedMutableStringArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFileBackedMutableStringArray)
@interface TRIFileLock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFileLock)
@interface TRIFlatbufferUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFlatbufferUtils)
@interface TRIFullMAAssetId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIFullMAAssetId)
@interface TRILevelChecked : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRILevelChecked)
@interface TRILockedFactorPackSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRILockedFactorPackSet)
@interface TRILogTreatmentReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRILogTreatmentReader)
@interface TRIMASpecVer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIMASpecVer)
@interface TRIMisc : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIMisc)
@interface TRINaiveFactorLevelCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINaiveFactorLevelCache)
@interface TRINamespaceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceDescriptor)
@interface TRINamespaceFactorProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceFactorProvider)
@interface TRINamespaceFactorProviderChain : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceFactorProviderChain)
@interface TRINamespaceOptionalParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceOptionalParams)
@interface TRINamespaceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceRecord)
@interface TRINamespaceResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceResolver)
@interface TRINamespaceStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceStatus)
@interface TRINamespaceStatusProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceStatusProvider)
@interface TRINamespaceUpdateNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINamespaceUpdateNotification)
@interface TRINotificationCallback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINotificationCallback)
@interface TRINotificationState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRINotificationState)
@interface TRIPartialExperimentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPartialExperimentRecord)
@interface TRIPartialRolloutRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPartialRolloutRecord)
@interface TRIPersistedAllocationCommon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedAllocationCommon)
@interface TRIPersistedAllocationStatusCursor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedAllocationStatusCursor)
@interface TRIPersistedExperimentAllocationStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedExperimentAllocationStatus)
@interface TRIPersistedExperimentAllocationStatus_VersionedNamespace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedExperimentAllocationStatus_VersionedNamespace)
@interface TRIPersistedExperimentFactorsState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedExperimentFactorsState)
@interface TRIPersistedFactorsState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedFactorsState)
@interface TRIPersistedNamespaceStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedNamespaceStatus)
@interface TRIPersistedNetworkBehavior : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedNetworkBehavior)
@interface TRIPersistedRolloutAllocationStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedRolloutAllocationStatus)
@interface TRIPersistedRolloutAllocationStatus_NamespaceFactorPack : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPersistedRolloutAllocationStatus_NamespaceFactorPack)
@interface TRIPlaceholderTriallogSysdiagnoseProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPlaceholderTriallogSysdiagnoseProvider)
@interface TRIProcessInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIProcessInfo)
@interface TRIPruningFactorLevelCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPruningFactorLevelCache)
@interface TRIPruningFactorLevelCacheGuardedData : NSObject {
	id loadFactorLevels;
	id prefetchedLevels;
	id requiredLevels;
}
@end
STUBGEN_CLASS_IMPL(TRIPruningFactorLevelCacheGuardedData)
@interface TRIPurgeabilityLevelMapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIPurgeabilityLevelMapper)
@interface TRIReferenceManagedDirReaderLock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIReferenceManagedDirReaderLock)
@interface TRIReferenceManagedDirReaderLockGuardedData : NSObject {
	id fd;
}
@end
STUBGEN_CLASS_IMPL(TRIReferenceManagedDirReaderLockGuardedData)
@interface TRIRolloutAllocationStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutAllocationStatus)
@interface TRIRolloutDeployment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutDeployment)
@interface TRIRolloutHistoryRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutHistoryRecord)
@interface TRIRolloutIdentifiers : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIRolloutIdentifiers)
@interface TRIStandardPaths : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIStandardPaths)
@interface TRIStandardPathsGuardedData : NSObject {
	id homeDirectoriesByUser;
}
@end
STUBGEN_CLASS_IMPL(TRIStandardPathsGuardedData)
@interface TRISubjectProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRISubjectProvider)
@interface TRISubjectProviderGuardedData : NSObject {
	id nextRotationDate;
	id subject;
	id tempDeviceIds;
}
@end
STUBGEN_CLASS_IMPL(TRISubjectProviderGuardedData)
@interface TRISubjectRotationNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRISubjectRotationNotification)
@interface TRISysdiagnoseLogWriter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRISysdiagnoseLogWriter)
@interface TRISysdiagnoseOutputFormatter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRISysdiagnoseOutputFormatter)
@interface TRITrackingId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITrackingId)
@interface TRITreatmentInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITreatmentInfo)
@interface TRITriclientNamespaceMetadataRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITriclientNamespaceMetadataRoot)
@interface TRITripersistedAllocationStatusRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITripersistedAllocationStatusRoot)
@interface TRITripersistedEvaluationStatusRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITripersistedEvaluationStatusRoot)
@interface TRITripersistedNamespaceStatusRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITripersistedNamespaceStatusRoot)
@interface TRITripersistedNetworkBehaviorRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITripersistedNetworkBehaviorRoot)
@interface TRITripurgeabilityLevelRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITripurgeabilityLevelRoot)
@interface TRITypedFactorProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRITypedFactorProvider)
@interface TRIVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIVersion)
@interface TRIVersionedNamespace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIVersionedNamespace)
@interface TRIXPCNamespaceManagementClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIXPCNamespaceManagementClient)
@interface TRIXPCUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TRIXPCUtils)
