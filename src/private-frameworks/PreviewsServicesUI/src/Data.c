// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const double stub_n0000 __asm__("_PreviewsServicesUIVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_PreviewsServicesUIVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s11MessageType18PreviewsServicesUI05SceneA0PTl") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s18PreviewsServicesUI12SceneMessageMp") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s18PreviewsServicesUI12SceneMessageP0E4TypeAC_SYTn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s18PreviewsServicesUI12SceneMessageP11fenceHandleSo07UVFenceG0CSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s18PreviewsServicesUI12SceneMessageP11messageType0eG0QzvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s18PreviewsServicesUI12SceneMessageP11messageType11fenceHandle7payloadx0eG0Qz_So07UVFenceI0CSgSDySSypGtKcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s18PreviewsServicesUI12SceneMessageP18payloadDescriptionSSSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s18PreviewsServicesUI12SceneMessageP7payloadSDySSypGSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s18PreviewsServicesUI12SceneMessagePAAE11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s18PreviewsServicesUI12SceneMessagePAAE17timingDescriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s18PreviewsServicesUI12SceneMessagePAAE18payloadDescriptionSSSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s18PreviewsServicesUI12SceneMessagePAAE6timingAA0D12UpdateTimingOvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s18PreviewsServicesUI12SceneMessagePs23CustomStringConvertibleTb") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s18PreviewsServicesUI12SceneMessageTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedV11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedV8rawValueSivpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedVSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedVSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedVSYAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$s18PreviewsServicesUI15SceneUpdateSeedVs23CustomStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingO07unknownF5Errors0H0_pvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingO11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingO5asyncyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingO6fencedyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingO8rawValueSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingOSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingOSYAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("_$s18PreviewsServicesUI17SceneUpdateTimingOs23CustomStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV13preferredSizeSo6CGSizeVSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV15dictionaryValueSDySSypGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationO11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0037[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationO13landscapeLeftyA2EmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationO14landscapeRightyA2EmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0039[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationO18portraitUpsideDownyA2EmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0040[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationO8portraityA2EmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0041[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationO8rawValueSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0042[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0043[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0044[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationOSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0045[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0046[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationOSYAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0047[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20InterfaceOrientationOs23CustomStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0048[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV20preferredOrientationAC09InterfaceG0OvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0049[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesV7defaultACvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0050[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0051[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0052[64] __asm__("_$s18PreviewsServicesUI18PreviewPreferencesVs23CustomStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0053[64] __asm__("_$s18PreviewsServicesUI19WindowChromeContextV6radius12CoreGraphics7CGFloatVvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0054[64] __asm__("_$s18PreviewsServicesUI19WindowChromeContextVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0055[64] __asm__("_$s18PreviewsServicesUI19WindowChromeContextVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0056[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO10fontPickeryA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0057[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO10printPanelyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0058[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO10shareSheetyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0059[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO11colorPickeryA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0060[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO14documentPickeryA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0061[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO15documentBrowseryA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0062[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO15sceneActivationyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0063[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO5childyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0064[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO5sheetyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0065[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO7unknownyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0066[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO8appModalyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0067[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationO8rawValueSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0068[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0069[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0070[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationOSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0071[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0072[64] __asm__("_$s18PreviewsServicesUI22SuppressedPresentationOSYAAMc") __attribute__((aligned(16))) = {0};
