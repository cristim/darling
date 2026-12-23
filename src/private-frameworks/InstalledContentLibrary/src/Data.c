// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_MITestExceptionReasonString") = NULL;
const CFStringRef stub_s0000 __asm__("_ICLWorkspaceErrorDomain") = CFSTR("ICLWorkspaceErrorDomain");
const CFStringRef stub_s0001 __asm__("_MIContainerManagerErrorDomain") = CFSTR("MIContainerManagerErrorDomain");
const CFStringRef stub_s0002 __asm__("_MIFunctionNameErrorKey") = CFSTR("MIFunctionNameErrorKey");
const CFStringRef stub_s0003 __asm__("_MIInstallerErrorDomain") = CFSTR("MIInstallerErrorDomain");
const CFStringRef stub_s0004 __asm__("_MILibMISErrorNumberKey") = CFSTR("MILibMISErrorNumberKey");
const CFStringRef stub_s0005 __asm__("_MIPathArgumentErrorKey") = CFSTR("MIPathArgumentErrorKey");
const CFStringRef stub_s0006 __asm__("_MIPlaceholderArchitecturesKey") = CFSTR("MIPlaceholderArchitecturesKey");
const CFStringRef stub_s0007 __asm__("_MIPlaceholderCPUSubtypeKey") = CFSTR("MIPlaceholderCPUSubtypeKey");
const CFStringRef stub_s0008 __asm__("_MIPlaceholderCPUTypeKey") = CFSTR("MIPlaceholderCPUTypeKey");
const CFStringRef stub_s0009 __asm__("_MIRequiredOSErrorKey") = CFSTR("MIRequiredOSErrorKey");
const CFStringRef stub_s0010 __asm__("_MIRequiredOSVersionErrorKey") = CFSTR("MIRequiredOSVersionErrorKey");
const CFStringRef stub_s0011 __asm__("_MISourceFileLineErrorKey") = CFSTR("MISourceFileLineErrorKey");
const CFStringRef stub_s0012 __asm__("_kMICallbackPercentCompleteKey") = CFSTR("kMICallbackPercentCompleteKey");
const CFStringRef stub_s0013 __asm__("_kMIDemotionCompleteErrorOccurredKey") = CFSTR("kMIDemotionCompleteErrorOccurredKey");
const CFStringRef stub_s0014 __asm__("_kMIDemotionCompleteNotificationName") = CFSTR("kMIDemotionCompleteNotificationName");
const CFStringRef stub_s0015 __asm__("_kMIInstallResultInstalledAppInfoArrayKey") = CFSTR("kMIInstallResultInstalledAppInfoArrayKey");
const CFStringRef stub_s0016 __asm__("_kMIUninstallParallelPlaceholderKey") = CFSTR("kMIUninstallParallelPlaceholderKey");
const CFStringRef stub_s0017 __asm__("_kMIUninstallResultRemovedAppInfoArrayKey") = CFSTR("kMIUninstallResultRemovedAppInfoArrayKey");
const CFStringRef stub_s0018 __asm__("_kMIWatchKitSnapshotInfoDiskUsageBytes") = CFSTR("kMIWatchKitSnapshotInfoDiskUsageBytes");
const CFStringRef stub_s0019 __asm__("_kMIWatchKitSnapshotOptionCreatePlaceholder") = CFSTR("kMIWatchKitSnapshotOptionCreatePlaceholder");
const CFStringRef stub_s0020 __asm__("_kMIWatchKitSnapshotOptionMaxWKAppVersion") = CFSTR("kMIWatchKitSnapshotOptionMaxWKAppVersion");
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$sSo21MILocationUserDefinedC23InstalledContentLibraryE20supportsSecureCodingSbvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$sSo30MILocationUserDefinedDirectoryC23InstalledContentLibraryE20supportsSecureCodingSbvpZMV") __attribute__((aligned(16))) = {0};
