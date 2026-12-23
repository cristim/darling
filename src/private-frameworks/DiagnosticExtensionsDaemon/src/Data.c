// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const CFStringRef stub_s0000 __asm__("_DEDDeviceHashingKey") = CFSTR("DEDDeviceHashingKey");
const CFStringRef stub_s0001 __asm__("_DEDErrorDomain") = CFSTR("DEDErrorDomain");
const CFStringRef stub_s0002 __asm__("_DEDFBKFeedbackUploadsKey") = CFSTR("DEDFBKFeedbackUploadsKey");
const CFStringRef stub_s0003 __asm__("_DEDKeyFollowupUseSpringboardNotification") = CFSTR("DEDKeyFollowupUseSpringboardNotification");
const CFStringRef stub_s0004 __asm__("_DEDSeedingClientErrorDomain") = CFSTR("DEDSeedingClientErrorDomain");
const CFStringRef stub_s0005 __asm__("_DEDSeedingFilerErrorDomain") = CFSTR("DEDSeedingFilerErrorDomain");
const CFStringRef stub_s0006 __asm__("_ResourceLoaderErrorDomain") = CFSTR("ResourceLoaderErrorDomain");
const CFStringRef stub_s0007 __asm__("_ResourceLoaderPayloadDataKey") = CFSTR("ResourceLoaderPayloadDataKey");
const CFStringRef stub_s0008 __asm__("_ResourceLoaderPayloadErrorKey") = CFSTR("ResourceLoaderPayloadErrorKey");
const CFStringRef stub_s0009 __asm__("_ResourceLoaderPayloadResponseKey") = CFSTR("ResourceLoaderPayloadResponseKey");
const double stub_n0000 __asm__("_DiagnosticExtensionsDaemonVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_DiagnosticExtensionsDaemonVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s26DiagnosticExtensionsDaemon10AEAHandlerCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s26DiagnosticExtensionsDaemon10AEAHandlerCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s26DiagnosticExtensionsDaemon10AEAHandlerCN") __attribute__((aligned(16))) = {0};
