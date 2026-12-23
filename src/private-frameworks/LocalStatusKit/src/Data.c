// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_$s14LocalStatusKit012LSKPublishedB8SequenceV13AsyncIteratorV4nextxSgyYaKFTu") = NULL;
void *stub_p0001 __asm__("_$s14LocalStatusKit08LSKLocalB6ClientC6status3forAA012LSKPublishedB0VyxG7initial_AA0hB8SequenceVyAHs5Error_pGSg7updatestAA6LSKKeyVyxG_tYaKSeRzSERzSQRzs8SendableRzlFTu") = NULL;
void *stub_p0002 __asm__("_$s14LocalStatusKit08LSKLocalB6ClientC7publish_3for7optionsAA012LSKPublishedB0VyxG7initial_AA0iB8SequenceVyAIs5Error_pGSg7updatestx_AA6LSKKeyVyxGAA16LSKStatusOptionsVtYaKSeRzSERzSQRzs8SendableRzlFTu") = NULL;
void *stub_p0003 __asm__("_$s14LocalStatusKit08LSKLocalB6ClientC9subscribe2toAA23LSKObservationsSequenceVySayAA0dB11ObservationVyxGGs5Error_pGAA6LSKKeyVyxG_tYaKSeRzSERzs8SendableRzlFTu") = NULL;
void *stub_p0004 __asm__("_$s14LocalStatusKit23LSKObservationsSequenceV13AsyncIteratorV4nextxSgyYaKFTu") = NULL;
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s10Foundation11FormatStyleP14LocalStatusKitAD22TinyDateRangeFormatterVRszrlE4tinyAFvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0V13pendingDeviesSayAA20LSKDestinationDeviceVGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0V16debugDescriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0V3keyAA6LSKKeyVyxGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0V5valuexSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0V7devicesSayAA20LSKDestinationDeviceVGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0VMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0VyxGSEAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0VyxGSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0VyxGSeAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s14LocalStatusKit012LSKPublishedB0VyxGs28CustomDebugStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s14LocalStatusKit012LSKPublishedB8SequenceV13AsyncIteratorVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s14LocalStatusKit012LSKPublishedB8SequenceV13AsyncIteratorVyxq__GScIAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s14LocalStatusKit012LSKPublishedB8SequenceVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s14LocalStatusKit012LSKPublishedB8SequenceVyxq_GSciAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s14LocalStatusKit07PublishB10InvocationC10ParametersV3keyAA6LSKKeyVy10Foundation4DataVGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s14LocalStatusKit07PublishB10InvocationC10ParametersV7optionsAA16LSKStatusOptionsVvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s14LocalStatusKit07PublishB10InvocationC10ParametersV7payload10Foundation4DataVSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s14LocalStatusKit07PublishB10InvocationC10ParametersVMn") __attribute__((aligned(16))) = {0};
