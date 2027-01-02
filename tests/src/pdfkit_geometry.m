// CFLAGS: -framework Foundation -framework CoreGraphics -framework PDFKit
// Copyright (C) 2027 Darling developers
//
// Exercises all 26 public PDFPoint*, PDFRect*, and PDFSize* geometry functions
// in PDFKit, covering normal, empty, negative-size, disjoint, touching-edge,
// boundary-point, and CGRectNull cases.
// Prints OK, or the failures with a non-zero exit status.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <PDFKit/PDFKit.h>
#include <math.h>
#include <stdio.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

int main(void)
{
	@autoreleasepool
	{
		// Point functions
		PDFPoint p1 = PDFPointMake(3.5, -4.25);
		PDFPoint p2 = PDFPointFromCGPoint(CGPointMake(3.5, -4.25));
		CGPoint cgp = PDFPointToCGPoint(p1);
		CHECK(p1.x == 3.5 && p1.y == -4.25);
		CHECK(PDFPointEqualToPoint(p1, p2));
		CHECK(!PDFPointEqualToPoint(p1, PDFPointMake(3.5, 4.25)));
		CHECK(cgp.x == 3.5 && cgp.y == -4.25);
		CHECK(PDFPointEqualToPoint(PDFPointZero, PDFPointMake(0, 0)));

		// Size functions
		PDFSize s1 = PDFSizeMake(12.5, 34.0);
		PDFSize s2 = PDFSizeFromCGSize(CGSizeMake(12.5, 34.0));
		CGSize cgs = PDFSizeToCGSize(s1);
		CHECK(s1.width == 12.5 && s1.height == 34.0);
		CHECK(s2.width == 12.5 && s2.height == 34.0);
		CHECK(cgs.width == 12.5 && cgs.height == 34.0);
		CHECK(PDFSizeZero.width == 0 && PDFSizeZero.height == 0);

		// Rect construction, conversion, and equality
		PDFRect r = PDFRectMake(10, 20, 30, 40);
		PDFRect rFromCG = PDFRectFromCGRect(CGRectMake(10, 20, 30, 40));
		CGRect cgFromPDF = PDFRectToCGRect(r);
		CHECK(PDFRectEqualToRect(r, rFromCG));
		CHECK(cgFromPDF.origin.x == 10 && cgFromPDF.origin.y == 20 &&
		      cgFromPDF.size.width == 30 && cgFromPDF.size.height == 40);
		CHECK(PDFRectEqualToRect(PDFRectZero, PDFRectMake(0, 0, 0, 0)));

		// Negative width/height standardization in accessors and equality
		PDFRect neg = PDFRectMake(40, 60, -30, -40);
		CHECK(PDFRectEqualToRect(r, neg));
		CHECK(PDFRectGetMinX(r) == 10 && PDFRectGetMidX(r) == 25 && PDFRectGetMaxX(r) == 40);
		CHECK(PDFRectGetMinY(r) == 20 && PDFRectGetMidY(r) == 40 && PDFRectGetMaxY(r) == 60);
		CHECK(PDFRectGetMinX(neg) == 10 && PDFRectGetMidX(neg) == 25 && PDFRectGetMaxX(neg) == 40);
		CHECK(PDFRectGetMinY(neg) == 20 && PDFRectGetMidY(neg) == 40 && PDFRectGetMaxY(neg) == 60);

		// Null rect accessors and equality
		PDFRect nullRect = PDFRectFromCGRect(CGRectNull);
		CHECK(PDFRectEqualToRect(nullRect, PDFRectNull));
		CHECK(!PDFRectEqualToRect(nullRect, PDFRectZero));
		CHECK(isinf(PDFRectGetMinX(nullRect)) && PDFRectGetMinX(nullRect) > 0);
		CHECK(isinf(PDFRectGetMidX(nullRect)) && PDFRectGetMidX(nullRect) > 0);
		CHECK(isinf(PDFRectGetMaxX(nullRect)) && PDFRectGetMaxX(nullRect) > 0);
		CHECK(isinf(PDFRectGetMinY(nullRect)) && PDFRectGetMinY(nullRect) > 0);
		CHECK(isinf(PDFRectGetMidY(nullRect)) && PDFRectGetMidY(nullRect) > 0);
		CHECK(isinf(PDFRectGetMaxY(nullRect)) && PDFRectGetMaxY(nullRect) > 0);

		// PDFRectIsEmpty
		CHECK(PDFRectIsEmpty(PDFRectZero));
		CHECK(PDFRectIsEmpty(PDFRectMake(5, 5, 0, 10)));
		CHECK(PDFRectIsEmpty(PDFRectMake(5, 5, 10, 0)));
		CHECK(PDFRectIsEmpty(nullRect));
		CHECK(!PDFRectIsEmpty(r));
		CHECK(!PDFRectIsEmpty(neg));

		// PDFRectContainsPoint (min edges inclusive, max edges exclusive)
		CHECK(PDFRectContainsPoint(r, PDFPointMake(10, 20)));
		CHECK(PDFRectContainsPoint(r, PDFPointMake(25, 40)));
		CHECK(!PDFRectContainsPoint(r, PDFPointMake(40, 20)));
		CHECK(!PDFRectContainsPoint(r, PDFPointMake(10, 60)));
		CHECK(!PDFRectContainsPoint(r, PDFPointMake(9.9, 20)));
		CHECK(PDFRectContainsPoint(neg, PDFPointMake(10, 20)));
		CHECK(!PDFRectContainsPoint(neg, PDFPointMake(40, 60)));
		CHECK(!PDFRectContainsPoint(PDFRectZero, PDFPointMake(0, 0)));
		CHECK(!PDFRectContainsPoint(nullRect, PDFPointMake(0, 0)));

		// PDFRectContainsRect
		CHECK(PDFRectContainsRect(r, r));
		CHECK(PDFRectContainsRect(r, PDFRectMake(15, 25, 10, 10)));
		CHECK(PDFRectContainsRect(r, PDFRectMake(25, 35, -10, -10)));
		CHECK(PDFRectContainsRect(r, PDFRectMake(15, 25, 0, 0)));
		CHECK(!PDFRectContainsRect(r, PDFRectMake(5, 25, 10, 10)));
		CHECK(!PDFRectContainsRect(r, nullRect));
		CHECK(!PDFRectContainsRect(nullRect, r));
		CHECK(!PDFRectContainsRect(nullRect, nullRect));

		// Partially-infinite rect is distinct from PDFRectNull
		PDFRect partInf = PDFRectMake(INFINITY, 0, 10, 10);
		CHECK(!PDFRectEqualToRect(partInf, nullRect));
		CHECK(!PDFRectIsEmpty(partInf));
		CHECK(PDFRectGetMinY(partInf) == 0);
		PDFRect partInfUnion = PDFRectUnion(partInf, r);
		CHECK(partInfUnion.origin.x == 10 && partInfUnion.origin.y == 0 &&
		      isinf(partInfUnion.size.width) && partInfUnion.size.height == 60);

		// PDFRectOffset
		CHECK(PDFRectEqualToRect(PDFRectOffset(r, 5, -10), PDFRectMake(15, 10, 30, 40)));
		PDFRect negOff = PDFRectOffset(neg, 5, -10);
		CHECK(negOff.origin.x == 45 && negOff.origin.y == 50 &&
		      negOff.size.width == -30 && negOff.size.height == -40);
		CHECK(PDFRectEqualToRect(PDFRectOffset(nullRect, 5, -10), nullRect));

		// PDFRectInset
		CHECK(PDFRectEqualToRect(PDFRectInset(r, 5, 10), PDFRectMake(15, 30, 20, 20)));
		CHECK(PDFRectEqualToRect(PDFRectInset(r, -5, -10), PDFRectMake(5, 10, 40, 60)));
		CHECK(PDFRectEqualToRect(PDFRectInset(r, 15, 20), PDFRectMake(25, 40, 0, 0)));
		CHECK(PDFRectEqualToRect(PDFRectInset(r, 16, 0), nullRect));
		CHECK(PDFRectEqualToRect(PDFRectInset(r, 0, 21), nullRect));
		CHECK(PDFRectEqualToRect(PDFRectInset(neg, 5, 10), PDFRectMake(15, 30, 20, 20)));
		CHECK(PDFRectEqualToRect(PDFRectInset(nullRect, 1, 1), nullRect));

		// PDFRectIntegral
		CHECK(PDFRectEqualToRect(PDFRectIntegral(PDFRectMake(1.2, 2.8, 3.1, 4.1)), PDFRectMake(1, 2, 4, 5)));
		CHECK(PDFRectEqualToRect(PDFRectIntegral(PDFRectMake(-1.2, -2.8, 3.1, 4.1)), PDFRectMake(-2, -3, 4, 5)));
		CHECK(PDFRectEqualToRect(PDFRectIntegral(PDFRectMake(5.5, 5.5, -2.0, -2.0)), PDFRectMake(3, 3, 3, 3)));
		CHECK(PDFRectEqualToRect(PDFRectIntegral(PDFRectZero), PDFRectZero));
		CHECK(PDFRectEqualToRect(PDFRectIntegral(PDFRectMake(1.2, 2.8, 0, 0)), PDFRectMake(1, 2, 1, 1)));
		CHECK(PDFRectEqualToRect(PDFRectIntegral(nullRect), nullRect));

		// PDFRectIntersection and PDFRectIntersectsRect
		PDFRect overlap = PDFRectMake(25, 30, 30, 50);
		CHECK(PDFRectIntersectsRect(r, overlap));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(r, overlap), PDFRectMake(25, 30, 15, 30)));
		CHECK(PDFRectIntersectsRect(neg, overlap));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(neg, overlap), PDFRectMake(25, 30, 15, 30)));
		PDFRect emptyInside = PDFRectMake(20, 30, 0, 0);
		CHECK(!PDFRectIntersectsRect(r, emptyInside));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(r, emptyInside), nullRect));
		PDFRect disjoint = PDFRectMake(100, 100, 10, 10);
		CHECK(!PDFRectIntersectsRect(r, disjoint));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(r, disjoint), nullRect));
		PDFRect touching = PDFRectMake(40, 20, 10, 40);
		CHECK(!PDFRectIntersectsRect(r, touching));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(r, touching), nullRect));
		CHECK(!PDFRectIntersectsRect(r, nullRect));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(r, nullRect), nullRect));

		// NaN handling in intersection and union
		PDFRect nanRect = PDFRectMake(NAN, 0, 10, 10);
		CHECK(!PDFRectIntersectsRect(r, nanRect));
		CHECK(!PDFRectIntersectsRect(nanRect, r));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(r, nanRect), nullRect));
		CHECK(PDFRectEqualToRect(PDFRectIntersection(nanRect, r), nullRect));
		PDFRect nanUnion = PDFRectUnion(r, nanRect);
		CHECK(isnan(nanUnion.origin.x) && isnan(nanUnion.size.width));

		// PDFRectUnion
		CHECK(PDFRectEqualToRect(PDFRectUnion(r, overlap), PDFRectMake(10, 20, 45, 60)));
		CHECK(PDFRectEqualToRect(PDFRectUnion(PDFRectZero, r), PDFRectMake(0, 0, 40, 60)));
		CHECK(PDFRectEqualToRect(PDFRectUnion(r, nullRect), r));
		CHECK(PDFRectEqualToRect(PDFRectUnion(nullRect, neg), r));
		CHECK(PDFRectEqualToRect(PDFRectUnion(nullRect, nullRect), nullRect));
	}
	if (g_failures) {
		printf("%d failure(s)\n", g_failures);
		return 1;
	}
	printf("OK\n");
	return 0;
}
