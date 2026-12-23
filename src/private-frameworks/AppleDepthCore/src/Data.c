// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_peridotSensorMap") = NULL;
const CFStringRef stub_s0000 __asm__("_kADCoreDeviceConfigurationKeyJasperPerformanceEmulatedDevice") = CFSTR("kADCoreDeviceConfigurationKeyJasperPerformanceEmulatedDevice");
const CFStringRef stub_s0001 __asm__("_kADCoreDeviceConfigurationKeyJasperPerformanceOverridePath") = CFSTR("kADCoreDeviceConfigurationKeyJasperPerformanceOverridePath");
const CFStringRef stub_s0002 __asm__("_kADCoreDeviceConfigurationKeyVerboseLogs") = CFSTR("kADCoreDeviceConfigurationKeyVerboseLogs");
const CFStringRef stub_s0003 __asm__("_kADCoreDeviceConfigurationKeyWriteCoverage") = CFSTR("kADCoreDeviceConfigurationKeyWriteCoverage");
const double stub_n0000 __asm__("_AppleDepthCoreVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_AppleDepthCoreVersionString") = "";
