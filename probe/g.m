// g.m CASE: geometry functions of BookUtility. Prints numbers only. Each is called with further arguments 0 and 7 to see whether they matter.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
typedef CGPoint P; typedef CGSize Z; typedef CGRect R; typedef double D; static void *m; static void *S(const char *n) { return dlsym(m, n); }
static NSString *p(P a) { return [NSString stringWithFormat:@"(%.10g %.10g)", a.x, a.y]; } static NSString *z(Z a) { return p((P){ a.width, a.height }); } static NSString *r(R a) { return [p(a.origin) stringByAppendingString:z(a.size)]; } static NSString *d(D a) { return [NSString stringWithFormat:@"%.10g", a]; }
#define SHOW(what, f, call) { D e = 0; NSString *a = f(call); e = 7; NSString *b = f(call); printf("%s = %s%s%s\n", [what UTF8String], a.UTF8String, [a isEqual:b] ? "" : "; with 7: ", [a isEqual:b] ? "" : b.UTF8String); }
#define N(...) [NSString stringWithFormat:__VA_ARGS__]
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); m = dlopen("/System/Library/PrivateFrameworks/BookUtility.framework/BookUtility", RTLD_NOW); if (!m) { puts("not opened"); return 1; }
	P a = { 1.3, -2.6 }, b = { 10.5, 20.25 }; Z s[] = { { 100, 50 }, { 30, 90 }, { 10.3, 7.7 }, { 0, 5 }, { 400, 300 } }; R q[] = { { { 0, 0 }, { 100, 50 } }, { { 10, 20 }, { 33, 77 } }, { { 5.5, 6.25 }, { 400, 301 } }, { { -3.3, 4.4 }, { 10.3, 7.7 } }, { { 0, 0 }, { 0, 0 } } }; D sc[] = { 1, 2, 3, 0 };
	if (k == 0) { SHOW(@"add", p, ((P (*)(P, P, D, D))S("CGPointAdd"))(a, b, e, e)); SHOW(@"subtract", p, ((P (*)(P, P, D, D))S("CGPointSubtract"))(a, b, e, e)); SHOW(@"multiply by 3", p, ((P (*)(P, D, D, D))S("CGPointMultiply"))(a, 3, e, e)); }
	if (k == 1) for (int i = 0; i < 4; i++) SHOW(N(@"round point %@ %@ for scale %g", p(a), p(b), sc[i]), p, ((P (*)(P, D, D))S("CGPointRoundForScale"))(i & 1 ? a : b, sc[i], e));
	if (k == 2) for (int i = 0; i < 4; i++) for (int j = 2; j < 4; j++) SHOW(N(@"round rect %@ for scale %g", r(q[j]), sc[i]), r, ((R (*)(R, D, D))S("CGRectRoundedForScale"))(q[j], sc[i], e));
	if (k == 3) for (int i = 0; i < 4; i++) SHOW(N(@"ceil size (10.3 7.7) for scale %g", sc[i]), z, ((Z (*)(Z, D, D))S("CGSizeCeilForScale"))(s[2], sc[i], e));
	if (k == 4) for (int i = 0; i < 3; i++) SHOW(N(@"scale %@ by 3", z(s[i])), z, ((Z (*)(Z, D, D, D))S("CGSizeScale"))(s[i], 3, e, e));
	if (k >= 5 && k < 8) for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) { if (i == j) continue; if (k == 5) SHOW(N(@"%@ scaled to fill %@", z(s[i]), z(s[j])), z, ((Z (*)(Z, Z, D, D))S("CGSizeScaledToFillInSize"))(s[i], s[j], e, e)); if (k == 6) SHOW(N(@"%@ scale that fills %@", z(s[i]), z(s[j])), d, ((D (*)(Z, Z, D, D))S("CGSizeScaleThatFillsInCGSize"))(s[i], s[j], e, e)); if (k == 7) SHOW(N(@"%@ scale that fits %@", z(s[i]), z(s[j])), d, ((D (*)(Z, Z, D, D))S("CGSizeScaleThatFitsInCGSize"))(s[i], s[j], e, e)); }
	if (k >= 8 && k < 12) { const char *n[] = { "CGRectCenterRectInRect", "CGRectFitRectInRect", "CGRectFitRectInRectAbsoluteNoRounding", "CGRectFitRectInRectClip" }; for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) if (i != j) SHOW(N(@"%s %@ in %@", n[k - 8] + 6, r(q[i]), r(q[j])), r, ((R (*)(R, R, D, D))S(n[k - 8]))(q[i], q[j], e, e)); }
	if (k == 12) for (int i = 0; i < 5; i++) { SHOW(N(@"center of %@", r(q[i])), p, ((P (*)(R, D, D))S("CGRectGetCenter"))(q[i], e, e)); SHOW(N(@"center without rounding of %@", r(q[i])), p, ((P (*)(R, D, D))S("CGRectGetCenterNoRounding"))(q[i], e, e)); }
	if (k == 13) for (int i = 0; i < 3; i++) { SHOW(N(@"rect with center (10.5 20.25) and size %@", z(s[i])), r, ((R (*)(P, Z, D, D))S("CGRectMakeWithCenterAndSize"))(b, s[i], e, e)); SHOW(N(@"rect with origin and size %@", z(s[i])), r, ((R (*)(P, Z, D, D))S("CGRectMakeWithOriginSize"))(b, s[i], e, e)); SHOW(N(@"rect with size %@", z(s[i])), r, ((R (*)(Z, D, D))S("CGRectMakeWithSize"))(s[i], e, e)); }
	return 0; } }
