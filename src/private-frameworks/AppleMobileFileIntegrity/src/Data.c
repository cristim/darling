// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_AMFIShowOverridePath") = NULL;
void *stub_p0001 __asm__("_allowedInChroot") = NULL;
void *stub_p0002 __asm__("_appSandboxEntitlements") = NULL;
void *stub_p0003 __asm__("_developerModeEntitlements") = NULL;
void *stub_p0004 __asm__("_entitlementsThatForceHardening") = NULL;
void *stub_p0005 __asm__("_hardenedRuntimeEntitlements") = NULL;
void *stub_p0006 __asm__("_hardenedRuntimeJITEntitlement") = NULL;
void *stub_p0007 __asm__("_iCloudForceHardeningEntitlements") = NULL;
void *stub_p0008 __asm__("_restrictionExemptEntitlements") = NULL;
void *stub_p0009 __asm__("_softRestrictedEntitlements") = NULL;
void *stub_p0010 __asm__("_systemExtensionEntitlements") = NULL;
void *stub_p0011 __asm__("_systemExtensionEntitlementsThatAllowJit") = NULL;
void *stub_p0012 __asm__("_tccForceHardeningEntitlements") = NULL;
void *stub_p0013 __asm__("_unrestrictedEntitlements") = NULL;
void *stub_p0014 __asm__("_unrestrictedWhenSIPisOff") = NULL;
const CFStringRef stub_s0000 __asm__("_kAMFILockdownErrHasPasscode") = CFSTR("kAMFILockdownErrHasPasscode");
const CFStringRef stub_s0001 __asm__("_kAMFILockdownErrKey") = CFSTR("kAMFILockdownErrKey");
const CFStringRef stub_s0002 __asm__("_kAMFILockdownErrNotADict") = CFSTR("kAMFILockdownErrNotADict");
const CFStringRef stub_s0003 __asm__("_kAMFILockdownErrUnknown") = CFSTR("kAMFILockdownErrUnknown");
const CFStringRef stub_s0004 __asm__("_kAMFIPreflightOptionsCpuSubType") = CFSTR("kAMFIPreflightOptionsCpuSubType");
const CFStringRef stub_s0005 __asm__("_kAMFIPreflightOptionsCpuType") = CFSTR("kAMFIPreflightOptionsCpuType");
const CFStringRef stub_s0006 __asm__("_kAMFIPreflightOptionsFlags") = CFSTR("kAMFIPreflightOptionsFlags");
const CFStringRef stub_s0007 __asm__("_kAMFIPreflightOptionsSliceOffset") = CFSTR("kAMFIPreflightOptionsSliceOffset");
const CFStringRef stub_s0008 __asm__("_kKnownBooleanOperators") = CFSTR("kKnownBooleanOperators");
const CFStringRef stub_s0009 __asm__("_kKnownBooleanOperatorsSize") = CFSTR("kKnownBooleanOperatorsSize");
const CFStringRef stub_s0010 __asm__("_kKnownFacts") = CFSTR("kKnownFacts");
const CFStringRef stub_s0011 __asm__("_kKnownFactsSize") = CFSTR("kKnownFactsSize");
const CFStringRef stub_s0012 __asm__("_kKnownFlagSetOnlyOperators") = CFSTR("kKnownFlagSetOnlyOperators");
const CFStringRef stub_s0013 __asm__("_kKnownFlagSetOnlyOperatorsSize") = CFSTR("kKnownFlagSetOnlyOperatorsSize");
const CFStringRef stub_s0014 __asm__("_kKnownMultiUseFactOperators") = CFSTR("kKnownMultiUseFactOperators");
const CFStringRef stub_s0015 __asm__("_kKnownMultiUseFactOperatorsSize") = CFSTR("kKnownMultiUseFactOperatorsSize");
const CFStringRef stub_s0016 __asm__("_kKnownNumericOnlyOperators") = CFSTR("kKnownNumericOnlyOperators");
const CFStringRef stub_s0017 __asm__("_kKnownNumericOnlyOperatorsSize") = CFSTR("kKnownNumericOnlyOperatorsSize");
const CFStringRef stub_s0018 __asm__("_kKnownOperatorArrayOperators") = CFSTR("kKnownOperatorArrayOperators");
const CFStringRef stub_s0019 __asm__("_kKnownOperatorArrayOperatorsSize") = CFSTR("kKnownOperatorArrayOperatorsSize");
const CFStringRef stub_s0020 __asm__("_kKnownQueryFacts") = CFSTR("kKnownQueryFacts");
const CFStringRef stub_s0021 __asm__("_kKnownQueryFactsSize") = CFSTR("kKnownQueryFactsSize");
const double stub_n0000 __asm__("_AppleMobileFileIntegrityVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_AppleMobileFileIntegrityVersionString") = "";
