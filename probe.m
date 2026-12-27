// What a presentation layer shows for the documented animation options. Public API; prints numbers only.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
static CALayer *root, *layer; static CAShapeLayer *shape; static CAGradientLayer *gradient;
static void show(const char *label, id v) {
  printf("%-34s ", label);
  if (!v) printf("nil");
  else if (CFGetTypeID((CFTypeRef)v) == CGColorGetTypeID()) { const CGFloat *c = CGColorGetComponents((CGColorRef)v); for (size_t i = 0; i < CGColorGetNumberOfComponents((CGColorRef)v); i++) printf("%.4f ", c[i]); }
  else if ([v isKindOfClass:[NSNumber class]]) printf("%.4f", [v doubleValue]);
  else if ([v isKindOfClass:[NSArray class]]) { for (id x in v) if ([x isKindOfClass:[NSNumber class]]) printf("%.4f ", [x doubleValue]); else printf("? "); }
  else if ([v isKindOfClass:[NSValue class]]) {
    const char *t = [v objCType]; NSUInteger n = 0; NSGetSizeAndAlignment(t, &n, NULL); CGFloat d[16] = {0};
    if (n <= sizeof d) { [v getValue:d]; for (NSUInteger i = 0; i < n / sizeof(CGFloat); i++) printf("%.4f ", d[i]); }
  } else printf("other");
  printf("\n"); fflush(stdout);
}
static void run(const char *label, CALayer *l, NSString *read, NSArray *anims) {
  @autoreleasepool { @try {
    int i = 0; for (CAAnimation *a in anims) [l addAnimation:a forKey:[NSString stringWithFormat:@"k%d", i++]];
    [CATransaction flush];
    show(label, [[l presentationLayer] valueForKeyPath:read]);
  } @catch (NSException *e) { printf("%-34s raised %s\n", label, e.name.UTF8String); }
  [l removeAllAnimations]; [CATransaction flush]; }
}
static id at(CAPropertyAnimation *a, double t) { a.speed = 0; a.timeOffset = t; a.duration = 1; if (!a.timingFunction) a.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]; a.removedOnCompletion = NO; return a; }
static CABasicAnimation *B(NSString *k, id f, id to, id by, double t) { CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:k]; a.fromValue = f; a.toValue = to; a.byValue = by; return at(a, t); }
static CAKeyframeAnimation *K(NSString *k, NSArray *v, double t) { CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:k]; a.values = v; return at(a, t); }
static id add(CAPropertyAnimation *a) { a.additive = YES; return a; }
static id cum(CAPropertyAnimation *a, float n) { a.cumulative = YES; a.repeatCount = n; return a; }
static id vf(CAPropertyAnimation *a, NSString *n) { a.valueFunction = [CAValueFunction functionWithName:n]; return a; }
#define P(x, y) [NSValue valueWithPoint:NSMakePoint(x, y)]
#define R(x, y, w, h) [NSValue valueWithRect:NSMakeRect(x, y, w, h)]
#define T(t) [NSValue valueWithCATransform3D:t]
static id col(CGFloat r, CGFloat g, CGFloat b, CGFloat a) { return (id)[NSColor colorWithSRGBRed:r green:g blue:b alpha:a].CGColor; }
int main(void) { @autoreleasepool {
  [NSApplication sharedApplication];
  NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,200,200) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
  NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(0,0,200,200)]; root = [CALayer layer]; v.layer = root; v.wantsLayer = YES; w.contentView = v; [w orderFront:nil];
  [CATransaction begin]; [CATransaction setDisableActions:YES];
  layer = [CALayer layer]; layer.bounds = CGRectMake(0,0,20,30); layer.position = CGPointMake(50,60); layer.cornerRadius = 10; layer.backgroundColor = (CGColorRef)col(.2,.4,.6,.5); [root addSublayer:layer];
  shape = [CAShapeLayer layer]; shape.strokeEnd = .8; shape.lineWidth = 3; [root addSublayer:shape];
  gradient = [CAGradientLayer layer]; gradient.colors = @[col(0,0,0,1), col(1,1,1,1)]; gradient.locations = @[@0, @1]; [root addSublayer:gradient];
  [CATransaction commit]; [CATransaction flush];

