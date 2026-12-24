// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZTVN2IR18FFTFilterTransposeE") __attribute__((aligned(16))) = {0};
