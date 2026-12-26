// How NSNumber and CFNumber write numbers as text.
#import <Foundation/Foundation.h>
#include <float.h>
#include <math.h>
static const char *s(id o) { return o ? [[[o description] stringByReplacingOccurrencesOfString:@"\u00a0" withString:@"~"] UTF8String] : "nil"; }
static void show(const char *name, NSNumber *n) {
	NSLocale *de = [[NSLocale alloc] initWithLocaleIdentifier:@"de_DE"], *fr = [[NSLocale alloc] initWithLocaleIdentifier:@"fr_FR"], *ar = [[NSLocale alloc] initWithLocaleIdentifier:@"ar_EG"], *us = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US"];
	NSString *cf = CFBridgingRelease(CFStringCreateWithFormat(NULL, NULL, CFSTR("%@"), (__bridge CFNumberRef)n)), *arr = [@[n] description];
	printf("NUM %s [%s] | %s | %s | nil %s | de %s | fr %s | ar %s | us %s | dict %s | cf %s | %%@ %s | array %s\n", name, n.objCType, s(n.description), s(n.stringValue), s([n descriptionWithLocale:nil]), s([n descriptionWithLocale:de]), s([n descriptionWithLocale:fr]), s([n descriptionWithLocale:ar]), s([n descriptionWithLocale:us]), s([n descriptionWithLocale:@{NSLocaleDecimalSeparator: @","}]), s(cf), s([NSString stringWithFormat:@"%@", n]), [[arr stringByReplacingOccurrencesOfString:@"\n" withString:@""] UTF8String]);
}
int main(void) {
	static const double d[] = {0, -0.0, 0.1, 0.2, 0.3, 1.0 / 3, 2.0 / 3, 1, -1, 1.5, 3.14159265358979, M_PI, 100, 1000, 1234.5, 12345.678, 123456, 1234567, 1e15, 1e16, 1e17, 1e20, 1e21, 1e22, 1e100, 1e-4, 1e-5, 0.00012345, 1.0000000000000002, 123456789.123456789, 9007199254740993.0, 0.1 + 0.2, 99.99, 1.1, 4.35, 2.675, DBL_MAX, DBL_MIN, 5e-324, INFINITY, -INFINITY, NAN, -NAN, 1e400};
	static const float f[] = {0, -0.0f, 0.1f, 0.2f, 0.3f, 1.0f / 3, 1, 1.5f, 3.1415927f, 100, 1234.5f, 1e6f, 1e7f, 1e8f, 16777216, 1e20f, 1e-4f, 1e-5f, 99.99f, 1.1f, 0.7f, 123456.78f, FLT_MAX, FLT_MIN, FLT_EPSILON, INFINITY, -INFINITY, NAN};
	@autoreleasepool {
		char name[64];
		for (size_t i = 0; i < sizeof d / sizeof *d; i++) { snprintf(name, 64, "double %.17g", d[i]); show(name, [NSNumber numberWithDouble:d[i]]); }
		for (size_t i = 0; i < sizeof f / sizeof *f; i++) { snprintf(name, 64, "float %.9g", f[i]); show(name, [NSNumber numberWithFloat:f[i]]); }
		show("int 0", @0); show("int 1234567", @1234567); show("int -1234567", @-1234567); show("long max", @(LLONG_MAX)); show("long min", @(LLONG_MIN)); show("ulong max", @(ULLONG_MAX)); show("char", @'a'); show("bool", @YES); show("short", [NSNumber numberWithShort:-5]); show("ushort", [NSNumber numberWithUnsignedShort:65535]); show("uint", [NSNumber numberWithUnsignedInt:4294967295u]); show("literal 0.1", @0.1); show("literal 0.1f", @0.1f);
		CGFloat g = 0.1; NSNumber *c = CFBridgingRelease(CFNumberCreate(NULL, kCFNumberCGFloatType, &g)); show("CGFloat", c);
		show("cf infinity", (__bridge NSNumber *)kCFNumberPositiveInfinity); show("cf nan", (__bridge NSNumber *)kCFNumberNaN);
		// Random doubles and floats against printf formats.
		int bad[6] = {0}, n = 0; srandom(5);
		for (int i = 0; i < 200000; i++) {
			union { unsigned long long u; double d; } v = { ((unsigned long long)random() << 42) ^ ((unsigned long long)random() << 21) ^ random() };
			double x = i % 2 ? v.d : (random() - 1073741824) / (double)(1 << (random() % 31)); if (!isfinite(x) || x == 0) continue;
			NSString *t = [@(x) description]; char b[64]; n++;
			snprintf(b, 64, "%.15g", x); bad[0] += strcmp(b, t.UTF8String) != 0; snprintf(b, 64, "%.16g", x); bad[1] += strcmp(b, t.UTF8String) != 0; snprintf(b, 64, "%.17g", x); bad[2] += strcmp(b, t.UTF8String) != 0;
			int q = 1; do snprintf(b, 64, "%.*g", q, x); while (strtod(b, NULL) != x && ++q < 18); bad[3] += strcmp(b, t.UTF8String) != 0; bad[4] += t.doubleValue != x;
			if (i < 12) printf("NUM sample %.17g = %s\n", x, t.UTF8String);
		}
		printf("NUM doubles %d: differs from %%.15g %d, %%.16g %d, %%.17g %d, shortest %d, not exact %d\n", n, bad[0], bad[1], bad[2], bad[3], bad[4]);
		memset(bad, 0, sizeof bad); n = 0;
		for (int i = 0; i < 200000; i++) {
			union { unsigned u; float f; } v = { (unsigned)random() ^ ((unsigned)random() << 1) }; float x = i % 2 ? v.f : (random() - 1073741824) / (float)(1 << (random() % 31)); if (!isfinite(x) || x == 0) continue;
			NSString *t = [@(x) description]; char b[64]; n++;
			for (int p = 6; p < 10; p++) { snprintf(b, 64, "%.*g", p, x); bad[p - 6] += strcmp(b, t.UTF8String) != 0; }
			int q = 1; do snprintf(b, 64, "%.*g", q, x); while (strtof(b, NULL) != x && ++q < 10); bad[4] += strcmp(b, t.UTF8String) != 0;
			if (i < 8) printf("NUM float sample %.9g = %s\n", x, t.UTF8String);
		}
		printf("NUM floats %d: differs from %%.6g %d, 7 %d, 8 %d, 9 %d, shortest %d\n", n, bad[0], bad[1], bad[2], bad[3], bad[4]);
		NSData *x = [NSPropertyListSerialization dataWithPropertyList:@[@0.1, @0.1f, @0.0, @(-0.0), @(INFINITY), @1e20] format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL];
		printf("NUM plist %s\n", [[[[NSString alloc] initWithData:x encoding:NSUTF8StringEncoding] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String]);
		printf("NUM json %s\n", [[[NSString alloc] initWithData:[NSJSONSerialization dataWithJSONObject:@[@0.1, @0.1f, @0.0, @(-0.0), @1e20, @1.5, @100.0, @(1.0 / 3)] options:0 error:NULL] encoding:NSUTF8StringEncoding] UTF8String]);
		printf("NUM end\n");
	}
}
