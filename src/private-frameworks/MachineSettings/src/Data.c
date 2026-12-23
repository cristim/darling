// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <CoreFoundation/CoreFoundation.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_NSSoundSettingsChangedNotificationName") = NULL;
void *stub_p0001 __asm__("_TrackPadCornerClickBehavior") = NULL;
void *stub_p0002 __asm__("_TrackPadEnableSecondaryClick") = NULL;
void *stub_p0003 __asm__("_TrackPadRotateGesture") = NULL;
void *stub_p0004 __asm__("_TrackpadFourFingerHorizSwipeGesture") = NULL;
void *stub_p0005 __asm__("_TrackpadFourFingerNavigationHorizSwipeGesture") = NULL;
void *stub_p0006 __asm__("_TrackpadFourFingerNavigationVertSwipeGesture") = NULL;
void *stub_p0007 __asm__("_TrackpadFourFingerVertSwipeGesture") = NULL;
void *stub_p0008 __asm__("_TrackpadPinchGesture") = NULL;
void *stub_p0009 __asm__("_TrackpadThreeFingerSwipeGesture") = NULL;
const CFStringRef stub_s0000 __asm__("_DelayUntilRepeatKey") = CFSTR("DelayUntilRepeatKey");
const CFStringRef stub_s0001 __asm__("_DoubleClickThresholdTimeKey") = CFSTR("DoubleClickThresholdTimeKey");
const CFStringRef stub_s0002 __asm__("_FNStateKey") = CFSTR("FNStateKey");
const CFStringRef stub_s0003 __asm__("_IgnoreTrackpadIfMousePresentKey") = CFSTR("IgnoreTrackpadIfMousePresentKey");
const CFStringRef stub_s0004 __asm__("_KeyRepeatIntervalKey") = CFSTR("KeyRepeatIntervalKey");
const CFStringRef stub_s0005 __asm__("_ModifierMappingKey") = CFSTR("ModifierMappingKey");
const CFStringRef stub_s0006 __asm__("_MouseButtonClickBehaviorKey") = CFSTR("MouseButtonClickBehaviorKey");
const CFStringRef stub_s0007 __asm__("_MouseScalingKey") = CFSTR("MouseScalingKey");
const CFStringRef stub_s0008 __asm__("_NewIgnoreTrackpadIfMousePresentKey") = CFSTR("NewIgnoreTrackpadIfMousePresentKey");
const CFStringRef stub_s0009 __asm__("_ScrollWheelScalingKey") = CFSTR("ScrollWheelScalingKey");
const CFStringRef stub_s0010 __asm__("_SwapMouseButtonsStateKey") = CFSTR("SwapMouseButtonsStateKey");
const CFStringRef stub_s0011 __asm__("_TrackPadIgnoreTypingKey") = CFSTR("TrackPadIgnoreTypingKey");
const CFStringRef stub_s0012 __asm__("_TrackPadScalingKey") = CFSTR("TrackPadScalingKey");
const CFStringRef stub_s0013 __asm__("_TrackPadScrollBehaviorKey") = CFSTR("TrackPadScrollBehaviorKey");
const CFStringRef stub_s0014 __asm__("_TrackPadScrollingKey") = CFSTR("TrackPadScrollingKey");
const CFStringRef stub_s0015 __asm__("_TrackPadTapBehaviorKey") = CFSTR("TrackPadTapBehaviorKey");
const CFStringRef stub_s0016 __asm__("_UseLinearAccelerationKey") = CFSTR("UseLinearAccelerationKey");
const CFStringRef stub_s0017 __asm__("_XServeLockEnclosureStateKey") = CFSTR("XServeLockEnclosureStateKey");
