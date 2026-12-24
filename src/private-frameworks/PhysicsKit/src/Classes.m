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

@interface PKPhysicsBody : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsBody)
@interface PKPhysicsContact : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsContact)
@interface PKPhysicsField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsField)
@interface PKPhysicsFieldCustomBlock : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldCustomBlock)
@interface PKPhysicsFieldDrag : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldDrag)
@interface PKPhysicsFieldElectric : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldElectric)
@interface PKPhysicsFieldLinearGravity : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldLinearGravity)
@interface PKPhysicsFieldMagnetic : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldMagnetic)
@interface PKPhysicsFieldNoise : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldNoise)
@interface PKPhysicsFieldRadialGravity : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldRadialGravity)
@interface PKPhysicsFieldSpring : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldSpring)
@interface PKPhysicsFieldTurbulence : PKPhysicsFieldNoise {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldTurbulence)
@interface PKPhysicsFieldVelocity : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldVelocity)
@interface PKPhysicsFieldVortex : PKPhysicsField {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsFieldVortex)
@interface PKPhysicsGrid : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsGrid)
@interface PKPhysicsJoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsJoint)
@interface PKPhysicsJointDistance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsJointDistance)
@interface PKPhysicsJointPrismatic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsJointPrismatic)
@interface PKPhysicsJointRevolute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsJointRevolute)
@interface PKPhysicsJointRope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsJointRope)
@interface PKPhysicsJointWeld : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsJointWeld)
@interface PKPhysicsWorld : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPhysicsWorld)
@interface PKQuadTree : NSObject {
	id quadTree;
}
@end
STUBGEN_CLASS_IMPL(PKQuadTree)
@interface PKRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKRegion)
