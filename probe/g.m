// g.m CASE: calls functions of PhotosUIFoundation with our own inputs and prints numbers. No text of macOS is printed, only equal or not and the length.
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
static const char *names[200]; static int count, want;
static void *F(const char *n) { static void *m; if (!m) m = dlopen("/System/Library/PrivateFrameworks/PhotosUIFoundation.framework/PhotosUIFoundation", RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
typedef CGRect Q; typedef CGPoint T; typedef CGSize Z; typedef struct { double a, b, c, d; } E; typedef struct { long a, b, c, d; } I;
#define R CGRectMake
#define P CGPointMake
#define S CGSizeMake
static void r(const char *n, Q q) { printf("%s = %.7g %.7g %.7g %.7g\n", n, q.origin.x, q.origin.y, q.size.width, q.size.height); }
static void e(const char *n, E q) { printf("%s = %.7g %.7g %.7g %.7g\n", n, q.a, q.b, q.c, q.d); }
static void p(const char *n, T q) { printf("%s = %.7g %.7g\n", n, q.x, q.y); }
static void z(const char *n, Z q) { printf("%s = %.7g %.7g\n", n, q.width, q.height); }
static void d(const char *n, double q) { printf("%s = %.10g\n", n, q); }
static void l(const char *n, long q) { printf("%s = %ld\n", n, q); }
static void b(const char *n, BOOL q) { printf("%s = %d\n", n, q); }
static void q(const char *n, NSString *s, NSString *g) { printf("%s length %lu equal to our guess: %d\n", n, (unsigned long)s.length, [s isEqual:g]); }
#define CASE if (count++ == want)
#define C(T, f, ...) ((T (*)(__VA_ARGS__))F(#f))
#define D1 double
static double edge(BOOL (^t)(double), double lo, double hi) { for (int i = 0; i < 80; i++) { double m = (lo + hi) / 2; if (t(m)) lo = m; else hi = m; } return lo; }
#include <mach-o/getsect.h>
static void num(const char *n, int size) { void *a = F(n); Dl_info i; unsigned long z = 0; dladdr(a, &i); uint8_t *t = getsectiondata(i.dli_fbase, "__TEXT", "__const", &z); if (!t || (uint8_t *)a < t || (uint8_t *)a + size > t + z) { printf("%s outside\n", n); return; } if (size == 8) printf("%s = %ld\n", n, *(long *)a); else printf("%s = %.17g %.17g\n", n, ((double *)a)[0], ((double *)a)[1]); }
@interface Asset : NSObject { @public long type; } @end
@implementation Asset - (long)mediaType { return type; } @end
static Asset *asset(long t) { Asset *a = [Asset new]; a->type = t; return a; }
static double w1(NSFont *f, NSString *t) { return [t sizeWithAttributes:@{ NSFontAttributeName: f }].width; }
static double up(void) { return [NSProcessInfo processInfo].systemUptime; }
int main(int c, char **v) { @autoreleasepool { want = atoi(v[1]); setbuf(stdout, NULL);
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, -1); printf("weight number -1: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 0); printf("weight number 0: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 1); printf("weight number 1: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 2); printf("weight number 2: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 3); printf("weight number 3: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 4); printf("weight number 4: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 5); printf("weight number 5: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 6); printf("weight number 6: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 7); printf("weight number 7: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 8); printf("weight number 8: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 9); printf("weight number 9: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 10); printf("weight number 10: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { NSFont *f = C(id, PXMonospacedNumberFontWithSizeAndWeight, D1, long)(17, 11); printf("weight number 11: 1 %.6g a %.6g\n", w1(f, @"1"), w1(f, @"a")); }
	CASE { typedef void (^Next)(void); NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(long i, Next next) { [o appendFormat:@"%ld ", i]; dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); }); }, ^{ [o appendString:@"end"]; }); printf("PXIterateAsynchronously(3, block(i, next), end): at once \"%s\"", o.UTF8String); [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:.6]]; printf(", later \"%s\"\n", o.UTF8String); }
	CASE { typedef void (^Next)(void); NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(long i, Next next) { [o appendFormat:@"%ld ", i]; next(); }, ^{ [o appendString:@"end"]; }); printf("next at once: \"%s\"\n", o.UTF8String); }
	CASE { typedef void (^Next)(void); NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(0, ^(long i, Next next) { [o appendFormat:@"%ld ", i]; next(); }, ^{ [o appendString:@"end"]; }); printf("none: \"%s\"\n", o.UTF8String); }
	CASE { typedef void (^Next)(BOOL); NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(long i, Next next) { [o appendFormat:@"%ld ", i]; next(YES); }, ^{ [o appendString:@"end"]; }); printf("next(YES): \"%s\"\n", o.UTF8String); }
	CASE { typedef void (^Next)(BOOL); NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(long i, Next next) { [o appendFormat:@"%ld ", i]; next(NO); }, ^{ [o appendString:@"end"]; }); printf("next(NO): \"%s\"\n", o.UTF8String); }
	CASE { dispatch_queue_t u = dispatch_queue_create("q", NULL); dispatch_async(u, ^{ usleep(1500000); }); double s = up(); long x = C(long, px_dispatch_queue_wait, id, D1)(u, .3); printf("px_dispatch_queue_wait(queue, .3) with 1.5 s of work: %.1f s, low byte %d\n", up() - s, (int)(x & 255)); }
	CASE { dispatch_queue_t u = dispatch_queue_create("q", NULL); double s = up(); long x = C(long, px_dispatch_queue_wait, id, D1)(u, .3); printf("px_dispatch_queue_wait(queue, .3) without work: %.1f s, low byte %d\n", up() - s, (int)(x & 255)); }
	CASE { double s = up(); __block double t = 0; __block int idle = 0; CFRunLoopAddObserver(CFRunLoopGetMain(), CFRunLoopObserverCreateWithHandler(NULL, kCFRunLoopBeforeWaiting, false, 0, ^(CFRunLoopObserverRef o, CFRunLoopActivity a) { idle = 1; }), kCFRunLoopCommonModes); C(void, px_dispatch_on_main_queue_when_idle_after_delay, D1, id)(0, ^{ t = up() - s; printf("when idle, no delay: the run loop was about to wait before %d\n", idle); }); printf("at once %d\n", t > 0); [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:1]]; printf("after %.2f s\n", t); }
	if (want >= count) puts("no such case"); return 0; } }
