// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// A line ending in a probe id has the value that probe read. The other values are guesses (zero data and
// self-named strings), because the .tbd lists names only.
const CFStringRef stub_s0000 __asm__("_kHIDUserDevicePropertyCreateInactiveKey") = CFSTR("HIDUserDeviceCreateInactive"); // G-XM71
const double stub_n0000 __asm__("_HIDVersionNumber") = 1.0; // G-XM71
const unsigned char stub_v0000[] __asm__("_HIDVersionString") = "@(#)PROGRAM:HID  PROJECT:IOHIDFamily-1\n"; // G-XM71
