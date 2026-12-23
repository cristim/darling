// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_FLIgnoreQuotaFilename") = NULL;
void *stub_p0001 __asm__("_FLUploadImmediately") = NULL;
void *stub_p0002 __asm__("_FL_LOG_SIGNPOSTS") = NULL;
const CFStringRef stub_s0000 __asm__("_FLErrorDomain") = CFSTR("FLErrorDomain");
const CFStringRef stub_s0001 __asm__("_FLUploadHeadersKey") = CFSTR("FLUploadHeadersKey");
const double stub_n0000 __asm__("_FeedbackLoggerVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_FeedbackLoggerVersionString") = "";
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO10productionyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO11developmentyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO21InternalSwiftProtobuf4EnumAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO2qayA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO4seedyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO5carryyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO8allCasesSayACGvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantO8rawValueSivpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantOSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantOSYAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s14FeedbackLogger32Com_Apple_Ve_Common_BuildVariantOs12CaseIterableAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV12buildVariantAA0c1_d1_e1_f6_BuildK0OvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV13unknownFields21InternalSwiftProtobuf14UnknownStorageVvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV15hasBuildVariantSbvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV21InternalSwiftProtobuf19_ProtoNameProvidingAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV21InternalSwiftProtobuf26_MessageImplementationBaseAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV21InternalSwiftProtobuf7MessageAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentV9hashValueSivpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentVSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentVSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("_$s14FeedbackLogger45Com_Apple_Ve_Common_Headers_IngestEnvironmentVs28CustomDebugStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_kMaxBatchContinuesDuration") __attribute__((aligned(16))) = {0};
