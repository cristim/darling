// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_BMAnyClientUseCaseAllowList") = NULL;
void *stub_p0001 __asm__("_BMAppleInternalPrunerEntitlement") = NULL;
void *stub_p0002 __asm__("_BMAppleInternalReadOnlyEntitlement") = NULL;
void *stub_p0003 __asm__("_BMAppleInternalReadWriteEntitlement") = NULL;
void *stub_p0004 __asm__("_BMAppleInternalUseCasesEntitlement") = NULL;
void *stub_p0005 __asm__("_BMAppleInternalWriteOnlyEntitlement") = NULL;
void *stub_p0006 __asm__("_BMAppleInternalWriterEntitlement") = NULL;
void *stub_p0007 __asm__("_BMBiomeDaemonUseCaseAllowList") = NULL;
void *stub_p0008 __asm__("_BMClientIdentifierEntitlement") = NULL;
void *stub_p0009 __asm__("_BMLegacyBiomeClientIdentifierEntitlement") = NULL;
void *stub_p0010 __asm__("_BMLegacyViewsReadOnlyEntitlement") = NULL;
void *stub_p0011 __asm__("_BMMachServiceNameLegacyAccessService") = NULL;
void *stub_p0012 __asm__("_BMMachServiceNameSystemAccessService") = NULL;
void *stub_p0013 __asm__("_BMMachServiceNameSystemComputePublisherService") = NULL;
void *stub_p0014 __asm__("_BMMachServiceNameSystemComputeSourceService") = NULL;
void *stub_p0015 __asm__("_BMMachServiceNameUserAccessService") = NULL;
void *stub_p0016 __asm__("_BMMachServiceNameUserComputePublisherService") = NULL;
void *stub_p0017 __asm__("_BMMachServiceNameUserComputeSourceService") = NULL;
void *stub_p0018 __asm__("_BMPrunerEntitlement") = NULL;
void *stub_p0019 __asm__("_BMReadOnlyEntitlement") = NULL;
void *stub_p0020 __asm__("_BMReadWriteEntitlement") = NULL;
void *stub_p0021 __asm__("_BMSandboxReadOperation") = NULL;
void *stub_p0022 __asm__("_BMSandboxWriteOperation") = NULL;
void *stub_p0023 __asm__("_BMSetDescriptorKeyDomainOverride") = NULL;
void *stub_p0024 __asm__("_BMSetDescriptorValueSystemDomainOverride") = NULL;
void *stub_p0025 __asm__("_BMSetsMergeableDeltasResource") = NULL;
void *stub_p0026 __asm__("_BMSetsResource") = NULL;
void *stub_p0027 __asm__("_BMSharedSyncResource") = NULL;
void *stub_p0028 __asm__("_BMSyncResource") = NULL;
void *stub_p0029 __asm__("_BMTemporaryLocationEntitlement") = NULL;
void *stub_p0030 __asm__("_BMUseCaseComputeSubscriptionPassthrough") = NULL;
void *stub_p0031 __asm__("_BMUseCaseConnectionProxy") = NULL;
void *stub_p0032 __asm__("_BMUseCaseCoreDuetClient") = NULL;
void *stub_p0033 __asm__("_BMUseCaseIncrementalViews") = NULL;
void *stub_p0034 __asm__("_BMUseCaseInternalTool") = NULL;
void *stub_p0035 __asm__("_BMUseCaseLegacy") = NULL;
void *stub_p0036 __asm__("_BMUseCaseLegacyKoa") = NULL;
void *stub_p0037 __asm__("_BMUseCaseLegacyView") = NULL;
void *stub_p0038 __asm__("_BMUseCaseMaintenance") = NULL;
void *stub_p0039 __asm__("_BMUseCaseNotApplicable") = NULL;
void *stub_p0040 __asm__("_BMUseCasePruner") = NULL;
void *stub_p0041 __asm__("_BMUseCaseSync") = NULL;
void *stub_p0042 __asm__("_BMUseCaseWriter") = NULL;
void *stub_p0043 __asm__("_BMUseCasesEntitlement") = NULL;
void *stub_p0044 __asm__("_BMValidatedPathKeyAccountIDHash") = NULL;
void *stub_p0045 __asm__("_BMValidatedPathKeyArtifactIdentifier") = NULL;
void *stub_p0046 __asm__("_BMValidatedPathKeyArtifacts") = NULL;
void *stub_p0047 __asm__("_BMValidatedPathKeyBookmarks") = NULL;
void *stub_p0048 __asm__("_BMValidatedPathKeyClientBookmark") = NULL;
void *stub_p0049 __asm__("_BMValidatedPathKeyClientIdentifier") = NULL;
void *stub_p0050 __asm__("_BMValidatedPathKeyDevice") = NULL;
void *stub_p0051 __asm__("_BMValidatedPathKeyDeviceType") = NULL;
void *stub_p0052 __asm__("_BMValidatedPathKeyGeneration") = NULL;
void *stub_p0053 __asm__("_BMValidatedPathKeyLock") = NULL;
void *stub_p0054 __asm__("_BMValidatedPathKeyMetadata") = NULL;
void *stub_p0055 __asm__("_BMValidatedPathKeyPath") = NULL;
void *stub_p0056 __asm__("_BMValidatedPathKeyPathType") = NULL;
void *stub_p0057 __asm__("_BMValidatedPathKeyPersistent") = NULL;
void *stub_p0058 __asm__("_BMValidatedPathKeySegment") = NULL;
void *stub_p0059 __asm__("_BMValidatedPathKeySessionIdentifier") = NULL;
void *stub_p0060 __asm__("_BMValidatedPathKeySessions") = NULL;
void *stub_p0061 __asm__("_BMValidatedPathKeyStream") = NULL;
void *stub_p0062 __asm__("_BMValidatedPathKeyStreamType") = NULL;
void *stub_p0063 __asm__("_BMValidatedPathKeySubscriptionIdentifier") = NULL;
void *stub_p0064 __asm__("_BMValidatedPathKeySubscriptions") = NULL;
void *stub_p0065 __asm__("_BMValidatedPathKeyTombstone") = NULL;
void *stub_p0066 __asm__("_BMValidatedPathTypeCompute") = NULL;
void *stub_p0067 __asm__("_BMValidatedPathTypeResourceGeneration") = NULL;
void *stub_p0068 __asm__("_BMValidatedPathTypeSharedDeviceSync") = NULL;
void *stub_p0069 __asm__("_BMValidatedPathTypeStreams") = NULL;
void *stub_p0070 __asm__("_BMWriteOnlyEntitlement") = NULL;
void *stub_p0071 __asm__("_BMWriterEntitlement") = NULL;
const CFStringRef stub_s0000 __asm__("_BMAccessErrorDomain") = CFSTR("BMAccessErrorDomain");
const CFStringRef stub_s0001 __asm__("_BMFileBackedCounterErrorDomain") = CFSTR("BMFileBackedCounterErrorDomain");
const CFStringRef stub_s0002 __asm__("_BMFileBackedDictionaryErrorDomain") = CFSTR("BMFileBackedDictionaryErrorDomain");
const CFStringRef stub_s0003 __asm__("_BMPersonaUtilitiesErrorDomain") = CFSTR("BMPersonaUtilitiesErrorDomain");
const CFStringRef stub_s0004 __asm__("_BMResourceDescriptorErrorDomain") = CFSTR("BMResourceDescriptorErrorDomain");
const CFStringRef stub_s0005 __asm__("_BMStorageErrorDomain") = CFSTR("BMStorageErrorDomain");
const CFStringRef stub_s0006 __asm__("_BMStorageErrorIsUserControlledKey") = CFSTR("BMStorageErrorIsUserControlledKey");
const CFStringRef stub_s0007 __asm__("_kBiomeUserVaultResourceID") = CFSTR("kBiomeUserVaultResourceID");
const double stub_n0000 __asm__("_BiomeFoundationVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_BiomeFoundationVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s15BiomeFoundation14ManagedSettingV12wrappedValueSbvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s15BiomeFoundation14ManagedSettingVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s15BiomeFoundation14ManagedSettingVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s15BiomeFoundation20ManagedConfigurationCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s15BiomeFoundation20ManagedConfigurationCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s15BiomeFoundation20ManagedConfigurationCN") __attribute__((aligned(16))) = {0};
