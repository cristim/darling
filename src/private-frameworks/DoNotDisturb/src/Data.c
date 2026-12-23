// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_DNDDefaultModeIdentifier") = NULL;
void *stub_p0001 __asm__("_DNDDefaultScheduleIdentifier") = NULL;
void *stub_p0002 __asm__("_DNDFocusConfigurationEventStream") = NULL;
void *stub_p0003 __asm__("_DNDLogAppConfiguration") = NULL;
void *stub_p0004 __asm__("_DNDLogAuxiliaryState") = NULL;
void *stub_p0005 __asm__("_DNDLogBehaviorResolution") = NULL;
void *stub_p0006 __asm__("_DNDLogGlobalConfiguration") = NULL;
void *stub_p0007 __asm__("_DNDLogHearingTest") = NULL;
void *stub_p0008 __asm__("_DNDLogMeDeviceService") = NULL;
void *stub_p0009 __asm__("_DNDLogModeAssertion") = NULL;
void *stub_p0010 __asm__("_DNDLogModeConfiguration") = NULL;
void *stub_p0011 __asm__("_DNDLogModeSelection") = NULL;
void *stub_p0012 __asm__("_DNDLogRemoteConnection") = NULL;
void *stub_p0013 __asm__("_DNDLogSettings") = NULL;
void *stub_p0014 __asm__("_DNDLogState") = NULL;
void *stub_p0015 __asm__("_DNDLogUtilities") = NULL;
void *stub_p0016 __asm__("_DNDLogXPCEventObserver") = NULL;
void *stub_p0017 __asm__("_DNDReduceInterruptionsIdentifier") = NULL;
void *stub_p0018 __asm__("_DNDSettingsBedtimeModeIdentifier") = NULL;
void *stub_p0019 __asm__("_DNDSystemClientIdentifier") = NULL;
const CFStringRef stub_s0000 __asm__("_DNDErrorDomain") = CFSTR("DNDErrorDomain");
const CFStringRef stub_s0001 __asm__("_DNDFocusConfigurationEventBundleIdentifierKey") = CFSTR("DNDFocusConfigurationEventBundleIdentifierKey");
const double stub_n0000 __asm__("_DoNotDisturbVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_DoNotDisturbVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("_kDefaultBedtimeBehaviorEnabledSetting") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_kDefaultDimsLockScreenSetting") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_kDefaultImmediateBypassEventSourceType") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_kDefaultImmediateBypassEventSourceTypePhone") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_kDefaultImpactsAvailabilitySetting") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_kDefaultResolvedRepeatEventSourceBehaviorEnabledSetting") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_kDefaultScheduleEnabledSetting") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_kDefaultSetting") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_kDefaultSettingCanUILock") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_kMaximumLifetimeDuration") __attribute__((aligned(16))) = {0};
