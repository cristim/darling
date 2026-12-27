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
	case 0: { double (*f)(P2) = NU("NUScaleToDouble"); printf("NUScaleToDouble 1/2 %g, 3/4 %g, 6/2 %g, 1/0 %g\n", f((P2){1,2}), f((P2){3,4}), f((P2){6,2}), f((P2){1,0})); break; }
	case 1: { P2 (*f)(P2) = NU("NUScaleInvert"); P2 q = f((P2){3,4}), z = f((P2){0,5}); printf("NUScaleInvert 3/4 -> %ld/%ld, 0/5 -> %ld/%ld\n", q.x, q.y, z.x, z.y); break; }
	case 2: { BOOL (*f)(P2) = NU("NUPixelSizeIsEmpty"); printf("NUPixelSizeIsEmpty 0x0 %d, 0x5 %d, 5x0 %d, 5x5 %d, -1x5 %d\n", f((P2){0,0}), f((P2){0,5}), f((P2){5,0}), f((P2){5,5}), f((P2){-1,5})); break; }
	case 3: { CGSize (*f)(P2) = NU("NUPixelSizeToCGSize"); CGSize q = f((P2){3,4}); CGPoint (*g)(P2) = NU("NUPixelPointToCGPoint"); CGPoint p = g((P2){-3,4}); printf("ToCGSize 3x4 %g %g, ToCGPoint -3,4 %g %g\n", q.width, q.height, p.x, p.y); break; }
	case 4: { CGRect (*f)(R4) = NU("NUPixelRectToCGRect"); CGRect q = f((R4){{1,2},{3,4}}); printf("NUPixelRectToCGRect 1,2,3,4 -> %g %g %g %g\n", q.origin.x, q.origin.y, q.size.width, q.size.height); break; }
	case 5: for (long m = -1; m <= 5; m++) { if (m == -1) continue; P2 (*f)(CGSize, long) = NU("NUPixelSizeFromCGSize"); P2 (*g)(CGPoint, long) = NU("NUPixelPointFromCGPoint"); P2 q = f((CGSize){1.4, 2.6}, m), p = g((CGPoint){-1.4, -2.6}, m), h = g((CGPoint){2.5, -2.5}, m); printf("mode %ld: size 1.4x2.6 %ld %ld, point -1.4,-2.6 %ld %ld, point 2.5,-2.5 %ld %ld\n", m, q.x, q.y, p.x, p.y, h.x, h.y); } break;
	case 6: for (long m = 0; m <= 5; m++) { R4 (*f)(CGRect, long) = NU("NUPixelRectFromCGRect"); R4 q = f(r, m), n = f(CGRectMake(-1.5, -2.5, 3, 4.5), m); printf("rect mode %ld: 1.4 2.6 10.5 20.2 -> %ld %ld %ld %ld; -1.5 -2.5 3 4.5 -> %ld %ld %ld %ld\n", m, q.o.x, q.o.y, q.s.x, q.s.y, n.o.x, n.o.y, n.s.x, n.s.y); } break;
	case 7: { long (*f)(long, long) = NU("NUOrientationConcat"); for (long i = 1; i <= 8; i++) { printf("concat %ld:", i); for (long j = 1; j <= 8; j++) printf(" %ld", f(i, j)); puts(""); } break; }
	case 8: { long (*f)(long) = NU("NUOrientationFromClockwiseRotation"); printf("from rotation 0 90 180 270 360 -90 45 1:"); long t[] = {0,90,180,270,360,-90,45,1}; for (int i = 0; i < 8; i++) printf(" %ld", f(t[i])); puts(""); break; }
	case 9: { CGPoint (*f)(long, CGPoint, CGSize) = NU("NUOrientationTransformPoint"); for (long i = 1; i <= 8; i++) { CGPoint p = f(i, CGPointMake(1, 2), CGSizeMake(10, 20)); printf("point (long, CGPoint, CGSize) o%ld -> %g %g\n", i, p.x, p.y); } break; }
	case 10: { P2 (*f)(long, long, long, P2) = NU("NUOrientationTransformPoint"); for (long i = 1; i <= 8; i++) { P2 p = f(i, 1, 2, (P2){10, 20}); printf("point (long, integers) o%ld -> %ld %ld\n", i, p.x, p.y); } break; }
	case 11: { CGRect (*f)(long, CGRect, CGSize) = NU("NUOrientationTransformRect"); for (long i = 1; i <= 8; i++) { CGRect p = f(i, CGRectMake(1, 2, 3, 4), CGSizeMake(10, 20)); printf("rect (long, CGRect, CGSize) o%ld -> %g %g %g %g\n", i, p.origin.x, p.origin.y, p.size.width, p.size.height); } break; }
	case 12: { R4 (*f)(long, R4, P2) = NU("NUOrientationTransformRect"); for (long i = 1; i <= 8; i++) { R4 p = f(i, (R4){{1,2},{3,4}}, (P2){10,20}); printf("rect (long, integers) o%ld -> %ld %ld %ld %ld\n", i, p.o.x, p.o.y, p.s.x, p.s.y); } break; }
	case 13: { BOOL (*f)(double, double, double) = NU("NUIsRoughlyEqual"); printf("NUIsRoughlyEqual(a, b, e): 1 1.05 .1 %d, 1 1.2 .1 %d, 1 1.1 .1 %d, 100 105 .1 %d\n", f(1,1.05,.1), f(1,1.2,.1), f(1,1.1,.1), f(100,105,.1)); BOOL (*g)(void) = NU("NUIsAppleInternal"); printf("NUIsAppleInternal %d\n", g()); break; }
	case 14: { id (*f)(id, id (^)(id)) = PF("PFMap"); printf("PFMap array "); ints(f(a, ^id(id o) { return @([o intValue] * 10); })); printf("PFMap skips nil "); ints(f(a, ^id(id o) { return [o intValue] % 2 ? o : nil; })); printf("PFMap nil "); ints(f(nil, ^id(id o) { return o; })); break; }
	case 15: { id (*f)(id, id (^)(id)) = PF("PFMap"); printf("PFMap set "); ints(f(s, ^id(id o) { return @1; })); break; }
	case 16: { id (*f)(id, BOOL (^)(id)) = PF("PFFilter"); printf("PFFilter array "); ints(f(a, ^BOOL(id o) { return [o intValue] > 2; })); printf("PFFilter nil "); ints(f(nil, ^BOOL(id o) { return YES; })); break; }
	case 17: { id (*f)(id, BOOL (^)(id)) = PF("PFFind"); printf("PFFind first > 2 "); ints(f(a, ^BOOL(id o) { return [o intValue] > 2; })); printf("PFFind none "); ints(f(a, ^BOOL(id o) { return NO; })); break; }
	case 18: { BOOL (*f)(id, BOOL (^)(id)) = PF("PFExists"); long (*g)(id, BOOL (^)(id)) = PF("PFCount"); printf("PFExists > 3 %d, > 4 %d; PFCount > 2 %ld\n", f(a, ^BOOL(id o) { return [o intValue] > 3; }), f(a, ^BOOL(id o) { return [o intValue] > 4; }), g(a, ^BOOL(id o) { return [o intValue] > 2; })); break; }
	case 19: { id (*f)(id, id, id (^)(id, id)) = PF("PFReduce"); printf("PFReduce(a, 100, block) "); ints(f(a, @100, ^id(id x, id y) { return @([x intValue] * 2 + [y intValue]); })); break; }
	case 20: { id (*f)(id, id (^)(NSUInteger)) = PF("PFMapIndexes"); printf("PFMapIndexes 2..4 "); ints(f([NSIndexSet indexSetWithIndexesInRange:NSMakeRange(2, 3)], ^id(NSUInteger i) { return @(i * 10); })); break; }
	case 21: { BOOL (*f)(void) = PF("PFOSVariantHasInternalUI"); id (*g)(void) = PF("PFUIGetLog"); printf("PFOSVariantHasInternalUI %d, PFUIGetLog object %d same %d\n", f(), g() != nil, g() == g()); break; }
	case 22: { id (*f)(id, id, ...) = PF("PFStringWithValidatedFormat"); id q = f(@"%@ and %d", @"%@ %d", @"x", 5); printf("PFStringWithValidatedFormat(format, valid, ...): equal to the plain format %d\n", [q isEqual:@"x and 5"]); break; }
	case 23: { id (*f)(id, id, ...) = PF("PFStringWithValidatedFormat"); id q = f(@"%@ and %@", @"%d", 5); printf("PFStringWithValidatedFormat, wrong format: nil %d length %lu\n", q == nil, [q length]); break; }
	case 24: { double (*f)(void) = S("PAImaging", "PAAnimationDuration"); printf("PAAnimationDuration %g\n", f()); break; }
	case 25: { CGRect (*f)(double, CGRect) = MO("MORectWithAspectRatioCenteredInsideRect"); CGRect q = f(2, CGRectMake(0, 0, 100, 100)), z = f(.5, CGRectMake(10, 20, 100, 60)); printf("MORectWithAspectRatio 2 in 100x100 -> %g %g %g %g; .5 in 10 20 100 60 -> %g %g %g %g\n", q.origin.x, q.origin.y, q.size.width, q.size.height, z.origin.x, z.origin.y, z.size.width, z.size.height); break; }
	case 26: { id (*g)(void) = MO("MOGetLog"); printf("MOGetLog object %d same %d\n", g() != nil, g() == g()); id (*f)(P2) = MO("NSStringFromMOGridSize"); id q = f((P2){3, 4}); printf("NSStringFromMOGridSize 3 4: length %lu, equal to {3, 4} %d\n", [q length], [q isEqual:@"{3, 4}"]); break; }
	case 27: { P2 (*f)(double) = MO("MOGridSizeForAspectRatio"); double t[] = {.3, .5, .75, 1, 1.33, 1.5, 2, 3}; for (int i = 0; i < 8; i++) { P2 q = f(t[i]); printf("MOGridSizeForAspectRatio %g -> %ld %ld\n", t[i], q.x, q.y); } break; }
	}
	return 0; } }
