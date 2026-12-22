// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_BMAccessErrorDomain") = CFSTR("BMAccessErrorDomain");
const CFStringRef stub_s0001 __asm__("_BMFileBackedCounterErrorDomain") = CFSTR("BMFileBackedCounterErrorDomain");
const CFStringRef stub_s0002 __asm__("_BMFileBackedDictionaryErrorDomain") = CFSTR("BMFileBackedDictionaryErrorDomain");
const CFStringRef stub_s0003 __asm__("_BMPersonaUtilitiesErrorDomain") = CFSTR("BMPersonaUtilitiesErrorDomain");
const CFStringRef stub_s0004 __asm__("_BMResourceDescriptorErrorDomain") = CFSTR("BMResourceDescriptorErrorDomain");
const CFStringRef stub_s0005 __asm__("_BMStorageErrorDomain") = CFSTR("BMStorageErrorDomain");
const CFStringRef stub_s0006 __asm__("_BMStorageErrorIsUserControlledKey") = CFSTR("BMStorageErrorIsUserControlledKey");
const CFStringRef stub_s0007 __asm__("_kBiomeUserVaultResourceID") = CFSTR("kBiomeUserVaultResourceID");
const double stub_n0000 __asm__("_BiomeFoundationVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_BiomeFoundationVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s15BiomeFoundation14ManagedSettingV12wrappedValueSbvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s15BiomeFoundation14ManagedSettingVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s15BiomeFoundation14ManagedSettingVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s15BiomeFoundation20ManagedConfigurationCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s15BiomeFoundation20ManagedConfigurationCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s15BiomeFoundation20ManagedConfigurationCN") __attribute__((aligned(16))) = {0};
