// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_CTCategoriesDidChangeNotification") = CFSTR("CTCategoriesDidChangeNotification");
const CFStringRef stub_s0001 __asm__("_CTCategoriesVersionIdentifierKey") = CFSTR("CTCategoriesVersionIdentifierKey");
const CFStringRef stub_s0002 __asm__("_CTErrorDomain") = CFSTR("CTErrorDomain");
const double stub_n0000 __asm__("_CTCategoriesVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_CTCategoriesVersionString") = "";
