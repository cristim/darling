// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_IPBackstopLanguage") = NULL;
void *stub_p0001 __asm__("_IPBackstopLocale") = NULL;
void *stub_p0002 __asm__("_IPBackstopRegion") = NULL;
void *stub_p0003 __asm__("_IPCustomDateFormatStrings") = NULL;
void *stub_p0004 __asm__("_IPFormatOptionCustom") = NULL;
void *stub_p0005 __asm__("_IPFormatOptionLanguage") = NULL;
void *stub_p0006 __asm__("_IPFormatOptionLocale") = NULL;
void *stub_p0007 __asm__("_IPLanguageCodeUndefined") = NULL;
void *stub_p0008 __asm__("_IPNumberFormatSampleNumber") = NULL;
void *stub_p0009 __asm__("_NSPersonNameDefaultNamePreferencesDomain") = NULL;
const CFStringRef stub_s0000 __asm__("_IPAllowToChangeEnablingStatePropertyKey") = CFSTR("IPAllowToChangeEnablingStatePropertyKey");
const CFStringRef stub_s0001 __asm__("_IPBundleIDPropertyKey") = CFSTR("IPBundleIDPropertyKey");
const CFStringRef stub_s0002 __asm__("_IPEnabledPropertyKey") = CFSTR("IPEnabledPropertyKey");
const CFStringRef stub_s0003 __asm__("_IPIconImagePropertyKey") = CFSTR("IPIconImagePropertyKey");
const CFStringRef stub_s0004 __asm__("_IPInputSourceIDPropertyKey") = CFSTR("IPInputSourceIDPropertyKey");
const CFStringRef stub_s0005 __asm__("_IPInputSourceObjectsPropertyKey") = CFSTR("IPInputSourceObjectsPropertyKey");
const CFStringRef stub_s0006 __asm__("_IPLanguageCodePropertyKey") = CFSTR("IPLanguageCodePropertyKey");
const CFStringRef stub_s0007 __asm__("_IPLocalizedInputSourceNamePropertyKey") = CFSTR("IPLocalizedInputSourceNamePropertyKey");
const CFStringRef stub_s0008 __asm__("_IPLocalizedLanguagePropertyKey") = CFSTR("IPLocalizedLanguagePropertyKey");
const CFStringRef stub_s0009 __asm__("_IPMetaDataPropertyKey") = CFSTR("IPMetaDataPropertyKey");
const CFStringRef stub_s0010 __asm__("_IPSystemProvidedPropertyKey") = CFSTR("IPSystemProvidedPropertyKey");
const CFStringRef stub_s0011 __asm__("_NSPersonNameDefaultDisplayNameOrderKey") = CFSTR("NSPersonNameDefaultDisplayNameOrderKey");
const CFStringRef stub_s0012 __asm__("_NSPersonNameDefaultShortNameEnabledKey") = CFSTR("NSPersonNameDefaultShortNameEnabledKey");
const CFStringRef stub_s0013 __asm__("_NSPersonNameDefaultShortNameFormatKey") = CFSTR("NSPersonNameDefaultShortNameFormatKey");
const CFStringRef stub_s0014 __asm__("_NSPersonNameDefaultShouldPreferNicknamesKey") = CFSTR("NSPersonNameDefaultShouldPreferNicknamesKey");
const CFStringRef stub_s0015 __asm__("_NSPersonNamePreferencesDidChangeNotification") = CFSTR("NSPersonNamePreferencesDidChangeNotification");
const CFStringRef stub_s0016 __asm__("_kAppleLanguagesKey") = CFSTR("kAppleLanguagesKey");
const CFStringRef stub_s0017 __asm__("_kAppleLocaleKey") = CFSTR("kAppleLocaleKey");
