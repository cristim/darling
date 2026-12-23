// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_OTCliqueChanged") = NULL;
void *stub_p0001 __asm__("_OTJoinedViaBottle") = NULL;
void *stub_p0002 __asm__("_OTUserControllableViewStatusChanged") = NULL;
const CFStringRef stub_s0000 __asm__("_OTInheritanceKeyErrorDomain") = CFSTR("OTInheritanceKeyErrorDomain");
const double stub_n0000 __asm__("_OctagonTrustVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_OctagonTrustVersionString") = "";
