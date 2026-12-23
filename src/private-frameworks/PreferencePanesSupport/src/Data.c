// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("_kTrackpadType_AnyT101") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_kTrackpadType_AppleBluetooth") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_kTrackpadType_T101") __attribute__((aligned(16))) = {0};
