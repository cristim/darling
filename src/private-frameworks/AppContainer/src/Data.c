// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_kASBContainerErrorDomain") = CFSTR("kASBContainerErrorDomain");
const CFStringRef stub_s0001 __asm__("_kASBContainerErrorsHasPermissionsDataKey") = CFSTR("kASBContainerErrorsHasPermissionsDataKey");
const CFStringRef stub_s0002 __asm__("_kASBContainerIdentityKey") = CFSTR("kASBContainerIdentityKey");
const CFStringRef stub_s0003 __asm__("_kASBContainerManagerErrorDomain") = CFSTR("kASBContainerManagerErrorDomain");
const CFStringRef stub_s0004 __asm__("_kASBContainerOwnersKey") = CFSTR("kASBContainerOwnersKey");
const CFStringRef stub_s0005 __asm__("_kASBContainerSandboxProfileDataKey") = CFSTR("kASBContainerSandboxProfileDataKey");
const CFStringRef stub_s0006 __asm__("_kASBContainerSandboxProfileDataValidationInfoKey") = CFSTR("kASBContainerSandboxProfileDataValidationInfoKey");
