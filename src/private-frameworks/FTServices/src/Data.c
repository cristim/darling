// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_FTServiceStatusNotifyRegister") = NULL;
void *stub_p0001 __asm__("_FTUserConfigurationSelectedSubscriptionLabelDidChange") = NULL;
const CFStringRef stub_s0000 __asm__("_FTCTRegistrationStatusCanRegisterKey") = CFSTR("FTCTRegistrationStatusCanRegisterKey");
const CFStringRef stub_s0001 __asm__("_FTCTRegistrationStatusChangedNotification") = CFSTR("FTCTRegistrationStatusChangedNotification");
const CFStringRef stub_s0002 __asm__("_FTCTRegistrationStatusIMSIKey") = CFSTR("FTCTRegistrationStatusIMSIKey");
const CFStringRef stub_s0003 __asm__("_FTCTRegistrationStatusPLMNKey") = CFSTR("FTCTRegistrationStatusPLMNKey");
const CFStringRef stub_s0004 __asm__("_FTCTRegistrationStatusPhoneNumberKey") = CFSTR("FTCTRegistrationStatusPhoneNumberKey");
const CFStringRef stub_s0005 __asm__("_FTEntitlementStatusChangedNotification") = CFSTR("FTEntitlementStatusChangedNotification");
const CFStringRef stub_s0006 __asm__("_FTErrorDomain") = CFSTR("FTErrorDomain");
const CFStringRef stub_s0007 __asm__("_FTRegionListFinishedLoadingNotification") = CFSTR("FTRegionListFinishedLoadingNotification");
const CFStringRef stub_s0008 __asm__("_FTServerBagFinishedLoadingNotification") = CFSTR("FTServerBagFinishedLoadingNotification");
const CFStringRef stub_s0009 __asm__("_FTServiceStatusDidChangeNotification") = CFSTR("FTServiceStatusDidChangeNotification");
const CFStringRef stub_s0010 __asm__("_FTServicesSuppressServiceErrorDialogsPropertyKey") = CFSTR("FTServicesSuppressServiceErrorDialogsPropertyKey");
const CFStringRef stub_s0011 __asm__("_FaceTimeDeviceCapabilityChangedNotification") = CFSTR("FaceTimeDeviceCapabilityChangedNotification");
const CFStringRef stub_s0012 __asm__("_FaceTimeDeviceRegistrationCapabilityChangedNotification") = CFSTR("FaceTimeDeviceRegistrationCapabilityChangedNotification");
const CFStringRef stub_s0013 __asm__("_FaceTimeDeviceRegistrationStateChangedNotification") = CFSTR("FaceTimeDeviceRegistrationStateChangedNotification");
const CFStringRef stub_s0014 __asm__("_FaceTimeDeviceRestictionsChangedNotification") = CFSTR("FaceTimeDeviceRestictionsChangedNotification");
const CFStringRef stub_s0015 __asm__("_FaceTimeDeviceSIMInsertedNotification") = CFSTR("FaceTimeDeviceSIMInsertedNotification");
const CFStringRef stub_s0016 __asm__("_FaceTimeDeviceSIMRemovedNotification") = CFSTR("FaceTimeDeviceSIMRemovedNotification");
const CFStringRef stub_s0017 __asm__("_kDualModeDeliveryTypeHeader") = CFSTR("kDualModeDeliveryTypeHeader");
const CFStringRef stub_s0018 __asm__("_kHTTPFallbackReasonHeader") = CFSTR("kHTTPFallbackReasonHeader");
