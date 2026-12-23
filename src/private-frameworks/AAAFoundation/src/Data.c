// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_AAFDeviceInfoLocalSecretTypeNone") = NULL;
void *stub_p0001 __asm__("_AAFDeviceInfoLocalSecretTypePasscode") = NULL;
void *stub_p0002 __asm__("_AAFDeviceInfoLocalSecretTypePassword") = NULL;
void *stub_p0003 __asm__("_AAFDeviceInfoLocalSecretTypeUnknown") = NULL;
void *stub_p0004 __asm__("_AAFNumberofUnderlyingError") = NULL;
void *stub_p0005 __asm__("_AAFRTCSessionInfoBatchEvent") = NULL;
void *stub_p0006 __asm__("_AAFRTCSessionInfoClientVersion") = NULL;
void *stub_p0007 __asm__("_AAFRTCSessionInfoSessionID") = NULL;
void *stub_p0008 __asm__("_AAFRTCUserInfoServiceName") = NULL;
void *stub_p0009 __asm__("_AFUtilitiesAppleIDBundleID") = NULL;
void *stub_p0010 __asm__("_AFUtilitiesBatteryBundleID") = NULL;
void *stub_p0011 __asm__("_AFUtilitiesFamilySharingBundleID") = NULL;
void *stub_p0012 __asm__("_AFUtilitiesInternetAccountsBundleID") = NULL;
void *stub_p0013 __asm__("_AFUtilitiesMailAppBundleIdentifier") = NULL;
void *stub_p0014 __asm__("_AFUtilitiesNetworkBundleID") = NULL;
void *stub_p0015 __asm__("_AFUtilitiesPhotosAppBundleIdentifier") = NULL;
void *stub_p0016 __asm__("_AFUtilitiesScreenTimeBundleID") = NULL;
void *stub_p0017 __asm__("_AFUtilitiesSecurityBundleID") = NULL;
void *stub_p0018 __asm__("_AFUtilitiesSharingBundleID") = NULL;
void *stub_p0019 __asm__("_AFUtilitiesSoftwareUpdateBundleIdentifier") = NULL;
void *stub_p0020 __asm__("_AFUtilitiesStoreAppBundleIdentifier") = NULL;
void *stub_p0021 __asm__("_AFUtilitiesSystemSettingsPath") = NULL;
void *stub_p0022 __asm__("_AFUtilitiesUsersAndGroupsBundleID") = NULL;
void *stub_p0023 __asm__("__AFTTRAutoDiagnosticsFullLogArchive") = NULL;
void *stub_p0024 __asm__("__AFTTRAutoDiagnosticsKey") = NULL;
void *stub_p0025 __asm__("__AFTTRAutoDiagnosticsPhone") = NULL;
void *stub_p0026 __asm__("__AFTTRClassificationKey") = NULL;
void *stub_p0027 __asm__("__AFTTRClassificationSeriousBug") = NULL;
void *stub_p0028 __asm__("__AFTTRComponentIDKey") = NULL;
void *stub_p0029 __asm__("__AFTTRComponentNameKey") = NULL;
void *stub_p0030 __asm__("__AFTTRComponentVersionKey") = NULL;
void *stub_p0031 __asm__("__AFTTRDescriptionKey") = NULL;
void *stub_p0032 __asm__("__AFTTRHost") = NULL;
void *stub_p0033 __asm__("__AFTTRKeywordsKey") = NULL;
void *stub_p0034 __asm__("__AFTTRReproducibilityDidntTry") = NULL;
void *stub_p0035 __asm__("__AFTTRReproducibilityKey") = NULL;
void *stub_p0036 __asm__("__AFTTRScheme") = NULL;
void *stub_p0037 __asm__("__AFTTRTitleKey") = NULL;
const CFStringRef stub_s0000 __asm__("_AAFSerializationErrorDomain") = CFSTR("AAFSerializationErrorDomain");
const CFStringRef stub_s0001 __asm__("_AAFTTRErrorDomain") = CFSTR("AAFTTRErrorDomain");
const CFStringRef stub_s0002 __asm__("_kAAFClearFollowupEvent") = CFSTR("kAAFClearFollowupEvent");
const CFStringRef stub_s0003 __asm__("_kAAFClickFollowupEvent") = CFSTR("kAAFClickFollowupEvent");
const CFStringRef stub_s0004 __asm__("_kAAFDeviceSessionId") = CFSTR("kAAFDeviceSessionId");
const CFStringRef stub_s0005 __asm__("_kAAFDeviceSessionIdString") = CFSTR("kAAFDeviceSessionIdString");
const CFStringRef stub_s0006 __asm__("_kAAFDidSucceed") = CFSTR("kAAFDidSucceed");
const CFStringRef stub_s0007 __asm__("_kAAFDisableCertPinningKey") = CFSTR("kAAFDisableCertPinningKey");
const CFStringRef stub_s0008 __asm__("_kAAFDuration") = CFSTR("kAAFDuration");
const CFStringRef stub_s0009 __asm__("_kAAFErrorCode") = CFSTR("kAAFErrorCode");
const CFStringRef stub_s0010 __asm__("_kAAFErrorDomain") = CFSTR("kAAFErrorDomain");
const CFStringRef stub_s0011 __asm__("_kAAFEventCreationTimestamp") = CFSTR("kAAFEventCreationTimestamp");
const CFStringRef stub_s0012 __asm__("_kAAFEventName") = CFSTR("kAAFEventName");
const CFStringRef stub_s0013 __asm__("_kAAFEventProcessName") = CFSTR("kAAFEventProcessName");
const CFStringRef stub_s0014 __asm__("_kAAFFlowId") = CFSTR("kAAFFlowId");
const CFStringRef stub_s0015 __asm__("_kAAFFlowIdString") = CFSTR("kAAFFlowIdString");
const CFStringRef stub_s0016 __asm__("_kAAFInternalSettingsDomain") = CFSTR("kAAFInternalSettingsDomain");
const CFStringRef stub_s0017 __asm__("_kAAFNumberOfUnderlyingErrors") = CFSTR("kAAFNumberOfUnderlyingErrors");
const CFStringRef stub_s0018 __asm__("_kAAFPendingCFUTypes") = CFSTR("kAAFPendingCFUTypes");
const CFStringRef stub_s0019 __asm__("_kAAFPostFollowupEvent") = CFSTR("kAAFPostFollowupEvent");
const CFStringRef stub_s0020 __asm__("_kAAFRecordBuildVersionString") = CFSTR("kAAFRecordBuildVersionString");
const CFStringRef stub_s0021 __asm__("_kAAFTestSignature") = CFSTR("kAAFTestSignature");
const CFStringRef stub_s0022 __asm__("_kAAFTestSignatureString") = CFSTR("kAAFTestSignatureString");
const CFStringRef stub_s0023 __asm__("_kAAFUnderlyingErrorCode") = CFSTR("kAAFUnderlyingErrorCode");
const CFStringRef stub_s0024 __asm__("_kAAFUnderlyingErrorDomain") = CFSTR("kAAFUnderlyingErrorDomain");
const CFStringRef stub_s0025 __asm__("_kAAFollowUpClient") = CFSTR("kAAFollowUpClient");
const CFStringRef stub_s0026 __asm__("_kAAFollowUpHasProxiedDevice") = CFSTR("kAAFollowUpHasProxiedDevice");
const CFStringRef stub_s0027 __asm__("_kAAFollowUpProxiedBundleID") = CFSTR("kAAFollowUpProxiedBundleID");
const CFStringRef stub_s0028 __asm__("_kAAFollowUpType") = CFSTR("kAAFollowUpType");
const double stub_n0000 __asm__("_AAAFoundationVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_AAAFoundationVersionString") = "";
