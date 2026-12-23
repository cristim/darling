// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
#ifdef __arm64__
void *stub_p0000 __asm__("_KeyCellIDSkip") = NULL;
void *stub_p0001 __asm__("_KeyChemistryDict") = NULL;
void *stub_p0002 __asm__("_KeyConfigurationDict") = NULL;
void *stub_p0003 __asm__("_KeyDNVDDict") = NULL;
void *stub_p0004 __asm__("_KeyDigest") = NULL;
void *stub_p0005 __asm__("_KeyDigestMapDerDict") = NULL;
void *stub_p0006 __asm__("_KeyFirmwareDict") = NULL;
void *stub_p0007 __asm__("_KeyFirmwareVersion") = NULL;
void *stub_p0008 __asm__("_KeyHWVersionA0P2") = NULL;
void *stub_p0009 __asm__("_KeyHWVersionDict") = NULL;
void *stub_p0010 __asm__("_KeyPayload") = NULL;
void *stub_p0011 __asm__("_KeySetId") = NULL;
void *stub_p0012 __asm__("_logContext") = NULL;
void *stub_p0013 __asm__("_logSinkFunc") = NULL;
#endif
#ifdef __arm64__
const CFStringRef stub_s0000 __asm__("_BC__readSMCKey") = CFSTR("BC__readSMCKey");
const CFStringRef stub_s0001 __asm__("_BC__writeSMCKey") = CFSTR("BC__writeSMCKey");
const CFStringRef stub_s0002 __asm__("_kT200BuildIdentityInfoKey") = CFSTR("kT200BuildIdentityInfoKey");
const CFStringRef stub_s0003 __asm__("_kT200BuildIdentityPathKey") = CFSTR("kT200BuildIdentityPathKey");
const CFStringRef stub_s0004 __asm__("_kT200CertificationURL") = CFSTR("kT200CertificationURL");
const CFStringRef stub_s0005 __asm__("_kT200DeviceHWVersion") = CFSTR("kT200DeviceHWVersion");
const CFStringRef stub_s0006 __asm__("_kT200DeviceInfoBMUID") = CFSTR("kT200DeviceInfoBMUID");
const CFStringRef stub_s0007 __asm__("_kT200DeviceInfoChemistryID") = CFSTR("kT200DeviceInfoChemistryID");
const CFStringRef stub_s0008 __asm__("_kT200DeviceInfoChipID") = CFSTR("kT200DeviceInfoChipID");
const CFStringRef stub_s0009 __asm__("_kT200DeviceInfoLocalSigningID") = CFSTR("kT200DeviceInfoLocalSigningID");
const CFStringRef stub_s0010 __asm__("_kT200DeviceInfoNonce") = CFSTR("kT200DeviceInfoNonce");
const CFStringRef stub_s0011 __asm__("_kT200DeviceInfoProductionMode") = CFSTR("kT200DeviceInfoProductionMode");
const CFStringRef stub_s0012 __asm__("_kT200DeviceInfoRevision") = CFSTR("kT200DeviceInfoRevision");
const CFStringRef stub_s0013 __asm__("_kT200DeviceInfoUniqueID") = CFSTR("kT200DeviceInfoUniqueID");
const CFStringRef stub_s0014 __asm__("_kT200DeviceInfoUpdateType") = CFSTR("kT200DeviceInfoUpdateType");
const CFStringRef stub_s0015 __asm__("_kT200MeasurementDictFirmware") = CFSTR("kT200MeasurementDictFirmware");
const CFStringRef stub_s0016 __asm__("_kT200OptionBuildIdentity") = CFSTR("kT200OptionBuildIdentity");
const CFStringRef stub_s0017 __asm__("_kT200OptionDebugArgs") = CFSTR("kT200OptionDebugArgs");
const CFStringRef stub_s0018 __asm__("_kT200OptionDeviceInfo") = CFSTR("kT200OptionDeviceInfo");
const CFStringRef stub_s0019 __asm__("_kT200OptionFirmwareData") = CFSTR("kT200OptionFirmwareData");
const CFStringRef stub_s0020 __asm__("_kT200OptionFirmwareIsOverride") = CFSTR("kT200OptionFirmwareIsOverride");
const CFStringRef stub_s0021 __asm__("_kT200OptionOptions") = CFSTR("kT200OptionOptions");
const CFStringRef stub_s0022 __asm__("_kT200OptionRestoreInternal") = CFSTR("kT200OptionRestoreInternal");
const CFStringRef stub_s0023 __asm__("_kT200OptionSourceBundlePath") = CFSTR("kT200OptionSourceBundlePath");
const CFStringRef stub_s0024 __asm__("_kT200OptionTicket") = CFSTR("kT200OptionTicket");
const CFStringRef stub_s0025 __asm__("_kT200OptionUpdateType") = CFSTR("kT200OptionUpdateType");
const CFStringRef stub_s0026 __asm__("_kT200PersonalizationOption") = CFSTR("kT200PersonalizationOption");
const CFStringRef stub_s0027 __asm__("_kT200PreflightContextBootedOS") = CFSTR("kT200PreflightContextBootedOS");
const CFStringRef stub_s0028 __asm__("_kT200PreflightContextLimited") = CFSTR("kT200PreflightContextLimited");
const CFStringRef stub_s0029 __asm__("_kT200RestoreSystemPartition") = CFSTR("kT200RestoreSystemPartition");
const CFStringRef stub_s0030 __asm__("_kT200ReturnTagsInBI") = CFSTR("kT200ReturnTagsInBI");
const CFStringRef stub_s0031 __asm__("_kT200ReturnTagsInTssResponse") = CFSTR("kT200ReturnTagsInTssResponse");
const CFStringRef stub_s0032 __asm__("_kT200SkipFirmwareMapStore") = CFSTR("kT200SkipFirmwareMapStore");
const CFStringRef stub_s0033 __asm__("_kT200TagBMU") = CFSTR("kT200TagBMU");
const CFStringRef stub_s0034 __asm__("_kT200TagBMU2") = CFSTR("kT200TagBMU2");
const CFStringRef stub_s0035 __asm__("_kT200TagBoardID") = CFSTR("kT200TagBoardID");
const CFStringRef stub_s0036 __asm__("_kT200TagCertificateEpoch") = CFSTR("kT200TagCertificateEpoch");
const CFStringRef stub_s0037 __asm__("_kT200TagChipID") = CFSTR("kT200TagChipID");
const CFStringRef stub_s0038 __asm__("_kT200TagDeferredCommit") = CFSTR("kT200TagDeferredCommit");
const CFStringRef stub_s0039 __asm__("_kT200TagEFFV") = CFSTR("kT200TagEFFV");
const CFStringRef stub_s0040 __asm__("_kT200TagFAEnable") = CFSTR("kT200TagFAEnable");
const CFStringRef stub_s0041 __asm__("_kT200TagFAEnableOption") = CFSTR("kT200TagFAEnableOption");
const CFStringRef stub_s0042 __asm__("_kT200TagFWSkipSameVersion") = CFSTR("kT200TagFWSkipSameVersion");
const CFStringRef stub_s0043 __asm__("_kT200TagMeasurementDigest") = CFSTR("kT200TagMeasurementDigest");
const CFStringRef stub_s0044 __asm__("_kT200TagMeasurementFirmware") = CFSTR("kT200TagMeasurementFirmware");
const CFStringRef stub_s0045 __asm__("_kT200TagMeasurementFirmwarePlist") = CFSTR("kT200TagMeasurementFirmwarePlist");
const CFStringRef stub_s0046 __asm__("_kT200TagNonce") = CFSTR("kT200TagNonce");
const CFStringRef stub_s0047 __asm__("_kT200TagPreflightContext") = CFSTR("kT200TagPreflightContext");
const CFStringRef stub_s0048 __asm__("_kT200TagPreflightRequired") = CFSTR("kT200TagPreflightRequired");
const CFStringRef stub_s0049 __asm__("_kT200TagPreflightTickets") = CFSTR("kT200TagPreflightTickets");
const CFStringRef stub_s0050 __asm__("_kT200TagProductionMode") = CFSTR("kT200TagProductionMode");
const CFStringRef stub_s0051 __asm__("_kT200TagRequestFirmwareTicket") = CFSTR("kT200TagRequestFirmwareTicket");
const CFStringRef stub_s0052 __asm__("_kT200TagResponseFirmwareTicket") = CFSTR("kT200TagResponseFirmwareTicket");
const CFStringRef stub_s0053 __asm__("_kT200TagRevision") = CFSTR("kT200TagRevision");
const CFStringRef stub_s0054 __asm__("_kT200TagRollbackFWVer") = CFSTR("kT200TagRollbackFWVer");
const CFStringRef stub_s0055 __asm__("_kT200TagUniqueID") = CFSTR("kT200TagUniqueID");
const CFStringRef stub_s0056 __asm__("_kT200TagVNVEnable") = CFSTR("kT200TagVNVEnable");
const CFStringRef stub_s0057 __asm__("_kT200TagVNVEnableOption") = CFSTR("kT200TagVNVEnableOption");
const CFStringRef stub_s0058 __asm__("_kT200UpdaterForceFirmwareUpgrade") = CFSTR("kT200UpdaterForceFirmwareUpgrade");
const CFStringRef stub_s0059 __asm__("_kT200UpdaterIsTwoStageSupported") = CFSTR("kT200UpdaterIsTwoStageSupported");
const CFStringRef stub_s0060 __asm__("_kT200UpdaterOptions") = CFSTR("kT200UpdaterOptions");
const CFStringRef stub_s0061 __asm__("_kT200UpdaterRollbackFWVer") = CFSTR("kT200UpdaterRollbackFWVer");
#endif
