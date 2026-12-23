// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("__activity") = NULL;
void *stub_p0001 __asm__("__nvramSema") = NULL;
const CFStringRef stub_s0000 __asm__("_kIDInstallerDiagnosticsClientCategoryNameAPFSConversions") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameAPFSConversions");
const CFStringRef stub_s0001 __asm__("_kIDInstallerDiagnosticsClientCategoryNameEFIUpdates") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameEFIUpdates");
const CFStringRef stub_s0002 __asm__("_kIDInstallerDiagnosticsClientCategoryNameEmbeddedOSInstalls") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameEmbeddedOSInstalls");
const CFStringRef stub_s0003 __asm__("_kIDInstallerDiagnosticsClientCategoryNameFailedInstalls") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameFailedInstalls");
const CFStringRef stub_s0004 __asm__("_kIDInstallerDiagnosticsClientCategoryNameGPUFirmwareUpdates") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameGPUFirmwareUpdates");
const CFStringRef stub_s0005 __asm__("_kIDInstallerDiagnosticsClientCategoryNameKeyRecoveryAssistant") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameKeyRecoveryAssistant");
const CFStringRef stub_s0006 __asm__("_kIDInstallerDiagnosticsClientCategoryNameSampledMetrics") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameSampledMetrics");
const CFStringRef stub_s0007 __asm__("_kIDInstallerDiagnosticsClientCategoryNameSuccessfulInstalls") = CFSTR("kIDInstallerDiagnosticsClientCategoryNameSuccessfulInstalls");
const CFStringRef stub_s0008 __asm__("_kIDInstallerDiagnosticsClientCategoryNamebridgeOSUpdate") = CFSTR("kIDInstallerDiagnosticsClientCategoryNamebridgeOSUpdate");
const CFStringRef stub_s0009 __asm__("_kIDInstallerDiagnosticsClientCategoryNamemacOSPersonalization") = CFSTR("kIDInstallerDiagnosticsClientCategoryNamemacOSPersonalization");
const CFStringRef stub_s0010 __asm__("_kIDInstallerDiagnosticsNVRAMV1Key") = CFSTR("kIDInstallerDiagnosticsNVRAMV1Key");
const CFStringRef stub_s0011 __asm__("_kIDInstallerDiagnosticsNVRAMV2Key") = CFSTR("kIDInstallerDiagnosticsNVRAMV2Key");
const CFStringRef stub_s0012 __asm__("_kIDInstallerDiagnosticsStoreErrorDomain") = CFSTR("kIDInstallerDiagnosticsStoreErrorDomain");
const CFStringRef stub_s0013 __asm__("_kInstallerDiagnosticsServiceName") = CFSTR("kInstallerDiagnosticsServiceName");
const double stub_n0000 __asm__("_InstallerDiagnosticsVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_InstallerDiagnosticsVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("_kIDInstallerDiagnosticsClientCategoryAPFSConversions") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_kIDInstallerDiagnosticsClientCategoryEFIUpdates") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_kIDInstallerDiagnosticsClientCategoryEmbeddedOSInstalls") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_kIDInstallerDiagnosticsClientCategoryFailedInstalls") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_kIDInstallerDiagnosticsClientCategoryGPUFirmwareUpdates") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_kIDInstallerDiagnosticsClientCategoryKeyRecoveryAssistant") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_kIDInstallerDiagnosticsClientCategorySampledMetrics") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_kIDInstallerDiagnosticsClientCategorySuccessfulInstalls") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_kIDInstallerDiagnosticsClientCategorybridgeOSUpdate") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_kIDInstallerDiagnosticsClientCategorymacOSPersonalization") __attribute__((aligned(16))) = {0};
