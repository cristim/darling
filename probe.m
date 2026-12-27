// The elements of an ellipse made in each public way. Numbers only.
#import <AppKit/AppKit.h>
#include <stdio.h>
static void el(void *i, const CGPathElement *e) { static const int n[] = {1,1,2,3,0}; printf(" %c", "MLQCZ"[e->type]); for (int k = 0; k < n[e->type]; k++) printf(" %.4f,%.4f", e->points[k].x, e->points[k].y); }
static void show(const char *n, CGPathRef p) { printf("%s:", n); if (p) CGPathApply(p, NULL, el); else printf(" NULL"); if (p) { CGPoint c = CGPathGetCurrentPoint(p); printf(" current %.3f,%.3f", c.x, c.y); } puts(""); }
int main(void) { @autoreleasepool { CGRect r = CGRectMake(0,0,40,20); CGMutablePathRef p = CGPathCreateMutable(); CGPathAddEllipseInRect(p, NULL, r); show("add", p);
 show("create", CGPathCreateWithEllipseInRect(r, NULL)); CGAffineTransform t = CGAffineTransformMake(0,2,-1,0,5,7); show("transform", CGPathCreateWithEllipseInRect(r, &t));
 show("negative", CGPathCreateWithEllipseInRect(CGRectMake(40,20,-40,-20), NULL)); show("empty", CGPathCreateWithEllipseInRect(CGRectMake(1,2,0,0), NULL)); show("null", CGPathCreateWithEllipseInRect(CGRectNull, NULL));
 p = CGPathCreateMutable(); CGPathMoveToPoint(p, NULL, 1, 1); CGPathAddLineToPoint(p, NULL, 2, 2); CGPathAddEllipseInRect(p, NULL, r); CGPathAddLineToPoint(p, NULL, 3, 3); show("after a line", p);
 CGColorSpaceRef s = CGColorSpaceCreateDeviceRGB(); CGContextRef c = CGBitmapContextCreate(NULL, 50, 50, 8, 0, s, kCGImageAlphaPremultipliedLast); CGContextAddEllipseInRect(c, r); show("context", CGContextCopyPath(c));
 NSBezierPath *b = [NSBezierPath bezierPathWithOvalInRect:NSRectFromCGRect(r)]; printf("oval:"); for (NSInteger i = 0; i < b.elementCount; i++) { NSPoint q[3] = {{0}}; NSInteger k = [b elementAtIndex:i associatedPoints:q]; printf(" %ld %.4f,%.4f %.4f,%.4f %.4f,%.4f", (long)k, q[0].x,q[0].y,q[1].x,q[1].y,q[2].x,q[2].y); } puts("\nEND"); } return 0; }
