// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_ioSetBoolPropertyWithNotification") = CFSTR("ioSetBoolPropertyWithNotification");
const CFStringRef stub_s0001 __asm__("_ioSetIntPropertyWithNotification") = CFSTR("ioSetIntPropertyWithNotification");
const CFStringRef stub_s0002 __asm__("_kTrackpadType_AnyT101") = CFSTR("kTrackpadType_AnyT101");
const CFStringRef stub_s0003 __asm__("_kTrackpadType_AppleBluetooth") = CFSTR("kTrackpadType_AppleBluetooth");
const CFStringRef stub_s0004 __asm__("_kTrackpadType_T101") = CFSTR("kTrackpadType_T101");
