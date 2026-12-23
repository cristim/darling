// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_PRLikenessPropertyCropRect") = NULL;
void *stub_p0001 __asm__("_PRLikenessPropertyCurrent") = NULL;
void *stub_p0002 __asm__("_PRLikenessPropertyExternalID") = NULL;
void *stub_p0003 __asm__("_PRLikenessPropertyRecipe") = NULL;
void *stub_p0004 __asm__("_PRLikenessPropertyStaticRepresentation") = NULL;
void *stub_p0005 __asm__("_PRNilLikenessIdentifier") = NULL;
void *stub_p0006 __asm__("_PRPersonaServiceMachName") = NULL;
const CFStringRef stub_s0000 __asm__("_PRCachedOtherValuesDidChangeNotification") = CFSTR("PRCachedOtherValuesDidChangeNotification");
const CFStringRef stub_s0001 __asm__("_PRCachedSelfValuesDidChangeNotification") = CFSTR("PRCachedSelfValuesDidChangeNotification");
const CFStringRef stub_s0002 __asm__("_PROtherLikenessesDidChangeNotification") = CFSTR("PROtherLikenessesDidChangeNotification");
const CFStringRef stub_s0003 __asm__("_PRPersonaErrorDomain") = CFSTR("PRPersonaErrorDomain");
const CFStringRef stub_s0004 __asm__("_PRSelfLikenessesDidChangeNotification") = CFSTR("PRSelfLikenessesDidChangeNotification");
const double stub_n0000 __asm__("_PersonaKitVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_PersonaKitVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("_kPRNilLikenessVersion") __attribute__((aligned(16))) = {0};
