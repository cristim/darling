// Dynamic properties of CALayer subclasses: overrides, equality, archives, copies. Prints numbers, own words, exception names.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf("%s raised %s\n", what, e.name.UTF8String); } fflush(stdout)
static int actions, undefinedGet, undefinedSet, will;
@interface L : CALayer
@property double progress; @property double clamped; @property (readonly) double fixed; @property float opacity; @property (retain) id kept; @property (copy) id copied; @property (assign) id assigned;
@property char c; @property short s; @property unsigned u; @property BOOL b; @property float f; @property int i; @property CGPoint spot; @property NSRect nsrect; @property CGPathRef path; @property CGSize size; @property double kvo; @property (weak) id weakling;
@end
@implementation L
@dynamic progress, clamped, fixed, opacity, kept, copied, assigned, c, s, u, b, f, i, spot, nsrect, path, size, kvo, weakling;
- (void)setClamped:(double)v { printf("own setter %g\n", v); [self setValue:@(v > 1 ? 1 : v) forUndefinedKey:@"other"]; }
- (id<CAAction>)actionForKey:(NSString *)k { actions++; return [super actionForKey:k]; }
- (id)valueForUndefinedKey:(NSString *)k { undefinedGet++; return [super valueForUndefinedKey:k]; }
- (void)setValue:(id)v forUndefinedKey:(NSString *)k { undefinedSet++; [super setValue:v forUndefinedKey:k]; }
- (void)willChangeValueForKey:(NSString *)k { will++; [super willChangeValueForKey:k]; }
@end
@interface Null : CALayer @end
@implementation Null - (id)valueForUndefinedKey:(NSString *)k { return nil; } @end
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; L *l = [L layer];
 TRY("override", [l setValue:@5 forKey:@"clamped"]; printf("clamped by getter %g kvc %s\n", l.clamped, [[[l valueForKey:@"clamped"] description] UTF8String]));
 TRY("readonly", [l setValue:@3 forKey:@"fixed"]; printf("fixed %g kvc %g\n", l.fixed, [[l valueForKey:@"fixed"] doubleValue]));
 TRY("opacity", l.opacity = .5; printf("opacity %g kvc %g super %g\n", l.opacity, [[l valueForKey:@"opacity"] doubleValue], ((CALayer *)l).presentationLayer ? 1.0 : 0.0); [l setValue:@.25 forKey:@"opacity"]; printf("opacity by kvc %g kvc %g\n", l.opacity, [[l valueForKey:@"opacity"] doubleValue]));
 undefinedGet = undefinedSet = 0; l.progress = 2; [l setValue:@3 forKey:@"progress"]; (void)l.progress; (void)[l valueForKey:@"progress"]; printf("undefined get %d set %d\n", undefinedGet, undefinedSet);
 NSMutableArray *a = [NSMutableArray array], *b = [NSMutableArray array]; l.kept = a; actions = will = 0; l.kept = b; printf("equal but distinct: replaced %d actions %d will %d\n", l.kept == b, actions, will); actions = will = 0; l.kept = b; printf("same object: actions %d will %d\n", actions, will);
 NSMutableString *m = [NSMutableString stringWithString:@"q"]; l.copied = m; actions = 0; l.copied = m; printf("copied again: actions %d\n", actions);
 l.assigned = a; actions = 0; l.assigned = b; printf("assigned equal: replaced %d actions %d\n", l.assigned == b, actions);
 NSString *n = @"12"; for (NSString *k in @[@"c", @"s", @"u", @"b", @"f", @"i"]) TRY(k.UTF8String, [l setValue:n forKey:k]; id v = [l valueForKey:k]; printf("%s kvc number %d", k.UTF8String, [v isKindOfClass:NSNumber.class]); printf(" kvc value %g", [v doubleValue]); printf(" getter %g\n", [k isEqual:@"c"] ? l.c : [k isEqual:@"s"] ? l.s : [k isEqual:@"u"] ? l.u : [k isEqual:@"b"] ? l.b : [k isEqual:@"f"] ? l.f : l.i));
 l.i = 0; [l setValue:@2.75 forKey:@"i"]; printf("2.75 into int: getter %d kvc %g\n", l.i, [[l valueForKey:@"i"] doubleValue]);
 TRY("null", [l setValue:NSNull.null forKey:@"kept"]; printf("null kept %d\n", l.kept == NSNull.null)); TRY("null number", [l setValue:NSNull.null forKey:@"progress"]; printf("null number %g\n", l.progress));
 l.spot = CGPointMake(3, 4); TRY("spot.x", printf("spot.x %g\n", [[l valueForKeyPath:@"spot.x"] doubleValue])); TRY("set spot.x", [l setValue:@9 forKeyPath:@"spot.x"]; printf("spot now %g %g\n", l.spot.x, l.spot.y));
 TRY("nsrect", l.nsrect = NSMakeRect(1,2,3,4); printf("nsrect %g\n", l.nsrect.size.height)); TRY("path", CGPathRef p = CGPathCreateWithRect(CGRectMake(0,0,1,1), NULL); l.path = p; CGPathRelease(p); printf("path same %d kvc same %d\n", l.path == p, [l valueForKey:@"path"] == (id)p));
 TRY("weak", @autoreleasepool { NSObject *o = [[NSObject alloc] init]; l.weakling = o; printf("weak set %d\n", l.weakling == o); [o release]; } );
 [l setValue:@8 forKey:@"undeclared"]; l.progress = 6; L *q = [[L alloc] initWithLayer:l]; printf("plain copy: progress %g undeclared %d\n", q.progress, [q valueForKey:@"undeclared"] != nil);
 NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,50,50) styleMask:0 backing:NSBackingStoreBuffered defer:NO]; w.contentView.wantsLayer = YES; [w orderFront:nil]; [w.contentView.layer addSublayer:l]; [CATransaction flush];
 L *p = l.presentationLayer; printf("presentation: progress %g undeclared %d\n", p.progress, [p valueForKey:@"undeclared"] != nil); q = [[L alloc] initWithLayer:l]; printf("plain copy afterwards: progress %g\n", q.progress);
 q = [[L alloc] initWithLayer:p]; printf("plain copy of the presentation: progress %g\n", q.progress);
 L *z = [L layer]; z.progress = 7; z.spot = CGPointMake(1, 2); z.kept = @"k"; z.s = 4; z.kvo = 0; TRY("archive", L *r = [NSKeyedUnarchiver unarchiveObjectWithData:[NSKeyedArchiver archivedDataWithRootObject:z]]; printf("archive: progress %g spot %g kept %d s %d\n", r.progress, r.spot.y, [r.kept isEqual:@"k"], r.s));
 z = [L layer]; z.assigned = @"as"; TRY("archive assigned", L *r = [NSKeyedUnarchiver unarchiveObjectWithData:[NSKeyedArchiver archivedDataWithRootObject:z]]; printf("archive: assigned %d\n", r.assigned != nil));
 z = [L layer]; CGColorRef red = CGColorCreateGenericRGB(1,0,0,1); [z setValue:(id)red forKey:@"undeclared"]; TRY("archive colour", L *r = [NSKeyedUnarchiver unarchiveObjectWithData:[NSKeyedArchiver archivedDataWithRootObject:z]]; printf("archive: undeclared colour %d\n", [r valueForKey:@"undeclared"] != nil));
 Null *u = [Null layer]; [u setValue:@1 forKey:@"x"]; printf("nil override %d\n", [u valueForKey:@"x"] != nil); puts("END"); } return 0; }
