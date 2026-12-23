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

@interface BMDSL : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSL)
@interface BMDSLAggregator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLAggregator)
@interface BMDSLArgumentTransform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLArgumentTransform)
@interface BMDSLArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLArray)
@interface BMDSLBaseCodable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLBaseCodable)
@interface BMDSLClassTransform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLClassTransform)
@interface BMDSLClasses : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLClasses)
@interface BMDSLCollect : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLCollect)
@interface BMDSLFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLFilter)
@interface BMDSLGraphValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLGraphValidator)
@interface BMDSLInstanceTransform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLInstanceTransform)
@interface BMDSLJSONAllowedClasses : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLJSONAllowedClasses)
@interface BMDSLJSONArchiver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLJSONArchiver)
@interface BMDSLJSONCoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLJSONCoder)
@interface BMDSLJSONUnarchiver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLJSONUnarchiver)
@interface BMDSLKeyPathSelector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLKeyPathSelector)
@interface BMDSLKeyPathTransform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLKeyPathTransform)
@interface BMDSLMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLMap)
@interface BMDSLMerge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLMerge)
@interface BMDSLMultiKeyPathsTransform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLMultiKeyPathsTransform)
@interface BMDSLOrderedMerge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLOrderedMerge)
@interface BMDSLState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLState)
@interface BMDSLSubscribeOn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLSubscribeOn)
@interface BMDSLSubscriber : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLSubscriber)
@interface BMDSLTransformInvocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLTransformInvocation)
@interface BMDSLTransforms : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLTransforms)
@interface BMDSLTumblingWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLTumblingWindowAssigner)
@interface BMDSLWindowAssigner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLWindowAssigner)
@interface BMDSLWindower : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDSLWindower)
@interface _BMDSLStatePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMDSLStatePublisher)
@interface _BMDSLStatePublisherInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMDSLStatePublisherInner)
@interface _BPSSubscribeOnInner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BPSSubscribeOnInner)
