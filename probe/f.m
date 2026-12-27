// f.m CASE: behaviour of helper functions. Prints numbers, kinds and lengths, never a text of macOS.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
typedef struct { long x, y; } P2; typedef struct { P2 o, s; } R4;
static void *S(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
#define NU(n) S("NeutrinoCore", n)
#define PF(n) S("PhotoFoundation", n)
#define MO(n) S("Mondrian", n)
static void ints(id o) { if (!o) { puts("nil"); return; } if ([o isKindOfClass:[NSNumber class]]) { printf("number %g\n", [o doubleValue]); return; } printf("%s(", [o isKindOfClass:[NSArray class]] ? "array" : [o isKindOfClass:[NSSet class]] ? "set" : [o isKindOfClass:[NSOrderedSet class]] ? "ordered set" : [o isKindOfClass:[NSDictionary class]] ? "dictionary" : "other"); if ([o conformsToProtocol:@protocol(NSFastEnumeration)]) for (id e in o) printf(" %g", [e respondsToSelector:@selector(doubleValue)] ? [e doubleValue] : -999.); puts(" )"); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); NSArray *a = @[@1, @2, @3, @4]; NSSet *s = [NSSet setWithArray:a]; CGRect r = CGRectMake(1.4, 2.6, 10.5, 20.2);
	switch (k) {
	case 0: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 1/2 = %g\n", f((P2){1,2})); break; }
	case 1: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 3/4 = %g\n", f((P2){3,4})); break; }
	case 2: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 6/2 = %g\n", f((P2){6,2})); break; }
	case 3: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 1/1 = %g\n", f((P2){1,1})); break; }
	case 4: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 0/5 = %g\n", f((P2){0,5})); break; }
	case 5: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble -1/2 = %g\n", f((P2){-1,2})); break; }
	case 6: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 1/0 = %g\n", f((P2){1,0})); break; }
	case 7: { float (*f)(P2) = NU("NUScaleToDouble"); (void)f; double (*g)(long, long) = NU("NUScaleToDouble"); printf("as two integers 3 4 = %g\n", g(3,4)); break; }
	case 8: { float (*f)(P2) = NU("NUScaleToDouble"); (void)f; double (*g)(long, long) = NU("NUScaleToDouble"); printf("as two integers 6 2 = %g\n", g(6,2)); break; }
	case 9: { float (*f)(P2) = NU("NUScaleToDouble"); (void)f; double (*g)(long, long) = NU("NUScaleToDouble"); printf("as two integers 0 5 = %g\n", g(0,5)); break; }
	case 10: { CGPoint (*f)(long, CGPoint, CGRect) = NU("NUOrientationTransformPoint"); printf("point, CGRect:"); for (long o = 1; o <= 8; o++) { CGPoint p = f(o, CGPointMake(1, 2), CGRectMake(0, 0, 10, 20)); printf(" o%ld %g %g;", o, p.x, p.y); } puts(""); break; }
	case 11: { CGPoint (*f)(long, CGPoint, R4) = NU("NUOrientationTransformPoint"); printf("point, integer rect:"); for (long o = 1; o <= 8; o++) { CGPoint p = f(o, CGPointMake(1, 2), (R4){{0,0},{10,20}}); printf(" o%ld %g %g;", o, p.x, p.y); } puts(""); break; }
	case 12: { CGPoint (*f)(long, CGPoint, R4) = NU("NUOrientationTransformPoint"); printf("point, integer rect with origin:"); for (long o = 1; o <= 8; o++) { CGPoint p = f(o, CGPointMake(1, 2), (R4){{100,200},{10,20}}); printf(" o%ld %g %g;", o, p.x, p.y); } puts(""); break; }
	case 13: { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); double z[] = {1.25, 3}; R4 q = f(CGRectMake(z[0], 0, z[1], 8), 4); printf("mode 4, x 1.25 w 3 -> %ld %ld\n", q.o.x, q.s.x); break; }
	case 14: { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); double z[] = {-1.4, 3}; R4 q = f(CGRectMake(z[0], 0, z[1], 8), 4); printf("mode 4, x -1.4 w 3 -> %ld %ld\n", q.o.x, q.s.x); break; }
	case 15: { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); double z[] = {2, 5}; R4 q = f(CGRectMake(z[0], 0, z[1], 8), 4); printf("mode 4, x 2 w 5 -> %ld %ld\n", q.o.x, q.s.x); break; }
	case 16: { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); double z[] = {0.5, 4}; R4 q = f(CGRectMake(z[0], 0, z[1], 8), 4); printf("mode 4, x 0.5 w 4 -> %ld %ld\n", q.o.x, q.s.x); break; }
	case 17: { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); double z[] = {0.25, 4.5}; R4 q = f(CGRectMake(z[0], 0, z[1], 8), 4); printf("mode 4, x 0.25 w 4.5 -> %ld %ld\n", q.o.x, q.s.x); break; }
	}
	return 0; } }
