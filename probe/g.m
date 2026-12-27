// g.m CASE: geometry of PhotosImagingFoundation and Geode by results of calls. A case that ends early is reported by run.sh.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <math.h>
static void *lib(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
#define F(n) lib("PhotosImagingFoundation", n)
typedef struct { CGRect r[3]; double d[4]; long i[2]; } In;
static const In base = { { { { 10, 20 }, { 100, 50 } }, { { 5, 7 }, { 300, 200 } }, { { 1, 2 }, { 40, 80 } } }, { 0.25, 0.5, 3, 4 }, { 1, 2 } };
typedef CGRect (*RF)(CGRect, CGRect, CGRect, double, double, double, double, long, long);
typedef CGPoint (*PF)(CGRect, CGRect, CGRect, double, double, double, double, long, long);
static CGRect call(void *f, int point, In a) { if (point) { CGPoint p = ((PF)f)(a.r[0], a.r[1], a.r[2], a.d[0], a.d[1], a.d[2], a.d[3], a.i[0], a.i[1]); return CGRectMake(p.x, p.y, 0, 0); } return ((RF)f)(a.r[0], a.r[1], a.r[2], a.d[0], a.d[1], a.d[2], a.d[3], a.i[0], a.i[1]); }
static void show(CGRect r) { printf("%.6g %.6g %.6g %.6g\n", r.origin.x, r.origin.y, r.size.width, r.size.height); }
static const char *const rects[] = { "PARectAspectConstrain", "PARectEnforceMinimumSizeAndAspectRatio", "PARectRescaleRelativeXY", "PARectResizeByMovingRelativePoint", "PARectResizeToFitInRect", "PFRectAlignWithRect", "PFRectCenteredScaleToContain", "PFRectCenteredScaleToFill", "PFRectCenteredScaleToFillByCropping", "PFRectCenteredScaleToFit", "PFRectContainPoint", "PFRectFromPoints", "PFRectMapRect", "PFRectScale", "PFRectScaleToFill", "PFRectUniformScale" };
static const char *const points[] = { "PAAbsolutePointInRect", "PARelativePointInRect", "PFPointMapToRect", "PFRectPoint" };
static void vary(const char *n, void *f, int point) { CGRect r = call(f, point, base); printf("%s: ", n); show(r);
	for (int k = 0; k < 18; k++) { In a = base; char what[24]; if (k < 12) { ((double *)a.r)[k] += 7; snprintf(what, sizeof what, "rect%d.%c+7", k / 4 + 1, "xywh"[k % 4]); } else if (k < 16) { a.d[k - 12] += 0.5; snprintf(what, sizeof what, "number%d+0.5", k - 11); } else { a.i[k - 16] += 1; snprintf(what, sizeof what, "int%d+1", k - 15); }
		CGRect q = call(f, point, a); if (memcmp(&q, &r, sizeof q)) { printf("  %s: ", what); show(q); } } }
typedef struct { double a, b; } D2; typedef struct { long a, b; } L2;
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL);
	if (k < 16) vary(rects[k], F(rects[k]), 0); else if (k < 20) vary(points[k - 16], F(points[k - 16]), 1);
	if (k == 20) { for (int o = -1; o < 10; o++) printf("IPAOrientationIsValid(%d) = %d\n", o, ((BOOL (*)(long))F("IPAOrientationIsValid"))(o)); }
	if (k == 21) for (int o = 1; o < 9; o++) printf("IPAOrientationInverse(%d) = %ld\n", o, ((long (*)(long))F("IPAOrientationInverse"))(o));
	if (k == 22) for (int a = 1; a < 9; a++) { printf("IPAOrientationConcat(%d, 1...8) =", a); for (int b = 1; b < 9; b++) printf(" %ld", ((long (*)(long, long))F("IPAOrientationConcat"))(a, b)); puts(""); }
	if (k == 23) { double d[] = { 0, 90, 180, 270, 360, -90, 45 }; for (int j = 0; j < 7; j++) printf("IPAOrientationFromClockwiseRotation(%g, %g) = %ld\n", d[j], d[j], ((long (*)(double, long))F("IPAOrientationFromClockwiseRotation"))(d[j], (long)d[j])); }
	if (k == 24) for (int o = 0; o < 10; o++) { id s = ((id (*)(long))F("IPAOrientationName"))(o); printf("IPAOrientationName(%d): %s of length %lu\n", o, [s isKindOfClass:[NSString class]] ? "string" : "other", s ? (unsigned long)[s length] : 0); }
	if (k == 25) for (int o = 1; o < 9; o++) { CGAffineTransform t = ((CGAffineTransform (*)(long, CGSize))F("IPAOrientationMakeTransformWithSize"))(o, CGSizeMake(100, 50)); printf("IPAOrientationMakeTransformWithSize(%d, 100 50) = %g %g %g %g %g %g\n", o, t.a, t.b, t.c, t.d, t.tx, t.ty); }
	if (k == 26) for (int o = 1; o < 9; o++) { CGPoint p = ((CGPoint (*)(long, CGPoint, CGSize))F("IPAOrientationTransformImagePoint"))(o, CGPointMake(10, 20), CGSizeMake(100, 50)); printf("IPAOrientationTransformImagePoint(%d, 10 20, 100 50) = %g %g\n", o, p.x, p.y); }
	if (k == 27) for (int o = 1; o < 9; o++) { CGPoint p = ((CGPoint (*)(long, CGPoint))F("IPAOrientationTransformImageSize"))(o, CGPointMake(100, 50)); CGPoint q = ((CGPoint (*)(long, CGPoint))F("IPAOrientationTransformVector"))(o, CGPointMake(10, 20)); printf("%d: IPAOrientationTransformImageSize(100 50) = %g %g, IPAOrientationTransformVector(10 20) = %g %g\n", o, p.x, p.y, q.x, q.y); }
	if (k == 28) { D2 d = ((D2 (*)(double, double, long, long))F("PAAspectRatioMake"))(16, 9, 32, 18); L2 l = ((L2 (*)(double, double, long, long))F("PAAspectRatioMake"))(16, 9, 32, 18); printf("PAAspectRatioMake(16. 9. 32 18) as doubles %g %g, as integers %ld %ld\n", d.a, d.b, l.a, l.b); }
	if (k == 29) { for (int j = 0; j < 3; j++) printf("PAAspectRatioValue = %g\n", ((double (*)(double, double, long, long))F("PAAspectRatioValue"))(j == 1 ? 32 : 16, 9, j == 2 ? 64 : 32, 9)); }
	if (k == 30) { printf("PAAspectRatioIsEqual(16 9, 32 18; 5 4, 10 8) = %d\n", ((BOOL (*)(double, double, double, double, long, long, long, long))F("PAAspectRatioIsEqual"))(16, 9, 32, 18, 5, 4, 10, 8)); printf("doubles differ: %d, integers differ: %d\n", ((BOOL (*)(double, double, double, double, long, long, long, long))F("PAAspectRatioIsEqual"))(16, 9, 3, 1, 5, 4, 5, 4), ((BOOL (*)(double, double, double, double, long, long, long, long))F("PAAspectRatioIsEqual"))(16, 9, 16, 9, 5, 4, 3, 1)); }
	if (k == 31) { const char *n[] = { "PAAspectRatioConformHeight", "PAAspectRatioConformWidth" }; for (int j = 0; j < 2; j++) for (int m = 0; m < 6; m++) { double d[] = { 16, 9, 100 }; long l[] = { 4, 3, 200 }; if (m > 0 && m < 4) d[m - 1] *= 2; if (m == 4) l[0] *= 2; if (m == 5) l[2] *= 2; printf("%s(%g %g %g; %ld %ld %ld) = %g\n", n[j], d[0], d[1], d[2], l[0], l[1], l[2], ((double (*)(double, double, double, long, long, long))F(n[j]))(d[0], d[1], d[2], l[0], l[1], l[2])); } }
	if (k == 32) { id t = ((id (*)(CGAffineTransform))F("PANSAffineTransformWithCGAffineTransform"))(CGAffineTransformMake(1, 2, 3, 4, 5, 6)); printf("PANSAffineTransformWithCGAffineTransform: kind of NSAffineTransform %d", [t isKindOfClass:[NSAffineTransform class]]); if (t) { NSAffineTransformStruct s = [(NSAffineTransform *)t transformStruct]; printf(" %g %g %g %g %g %g", s.m11, s.m12, s.m21, s.m22, s.tX, s.tY); } puts(""); }
	return 0; } }
