/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#import <PencilKit/PKStrokePath.h>
#include "PKSpline.h"

enum { X, Y, TIME, WIDTH, HEIGHT, OPACITY, FORCE, AZIMUTH, ALTITUDE, DIMENSION };
_Static_assert(DIMENSION <= PK_SPLINE_MAX_DIMENSION, "a point fits into the spline functions");

@implementation PKStrokePoint

- (instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size
			 opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude
{
	if ((self = [super init])) {
		_location = location;
		_timeOffset = timeOffset;
		_size = size;
		/*
		 * QUIRK: opacity and force have no upper limit, the azimuth is brought into -pi...pi, and the altitude is limited to
		 * 0...pi/2. macOS also rounds them to 16 bits, which is left out here. Evidence: black-box observation with the
		 * public API on macOS 26.7.3 (tier 2). Test: tests/src/pencilkit_drawing.swift.
		 */
		_opacity = MAX(opacity, 0);
		_force = MAX(force, 0);
		_azimuth = remainder(azimuth, 2 * M_PI);
		_altitude = MIN(MAX(altitude, 0), M_PI_2);
	}
	return self;
}

- (id)copyWithZone:(NSZone *)zone
{
	return self;
}

@end

static PKStrokePoint *point_from_values(const double *v)
{
	return [[PKStrokePoint alloc] initWithLocation:CGPointMake(v[X], v[Y]) timeOffset:v[TIME] size:CGSizeMake(v[WIDTH], v[HEIGHT])
					       opacity:v[OPACITY] force:v[FORCE] azimuth:v[AZIMUTH] altitude:v[ALTITUDE]];
}

@implementation PKFloatRange

- (instancetype)initWithLowerBound:(CGFloat)lowerBound upperBound:(CGFloat)upperBound
{
	if ((self = [super init])) {
		_lowerBound = lowerBound;
		_upperBound = upperBound;
	}
	return self;
}

- (id)copyWithZone:(NSZone *)zone
{
	return self;
}

@end

@implementation PKStrokePath {
	NSArray<PKStrokePoint *> *_points;
	NSData *_values; /* DIMENSION doubles for each control point */
}

- (instancetype)initWithControlPoints:(NSArray<PKStrokePoint *> *)controlPoints creationDate:(NSDate *)creationDate
{
	if ((self = [super init])) {
		_points = [controlPoints copy];
		_creationDate = [creationDate copy];
		NSMutableData *values = [NSMutableData dataWithLength:_points.count * DIMENSION * sizeof(double)];
		double *v = values.mutableBytes;
		for (PKStrokePoint *p in _points) {
			const double point[DIMENSION] = { p.location.x, p.location.y, p.timeOffset, p.size.width, p.size.height,
							  p.opacity, p.force, p.azimuth, p.altitude };
			memcpy(v, point, sizeof(point));
			v += DIMENSION;
		}
		_values = values;
	}
	return self;
}

- (instancetype)init
{
	return [self initWithControlPoints:@[] creationDate:[NSDate date]];
}

- (id)copyWithZone:(NSZone *)zone
{
	return self;
}

- (NSUInteger)count
{
	return _points.count;
}

- (PKStrokePoint *)pointAtIndex:(NSUInteger)i
{
	return _points[i];
}

- (PKStrokePoint *)objectAtIndexedSubscript:(NSUInteger)i
{
	return _points[i];
}

- (CGPoint)interpolatedLocationAt:(CGFloat)parametricValue
{
	double v[DIMENSION];
	PKSplineEvaluate(_values.bytes, _points.count, DIMENSION, parametricValue, v);
	return CGPointMake(v[X], v[Y]);
}

- (PKStrokePoint *)interpolatedPointAt:(CGFloat)parametricValue
{
	double v[DIMENSION];
	PKSplineEvaluate(_values.bytes, _points.count, DIMENSION, parametricValue, v);
	return point_from_values(v);
}

- (CGFloat)parametricValue:(CGFloat)parametricValue offsetByDistance:(CGFloat)distanceStep
{
	return PKSplineOffsetByDistance(_values.bytes, _points.count, DIMENSION, parametricValue, distanceStep);
}

- (CGFloat)parametricValue:(CGFloat)parametricValue offsetByTime:(NSTimeInterval)timeStep
{
	return PKSplineOffsetByValue(_values.bytes, _points.count, DIMENSION, TIME, parametricValue, timeStep);
}

- (void)enumerateInRange:(PKFloatRange *)range next:(CGFloat (NS_NOESCAPE ^)(CGFloat))next block:(void (NS_NOESCAPE ^)(PKStrokePoint *, BOOL *))block
{
	if (_points.count == 0)
		return;
	CGFloat t = MAX(range.lowerBound, 0), end = MIN(range.upperBound, _points.count - 1);
	BOOL stop = NO;
	while (t <= end && !stop) {
		block([self interpolatedPointAt:t], &stop);
		CGFloat following = next(t);
		/* At the end of the curve, or with a step of 0, the value does not grow any more. */
		if (!(following - t >= PK_SPLINE_SMALLEST_STEP))
			break;
		t = following;
	}
}

- (void)enumerateInterpolatedPointsInRange:(PKFloatRange *)range strideByDistance:(CGFloat)distanceStep usingBlock:(void (NS_NOESCAPE ^)(PKStrokePoint *, BOOL *))block
{
	[self enumerateInRange:range next:^(CGFloat t) { return [self parametricValue:t offsetByDistance:distanceStep]; } block:block];
}

- (void)enumerateInterpolatedPointsInRange:(PKFloatRange *)range strideByTime:(NSTimeInterval)timeStep usingBlock:(void (NS_NOESCAPE ^)(PKStrokePoint *, BOOL *))block
{
	[self enumerateInRange:range next:^(CGFloat t) { return [self parametricValue:t offsetByTime:timeStep]; } block:block];
}

- (void)enumerateInterpolatedPointsInRange:(PKFloatRange *)range strideByParametricStep:(CGFloat)parametricStep usingBlock:(void (NS_NOESCAPE ^)(PKStrokePoint *, BOOL *))block
{
	[self enumerateInRange:range next:^(CGFloat t) { return t + parametricStep; } block:block];
}

@end
