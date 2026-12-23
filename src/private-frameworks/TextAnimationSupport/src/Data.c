// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s10Foundation4DateV20TextAnimationSupportE012timeShiftForC19GlassWipeTransitionSdvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyC11Observation10ObservableAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyC8progressSdSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyCACycfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyCMm") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s20TextAnimationSupport16AODProgressProxyCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s7SwiftUI4TextV0C16AnimationSupportE23textGlassWipeTransition9alignmentQrAA19HorizontalAlignmentV_tFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s7SwiftUI4TextV0C16AnimationSupportE23textGlassWipeTransitionQryFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE023textGlassWipeTransitionH10SubvariantyQrSSSgFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE27textGlassWipeTransitionTint5colorQrAA5ColorVSg_tFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE28textGlassWipeTransitionFrostyQrSfSgFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE31textGlassWipeTransitionAnimatedyQrSbFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE34textGlassWipeTransitionDynamicFontyQrSbFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE39textGlassWipeTransitionAODProgressProxyyQrAD0kL0CSgFQOMQ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s7SwiftUI4ViewP20TextAnimationSupportE41textGlassWipeTransitionReduceTransparencyyQrSbFQOMQ") __attribute__((aligned(16))) = {0};
