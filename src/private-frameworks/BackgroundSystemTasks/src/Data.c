// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("__BGSTAssetsRateLimitConfigurationName") = NULL;
void *stub_p0001 __asm__("__BGSTBirdRateLimitConfigurationName") = NULL;
void *stub_p0002 __asm__("__BGSTPECRateLimitConfigurationName") = NULL;
const CFStringRef stub_s0000 __asm__("_BGSystemTaskSchedulerErrorDomain") = CFSTR("BGSystemTaskSchedulerErrorDomain");
const CFStringRef stub_s0001 __asm__("_kBGSTKeyFeatureCode") = CFSTR("kBGSTKeyFeatureCode");
const CFStringRef stub_s0002 __asm__("_kBGSTKeyInvolvedProcesses") = CFSTR("kBGSTKeyInvolvedProcesses");
const CFStringRef stub_s0003 __asm__("_kBGSTKeyPaused") = CFSTR("kBGSTKeyPaused");
const CFStringRef stub_s0004 __asm__("_kBGSTKeyTaskName") = CFSTR("kBGSTKeyTaskName");
