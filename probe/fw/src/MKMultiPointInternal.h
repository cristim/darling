/*
 This file is part of Darling.

 Copyright (C) 2026 Darling developers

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

#ifndef _MKMultiPointInternal_H_
#define _MKMultiPointInternal_H_

#import <CoreLocation/CoreLocation.h>
#import <MapKit/MKMultiPoint.h>
#include <math.h>

// The latitude and longitude extent of a set of coordinates.
typedef struct
{
    CLLocationDegrees minLatitude, maxLatitude, minLongitude, maxLongitude;
} DarlingMKBounds;

static inline DarlingMKBounds DarlingMKEmptyBounds(void)
{
    DarlingMKBounds bounds = { INFINITY, -INFINITY, INFINITY, -INFINITY };
    return bounds;
}

static inline MKMapRect DarlingMKBoundsMapRect(DarlingMKBounds bounds)
{
    if (bounds.minLatitude > bounds.maxLatitude)
        return MKMapRectNull;
    MKMapPoint topLeft = MKMapPointForCoordinate(CLLocationCoordinate2DMake(bounds.maxLatitude, bounds.minLongitude));
    MKMapPoint bottomRight = MKMapPointForCoordinate(CLLocationCoordinate2DMake(bounds.minLatitude, bounds.maxLongitude));
    return MKMapRectMake(topLeft.x, topLeft.y, bottomRight.x - topLeft.x, bottomRight.y - topLeft.y);
}

// The coordinate of a shape is the middle of its bounding map rectangle, not of its latitudes.
// Tier 2 (black-box), macOS 26.7.3, tests/src/mapkit_geometry.m.
// GUESS: a shape that crosses the antimeridian gets a center on the far side of the globe, and one without points an
// invalid one.
static inline CLLocationCoordinate2D DarlingMKBoundsCenter(DarlingMKBounds bounds)
{
    MKMapRect rect = DarlingMKBoundsMapRect(bounds);
    if (MKMapRectIsNull(rect))
        return kCLLocationCoordinate2DInvalid;
    return MKCoordinateForMapPoint(MKMapPointMake(MKMapRectGetMidX(rect), MKMapRectGetMidY(rect)));
}

@interface MKMultiPoint (DarlingInternal)
- (instancetype)_initWithCoordinates:(const CLLocationCoordinate2D *)coords count:(NSUInteger)count;
- (instancetype)_initWithPoints:(const MKMapPoint *)points count:(NSUInteger)count;
- (void)_extendBounds:(DarlingMKBounds *)bounds;
@end

#endif
