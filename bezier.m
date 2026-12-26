#import <AppKit/AppKit.h>
static void show(const char *n, NSBezierPath *p) {
	printf("P %s:", n); NSPoint q[3];
	for (NSInteger i = 0; i < p.elementCount; i++) { NSBezierPathElement e = [p elementAtIndex:i associatedPoints:q]; if (e == 0 || e == 1) printf(" %s(%g,%g)", e ? "line" : "move", q[0].x, q[0].y); else if (e == 3) printf(" close"); else printf(" curve(%g,%g)", q[2].x, q[2].y); }
	printf("\n");
}
static void cg(const char *n, CGPathRef p) { printf("P %s:", n); CGPathApplyWithBlock(p, ^(const CGPathElement *e) { if (e->type <= 1) printf(" %s(%g,%g)", e->type ? "line" : "move", e->points[0].x, e->points[0].y); else if (e->type == 4) printf(" close"); else printf(" curve"); }); printf("\n"); CGPathRelease(p); }
int main(void) { @autoreleasepool {
	NSRect r[] = { {{10, 20}, {30, 40}}, {{100, 50}, {-30, -20}}, {{100, 50}, {-30, 20}}, {{100, 50}, {30, -20}} };
	for (int i = 0; i < 4; i++) { char n[40];
		snprintf(n, sizeof n, "append rect %d", i); NSBezierPath *p = [NSBezierPath bezierPath]; [p appendBezierPathWithRect:r[i]]; show(n, p);
		snprintf(n, sizeof n, "with rect %d", i); show(n, [NSBezierPath bezierPathWithRect:r[i]]);
		snprintf(n, sizeof n, "oval %d", i); show(n, [NSBezierPath bezierPathWithOvalInRect:r[i]]);
		snprintf(n, sizeof n, "cgpath rect %d", i); cg(n, CGPathCreateWithRect(NSRectToCGRect(r[i]), NULL));
		printf("P NS edges %d: %g %g %g | %g %g %g | %g %g\n", i, NSMinX(r[i]), NSMidX(r[i]), NSMaxX(r[i]), NSMinY(r[i]), NSMidY(r[i]), NSMaxY(r[i]), NSWidth(r[i]), NSHeight(r[i])); }
	printf("P mid of null %g %g, of infinite %g %g\n", CGRectGetMidX(CGRectNull), CGRectGetMidY(CGRectNull), CGRectGetMidX(CGRectInfinite), CGRectGetMidY(CGRectInfinite));
} return 0; }
