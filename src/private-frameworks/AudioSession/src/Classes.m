// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Answers every message it does not implement with a zero result and reports it to libdarlingstubs.
#define STUBGEN_CLASS_IMPL(name) \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	@end

@interface AVAudioAggregateStreamMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioAggregateStreamMapping)
@interface AVAudioAggregateStreamTopology : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioAggregateStreamTopology)
@interface AVAudioApplication : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioApplication)
@interface AVAudioDeviceBasedRouteTopology : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioDeviceBasedRouteTopology)
@interface AVAudioDoubleRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioDoubleRange)
@interface AVAudioFloatRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioFloatRange)
@interface AVAudioHardwareAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareAddress)
@interface AVAudioHardwareObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareObject)
@interface AVAudioHardwareControl : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareControl)
@interface AVAudioHardwareBooleanControl : AVAudioHardwareControl {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareBooleanControl)
@interface AVAudioHardwareBox : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareBox)
@interface AVAudioHardwareClock : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareClock)
@interface AVAudioHardwareConfigurationChangeEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareConfigurationChangeEvent)
@interface AVAudioHardwareDefaultRouteChangeEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareDefaultRouteChangeEvent)
@interface AVAudioHardwareDevice : AVAudioHardwareClock {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareDevice)
@interface AVAudioHardwareDriver : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareDriver)
@interface AVAudioHardwareLevelControl : AVAudioHardwareControl {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareLevelControl)
@interface AVAudioHardwareObjectChangeEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareObjectChangeEvent)
@interface AVAudioHardwarePort : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwarePort)
@interface AVAudioHardwareSelectorControl : AVAudioHardwareControl {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareSelectorControl)
@interface AVAudioHardwareSelectorItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareSelectorItem)
@interface AVAudioHardwareSliderControl : AVAudioHardwareControl {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareSliderControl)
@interface AVAudioHardwareStereoPanControl : AVAudioHardwareControl {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareStereoPanControl)
@interface AVAudioHardwareStream : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareStream)
@interface AVAudioHardwareStreamIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareStreamIdentifier)
@interface AVAudioHardwareSystem : AVAudioHardwareObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioHardwareSystem)
@interface AVAudioIOClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioIOClient)
@interface AVAudioIOController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioIOController)
@interface AVAudioIOStateChangeEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioIOStateChangeEvent)
@interface AVAudioIOStream : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioIOStream)
@interface AVAudioInterruptionNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioInterruptionNotification)
@interface AVAudioNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioNotification)
@interface AVAudioNotificationCenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioNotificationCenter)
@interface AVAudioPlatform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioPlatform)
@interface AVAudioPropertyNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioPropertyNotification)
@interface AVAudioRouteTopology : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioRouteTopology)
@interface AVAudioRoutingArbiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioRoutingArbiter)
@interface AVAudioSecureSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSecureSession)
@interface AVAudioSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSession)
@interface AVAudioSessionCapability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionCapability)
@interface AVAudioSessionChannelDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionChannelDescription)
@interface AVAudioSessionDataSourceDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionDataSourceDescription)
@interface AVAudioSessionDriftCompensationDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionDriftCompensationDescription)
@interface AVAudioSessionGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionGroup)
@interface AVAudioSessionIOBinding : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionIOBinding)
@interface AVAudioSessionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionManager)
@interface AVAudioSessionPlayStateInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionPlayStateInfo)
@interface AVAudioSessionPortDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionPortDescription)
@interface AVAudioSessionPortExtensionBluetoothMicrophone : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionPortExtensionBluetoothMicrophone)
@interface AVAudioSessionReflectorPortDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionReflectorPortDescription)
@interface AVAudioSessionRouteDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSessionRouteDescription)
@interface AVAudioUIntegerRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioUIntegerRange)
