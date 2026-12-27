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
	case 0: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 1/2 %g, 3/4 %g, 6/2 %g, -1/2 %g\n", f((P2){1,2}), f((P2){3,4}), f((P2){6,2}), f((P2){-1,2})); break; }
	case 1: case 2: case 3: case 4: case 5: { long m = k - 1; R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); double x[] = {.4,.5,.6,1.4,1.5,1.6,2.5,-.4,-.5,-.6,-1.4,-1.5,-1.6,-2.5}, w[] = {3, 3.4, 3.5, 3.6, 4.5}; for (int i = 0; i < 14; i++) { printf("mode %ld x %g:", m, x[i]); for (int j = 0; j < 5; j++) { R4 q = f(CGRectMake(x[i], 0, w[j], 8), m); printf(" w%g->%ld,%ld", w[j], q.o.x, q.s.x); } puts(""); } break; }
	case 6: { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); for (long m = 0; m < 5; m++) { R4 q = f(CGRectNull, m), z = f(CGRectMake(1.2, 3.4, 0, 0), m); printf("mode %ld: null -> %ld %ld %ld %ld, 1.2 3.4 0 0 -> %ld %ld %ld %ld\n", m, q.o.x, q.o.y, q.s.x, q.s.y, z.o.x, z.o.y, z.s.x, z.s.y); } break; }
	case 7: { P2 (*f)(CGSize, long) = NU("NUPixelSizeFromCGSize"); P2 q = f((CGSize){1.4, 2.6}, 4); printf("size mode 4: %ld %ld\n", q.x, q.y); break; }
	case 8: { P2 (*g)(CGPoint, long) = NU("NUPixelPointFromCGPoint"); P2 q = g((CGPoint){1.4, -2.6}, 4); printf("point mode 4: %ld %ld\n", q.x, q.y); break; }
	case 9: { CGPoint (*f)(long, CGPoint, P2) = NU("NUOrientationTransformPoint"); for (long i = 1; i <= 8; i++) { CGPoint p = f(i, CGPointMake(1, 2), (P2){10, 20}); printf("point (long, CGPoint, integers) o%ld -> %g %g\n", i, p.x, p.y); } break; }
	case 10: { CGRect (*f)(long, CGRect, P2) = NU("NUOrientationTransformRect"); for (long i = 1; i <= 8; i++) { CGRect p = f(i, CGRectMake(1, 2, 3, 4), (P2){10, 20}); printf("rect (long, CGRect, integers) o%ld -> %g %g %g %g\n", i, p.origin.x, p.origin.y, p.size.width, p.size.height); } break; }
	case 11: { long (*f)(long, long) = NU("NUOrientationConcat"); printf("concat 0,1 %ld 1,0 %ld 9,1 %ld\n", f(0,1), f(1,0), f(9,1)); break; }
	case 12: { BOOL (*f)(double, double, double) = NU("NUIsRoughlyEqual"); printf("NUIsRoughlyEqual: 1 1.5 .5 %d, 1 1.25 .5 %d, 2 1 1 %d, 2 1 1.5 %d, 1 1 0 %d, -1 1 3 %d\n", f(1,1.5,.5), f(1,1.25,.5), f(2,1,1), f(2,1,1.5), f(1,1,0), f(-1,1,3)); break; }
	case 13: { typedef struct { int w, h; } G; G (*f)(double) = MO("MOGridSizeForAspectRatio"); double lo[8]; int n = 0; G last = f(.05); printf("grid .05 %dx%d;", last.w, last.h); for (double t = .06; t <= 8; t += .005) { G q = f(t); if (q.w != last.w || q.h != last.h) { printf(" from %.3f %dx%d;", t, q.w, q.h); last = q; } } puts(""); id (*g)(G) = MO("NSStringFromMOGridSize"); printf("NSStringFromMOGridSize 3 4: equal to 3x4 %d\n", [g((G){3, 4}) isEqual:@"3x4"]); break; }
	case 14: { typedef struct { int w, h; } G; int (*f)(CGRect, long) = MO("MOGridRectGetEdge"); (void)f; puts("MOGridRectGetEdge: not called"); break; }
	case 15: { CGRect (*f)(double, CGRect) = MO("MORectWithAspectRatioCenteredInsideRect"); double t[] = {1.5, .7, 0}; for (int i = 0; i < 3; i++) { CGRect q = f(t[i], CGRectMake(3, 5, 101, 77)); printf("MORect %g in 3 5 101 77 -> %.6g %.6g %.6g %.6g\n", t[i], q.origin.x, q.origin.y, q.size.width, q.size.height); } break; }
	case 16: { id (*f)(id, id (^)(id)) = PF("PFMap"); NSDictionary *d = @{@"a": @1, @"b": @2}; printf("PFMap dictionary block gets "); __block int str = 0; id q = f(d, ^id(id o) { str += [o isKindOfClass:[NSString class]]; return @7; }); printf("%d keys; result ", str); ints(q); printf("PFMap empty "); ints(f(@[], ^id(id o) { return o; })); break; }
	case 17: { id (*f)(id, BOOL (^)(id)) = PF("PFFilter"); printf("PFFilter set "); ints(f(s, ^BOOL(id o) { return [o intValue] == 2; })); printf("PFFilter ordered set "); ints(f([NSOrderedSet orderedSetWithArray:a], ^BOOL(id o) { return [o intValue] == 2; })); break; }
	case 18: { id (*f)(id, id, id (^)(id, id)) = PF("PFReduce"); printf("PFReduce(nil, 5) "); ints(f(nil, @5, ^id(id x, id y) { return x; })); printf("PFReduce block gives nil at 2 "); ints(f(a, @0, ^id(id x, id y) { return [y intValue] == 2 ? nil : @([x intValue] + [y intValue]); })); break; }
	case 19: { id (*f)(id, id (^)(NSUInteger)) = PF("PFMapIndexes"); printf("PFMapIndexes skips nil "); ints(f([NSIndexSet indexSetWithIndexesInRange:NSMakeRange(2, 3)], ^id(NSUInteger i) { return i == 3 ? nil : @(i); })); printf("PFMapIndexes nil "); ints(f(nil, ^id(NSUInteger i) { return @1; })); break; }
	case 20: { BOOL (*f)(id, BOOL (^)(id)) = PF("PFExists"); long (*g)(id, BOOL (^)(id)) = PF("PFCount"); id (*h)(id, BOOL (^)(id)) = PF("PFFind"); BOOL (^y)(id) = ^BOOL(id o) { return YES; }; printf("nil: PFExists %d PFCount %ld PFFind nil %d\n", f(nil, y), g(nil, y), h(nil, y) == nil); break; }
	case 21: { id (*f)(void) = PF("PFStringVersionOfLinkTimeLibrary"); (void)f; int (*g)(const char *) = PF("PFStringVersionOfRunTimeLibrary"); (void)g; puts("PFStringVersionOf...: not called"); break; }
	}
	return 0; } }
