// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
#ifdef __arm64__
unsigned char stub_z0000[64] __asm__("_$sSo12CBPMClientIDVs23CustomStringConvertible14CoreBrightnessMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$sSo14CBPMBudgetTypeas12CaseIterable14CoreBrightnessMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$sSo14CBPMBudgetTypeas23CustomStringConvertible14CoreBrightnessMc") __attribute__((aligned(16))) = {0};
#endif
unsigned char stub_z0003[64] __asm__("_kKBIDBuiltIn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_kKBIDDefault") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_kKBIDPrimary") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_kKBIDSecondary") __attribute__((aligned(16))) = {0};
