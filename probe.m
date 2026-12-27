// Does a close after a shape, an added path or a move add an element, and where is the current point? Numbers only.
#import <Cocoa/Cocoa.h>
#include <math.h>
#include <stdio.h>
static int count(CGPathRef p) { __block int n = 0; CGPathApplyWithBlock(p, ^(const CGPathElement *e) { n++; }); return n; }
static void closing(const char *w, CGMutablePathRef p) { int a = count(p); CGPathCloseSubpath(p); int b = count(p); CGPathCloseSubpath(p); int c = count(p); CGPoint q = CGPathGetCurrentPoint(p); printf("%-22s elements %d %d %d point %g %g\n", w, a, b, c, q.x, q.y); }
int main(void) { @autoreleasepool { CGRect r = CGRectMake(1, 2, 10, 20); CGPathRef rect = CGPathCreateWithRect(r, NULL);
    CGMutablePathRef p = CGPathCreateMutable(); CGPathAddRect(p, NULL, r); closing("AddRect", p);
    p = CGPathCreateMutable(); CGPathAddEllipseInRect(p, NULL, r); closing("AddEllipse", p);
    p = CGPathCreateMutable(); CGPathAddRoundedRect(p, NULL, r, 2, 2); closing("AddRoundedRect", p);
    p = CGPathCreateMutable(); CGPathAddPath(p, NULL, rect); closing("AddPath", p);
    p = CGPathCreateMutable(); CGPathMoveToPoint(p, NULL, 3, 4); closing("move", p);
    p = CGPathCreateMutable(); CGPathMoveToPoint(p, NULL, 3, 4); CGPathAddLineToPoint(p, NULL, 5, 6); closing("line", p);
    p = CGPathCreateMutable(); closing("empty", p);
    double v[][4] = { { -INFINITY, 2, INFINITY, 20 }, { 1, 2, INFINITY, 20 }, { INFINITY, 2, 10, 20 }, { -INFINITY, -INFINITY, INFINITY, INFINITY } };
    for (int i = 0; i < 4; i++) { CGRect o = CGRectMake(-7, -7, -7, -7); CGPathRef q = CGPathCreateWithRect(CGRectMake(v[i][0], v[i][1], v[i][2], v[i][3]), NULL); int b = CGPathIsRect(q, &o); printf("rect %g %g %g %g: %d  %g %g %g %g\n", v[i][0], v[i][1], v[i][2], v[i][3], b, o.origin.x, o.origin.y, o.size.width, o.size.height); }
    } return 0; }
