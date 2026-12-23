// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_debugFwStatsData") = NULL;
void *stub_p0001 __asm__("_fAneSubType") = NULL;
void *stub_p0002 __asm__("_fDriverLoggingFlags") = NULL;
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZTIN3ANE21ANECFLocalMessagePortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZTIN3ANE22ANECFRemoteMessagePortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZTSN3ANE21ANECFLocalMessagePortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZTSN3ANE22ANECFRemoteMessagePortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZTVN3ANE21ANECFLocalMessagePortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZTVN3ANE22ANECFRemoteMessagePortE") __attribute__((aligned(16))) = {0};
