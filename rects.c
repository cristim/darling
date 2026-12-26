#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
static void p(const char *n, CGRect a, CGRect b) { CGRect i = CGRectIntersection(a, b); printf("P %s: intersects %d %d, intersection %g %g %g %g null %d empty %d, contains %d %d\n", n, CGRectIntersectsRect(a, b), CGRectIntersectsRect(b, a), i.origin.x, i.origin.y, i.size.width, i.size.height, CGRectIsNull(i), CGRectIsEmpty(i), CGRectContainsRect(a, b), CGRectContainsRect(b, a)); }
int main(void) {
	CGRect a = CGRectMake(0, 0, 100, 100);
	p("overlap", a, CGRectMake(50, 50, 100, 100)); p("edge below", a, CGRectMake(0, 100, 100, 50)); p("edge right", a, CGRectMake(100, 0, 50, 100)); p("corner", a, CGRectMake(100, 100, 5, 5)); p("apart", a, CGRectMake(0, 101, 5, 5));
	p("empty inside", a, CGRectMake(50, 50, 0, 0)); p("no height inside", a, CGRectMake(0, 50, 100, 0)); p("no height at the top", a, CGRectMake(0, 0, 100, 0)); p("no height at the bottom", a, CGRectMake(0, 100, 100, 0)); p("empty at the corner", a, CGRectMake(100, 100, 0, 0)); p("same empty", CGRectMake(5, 5, 0, 0), CGRectMake(5, 5, 0, 0)); p("zero", CGRectZero, CGRectZero);
	p("negative overlap", a, CGRectMake(120, 120, -50, -50)); p("negative edge", a, CGRectMake(150, 0, -50, 100)); p("negative itself", CGRectMake(100, 100, -100, -100), CGRectMake(10, 10, 5, 5)); p("null", a, CGRectNull); p("null both", CGRectNull, CGRectNull); p("infinite", a, CGRectInfinite); p("infinite null", CGRectInfinite, CGRectNull); return 0; }
