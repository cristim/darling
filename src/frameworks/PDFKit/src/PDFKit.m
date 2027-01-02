/*
 This file is part of Darling.

 Copyright (C) 2019 Lubos Dolezel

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

#import <PDFKit/PDFKit.h>
#include <math.h>

static inline bool pdf_rect_is_null(CGRect r) {
    return (isinf(r.origin.x) && r.origin.x > 0) &&
           (isinf(r.origin.y) && r.origin.y > 0) &&
           r.size.width == 0 && r.size.height == 0;
}

static inline bool pdf_rect_has_nan(CGRect r) {
    return isnan(r.origin.x) || isnan(r.origin.y) ||
           isnan(r.size.width) || isnan(r.size.height);
}

static inline CGFloat pdf_min(CGFloat a, CGFloat b) {
    return (isnan(a) || isnan(b)) ? (CGFloat)NAN : (a < b ? a : b);
}

static inline CGFloat pdf_max(CGFloat a, CGFloat b) {
    return (isnan(a) || isnan(b)) ? (CGFloat)NAN : (a > b ? a : b);
}

static inline CGRect pdf_rect_standardize(CGRect r) {
    if (pdf_rect_is_null(r))
        return CGRectNull;
    if (r.size.width < 0)
        r.origin.x += r.size.width;
    if (r.size.height < 0)
        r.origin.y += r.size.height;
    r.size.width = (CGFloat)fabs((double)r.size.width);
    r.size.height = (CGFloat)fabs((double)r.size.height);
    return r;
}

PDFPoint PDFPointMake(CGFloat x, CGFloat y) {
    return NSMakePoint(x, y);
}

bool PDFPointEqualToPoint(PDFPoint a, PDFPoint b) {
    return a.x == b.x && a.y == b.y;
}

PDFPoint PDFPointFromCGPoint(CGPoint point) {
    return NSMakePoint(point.x, point.y);
}

CGPoint PDFPointToCGPoint(PDFPoint point) {
    return CGPointMake(point.x, point.y);
}

PDFSize PDFSizeMake(CGFloat w, CGFloat h) {
    return NSMakeSize(w, h);
}

PDFSize PDFSizeFromCGSize(CGSize size) {
    return NSMakeSize(size.width, size.height);
}

CGSize PDFSizeToCGSize(PDFSize size) {
    return CGSizeMake(size.width, size.height);
}

PDFRect PDFRectMake(CGFloat x, CGFloat y, CGFloat width, CGFloat height) {
    return NSMakeRect(x, y, width, height);
}

PDFRect PDFRectFromCGRect(CGRect rect) {
    return NSMakeRect(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}

CGRect PDFRectToCGRect(PDFRect rect) {
    return CGRectMake(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}

CGFloat PDFRectGetMinX(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return pdf_rect_is_null(r) ? (CGFloat)INFINITY : r.origin.x;
}

CGFloat PDFRectGetMidX(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return pdf_rect_is_null(r) ? (CGFloat)INFINITY : r.origin.x + r.size.width * (CGFloat)0.5;
}

CGFloat PDFRectGetMaxX(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return pdf_rect_is_null(r) ? (CGFloat)INFINITY : r.origin.x + r.size.width;
}

CGFloat PDFRectGetMinY(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return pdf_rect_is_null(r) ? (CGFloat)INFINITY : r.origin.y;
}

CGFloat PDFRectGetMidY(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return pdf_rect_is_null(r) ? (CGFloat)INFINITY : r.origin.y + r.size.height * (CGFloat)0.5;
}

CGFloat PDFRectGetMaxY(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return pdf_rect_is_null(r) ? (CGFloat)INFINITY : r.origin.y + r.size.height;
}

bool PDFRectIsEmpty(PDFRect rect) {
    CGRect r = PDFRectToCGRect(rect);
    return pdf_rect_is_null(r) || r.size.width == 0 || r.size.height == 0;
}

bool PDFRectEqualToRect(PDFRect rect1, PDFRect rect2) {
    CGRect a = pdf_rect_standardize(PDFRectToCGRect(rect1));
    CGRect b = pdf_rect_standardize(PDFRectToCGRect(rect2));
    if (pdf_rect_is_null(a) && pdf_rect_is_null(b))
        return true;
    if (pdf_rect_is_null(a) || pdf_rect_is_null(b))
        return false;
    return a.origin.x == b.origin.x && a.origin.y == b.origin.y &&
           a.size.width == b.size.width && a.size.height == b.size.height;
}

bool PDFRectContainsPoint(PDFRect rect, PDFPoint point) {
    if (PDFRectIsEmpty(rect))
        return false;
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    return point.x >= r.origin.x && point.x < r.origin.x + r.size.width &&
           point.y >= r.origin.y && point.y < r.origin.y + r.size.height;
}

bool PDFRectContainsRect(PDFRect rect1, PDFRect rect2) {
    CGRect a = pdf_rect_standardize(PDFRectToCGRect(rect1));
    CGRect b = pdf_rect_standardize(PDFRectToCGRect(rect2));
    if (pdf_rect_is_null(a) || pdf_rect_is_null(b))
        return false;
    return a.origin.x <= b.origin.x && a.origin.y <= b.origin.y &&
           (a.origin.x + a.size.width) >= (b.origin.x + b.size.width) &&
           (a.origin.y + a.size.height) >= (b.origin.y + b.size.height);
}

PDFRect PDFRectOffset(PDFRect rect, CGFloat dx, CGFloat dy) {
    CGRect r = PDFRectToCGRect(rect);
    if (pdf_rect_is_null(r))
        return PDFRectFromCGRect(CGRectNull);
    r.origin.x += dx;
    r.origin.y += dy;
    return PDFRectFromCGRect(r);
}

PDFRect PDFRectInset(PDFRect rect, CGFloat dx, CGFloat dy) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    if (pdf_rect_is_null(r))
        return PDFRectFromCGRect(CGRectNull);
    r.origin.x += dx;
    r.origin.y += dy;
    r.size.width -= dx * (CGFloat)2.0;
    r.size.height -= dy * (CGFloat)2.0;
    if (r.size.width < 0 || r.size.height < 0)
        return PDFRectFromCGRect(CGRectNull);
    return PDFRectFromCGRect(r);
}

PDFRect PDFRectIntegral(PDFRect rect) {
    CGRect r = pdf_rect_standardize(PDFRectToCGRect(rect));
    if (pdf_rect_is_null(r))
        return PDFRectFromCGRect(CGRectNull);
    CGFloat minX = (CGFloat)floor((double)r.origin.x);
    CGFloat minY = (CGFloat)floor((double)r.origin.y);
    CGFloat maxX = (CGFloat)ceil((double)(r.origin.x + r.size.width));
    CGFloat maxY = (CGFloat)ceil((double)(r.origin.y + r.size.height));
    return PDFRectMake(minX, minY, maxX - minX, maxY - minY);
}

PDFRect PDFRectIntersection(PDFRect rect1, PDFRect rect2) {
    CGRect a = pdf_rect_standardize(PDFRectToCGRect(rect1));
    CGRect b = pdf_rect_standardize(PDFRectToCGRect(rect2));
    if (pdf_rect_is_null(a) || pdf_rect_is_null(b) || pdf_rect_has_nan(a) || pdf_rect_has_nan(b))
        return PDFRectFromCGRect(CGRectNull);
    CGFloat minX = pdf_max(a.origin.x, b.origin.x);
    CGFloat minY = pdf_max(a.origin.y, b.origin.y);
    CGFloat maxX = pdf_min(a.origin.x + a.size.width, b.origin.x + b.size.width);
    CGFloat maxY = pdf_min(a.origin.y + a.size.height, b.origin.y + b.size.height);
    if (!(maxX > minX) || !(maxY > minY))
        return PDFRectFromCGRect(CGRectNull);
    return PDFRectMake(minX, minY, maxX - minX, maxY - minY);
}

bool PDFRectIntersectsRect(PDFRect rect1, PDFRect rect2) {
    return !pdf_rect_is_null(PDFRectToCGRect(PDFRectIntersection(rect1, rect2)));
}

PDFRect PDFRectUnion(PDFRect rect1, PDFRect rect2) {
    CGRect a = pdf_rect_standardize(PDFRectToCGRect(rect1));
    CGRect b = pdf_rect_standardize(PDFRectToCGRect(rect2));
    if (pdf_rect_is_null(a))
        return PDFRectFromCGRect(b);
    if (pdf_rect_is_null(b))
        return PDFRectFromCGRect(a);
    CGFloat minX = pdf_min(a.origin.x, b.origin.x);
    CGFloat minY = pdf_min(a.origin.y, b.origin.y);
    CGFloat maxX = pdf_max(a.origin.x + a.size.width, b.origin.x + b.size.width);
    CGFloat maxY = pdf_max(a.origin.y + a.size.height, b.origin.y + b.size.height);
    return PDFRectMake(minX, minY, maxX - minX, maxY - minY);
}
