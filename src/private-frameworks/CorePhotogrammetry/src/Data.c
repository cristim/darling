// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
#ifdef __arm64__
void *stub_p0000 __asm__("_CommonCounterClipperInvocations") = NULL;
void *stub_p0001 __asm__("_CommonCounterClipperPrimitivesOut") = NULL;
void *stub_p0002 __asm__("_CommonCounterComputeKernelInvocations") = NULL;
void *stub_p0003 __asm__("_CommonCounterFragmentCycles") = NULL;
void *stub_p0004 __asm__("_CommonCounterFragmentInvocations") = NULL;
void *stub_p0005 __asm__("_CommonCounterFragmentsPassed") = NULL;
void *stub_p0006 __asm__("_CommonCounterPostTessellationVertexCycles") = NULL;
void *stub_p0007 __asm__("_CommonCounterPostTessellationVertexInvocations") = NULL;
void *stub_p0008 __asm__("_CommonCounterRenderTargetWriteCycles") = NULL;
void *stub_p0009 __asm__("_CommonCounterSetStageUtilization") = NULL;
void *stub_p0010 __asm__("_CommonCounterSetStatistic") = NULL;
void *stub_p0011 __asm__("_CommonCounterSetTimestamp") = NULL;
void *stub_p0012 __asm__("_CommonCounterTessellationCycles") = NULL;
void *stub_p0013 __asm__("_CommonCounterTessellationInputPatches") = NULL;
void *stub_p0014 __asm__("_CommonCounterTimestamp") = NULL;
void *stub_p0015 __asm__("_CommonCounterTotalCycles") = NULL;
void *stub_p0016 __asm__("_CommonCounterVertexCycles") = NULL;
void *stub_p0017 __asm__("_CommonCounterVertexInvocations") = NULL;
void *stub_p0018 __asm__("_DeviceCertificationiPhonePerformanceGaming") = NULL;
void *stub_p0019 __asm__("_ProcessPerformanceProfileDefault") = NULL;
void *stub_p0020 __asm__("_ProcessPerformanceProfileSustained") = NULL;
#endif
#ifdef __arm64__
const CFStringRef stub_s0000 __asm__("_BundleDidLoadNotification") = CFSTR("BundleDidLoadNotification");
const CFStringRef stub_s0001 __asm__("_BundleResourceRequestLowDiskSpaceNotification") = CFSTR("BundleResourceRequestLowDiskSpaceNotification");
const CFStringRef stub_s0002 __asm__("_CocoaErrorDomain") = CFSTR("CocoaErrorDomain");
const CFStringRef stub_s0003 __asm__("_CommandBufferEncoderInfoErrorKey") = CFSTR("CommandBufferEncoderInfoErrorKey");
const CFStringRef stub_s0004 __asm__("_CounterErrorDomain") = CFSTR("CounterErrorDomain");
const CFStringRef stub_s0005 __asm__("_DebugDescriptionErrorKey") = CFSTR("DebugDescriptionErrorKey");
const CFStringRef stub_s0006 __asm__("_FilePathErrorKey") = CFSTR("FilePathErrorKey");
const CFStringRef stub_s0007 __asm__("_HelpAnchorErrorKey") = CFSTR("HelpAnchorErrorKey");
const CFStringRef stub_s0008 __asm__("_LocalizedDescriptionKey") = CFSTR("LocalizedDescriptionKey");
const CFStringRef stub_s0009 __asm__("_LocalizedFailureErrorKey") = CFSTR("LocalizedFailureErrorKey");
const CFStringRef stub_s0010 __asm__("_LocalizedFailureReasonErrorKey") = CFSTR("LocalizedFailureReasonErrorKey");
const CFStringRef stub_s0011 __asm__("_LocalizedRecoveryOptionsErrorKey") = CFSTR("LocalizedRecoveryOptionsErrorKey");
const CFStringRef stub_s0012 __asm__("_LocalizedRecoverySuggestionErrorKey") = CFSTR("LocalizedRecoverySuggestionErrorKey");
const CFStringRef stub_s0013 __asm__("_MachErrorDomain") = CFSTR("MachErrorDomain");
const CFStringRef stub_s0014 __asm__("_OSStatusErrorDomain") = CFSTR("OSStatusErrorDomain");
const CFStringRef stub_s0015 __asm__("_POSIXErrorDomain") = CFSTR("POSIXErrorDomain");
const CFStringRef stub_s0016 __asm__("_ProcessInfoPerformanceProfileDidChangeNotification") = CFSTR("ProcessInfoPerformanceProfileDidChangeNotification");
const CFStringRef stub_s0017 __asm__("_ProcessInfoPowerStateDidChangeNotification") = CFSTR("ProcessInfoPowerStateDidChangeNotification");
const CFStringRef stub_s0018 __asm__("_ProcessInfoThermalStateDidChangeNotification") = CFSTR("ProcessInfoThermalStateDidChangeNotification");
const CFStringRef stub_s0019 __asm__("_RecoveryAttempterErrorKey") = CFSTR("RecoveryAttempterErrorKey");
const CFStringRef stub_s0020 __asm__("_StringEncodingErrorKey") = CFSTR("StringEncodingErrorKey");
const CFStringRef stub_s0021 __asm__("_URLErrorKey") = CFSTR("URLErrorKey");
const CFStringRef stub_s0022 __asm__("_UnderlyingErrorKey") = CFSTR("UnderlyingErrorKey");
#endif
