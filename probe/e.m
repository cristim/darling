// e.m: edge cases of geometry functions of BookUtility. Prints numbers only.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <math.h>
int main(void) { void *m = dlopen("/System/Library/PrivateFrameworks/BookUtility.framework/BookUtility", RTLD_NOW); if (!m) return 1; setbuf(stdout, NULL);
	CGPoint (*ce)(CGRect) = dlsym(m, "CGRectGetCenter"), (*cn)(CGRect) = dlsym(m, "CGRectGetCenterNoRounding"); double f[] = { 8.1, 8.25, 8.49, 8.5, 8.75, 8.0, 8.0001, -8.1, -8.25, -8.5, -8.75, 0.2 };
	for (int i = 0; i < 12; i++) { CGPoint p = ce((CGRect){ { f[i], f[i] }, { 0, 0 } }), q = ce((CGRect){ { f[i] - 1, f[i] - 2 }, { 2, 4 } }); printf("center at %g: %g %g, with a size %g %g\n", f[i], p.x, p.y, q.x, q.y); }
	CGPoint n = cn((CGRect){ { 10, 20 }, { -4, -6 } }), o = ce((CGRect){ { 10, 20 }, { -4, -6 } }); printf("center of a negative size: %g %g, rounded %g %g\n", n.x, n.y, o.x, o.y);
	const char *N[] = { "CGRectFitRectInRect", "CGRectFitRectInRectAbsoluteNoRounding", "CGRectFitRectInRectClip", "CGRectCenterRectInRect" }; CGRect t[] = { { { 10, 20 }, { 33, 77 } }, { { 50, 60 }, { -33, 77 } } }; CGSize s[] = { { -10, -5 }, { 10, -5 }, { -10, 5 }, { 10, 5 } };
	for (int i = 0; i < 4; i++) for (int k = 0; k < 2; k++) for (int j = 0; j < 4; j++) { CGRect r = ((CGRect (*)(CGRect, CGRect))dlsym(m, N[i]))((CGRect){ { 0, 0 }, s[j] }, t[k]); printf("%s size %g %g in target %d: %g %g %g %g\n", N[i] + 6, s[j].width, s[j].height, k, r.origin.x, r.origin.y, r.size.width, r.size.height); }
	double (*fi)(CGSize, CGSize) = dlsym(m, "CGSizeScaleThatFitsInCGSize"), (*fl)(CGSize, CGSize) = dlsym(m, "CGSizeScaleThatFillsInCGSize"); CGSize a[][2] = { { { 0, 0 }, { 0, 0 } }, { { 0, 5 }, { 0, 10 } }, { { 5, 0 }, { 10, 0 } }, { { 0, 0 }, { 10, 20 } }, { { -10, 5 }, { 33, 77 } } };
	for (int i = 0; i < 5; i++) printf("size %g %g to %g %g: fits %g, fills %g\n", a[i][0].width, a[i][0].height, a[i][1].width, a[i][1].height, fi(a[i][0], a[i][1]), fl(a[i][0], a[i][1]));
	id (*dc)(Class, id) = dlsym(m, "BUDynamicCast"), (*pc)(Protocol *, id) = dlsym(m, "BUProtocolCast"); printf("nil class %d, nil protocol %d\n", dc(Nil, @"a") != nil, pc(nil, @"a") != nil); return 0; }
