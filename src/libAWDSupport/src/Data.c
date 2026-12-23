// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZN3awd27AwddStartedNotificationNameE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZN3awd29AwddStartedNotificationObjectE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZTI25AwdMetadataLoaderDelegate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZTI32BestChoiceMetadataLoaderDelegate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZTS25AwdMetadataLoaderDelegate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZTS32BestChoiceMetadataLoaderDelegate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("__ZTV25AwdMetadataLoaderDelegate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("__ZTV32BestChoiceMetadataLoaderDelegate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("__ZTVN5boost10filesystem16filesystem_errorE") __attribute__((aligned(16))) = {0};
