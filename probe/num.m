// num.m CASE: functions that give numbers, one process for each case. No text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool {
	int k = atoi(v[1]); void *m = dlopen("/System/Library/PrivateFrameworks/MobileTimer.framework/MobileTimer", RTLD_NOW), *u = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/MobileTimerUI.framework/MobileTimerUI", RTLD_NOW);
	#define B(l, n) { int r = ((int (*)(void))dlsym(l, n))(); printf(n " %d\n", r & 0xff); }
	switch (k) {
	case 0: B(m, "MTIdiomIpad") break; case 1: B(m, "MTShouldHandleForBedtime") break;
	case 2: B(u, "MTUIIsPadIdiom") break; case 3: B(u, "MTUIIsPhoneIdiom") break; case 4: B(u, "MTUIIsVeryWidePhoneSize") break; case 5: B(u, "MTUIShouldUseLargePadLayout") break;
	case 6: printf("MTUIMainScreenScale %g\n", ((double (*)(void))dlsym(u, "MTUIMainScreenScale"))()); break;
	case 7: { double (*f)(double) = dlsym(u, "MTUIRoundToPixel"); for (double x = -1.3; x < 1.4; x += 0.1) printf("round %.1f %g\n", x, f(x)); break; }
	case 8: { typedef struct { double a, b; } P; P p = ((P (*)(double, double))dlsym(u, "MTUILocationCoordinate2DMake"))(1.5, 200); printf("coordinate %g %g\n", p.a, p.b); break; }
	case 9: { id o = ((id (*)(void))dlsym(m, "MTCurrentDateProvider"))(); printf("date provider: %s, block %d, same %d\n", o ? "object" : "nil", [o isKindOfClass:NSClassFromString(@"NSBlock")], o == ((id (*)(void))dlsym(m, "MTCurrentDateProvider"))()); if ([o isKindOfClass:NSClassFromString(@"NSBlock")]) { id d = ((id (^)(void))o)(); printf("block gives a date %d, now %d\n", [d isKindOfClass:[NSDate class]], [d isKindOfClass:[NSDate class]] && fabs([d timeIntervalSinceNow]) < 5); } break; }
	case 10: for (long i = -1; i < 20; i++) { id o = ((id (*)(long))dlsym(m, "MTLogForCategory"))(i); printf("log %ld: %s\n", i, o ? [o isKindOfClass:NSClassFromString(@"OS_os_log")] ? "os_log" : "object" : "nil"); } break;
	case 11: for (int i = 0; i < 128; i = i ? i * 2 : 1) { id o = ((id (*)(int))dlsym(m, "DateMaskToString"))(i); printf("mask %d: string %d length %lu\n", i, [o isKindOfClass:[NSString class]], [o isKindOfClass:[NSString class]] ? (unsigned long)[o length] : 0); } break;
	case 12: for (int i = 0; i < 128; i = i ? i * 2 : 1) { id o = ((id (*)(int))dlsym(m, "DetailDateMaskToString"))(i); printf("detail mask %d: string %d length %lu\n", i, [o isKindOfClass:[NSString class]], [o isKindOfClass:[NSString class]] ? (unsigned long)[o length] : 0); } break;
	case 13: for (int h = 0; h < 24; h += 5) { id o = ((id (*)(long, long))dlsym(m, "FormatTime"))(h, 7); printf("time %d: string %d length %lu\n", h, [o isKindOfClass:[NSString class]], [o isKindOfClass:[NSString class]] ? (unsigned long)[o length] : 0); } break;
	case 14: for (int i = 0; i < 128; i = i * 2 + 1) { id o = ((id (*)(int))dlsym(m, "DateMaskToString"))(i); printf("days up to mask %d: length %lu\n", i, [o isKindOfClass:[NSString class]] ? (unsigned long)[o length] : 0); } break;
	} return 0; } }
