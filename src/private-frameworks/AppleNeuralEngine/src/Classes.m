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

@interface _ANEBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEBuffer)
@interface _ANEChainingRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEChainingRequest)
@interface _ANEClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEClient)
@interface _ANECloneHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANECloneHelper)
@interface _ANEDaemonConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEDaemonConnection)
@interface _ANEDataReporter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEDataReporter)
@interface _ANEDeviceController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEDeviceController)
@interface _ANEDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEDeviceInfo)
@interface _ANEErrors : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEErrors)
@interface _ANEHashEncoding : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEHashEncoding)
@interface _ANEIOSurfaceObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEIOSurfaceObject)
@interface _ANEIOSurfaceOutputSets : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEIOSurfaceOutputSets)
@interface _ANEInMemoryModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEInMemoryModel)
@interface _ANEInMemoryModelDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEInMemoryModelDescriptor)
@interface _ANEInputBuffersReady : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEInputBuffersReady)
@interface _ANELog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANELog)
@interface _ANEModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEModel)
@interface _ANEModelInstanceParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEModelInstanceParameters)
@interface _ANEModelToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEModelToken)
@interface _ANEOutputSetEnqueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEOutputSetEnqueue)
@interface _ANEPerformanceStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEPerformanceStats)
@interface _ANEPerformanceStatsIOSurface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEPerformanceStatsIOSurface)
@interface _ANEProcedureData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEProcedureData)
@interface _ANEProgramForEvaluation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEProgramForEvaluation)
@interface _ANEProgramIOSurfacesMapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEProgramIOSurfacesMapper)
@interface _ANEQoSMapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEQoSMapper)
@interface _ANERequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANERequest)
@interface _ANESandboxingHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANESandboxingHelper)
@interface _ANESharedEvents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANESharedEvents)
@interface _ANESharedSignalEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANESharedSignalEvent)
@interface _ANESharedWaitEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANESharedWaitEvent)
@interface _ANEStrings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEStrings)
@interface _ANEVirtualClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEVirtualClient)
@interface _ANEWeight : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_ANEWeight)
