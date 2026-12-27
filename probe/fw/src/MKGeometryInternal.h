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

#import <MapKit/MKGeometry.h>

// The rectangle as tall and wide as a region, around the region's center. Because the map stretches towards the poles, it does
// not end exactly at the region's northern and southern edge.
// Tier 2 (black-box), macOS 26.7.3, tests/src/mapkit_geometry.m.
static inline MKMapRect DarlingMKMapRectForRegion(MKCoordinateRegion region)
{
    double north = region.center.latitude + region.span.latitudeDelta / 2.0, south = region.center.latitude - region.span.latitudeDelta / 2.0;
    double top = MKMapPointForCoordinate(CLLocationCoordinate2DMake(fmin(north, 90.0), 0.0)).y;
    double bottom = MKMapPointForCoordinate(CLLocationCoordinate2DMake(fmax(south, -90.0), 0.0)).y;
    double width = region.span.longitudeDelta / 360.0 * MKMapSizeWorld.width, height = bottom - top;
    MKMapPoint center = MKMapPointForCoordinate(region.center);
    return MKMapRectMake(center.x - width / 2.0, center.y - height / 2.0, width, height);
}
