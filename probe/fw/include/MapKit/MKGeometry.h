/*
 This file is part of Darling.

 Copyright (C) 2026 Lubos Dolezel

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#ifndef _MKGeometry_H_
#define _MKGeometry_H_

#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#include <math.h>

#ifdef __cplusplus
extern "C" {
#endif

// The size of a map region in degrees of latitude and longitude.
// QUIRK: MKCoordinateSpan and MKCoordinateRegion are unnamed struct typedefs, so their type encodings are
// {?=dd} and {?={CLLocationCoordinate2D=dd}{?=dd}} (CLLocationCoordinate2D itself is a named struct); the
// Swift overlay compares NSValue encodings against these. Not documented. Evidence: black-box observation
// on macOS 26.7.3 x86_64 (tier 2). Test: test_quirk_span_encoding_is_anonymous_struct in
// tests/src/mapkit_geometry_nsvalue.m
typedef struct
{
    CLLocationDegrees latitudeDelta;
    CLLocationDegrees longitudeDelta;
} MKCoordinateSpan;

// A region of the map: its center coordinate and the span around it.
typedef struct
{
    CLLocationCoordinate2D center;
    MKCoordinateSpan span;
} MKCoordinateRegion;

static inline MKCoordinateSpan MKCoordinateSpanMake(CLLocationDegrees latitudeDelta, CLLocationDegrees longitudeDelta)
{
    MKCoordinateSpan span;
    span.latitudeDelta = latitudeDelta;
    span.longitudeDelta = longitudeDelta;
    return span;
}

static inline MKCoordinateRegion MKCoordinateRegionMake(CLLocationCoordinate2D centerCoordinate, MKCoordinateSpan span)
{
    MKCoordinateRegion region;
    region.center = centerCoordinate;
    region.span = span;
    return region;
}

// A point, size and rectangle on the two-dimensional map projection.
typedef struct {
    double x;
    double y;
} MKMapPoint;

typedef struct {
    double width;
    double height;
} MKMapSize;

typedef struct {
    MKMapPoint origin;
    MKMapSize size;
} MKMapRect;

FOUNDATION_EXPORT const MKMapSize MKMapSizeWorld;
FOUNDATION_EXPORT const MKMapRect MKMapRectWorld;
FOUNDATION_EXPORT const MKMapRect MKMapRectNull;

static inline MKMapPoint MKMapPointMake(double x, double y)
{
    MKMapPoint point = { x, y };
    return point;
}

static inline MKMapSize MKMapSizeMake(double width, double height)
{
    MKMapSize size = { width, height };
    return size;
}

static inline MKMapRect MKMapRectMake(double x, double y, double width, double height)
{
    MKMapRect rect = { { x, y }, { width, height } };
    return rect;
}

static inline BOOL MKMapRectIsNull(MKMapRect rect)
{
    return isinf(rect.origin.x) || isinf(rect.origin.y);
}

// The rectangle that MKMapRectContainsPoint tests includes all of its edges.
FOUNDATION_EXPORT BOOL MKMapRectContainsPoint(MKMapRect rect, MKMapPoint point);
FOUNDATION_EXPORT BOOL MKMapRectContainsRect(MKMapRect rect1, MKMapRect rect2);
FOUNDATION_EXPORT BOOL MKMapRectIntersectsRect(MKMapRect rect1, MKMapRect rect2);
FOUNDATION_EXPORT MKMapRect MKMapRectUnion(MKMapRect rect1, MKMapRect rect2);
FOUNDATION_EXPORT MKMapRect MKMapRectIntersection(MKMapRect rect1, MKMapRect rect2);
FOUNDATION_EXPORT MKMapRect MKMapRectInset(MKMapRect rect, double dx, double dy);
FOUNDATION_EXPORT MKMapRect MKMapRectOffset(MKMapRect rect, double dx, double dy);
FOUNDATION_EXPORT void MKMapRectDivide(MKMapRect rect, MKMapRect *slice, MKMapRect *remainder, double amount, CGRectEdge edge);
FOUNDATION_EXPORT BOOL MKMapRectSpans180thMeridian(MKMapRect rect);
FOUNDATION_EXPORT MKMapRect MKMapRectRemainder(MKMapRect rect);

FOUNDATION_EXPORT MKMapPoint MKMapPointForCoordinate(CLLocationCoordinate2D coordinate);
FOUNDATION_EXPORT CLLocationCoordinate2D MKCoordinateForMapPoint(MKMapPoint mapPoint);
FOUNDATION_EXPORT MKCoordinateRegion MKCoordinateRegionForMapRect(MKMapRect rect);
FOUNDATION_EXPORT MKCoordinateRegion MKCoordinateRegionMakeWithDistance(CLLocationCoordinate2D centerCoordinate, CLLocationDistance latitudinalMeters, CLLocationDistance longitudinalMeters);
FOUNDATION_EXPORT CLLocationDistance MKMetersPerMapPointAtLatitude(CLLocationDegrees latitude);
FOUNDATION_EXPORT double MKMapPointsPerMeterAtLatitude(CLLocationDegrees latitude);
FOUNDATION_EXPORT CLLocationDistance MKMetersBetweenMapPoints(MKMapPoint a, MKMapPoint b);

static inline double MKMapRectGetMinX(MKMapRect rect) { return rect.origin.x; }
static inline double MKMapRectGetMinY(MKMapRect rect) { return rect.origin.y; }
static inline double MKMapRectGetMidX(MKMapRect rect) { return rect.origin.x + rect.size.width / 2.0; }
static inline double MKMapRectGetMidY(MKMapRect rect) { return rect.origin.y + rect.size.height / 2.0; }
static inline double MKMapRectGetMaxX(MKMapRect rect) { return rect.origin.x + rect.size.width; }
static inline double MKMapRectGetMaxY(MKMapRect rect) { return rect.origin.y + rect.size.height; }
static inline double MKMapRectGetWidth(MKMapRect rect) { return rect.size.width; }
static inline double MKMapRectGetHeight(MKMapRect rect) { return rect.size.height; }
static inline BOOL MKMapPointEqualToPoint(MKMapPoint point1, MKMapPoint point2) { return point1.x == point2.x && point1.y == point2.y; }
static inline BOOL MKMapSizeEqualToSize(MKMapSize size1, MKMapSize size2) { return size1.width == size2.width && size1.height == size2.height; }
static inline BOOL MKMapRectEqualToRect(MKMapRect rect1, MKMapRect rect2) { return MKMapPointEqualToPoint(rect1.origin, rect2.origin) && MKMapSizeEqualToSize(rect1.size, rect2.size); }
static inline BOOL MKMapRectIsEmpty(MKMapRect rect) { return MKMapRectIsNull(rect) || (rect.size.width == 0.0 && rect.size.height == 0.0); }

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_BEGIN

@interface NSValue (MKGeometryAdditions)

+ (instancetype)valueWithMKCoordinate:(CLLocationCoordinate2D)coordinate;
+ (instancetype)valueWithMKCoordinateSpan:(MKCoordinateSpan)span;
@property (readonly) CLLocationCoordinate2D MKCoordinateValue;
@property (readonly) MKCoordinateSpan MKCoordinateSpanValue;

@end

NS_ASSUME_NONNULL_END

#endif
