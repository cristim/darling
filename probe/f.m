// f.m INDEX: compares FormatTime with guesses about rounding and odd values. Prints lengths and which guess is equal, no text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <math.h>
static NSString *text(long h) { long s = h / 100, H = s / 3600; NSString *r = [NSString stringWithFormat:@"%02ld:%02ld.%02ld", s / 60 % 60, s % 60, h % 100]; return H ? [NSString stringWithFormat:@"%ld:%@", H, r] : r; }
int main(int c, char **v) { @autoreleasepool {
	double t[] = { 1.13, 0.29, 2.3, 1.235, 1.239, 4.35, 1.005, 59.995, 59.999, 3599.996, 8.29, 1234.57, 100000.07, -0.001, -0.5, -1.5, -61.25, -3700, 3.6e6, 1e9, 1e15, 1e30, INFINITY, -INFINITY, NAN };
	int i = atoi(v[1]); if (i >= sizeof t / sizeof *t) return 9; double x = t[i], a = fabs(x); BOOL ok = isfinite(x) && a < 1e16;
	NSString *r = ((id (*)(double))dlsym(dlopen("/System/Library/PrivateFrameworks/MobileTimer.framework/MobileTimer", RTLD_NOW), "FormatTime"))(x);
	printf("%g: length %lu, starts with - %d;", x, (unsigned long)[r length], [r hasPrefix:@"-"]);
	const char *n[] = { "floor(t*100)", "whole seconds, then floor of the rest*100", "round(t*100)", "whole seconds, then round of the rest*100", "zero", "minus and the text of -t", "float floor", "floor(t*100+1e-6)" };
	NSString *g[] = { ok ? text(floor(a * 100)) : @"-", ok ? text((long)floor(a) * 100 + (long)floor((a - floor(a)) * 100)) : @"-", ok ? text(lround(a * 100)) : @"-", ok ? text((long)floor(a) * 100 + lround((a - floor(a)) * 100)) : @"-", text(0), ok ? [@"-" stringByAppendingString:text(floor(a * 100))] : @"-", ok ? text(floorf((float)a * 100)) : @"-", ok ? text(floor(a * 100 + 1e-6)) : @"-" };
	for (int k = 0; k < 8; k++) if ([r isEqualToString:g[k]]) printf(" [%s%s]", n[k], x < 0 && k < 4 ? " of -t" : ""); puts(""); return 0; } }
