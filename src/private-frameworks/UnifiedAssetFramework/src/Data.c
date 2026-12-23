// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_UAFErrorCodeAssetHistoryFailedToCreateFile") = NULL;
void *stub_p0001 __asm__("_UAFErrorCodeAssetHistoryFailedToCreateObject") = NULL;
void *stub_p0002 __asm__("_UAFErrorCodeAssetHistoryPathExistsIsNotDir") = NULL;
void *stub_p0003 __asm__("_UAFErrorCodeAssetHistoryUnknownType") = NULL;
void *stub_p0004 __asm__("_UAFLogContextAssetUtilities") = NULL;
void *stub_p0005 __asm__("_UAFLogContextClient") = NULL;
void *stub_p0006 __asm__("_UAFLogContextConfiguration") = NULL;
void *stub_p0007 __asm__("_UAFLogContextInstrumentation") = NULL;
void *stub_p0008 __asm__("_UAFLogContextLargeMessage") = NULL;
void *stub_p0009 __asm__("_UAFLogContextMAConfig") = NULL;
void *stub_p0010 __asm__("_UAFLogContextStagingLogManager") = NULL;
void *stub_p0011 __asm__("_UAFLogContextStorage") = NULL;
void *stub_p0012 __asm__("_UAFLogContextSubscription") = NULL;
void *stub_p0013 __asm__("_UAFLogContextUAFTool") = NULL;
void *stub_p0014 __asm__("_UAFLogContextXPCActivity") = NULL;
void *stub_p0015 __asm__("_UAFLogContextXPCService") = NULL;
const CFStringRef stub_s0000 __asm__("_kDefaultUAFServiceName") = CFSTR("kDefaultUAFServiceName");
const CFStringRef stub_s0001 __asm__("_kDefaultUAFSubscriptionServiceName") = CFSTR("kDefaultUAFSubscriptionServiceName");
const CFStringRef stub_s0002 __asm__("_kUAFABCDatabaseFailure") = CFSTR("kUAFABCDatabaseFailure");
const CFStringRef stub_s0003 __asm__("_kUAFABCInstanceFailure") = CFSTR("kUAFABCInstanceFailure");
const CFStringRef stub_s0004 __asm__("_kUAFABCMissingAssetFailure") = CFSTR("kUAFABCMissingAssetFailure");
const CFStringRef stub_s0005 __asm__("_kUAFABCMissingAssetSetIDFailure") = CFSTR("kUAFABCMissingAssetSetIDFailure");
const CFStringRef stub_s0006 __asm__("_kUAFABCNotifyRegisterFailure") = CFSTR("kUAFABCNotifyRegisterFailure");
const CFStringRef stub_s0007 __asm__("_kUAFAIRUseCaseIdentifier") = CFSTR("kUAFAIRUseCaseIdentifier");
const CFStringRef stub_s0008 __asm__("_kUAFAllDevices") = CFSTR("kUAFAllDevices");
const CFStringRef stub_s0009 __asm__("_kUAFAssetExperimentId") = CFSTR("kUAFAssetExperimentId");
const CFStringRef stub_s0010 __asm__("_kUAFAssetExperimentationEnabled") = CFSTR("kUAFAssetExperimentationEnabled");
const CFStringRef stub_s0011 __asm__("_kUAFAssetMetadataAssetIdKey") = CFSTR("kUAFAssetMetadataAssetIdKey");
const CFStringRef stub_s0012 __asm__("_kUAFAssetMetadataAssetSpecifierKey") = CFSTR("kUAFAssetMetadataAssetSpecifierKey");
const CFStringRef stub_s0013 __asm__("_kUAFAssetMetadataAssetTypeKey") = CFSTR("kUAFAssetMetadataAssetTypeKey");
const CFStringRef stub_s0014 __asm__("_kUAFAssetMetadataAssetVersionKey") = CFSTR("kUAFAssetMetadataAssetVersionKey");
const CFStringRef stub_s0015 __asm__("_kUAFAssetMetadataDownloadSizeKey") = CFSTR("kUAFAssetMetadataDownloadSizeKey");
const CFStringRef stub_s0016 __asm__("_kUAFAssetMetadataLanguageKey") = CFSTR("kUAFAssetMetadataLanguageKey");
const CFStringRef stub_s0017 __asm__("_kUAFAssetMetadataPrerequisiteBuildsKey") = CFSTR("kUAFAssetMetadataPrerequisiteBuildsKey");
const CFStringRef stub_s0018 __asm__("_kUAFAssetMetadataSourceFactoryValue") = CFSTR("kUAFAssetMetadataSourceFactoryValue");
const CFStringRef stub_s0019 __asm__("_kUAFAssetMetadataSourceKey") = CFSTR("kUAFAssetMetadataSourceKey");
const CFStringRef stub_s0020 __asm__("_kUAFAssetMetadataSourceMAValue") = CFSTR("kUAFAssetMetadataSourceMAValue");
const CFStringRef stub_s0021 __asm__("_kUAFAssetMetadataSourceRootValue") = CFSTR("kUAFAssetMetadataSourceRootValue");
const CFStringRef stub_s0022 __asm__("_kUAFAssetMetadataSourceTrialValue") = CFSTR("kUAFAssetMetadataSourceTrialValue");
const CFStringRef stub_s0023 __asm__("_kUAFAssetMetadataSourceUnknownValue") = CFSTR("kUAFAssetMetadataSourceUnknownValue");
const CFStringRef stub_s0024 __asm__("_kUAFAssetMetadataUnarchivedSizeKey") = CFSTR("kUAFAssetMetadataUnarchivedSizeKey");
const CFStringRef stub_s0025 __asm__("_kUAFAssetMetadataVersionKey") = CFSTR("kUAFAssetMetadataVersionKey");
const CFStringRef stub_s0026 __asm__("_kUAFAssetName") = CFSTR("kUAFAssetName");
const CFStringRef stub_s0027 __asm__("_kUAFAssetSetConfigurationDir") = CFSTR("kUAFAssetSetConfigurationDir");
const CFStringRef stub_s0028 __asm__("_kUAFAssetSetConsistencyTokenVersion_1_0_0") = CFSTR("kUAFAssetSetConsistencyTokenVersion_1_0_0");
const CFStringRef stub_s0029 __asm__("_kUAFAssetSetExperimenFileVersion_1_0_0") = CFSTR("kUAFAssetSetExperimenFileVersion_1_0_0");
const CFStringRef stub_s0030 __asm__("_kUAFAssetSetExperimentFileName") = CFSTR("kUAFAssetSetExperimentFileName");
const CFStringRef stub_s0031 __asm__("_kUAFAssetSetExperimentFileType") = CFSTR("kUAFAssetSetExperimentFileType");
const CFStringRef stub_s0032 __asm__("_kUAFAssetSetFileType") = CFSTR("kUAFAssetSetFileType");
const CFStringRef stub_s0033 __asm__("_kUAFAssetSetFileVersion_1_0_0") = CFSTR("kUAFAssetSetFileVersion_1_0_0");
const CFStringRef stub_s0034 __asm__("_kUAFAssetSetMetadataFileType") = CFSTR("kUAFAssetSetMetadataFileType");
const CFStringRef stub_s0035 __asm__("_kUAFAssetSetMetadataFileVersion_1_0_0") = CFSTR("kUAFAssetSetMetadataFileVersion_1_0_0");
const CFStringRef stub_s0036 __asm__("_kUAFAssetSetName") = CFSTR("kUAFAssetSetName");
const CFStringRef stub_s0037 __asm__("_kUAFAssetSetNotificationPrefix") = CFSTR("kUAFAssetSetNotificationPrefix");
const CFStringRef stub_s0038 __asm__("_kUAFAssetSetNotificationRootSuffix") = CFSTR("kUAFAssetSetNotificationRootSuffix");
const CFStringRef stub_s0039 __asm__("_kUAFAssetStatusDidChangeDarwinNotification") = CFSTR("kUAFAssetStatusDidChangeDarwinNotification");
const CFStringRef stub_s0040 __asm__("_kUAFAssets") = CFSTR("kUAFAssets");
const CFStringRef stub_s0041 __asm__("_kUAFAssistantAssistantEngineLanguageUsageAlias") = CFSTR("kUAFAssistantAssistantEngineLanguageUsageAlias");
const CFStringRef stub_s0042 __asm__("_kUAFAssistantHybridLanguageUsageAlias") = CFSTR("kUAFAssistantHybridLanguageUsageAlias");
const CFStringRef stub_s0043 __asm__("_kUAFAssistantLanguageUsageAlias") = CFSTR("kUAFAssistantLanguageUsageAlias");
const CFStringRef stub_s0044 __asm__("_kUAFAssistantLegacyLanguageUsageAlias") = CFSTR("kUAFAssistantLegacyLanguageUsageAlias");
const CFStringRef stub_s0045 __asm__("_kUAFAssistantSubscriber") = CFSTR("kUAFAssistantSubscriber");
const CFStringRef stub_s0046 __asm__("_kUAFAssistantSubscription") = CFSTR("kUAFAssistantSubscription");
const CFStringRef stub_s0047 __asm__("_kUAFAutoAssetBlockReason") = CFSTR("kUAFAutoAssetBlockReason");
const CFStringRef stub_s0048 __asm__("_kUAFAutoAssetCheckReason") = CFSTR("kUAFAutoAssetCheckReason");
const CFStringRef stub_s0049 __asm__("_kUAFAutoAssetDiscretionaryReason") = CFSTR("kUAFAutoAssetDiscretionaryReason");
