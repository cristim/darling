// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_DRAnalyticsBrainBuildBuiltIn") = NULL;
void *stub_p0001 __asm__("_DRAnalyticsBrainTypeBuiltIn") = NULL;
void *stub_p0002 __asm__("_DRAnalyticsBrainTypeExternal") = NULL;
void *stub_p0003 __asm__("_DRAnalyticsBrainTypeNotFound") = NULL;
void *stub_p0004 __asm__("_DRAnalyticsEventBrainLoad") = NULL;
void *stub_p0005 __asm__("_DRAnalyticsEventDataVolumeMounted") = NULL;
void *stub_p0006 __asm__("_DRAnalyticsEventEnteredDeviceRecovery") = NULL;
void *stub_p0007 __asm__("_DRAnalyticsEventIssueScan") = NULL;
void *stub_p0008 __asm__("_DRAnalyticsEventPostRecovery") = NULL;
void *stub_p0009 __asm__("_DRAnalyticsEventRecoverDevice") = NULL;
void *stub_p0010 __asm__("_DRAnalyticsEventUserAuthenticated") = NULL;
void *stub_p0011 __asm__("_DRAnalyticsKeyBootedPostRecovery") = NULL;
void *stub_p0012 __asm__("_DRAnalyticsKeyBrainInfo") = NULL;
void *stub_p0013 __asm__("_DRAnalyticsKeyBrainType") = NULL;
void *stub_p0014 __asm__("_DRAnalyticsKeyEntryDescription") = NULL;
void *stub_p0015 __asm__("_DRAnalyticsKeyEntryMethod") = NULL;
void *stub_p0016 __asm__("_DRAnalyticsKeyError") = NULL;
void *stub_p0017 __asm__("_DRAnalyticsKeyRepairableIssuesFound") = NULL;
void *stub_p0018 __asm__("_DRAnalyticsKeyStatus") = NULL;
void *stub_p0019 __asm__("_DRAnalyticsStatusFailure") = NULL;
void *stub_p0020 __asm__("_DRAnalyticsStatusSuccess") = NULL;
void *stub_p0021 __asm__("_DREEntryReasonBootCommand") = NULL;
void *stub_p0022 __asm__("_DREEntryReasonConsole") = NULL;
void *stub_p0023 __asm__("_DREEntryReasonCriticalProcessCrashLoop") = NULL;
void *stub_p0024 __asm__("_DREEntryReasonOther") = NULL;
void *stub_p0025 __asm__("_DREEntryReasonPanicMedic") = NULL;
void *stub_p0026 __asm__("_DREEntryReasonSnagKeys") = NULL;
void *stub_p0027 __asm__("_DREEntryReasonUnknown") = NULL;
void *stub_p0028 __asm__("_DROperationLoadBrain") = NULL;
void *stub_p0029 __asm__("_DROperationNetworkAvail") = NULL;
void *stub_p0030 __asm__("_DROperationProcessStateFile") = NULL;
void *stub_p0031 __asm__("_DROperationRecoverDevice") = NULL;
void *stub_p0032 __asm__("_DROperationScanForIssues") = NULL;
void *stub_p0033 __asm__("_DROperationUserAuth") = NULL;
void *stub_p0034 __asm__("_DROverrideNameBrainBundlePath") = NULL;
void *stub_p0035 __asm__("_DROverrideNameBrainLoadResult") = NULL;
void *stub_p0036 __asm__("_DROverrideNameBrainType") = NULL;
void *stub_p0037 __asm__("_DROverrideNameFreeSpaceThreshold") = NULL;
void *stub_p0038 __asm__("_DROverrideNameIssuesScanResult") = NULL;
void *stub_p0039 __asm__("_DROverrideNameNetworkAvailableResult") = NULL;
void *stub_p0040 __asm__("_DROverrideNameRecoveryResult") = NULL;
void *stub_p0041 __asm__("_DROverrideNameSystemDataPath") = NULL;
void *stub_p0042 __asm__("_DROverrideNameUpdateVolumePath") = NULL;
void *stub_p0043 __asm__("_DROverrideNameUserAuthResult") = NULL;
void *stub_p0044 __asm__("_DROverrideNameUserDataPath") = NULL;
void *stub_p0045 __asm__("_DRServiceAttributeDataVolumeMounted") = NULL;
void *stub_p0046 __asm__("_DRServiceAttributeDiagnosticsSubmissionApproved") = NULL;
void *stub_p0047 __asm__("_DRServiceAttributeIssuesScanComplete") = NULL;
void *stub_p0048 __asm__("_DRServiceAttributeMainOSLanguageCode") = NULL;
void *stub_p0049 __asm__("_DRServiceAttributeNetworkAvailable") = NULL;
void *stub_p0050 __asm__("_DRServiceAttributeRecoveryBrainLoaded") = NULL;
void *stub_p0051 __asm__("_DRServiceAttributeRecoveryComplete") = NULL;
void *stub_p0052 __asm__("_DRServiceAttributeRepairableIssuesFound") = NULL;
void *stub_p0053 __asm__("_DRServiceAttributeTestModeEnabled") = NULL;
void *stub_p0054 __asm__("_DRServiceAttributeUserAuthenticated") = NULL;
void *stub_p0055 __asm__("_DRUserAuthParamDiagnosticsSubmissionApproved") = NULL;
void *stub_p0056 __asm__("_DeviceRecoveryErrorAttributePasscodeBackOffEndDate") = NULL;
void *stub_p0057 __asm__("_DeviceRecoveryRepairableIssueDescription") = NULL;
void *stub_p0058 __asm__("_DeviceRecoveryResultsAttributeRepairableIssues") = NULL;
void *stub_p0059 __asm__("_DeviceRecoveryResultsAttributeRequriedUserApproval") = NULL;
void *stub_p0060 __asm__("_DeviceRecoveryResultsRequiredUserApprovalBack") = NULL;
void *stub_p0061 __asm__("_DeviceRecoveryResultsRequiredUserApprovalContinue") = NULL;
void *stub_p0062 __asm__("_DeviceRecoveryResultsRequiredUserApprovalDescription") = NULL;
void *stub_p0063 __asm__("_DeviceRecoveryResultsRequiredUserApprovalIconSymbolName") = NULL;
void *stub_p0064 __asm__("_DeviceRecoveryResultsRequiredUserApprovalTitle") = NULL;
const CFStringRef stub_s0000 __asm__("_DeviceRecoveryErrorDomain") = CFSTR("DeviceRecoveryErrorDomain");
const CFStringRef stub_s0001 __asm__("_kDeviceRecoveryStaticStringKey") = CFSTR("kDeviceRecoveryStaticStringKey");
