// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_BMStreamHealthErrorDomain") = CFSTR("BMStreamHealthErrorDomain");
const double stub_n0000 __asm__("_BiomeStorageVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_BiomeStorageVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("_kSegmentMagic") __attribute__((aligned(16))) = {0};
