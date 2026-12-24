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

@interface AUAudioUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUAudioUnit)
@interface AUAudioUnitBus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUAudioUnitBus)
@interface AUAudioUnitBusArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUAudioUnitBusArray)
@interface AUAudioUnitPreset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUAudioUnitPreset)
@interface AUAudioUnitV2Bridge : AUAudioUnit {
}
@end
STUBGEN_CLASS_IMPL(AUAudioUnitV2Bridge)
@interface AUHostExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUHostExtensionContext)
@interface AUHostingServiceDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUHostingServiceDelegate)
@interface AUHostingServiceInstanceMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUHostingServiceInstanceMap)
@interface AUParameterNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AUParameterNode)
@interface AUParameter : AUParameterNode {
}
@end
STUBGEN_CLASS_IMPL(AUParameter)
@interface AUParameterGroup : AUParameterNode {
}
@end
STUBGEN_CLASS_IMPL(AUParameterGroup)
@interface AUParameterTree : AUParameterGroup {
}
@end
STUBGEN_CLASS_IMPL(AUParameterTree)
@interface AURemoteExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AURemoteExtensionContext)
@interface AURemoteHost : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AURemoteHost)
@interface AVAudioChannelGroupSemantics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioChannelGroupSemantics)
@interface AVAudioSemantics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioSemantics)
@interface AVHapticEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVHapticEvent)
@interface AVHapticPlayerParameterCurve : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVHapticPlayerParameterCurve)
@interface AVHapticPlayerParameterCurveControlPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVHapticPlayerParameterCurveControlPoint)
@interface AVHapticProcessTaskToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVHapticProcessTaskToken)
@interface AudioComponentRegistrar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AudioComponentRegistrar)
#ifdef __x86_64__
@interface _ACCarbonComponentCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ACCarbonComponentCache)
#endif
@interface _AUAudioUnitV3ViewFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_AUAudioUnitV3ViewFactory)
@interface _RemoteAUv2ViewFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_RemoteAUv2ViewFactory)
