// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
#ifdef __arm64__
void *stub_p0000 __asm__("_OAHSUPredicateUpdateProductPredicateTag") = NULL;
void *stub_p0001 __asm__("_OAHSoftwareUpdateOptionsKeyDownloadDirectory") = NULL;
void *stub_p0002 __asm__("_OAHSoftwareUpdateOptionsKeyDownloadOnly") = NULL;
void *stub_p0003 __asm__("_OAHSoftwareUpdateStatusKeyDownloadedBytes") = NULL;
void *stub_p0004 __asm__("_OAHSoftwareUpdateStatusKeyEstimatedTimeRemaining") = NULL;
void *stub_p0005 __asm__("_OAHSoftwareUpdateStatusKeyPercentComplete") = NULL;
void *stub_p0006 __asm__("_OAHSoftwareUpdateStatusKeyState") = NULL;
void *stub_p0007 __asm__("_OAHSoftwareUpdateStatusKeyStateDescription") = NULL;
#endif
#ifdef __arm64__
const CFStringRef stub_s0000 __asm__("_OAHSUAnalyticsDateKey") = CFSTR("OAHSUAnalyticsDateKey");
const CFStringRef stub_s0001 __asm__("_OAHSUAnalyticsErrorCodeKey") = CFSTR("OAHSUAnalyticsErrorCodeKey");
const CFStringRef stub_s0002 __asm__("_OAHSUAnalyticsSuccessKey") = CFSTR("OAHSUAnalyticsSuccessKey");
const CFStringRef stub_s0003 __asm__("_OAHSUErrorDomain") = CFSTR("OAHSUErrorDomain");
const CFStringRef stub_s0004 __asm__("_OAHSoftwareUpdateOptionsMessageKey") = CFSTR("OAHSoftwareUpdateOptionsMessageKey");
const CFStringRef stub_s0005 __asm__("_OAHSoftwareUpdateOptionsOSBuildVersionKey") = CFSTR("OAHSoftwareUpdateOptionsOSBuildVersionKey");
const CFStringRef stub_s0006 __asm__("_OAHSoftwareUpdateOptionsTitleKey") = CFSTR("OAHSoftwareUpdateOptionsTitleKey");
#endif
#ifdef __arm64__
const double stub_n0000 __asm__("_OAHSoftwareUpdateVersionNumber") = 0;
#endif
#ifdef __arm64__
const unsigned char stub_v0000[] __asm__("_OAHSoftwareUpdateVersionString") = "";
#endif
