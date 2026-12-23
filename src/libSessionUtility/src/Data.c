// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_temp_AVAudioSessionErrorCodeActivationInterrupted") = NULL;
void *stub_p0001 __asm__("_temp_AVAudioSessionErrorCodeActivationStateUnchanged") = NULL;
const CFStringRef stub_s0000 __asm__("_kAudioSessionInterruptionNotification") = CFSTR("kAudioSessionInterruptionNotification");
const CFStringRef stub_s0001 __asm__("_kAudioSessionNotification_InterruptionInfoKey_InterruptionReason") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_InterruptionReason");
const CFStringRef stub_s0002 __asm__("_kAudioSessionNotification_InterruptionInfoKey_InterruptorBundleID") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_InterruptorBundleID");
const CFStringRef stub_s0003 __asm__("_kAudioSessionNotification_InterruptionInfoKey_InterruptorName") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_InterruptorName");
const CFStringRef stub_s0004 __asm__("_kAudioSessionNotification_InterruptionInfoKey_InterruptorSessionID") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_InterruptorSessionID");
const CFStringRef stub_s0005 __asm__("_kAudioSessionNotification_InterruptionInfoKey_State") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_State");
const CFStringRef stub_s0006 __asm__("_kAudioSessionNotification_InterruptionInfoKey_Type") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_Type");
const CFStringRef stub_s0007 __asm__("_kAudioSessionNotification_InterruptionInfoKey_WasSuspended") = CFSTR("kAudioSessionNotification_InterruptionInfoKey_WasSuspended");
const CFStringRef stub_s0008 __asm__("_kAudioSessionNotification_MicrophoneInjectionCapabilityChanged") = CFSTR("kAudioSessionNotification_MicrophoneInjectionCapabilityChanged");
const CFStringRef stub_s0009 __asm__("_kAudioSessionNotification_RouteChangeKey_SpatialEnabled") = CFSTR("kAudioSessionNotification_RouteChangeKey_SpatialEnabled");
const CFStringRef stub_s0010 __asm__("_kAudioSessionNotification_SpatialPreferencesChanged") = CFSTR("kAudioSessionNotification_SpatialPreferencesChanged");
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
unsigned char stub_z0000[64] __asm__("__ZN12CAXException15sWarningHandlerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZTT11CAException") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZTV11CAException") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZTV12CAXException") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZTVN4avas12StreamFormatE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZTVN4avas13ChannelLayoutE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("__ZTVN4avas14error_categoryE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("__ZTVN4avas15AggregateDeviceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("__ZTVN4avas15RouteIdentifierE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("__ZTVN4avas15SampleRateRangeE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("__ZTVN4avas17ActivationContextE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("__ZTVN4avas18ChannelDescriptionE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("__ZTVN4avas19RouteIdentifierCoreE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("__ZTVN4avas21AvailableStreamFormatE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("__ZTVN4avas21public_error_categoryE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("__ZTVN4avas24mxsession_error_categoryE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("__ZTVN4avas6client11StreamPrefsE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("__ZTVN4avas6client12SessionStateE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("__ZTVN4avas6client14TurnByTurnPrefE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("__ZTVN4avas6client16PolarPatternPrefE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("__ZTVN4avas6client17IOControllerPrefsE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("__ZTVN4avas6client9PortPrefsE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("__ZTVN4avas6server11VirtualPortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("__ZTVN4avas6server12ControlValueE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("__ZTVN4avas6server12Device_ClockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("__ZTVN4avas6server12HardwareInfoE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("__ZTVN4avas6server13ChangedObjectE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("__ZTVN4avas6server13IOStreamStateE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("__ZTVN4avas6server14PortInvariantsE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("__ZTVN4avas6server15ControlAndValueE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("__ZTVN4avas6server15PlatformSupportE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("__ZTVN4avas6server15VirtualPortListE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("__ZTVN4avas6server16EligiblePortListE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("__ZTVN4avas6server16SessionFullStateE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("__ZTVN4avas6server16SessionTokenListE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("__ZTVN4avas6server17IOControllerStateE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("__ZTVN4avas6server17ObjectDescriptionE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0037[64] __asm__("__ZTVN4avas6server18SessionServerStateE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("__ZTVN4avas6server19ConfigChangeSummaryE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0039[64] __asm__("__ZTVN4avas6server19HardwareSystemStateE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0040[64] __asm__("__ZTVN4avas6server19SelectorControlItemE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0041[64] __asm__("__ZTVN4avas6server20SessionUpdateSummaryE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0042[64] __asm__("__ZTVN4avas6server21CustomPropertyAddressE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0043[64] __asm__("__ZTVN4avas6server23MicrophoneConfigurationE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0044[64] __asm__("__ZTVN4avas6server3BoxE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0045[64] __asm__("__ZTVN4avas6server4PortE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0046[64] __asm__("__ZTVN4avas6server5ClockE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0047[64] __asm__("__ZTVN4avas6server6DeviceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0048[64] __asm__("__ZTVN4avas6server6DriverE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0049[64] __asm__("__ZTVN4avas6server7ControlE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0050[64] __asm__("__ZTVN4avas6server8HWStreamE") __attribute__((aligned(16))) = {0};