#define SET(x) [CATransaction begin]; [CATransaction setDisableActions:YES]; layer.transform = x; [CATransaction commit]; [CATransaction flush]
#define C CATransform3DConcat
#define RX(a) CATransform3DMakeRotation(a,1,0,0)
#define RY(a) CATransform3DMakeRotation(a,0,1,0)
#define RZ(a) CATransform3DMakeRotation(a,0,0,1)
  double tri[][3] = {{2.5,2.5,0},{2.5,2.5,2.5},{2,2,0},{2,2,2},{1,2,0},{0,2,2},{0,2,1},{2,0,2},{3,1,0},{0,2.5,.5},{.5,2.5,0},{0,1.5707963267948966,0},{.4,1.5707963267948966,.3},{0,-1.5707963267948966,1},{-2,-2,0},{-1,2,1},{1.4,1.8,0},{1.6,1.6,0},{1.6,1.5,0},{0,1.6,1.6},{0,1.6,1.5},{1.5,1.6,1.5},{0,2,3},{3,2,3}};
  for (int i = 0; i < 24; i++) { SET(C(C(RX(tri[i][0]),RY(tri[i][1])),RZ(tri[i][2]))); char s[96]; double a[3]; for (int k = 0; k < 3; k++) a[k] = [[layer valueForKeyPath:@[@"transform.rotation.x",@"transform.rotation.y",@"transform.rotation.z"][k]] doubleValue]; printf("angles %.4f %.4f %.4f -> %.4f %.4f %.4f\n", tri[i][0],tri[i][1],tri[i][2],a[0],a[1],a[2]);
    [CATransaction begin]; [CATransaction setDisableActions:YES]; [layer setValue:@.7 forKeyPath:@"transform.rotation.z"]; [CATransaction commit]; snprintf(s,96,"then z .7"); show(s, [layer valueForKey:@"transform"]); }
  SET(CATransform3DIdentity);
  for (int i = 0; i < 24; i++) { double a = i * .27; char s[64]; snprintf(s,64,"x y z all %.2f",a); NSNumber *n = @(a); run(s, layer, @"transform", @[B(@"transform.rotation.x",n,n,nil,.25), B(@"transform.rotation.y",n,n,nil,.25), B(@"transform.rotation.z",n,n,nil,.25)]); CATransform3D m = C(C(RX(a),RY(a)),RZ(a)); show("   Rx Ry Rz", [NSValue valueWithCATransform3D:m]); }
  SET(CATransform3DMakeScale(1,-1,1));
  [layer setValue:@3 forKeyPath:@"transform.rotation.z"]; { CATransform3D m = layer.transform; printf("mirror affine %d %g %g %g %g\n", CATransform3DIsAffine(m), m.m13, m.m31, m.m23, m.m32); }
  SET(CATransform3DIdentity);
  { CGMutablePathRef q = CGPathCreateMutable(); CGPathMoveToPoint(q,0,0,0); CGPathAddCurveToPoint(q,0,0,0,0,40,40,40); CGPathAddCurveToPoint(q,0,40,80,80,80,80,80); CGPathAddCurveToPoint(q,0,80,80,80,80,120,40);
    double ts[] = {0,.0001,.001,.01,.3,.3333,.334,.6,.6666,.6667,.667,.9,.9999}; for (int d = 0; d < 2; d++) for (int j = 0; j < 13; j++) { CAKeyframeAnimation *a = K(@"position",nil,ts[j]); a.path = q; a.rotationMode = kCAAnimationRotateAuto; if (d) a.calculationMode = kCAAnimationDiscrete; char s[64]; snprintf(s,64,"tangent discrete %d %.4f",d,ts[j]); run(s, layer, @"transform.rotation.z", @[a]); } }
} return 0; }
