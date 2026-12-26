#include <CoreGraphics/CoreGraphics.h>
#include <math.h>
#include <stdio.h>
static void p(const char *n, CGRect a, CGRect b) { CGRect i = CGRectIntersection(a, b); printf("P %s: intersects %d %d, itself %d, intersection %g %g %g %g null %d empty %d\n", n, CGRectIntersectsRect(a, b), CGRectIntersectsRect(b, a), CGRectIntersectsRect(b, b), i.origin.x, i.origin.y, i.size.width, i.size.height, CGRectIsNull(i), CGRectIsEmpty(i)); }
static void m(const char *n, CGRect r) { printf("P %s: min %g %g max %g %g mid %g %g size %g %g\n", n, CGRectGetMinX(r), CGRectGetMinY(r), CGRectGetMaxX(r), CGRectGetMaxY(r), CGRectGetMidX(r), CGRectGetMidY(r), CGRectGetWidth(r), CGRectGetHeight(r)); }
int main(void) {
	CGRect a = CGRectMake(0, 0, 100, 100); const double I = INFINITY, N = NAN;
	p("all of it, from -inf", a, CGRectMake(-I, -I, I, I)); p("inf size", a, CGRectMake(0, 0, I, I)); p("inf size, lower", a, CGRectMake(50, 50, I, I)); p("inf size, beyond", a, CGRectMake(150, 0, I, I)); p("-inf in x only", a, CGRectMake(-I, 0, I, 5)); p("inf origin in x only", a, CGRectMake(I, 0, 5, 5)); p("inf origin, empty", a, CGRectMake(0, I, 0, 0));
	p("nan x", a, CGRectMake(N, 0, 5, 5)); p("nan width", a, CGRectMake(0, 0, N, 5)); p("nan width inside", a, CGRectMake(10, 10, N, 5)); p("nan y", a, CGRectMake(0, N, 5, 5)); p("all nan", a, CGRectMake(N, N, N, N));
	m("negative size", CGRectMake(100, 50, -30, -20)); m("null", CGRectNull); m("infinite", CGRectInfinite); return 0; }
