// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_TMSourceAPNS") = NULL;
void *stub_p0001 __asm__("_TMSourceAccessory") = NULL;
void *stub_p0002 __asm__("_TMSourceAirPlay") = NULL;
void *stub_p0003 __asm__("_TMSourceCdma") = NULL;
void *stub_p0004 __asm__("_TMSourceGps") = NULL;
void *stub_p0005 __asm__("_TMSourceHarvestServer") = NULL;
void *stub_p0006 __asm__("_TMSourceLocation") = NULL;
void *stub_p0007 __asm__("_TMSourceLocationBorder") = NULL;
void *stub_p0008 __asm__("_TMSourceLocationServer") = NULL;
void *stub_p0009 __asm__("_TMSourceMobileLockdown") = NULL;
void *stub_p0010 __asm__("_TMSourceNitz") = NULL;
void *stub_p0011 __asm__("_TMSourceNtp") = NULL;
void *stub_p0012 __asm__("_TMSourceNtpLowConfidence") = NULL;
void *stub_p0013 __asm__("_TMSourceNtpPacket") = NULL;
void *stub_p0014 __asm__("_TMSourceProxBuddy") = NULL;
void *stub_p0015 __asm__("_TMSourceiTunesServer") = NULL;
const CFStringRef stub_s0000 __asm__("_TMBBTimeActiveNotification") = CFSTR("TMBBTimeActiveNotification");
const CFStringRef stub_s0001 __asm__("_TMLocationTimeZoneActiveNotification") = CFSTR("TMLocationTimeZoneActiveNotification");
const CFStringRef stub_s0002 __asm__("_TMRTCResetNotification") = CFSTR("TMRTCResetNotification");
const CFStringRef stub_s0003 __asm__("_TMTimeZoneConfirmedNotification") = CFSTR("TMTimeZoneConfirmedNotification");
