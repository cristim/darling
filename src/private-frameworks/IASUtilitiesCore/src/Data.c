// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_IASAuthenticationDidFinish") = NULL;
void *stub_p0001 __asm__("_IASChunklistFileSettingDefaultChunkSize") = NULL;
void *stub_p0002 __asm__("_IASChunklistFileSettingExpectedChunkCount") = NULL;
void *stub_p0003 __asm__("_IASChunklistFileSettingSetSignatureHeaderOnly") = NULL;
void *stub_p0004 __asm__("_IASNVRAMKeyBootCommand") = NULL;
void *stub_p0005 __asm__("_IASNVRAMKeyBootCommandOneTime") = NULL;
void *stub_p0006 __asm__("_IASNVRAMKeyRecoveryBootMode") = NULL;
void *stub_p0007 __asm__("_IASNVRAMKeyRecoveryOSPasscodeBlob") = NULL;
void *stub_p0008 __asm__("_IASNVRAMKeyTemporarySystemPasscodeLockBlob") = NULL;
void *stub_p0009 __asm__("_IASNVRAMNamespaceSystem") = NULL;
void *stub_p0010 __asm__("_IASStreamFormatBZIP2") = NULL;
void *stub_p0011 __asm__("_IASStreamFormatLZMA") = NULL;
void *stub_p0012 __asm__("_IASStreamFormatOctetStream") = NULL;
void *stub_p0013 __asm__("_IASStreamFormatParallelCompression") = NULL;
void *stub_p0014 __asm__("_IASStreamFormatSizeLimited") = NULL;
void *stub_p0015 __asm__("_IASStreamFormatZLIB") = NULL;
void *stub_p0016 __asm__("_IASUtilitiesDigestNone") = NULL;
void *stub_p0017 __asm__("_IASUtilitiesDigestSHA1") = NULL;
void *stub_p0018 __asm__("_IASUtilitiesDigestSHA256") = NULL;
void *stub_p0019 __asm__("_IASUtilitiesDigestSHA384") = NULL;
void *stub_p0020 __asm__("_IASUtilitiesDigestSHA512") = NULL;
const CFStringRef stub_s0000 __asm__("_IASAuthenticationErrorDomain") = CFSTR("IASAuthenticationErrorDomain");
const CFStringRef stub_s0001 __asm__("_IASAuthenticationWillStartWithUINotification") = CFSTR("IASAuthenticationWillStartWithUINotification");
const CFStringRef stub_s0002 __asm__("_IASAuthenticationWillStartWithoutUINotification") = CFSTR("IASAuthenticationWillStartWithoutUINotification");
const CFStringRef stub_s0003 __asm__("_IASBootTimeInstallManagerAlternateStatusKey") = CFSTR("IASBootTimeInstallManagerAlternateStatusKey");
const CFStringRef stub_s0004 __asm__("_IASBootTimeInstallManagerErrorDomain") = CFSTR("IASBootTimeInstallManagerErrorDomain");
const CFStringRef stub_s0005 __asm__("_IASBootTimeInstallManagerPrimaryStatusKey") = CFSTR("IASBootTimeInstallManagerPrimaryStatusKey");
const CFStringRef stub_s0006 __asm__("_IASBootTimeInstallableItemErrorDomain") = CFSTR("IASBootTimeInstallableItemErrorDomain");
const CFStringRef stub_s0007 __asm__("_IASChunklistErrorDomain") = CFSTR("IASChunklistErrorDomain");
const CFStringRef stub_s0008 __asm__("_IASChunklistOptionsAllowDevSignatureKey") = CFSTR("IASChunklistOptionsAllowDevSignatureKey");
const CFStringRef stub_s0009 __asm__("_IASChunklistOptionsRequireSignatureKey") = CFSTR("IASChunklistOptionsRequireSignatureKey");
const CFStringRef stub_s0010 __asm__("_IASParallelCompressionStreamErrorDomain") = CFSTR("IASParallelCompressionStreamErrorDomain");
const CFStringRef stub_s0011 __asm__("_IASStreamErrorDomain") = CFSTR("IASStreamErrorDomain");
const CFStringRef stub_s0012 __asm__("_kIASAuthInstallServiceID") = CFSTR("kIASAuthInstallServiceID");
const CFStringRef stub_s0013 __asm__("_kIASWoolyJumperServiceID") = CFSTR("kIASWoolyJumperServiceID");
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("_kACMAppID") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_kIASChunklistChunkFormatV1") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_kIASChunklistEFIModulusLength") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_kIASChunklistEFIRSASignatureLength") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_kIASChunklistFileVersionV1") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_kIASChunklistIntegrityOnlySignatureLength") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_kIASChunklistMagic") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_kIASChunklistV1ChunkSize") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_kIASWoolyJumperAppID") __attribute__((aligned(16))) = {0};
