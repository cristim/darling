// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_kKBIDBuiltIn") = CFSTR("kKBIDBuiltIn");
const CFStringRef stub_s0001 __asm__("_kKBIDDefault") = CFSTR("kKBIDDefault");
const CFStringRef stub_s0002 __asm__("_kKBIDPrimary") = CFSTR("kKBIDPrimary");
const CFStringRef stub_s0003 __asm__("_kKBIDSecondary") = CFSTR("kKBIDSecondary");
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
#ifdef __arm64__
unsigned char stub_z0000[64] __asm__("_$sSo12CBPMClientIDVs23CustomStringConvertible14CoreBrightnessMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$sSo14CBPMBudgetTypeas12CaseIterable14CoreBrightnessMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$sSo14CBPMBudgetTypeas23CustomStringConvertible14CoreBrightnessMc") __attribute__((aligned(16))) = {0};
#endif
