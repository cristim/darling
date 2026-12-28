/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#ifndef PHYSICSKIT_H
#define PHYSICSKIT_H

#define PHYSICSKIT_EXPORT __attribute__((visibility("default")))

#ifdef __OBJC__
#import <Foundation/Foundation.h>

/* GUESS: the superclasses. */
PHYSICSKIT_EXPORT
@interface PKPhysicsBody : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsContact : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldCustomBlock : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldDrag : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldElectric : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldLinearGravity : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldMagnetic : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldNoise : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldRadialGravity : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldSpring : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldTurbulence : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldVelocity : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsFieldVortex : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsGrid : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsJoint : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsJointDistance : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsJointPrismatic : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsJointRevolute : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsJointRope : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsJointWeld : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKPhysicsWorld : NSObject
@end

PHYSICSKIT_EXPORT
@interface PKRegion : NSObject
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

/* The parameters of these functions are not known; a caller's arguments are ignored. GUESS: the result types. */
PHYSICSKIT_EXPORT void *PKArrayFromCGPath(void);
PHYSICSKIT_EXPORT void *PKCGPathCreateFromArray(void);
PHYSICSKIT_EXPORT void *PKPathCreateFromCGPathWithOptions(void);
PHYSICSKIT_EXPORT void *fieldRepresentedObject(void);
PHYSICSKIT_EXPORT float PKGet_PTM_RATIO(void);
PHYSICSKIT_EXPORT float PKGet_INV_PTM_RATIO(void);
/* These are the names of publicly known simplex noise functions. No noise is computed. */
PHYSICSKIT_EXPORT float snoise2(void);
PHYSICSKIT_EXPORT float srdnoise3(void);

#ifdef __cplusplus
}

/* The parameter types come from the mangled names. GUESS: the result types. */
struct PKFieldSampleVec2;

class PKPath {
public:
	PHYSICSKIT_EXPORT void *createPath();
};

class PKCAether {
public:
	class Evaluator {
	public:
		PHYSICSKIT_EXPORT Evaluator(const PKCAether *aether);
		PHYSICSKIT_EXPORT void evalFieldsVec2(PKFieldSampleVec2 *samples, int count) const;
	};
};
#endif

#endif
