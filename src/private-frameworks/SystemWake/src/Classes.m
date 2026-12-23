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

@interface SWActiveSystemActivityRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWActiveSystemActivityRegistry)
@interface SWDeclareSystemActivityResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWDeclareSystemActivityResult)
@interface SWPreventSystemSleepAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWPreventSystemSleepAssertion)
@interface SWScheduledSystemWake : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWScheduledSystemWake)
@interface SWSystemActivityAcquisitionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemActivityAcquisitionDetails)
@interface SWSystemActivityAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemActivityAssertion)
@interface SWSystemActivityProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemActivityProvider)
@interface SWSystemSleepAssertionProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemSleepAssertionProvider)
@interface SWSystemSleepMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemSleepMonitor)
@interface SWSystemSleepMonitorAggregateState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemSleepMonitorAggregateState)
@interface SWSystemSleepMonitorProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWSystemSleepMonitorProvider)
@interface SWWakingTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SWWakingTimer)
