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

@interface AVAudioApplicationSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioApplicationSpecification)
@interface AVAudioInterruptionNotificationInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioInterruptionNotificationInternal)
@interface AVAudioNotificationFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioNotificationFilter)
@interface AVAudioNotificationInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioNotificationInternal)
@interface AVAudioNotificationRouter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioNotificationRouter)
@interface AVAudioPropertyNotificationInternal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioPropertyNotificationInternal)
@interface AVAudioRemoteNotificationPayload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AVAudioRemoteNotificationPayload)
@interface IOCAggregateBuildDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCAggregateBuildDescription)
@interface IOCAudioConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCAudioConfig)
@interface IOCDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCDevice)
@interface IOCEventAudioIOClientStart : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventAudioIOClientStart)
@interface IOCEventAudioIOClientStop : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventAudioIOClientStop)
@interface IOCEventCachedStreamUpdateEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventCachedStreamUpdateEvent)
@interface IOCEventDeviceBuildRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventDeviceBuildRequest)
@interface IOCEventFormatChangeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventFormatChangeRequest)
@interface IOCEventIOResumeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventIOResumeRequest)
@interface IOCEventIOStopRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventIOStopRequest)
@interface IOCEventMute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCEventMute)
@interface IOCStateUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IOCStateUpdate)
