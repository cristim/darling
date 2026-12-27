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
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <objc/runtime.h>
static void kind(const char *n, long v) { void *isa = NULL; mach_vm_size_t got = 0; printf("%s: ", n); if (v > -1000 && v < 1000) { printf("number %ld\n", v); return; } if (mach_vm_read_overwrite(mach_task_self(), v, 8, (mach_vm_address_t)&isa, &got) || got != 8) { puts("not readable"); return; } Dl_info d; extern void *_NSConcreteStackBlock[], *_NSConcreteMallocBlock[], *_NSConcreteGlobalBlock[]; if (isa == (void *)_NSConcreteStackBlock || isa == (void *)_NSConcreteMallocBlock || isa == (void *)_NSConcreteGlobalBlock) puts("a block"); else printf("readable, low byte zero %d\n", ((long)isa & 255) == 0); }
static double w1(NSFont *f, NSString *t) { return [t sizeWithAttributes:@{ NSFontAttributeName: f }].width; }
static double up(void) { return [NSProcessInfo processInfo].systemUptime; }
int main(int c, char **v) { @autoreleasepool { want = atoi(v[1]); setbuf(stdout, NULL);
	CASE { C(void, PXIterateAsynchronously, long, id, id)(3, ^(long a, long b, long c, long d) { kind("argument 1", a); kind("argument 2", b); kind("argument 3", c); kind("argument 4", d); fflush(stdout); }, ^{ puts("end"); }); }
	CASE { NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(long i, BOOL *stop, dispatch_block_t next) { [o appendFormat:@"%ld ", i]; next(); }, ^{ [o appendString:@"end"]; }); printf("next as third, called at once: %s\n", o.UTF8String); }
	CASE { NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(long i, BOOL *stop, dispatch_block_t next) { [o appendFormat:@"%ld ", i]; dispatch_async(dispatch_get_main_queue(), next); }, ^{ [o appendString:@"end"]; }); [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:.4]]; printf("next as third, called later: %s\n", o.UTF8String); }
	CASE { NSMutableString *o = [NSMutableString string]; C(void, PXIterateAsynchronously, long, id, id)(3, ^(dispatch_block_t next, long i) { [o appendFormat:@"%ld ", i]; next(); }, ^{ [o appendString:@"end"]; }); printf("next as first, called at once: %s\n", o.UTF8String); }
	CASE { double t[] = { 0, .4, 5, 65, 3725, -5 }; NSString *g[] = { @"0:00", @"0:00", @"0:05", @"1:05", @"1:02:05", @"-0:05" }; for (int k = 0; k < 6; k++) q("PXLocalizedVideoDuration(seconds, nil)", C(id, PXLocalizedVideoDuration, D1, id)(t[k], nil), g[k]); }
	CASE { double t[] = { 5, 65, 3725 }; NSString *g[] = { @"0:05", @"1:05", @"1:02:05" }; NSDateComponentsFormatter *f = [NSDateComponentsFormatter new]; for (int k = 0; k < 3; k++) q("PXLocalizedVideoDuration(seconds, a new formatter)", C(id, PXLocalizedVideoDuration, D1, id)(t[k], f), g[k]); printf("the formatter has units now: %d\n", f.allowedUnits != 0); }
	CASE { double t[] = { 5, 65, 3725 }; NSString *g[] = { @"0:05", @"1:05", @"1:02:05" }; for (int k = 0; k < 3; k++) q("PXLocalizedVideoDuration(seconds, a number)", C(id, PXLocalizedVideoDuration, D1, id)(t[k], @5), g[k]); }
	CASE { double t[] = { 5, 65, 3725 }; NSString *g[] = { @"0:05", @"1:05", @"1:02:05" }; for (int k = 0; k < 3; k++) q("PXLocalizedVideoDuration(seconds) in a pool of its own", ({ NSString *s; @autoreleasepool { s = [C(id, PXLocalizedVideoDuration, D1, long, long, long)(t[k], 0, 0, 0) retain]; } s; }), g[k]); }
	CASE { NSError *x = C(id, PXAssetActionNoAdjustmentToPasteErrorForAssets, id)(@[]); printf("PXAssetActionNoAdjustmentToPasteErrorForAssets(none): code %ld\n", (long)x.code); }
	if (want >= count) puts("no such case"); return 0; } }
