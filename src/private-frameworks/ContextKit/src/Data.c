// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_CKContextKitNotification_ConfigurationUpdate") = NULL;
void *stub_p0001 __asm__("_CKContextTagTypeAddress") = NULL;
void *stub_p0002 __asm__("_CKContextTagTypeDateTime") = NULL;
void *stub_p0003 __asm__("_CKContextTagTypeHMAccessory") = NULL;
void *stub_p0004 __asm__("_CKContextTagTypeHMHome") = NULL;
void *stub_p0005 __asm__("_CKContextTagTypeHMRoom") = NULL;
void *stub_p0006 __asm__("_CKContextTagTypeLiveText") = NULL;
void *stub_p0007 __asm__("_CKContextTagTypePersonReal") = NULL;
void *stub_p0008 __asm__("_CKContextTagTypePhoneNumber") = NULL;
void *stub_p0009 __asm__("_CKContextTagTypePlainTextLabel") = NULL;
void *stub_p0010 __asm__("_CKContextTagTypeTitle") = NULL;
void *stub_p0011 __asm__("_CKContextTagTypeURL") = NULL;
const CFStringRef stub_s0000 __asm__("_ContextKitErrorDomain") = CFSTR("ContextKitErrorDomain");
const double stub_n0000 __asm__("_ContextKitVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_ContextKitVersionString") = "";
