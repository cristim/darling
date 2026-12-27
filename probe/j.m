// j.m CASE: the open points of PhotosImagingFoundation and Geode. Never prints a text of macOS.
#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
static void *lib(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
#define F(n) lib("PhotosImagingFoundation", n)
#define G(n) lib("Geode", n)
#define R CGRectMake
#define P CGPointMake
typedef CGRect Q; typedef CGPoint T;
static void r(const char *n, Q q) { printf("%s = %.6g %.6g %.6g %.6g\n", n, q.origin.x, q.origin.y, q.size.width, q.size.height); }
#define SR(e) r(#e, e)
static BOOL constant(const void *s, size_t width) { Dl_info i; unsigned long z = 0; dladdr(s, &i); const uint8_t *c = getsectiondata(i.dli_fbase, "__TEXT", "__const", &z), *a = s; return c && a >= c && a + width <= c + z; }
static const char *const guesses[][3] = {
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor_AutoLoop", "AutoLoop" }, { "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor_LongExposure", "LongExposure" }, { "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor_Mirror", "Mirror" },
	{ "Geode", "kDGOperationIdentifier_Color", "DGColorOperation" }, { "Geode", "kDGOperationIdentifier_Curves", "DGCurvesOperation" }, { "Geode", "kDGOperationIdentifier_Definition2", "DGDefinition2Operation" }, { "Geode", "kDGOperationIdentifier_Levels", "DGLevelsOperation" }, { "Geode", "kDGOperationIdentifier_NoiseReduction", "DGNoiseReductionOperation" }, { "Geode", "kDGOperationIdentifier_RawDecode", "DGRawDecodeOperation" }, { "Geode", "kDGOperationIdentifier_RAWReduceNoise", "DGRAWReduceNoiseOperation" }, { "Geode", "kDGOperationIdentifier_RedEye", "DGRedEyeOperation" }, { "Geode", "kDGOperationIdentifier_SelectiveColor", "DGSelectiveColorOperation" }, { "Geode", "kDGOperationIdentifier_VignetteEffect", "DGVignetteEffectOperation" } };
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); Q wide = R(10, 20, 100, 50), big = R(5, 7, 300, 200);
	if (k == 0) for (int i = 0; i < 13; i++) printf("%s: equal to the guess \"%s\": %d\n", guesses[i][1], guesses[i][2], [*(NSString **)lib(guesses[i][0], guesses[i][1]) isEqualToString:[NSString stringWithUTF8String:guesses[i][2]]]);
	if (k == 1) { const char *n[] = { "kDGAttributeMax", "kDGAttributeMin", "kDGAttributeSliderMax", "kDGAttributeSliderMin" }; NSString *w[] = { kCIAttributeMax, kCIAttributeMin, kCIAttributeSliderMax, kCIAttributeSliderMin }; for (int i = 0; i < 4; i++) { id o = *(id *)G(n[i]); printf("%s: %s, equal to the same name of Core Image: %d\n", n[i], !o ? "nil" : [o isKindOfClass:[NSString class]] ? "a string" : "another object", [w[i] isEqual:o]); } }
	if (k == 2) { const int *s = G("kDGFormatI8"); if (constant(s, 4)) printf("kDGFormatI8, 4 bytes as int = %d\n", *s); }
	if (k == 3) { const char zero[16] = { 0 }; const void *s = F("PFZeroIntSize"); if (constant(s, 16)) printf("PFZeroIntSize: 16 bytes equal to zero: %d\n", !memcmp(s, zero, 16)); }
	if (k == 4) { T (*f)(Q, T) = F("PFRectContainPoint"); T a[] = { P(50, 40), P(0, 0), P(200, 300), P(110, 70), P(50, 300) }; for (int i = 0; i < 5; i++) { T q = f(wide, a[i]); printf("PFRectContainPoint(wide, %g %g) = %.6g %.6g\n", a[i].x, a[i].y, q.x, q.y); } }
	typedef struct { long w, h; } A; const char *cw[] = { "PAAspectRatioConformWidth", "PAAspectRatioConformHeight" };
	if (k == 5) for (int i = 0; i < 2; i++) { A (*f)(A, A) = F(cw[i]); A s[] = { { 4, 3 }, { 1000, 700 }, { -5, -5 }, { 0, 0 } }, t[] = { { 200, 300 }, { 16, 9 }, { 3, 2 } }; for (int m = 0; m < 4; m++) for (int n = 0; n < 3; n++) { A q = f(s[m], t[n]); printf("%s(%ld %ld, %ld %ld) = %ld %ld\n", cw[i], s[m].w, s[m].h, t[n].w, t[n].h, q.w, q.h); } }
	if (k == 6 || k == 7) { A (*f)(A, A) = F(cw[k - 6]); A q = f((A){ 4, 3 }, (A){ 0, 0 }); printf("%s(4 3, 0 0) = %ld %ld\n", cw[k - 6], q.w, q.h); }
	if (k == 8) { typedef Q (*M)(Q, double, double, double, double, double, double, double, double, long, long, long, long); M f = F("PARectResizeByMovingRelativePoint"); double d[] = { 1, 1, 20, 10, 5, 6, 7, 8 }; long l[] = { 3, 2, 1, 1 };
		for (int i = -1; i < 12; i++) { double e[8]; long m[4]; memcpy(e, d, sizeof d); memcpy(m, l, sizeof l); if (i >= 0 && i < 8) e[i] += 0.5; if (i >= 8) m[i - 8] += 1; printf("%s%d+: ", i < 8 ? "number" : "int", i < 8 ? i + 1 : i - 7); SR(f(wide, e[0], e[1], e[2], e[3], e[4], e[5], e[6], e[7], m[0], m[1], m[2], m[3])); } }
	if (k == 9) { typedef Q (*M)(Q, Q, Q, double, double, double, double, double, double, double, double, long, long, long, long); M f = F("PARectResizeByMovingRelativePoint"); for (int i = 0; i < 9; i++) { Q x = big, y = R(1, 2, 40, 80); if (i && i < 5) ((double *)&x)[i - 1] += 7; if (i >= 5) ((double *)&y)[i - 5] += 7; printf("stack %d+7: ", i); SR(f(wide, x, y, 1, 1, 20, 10, 5, 6, 7, 8, 3, 2, 1, 1)); } }
	if (k == 10) { typedef struct { float x, y, w, h; } S4; Q (*f)(Q, Q) = G("DGIntersectionRect"), (*u)(Q, Q) = G("DGUnionRect"); Q e1 = R(10, 20, 110, 70), e2 = R(50, 30, 300, 200); SR(f(e1, e2)); SR(f(e2, e1)); SR(f(e1, e1)); SR(u(e1, e2)); SR(u(R(10, 20, 5, 5), R(100, 100, 7, 7))); SR(f(R(0, 0, 10, 10), R(5, 5, 10, 10))); }
	if (k == 11) { T (*f)(T) = G("roundDGCurvePoint"); T a[] = { P(0.123456789, 0.987654321), P(1.5, 2.5), P(-0.3, 7) }; for (int i = 0; i < 3; i++) { T q = f(a[i]); printf("roundDGCurvePoint(%.10g %.10g) = %.17g %.17g\n", a[i].x, a[i].y, q.x, q.y); } }
	if (k == 12) { Q (*f)(Q, Q, long, long) = F("PFRectAlignWithRect"); SR(f(wide, big, 5, 5)); SR(f(wide, big, 9, 7)); SR(f(wide, big, 10, 5)); SR(f(wide, big, 5, 10)); }
	if (k == 13) { long (*f)(long) = F("IPAOrientationFromClockwiseRotation"); printf("rotation 450 -180 -270 720 89 91 =");  long a[] = { 450, -180, -270, 720, 89, 91 }; for (int i = 0; i < 6; i++) printf(" %ld", f(a[i])); puts(""); }
	return 0; } }
