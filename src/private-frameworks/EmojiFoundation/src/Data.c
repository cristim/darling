// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_EMFEmojiCategoryActivity") = NULL;
void *stub_p0001 __asm__("_EMFEmojiCategoryFlags") = NULL;
void *stub_p0002 __asm__("_EMFEmojiCategoryFoodAndDrink") = NULL;
void *stub_p0003 __asm__("_EMFEmojiCategoryNature") = NULL;
void *stub_p0004 __asm__("_EMFEmojiCategoryObjects") = NULL;
void *stub_p0005 __asm__("_EMFEmojiCategoryPeople") = NULL;
void *stub_p0006 __asm__("_EMFEmojiCategoryPrepopulated") = NULL;
void *stub_p0007 __asm__("_EMFEmojiCategoryRecents") = NULL;
void *stub_p0008 __asm__("_EMFEmojiCategorySymbols") = NULL;
void *stub_p0009 __asm__("_EMFEmojiCategoryTravelAndPlaces") = NULL;
void *stub_p0010 __asm__("_EMFEmojiPreferencesServiceName") = NULL;
void *stub_p0011 __asm__("_EMFEmojiUsageAdornment") = NULL;
void *stub_p0012 __asm__("_EMFEmojiUsageKeyboard") = NULL;
void *stub_p0013 __asm__("_EMFEmojiUsageKeywordMatch") = NULL;
void *stub_p0014 __asm__("_EMFEmojiUsageLearning") = NULL;
void *stub_p0015 __asm__("_EMFSkinToneSpecifierTypeFitzpatrick1_2") = NULL;
void *stub_p0016 __asm__("_EMFSkinToneSpecifierTypeFitzpatrick3") = NULL;
void *stub_p0017 __asm__("_EMFSkinToneSpecifierTypeFitzpatrick4") = NULL;
void *stub_p0018 __asm__("_EMFSkinToneSpecifierTypeFitzpatrick5") = NULL;
void *stub_p0019 __asm__("_EMFSkinToneSpecifierTypeFitzpatrick6") = NULL;
void *stub_p0020 __asm__("_EMFSkinToneSpecifierTypeFitzpatrickNone") = NULL;
void *stub_p0021 __asm__("_EMFSkinToneSpecifierTypeFitzpatrickSilhouette") = NULL;
const CFStringRef stub_s0000 __asm__("_EMFEmojiPreferencesChangedNotification") = CFSTR("EMFEmojiPreferencesChangedNotification");
const CFStringRef stub_s0001 __asm__("_kEMFContextBuilderContextWindowLengthDefault") = CFSTR("kEMFContextBuilderContextWindowLengthDefault");
const double stub_n0000 __asm__("_EmojiFoundationVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_EmojiFoundationVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s15EmojiFoundation0A13CenteringDataVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s15EmojiFoundation0A13CenteringDataVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s15EmojiFoundation0A13CenteringDataVSEAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s15EmojiFoundation0A13CenteringDataVSeAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_kEMFEmojiIndexRaisedFistSkintone4") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_kEMFEmojiIndexRaisedFistSkintone5") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_kEMFEmojiIndexRaisedFistSkintone6") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_kFontFeatureSelectorSilhouetteOnLeft") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_kFontFeatureSelectorSilhouetteOnRight") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_kFontFeatureTypeIdentifier") __attribute__((aligned(16))) = {0};
