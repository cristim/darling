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
  NSString *c = @"cornerRadius", *t = @"transform";
#define SET(x) [CATransaction begin]; [CATransaction setDisableActions:YES]; layer.transform = x; [CATransaction commit]; [CATransaction flush]
  CATransform3D S = CATransform3DMakeScale(2,3,1), M = CATransform3DMakeTranslation(4,8,0), Q = CATransform3DMakeRotation(1,0,0,1);
  SET(S);
  printf("-- model scale 2 3\n");
  run("none", layer, t, @[]);
  run("rotateZ 1..1", layer, t, @[vf(B(t,@1,@1,nil,.25), kCAValueFunctionRotateZ)]);
  run("+rotateZ 1..1", layer, t, @[add(vf(B(t,@1,@1,nil,.25), kCAValueFunctionRotateZ))]);
  run("rotateZ from 1 only", layer, t, @[vf(B(t,@1,nil,nil,.25), kCAValueFunctionRotateZ)]);
  run("rotateZ from 1 by 2", layer, t, @[vf(B(t,@1,nil,@2,.25), kCAValueFunctionRotateZ)]);
  run("rotateZ to 1 by 2", layer, t, @[vf(B(t,nil,@1,@2,.25), kCAValueFunctionRotateZ)]);
  run("rotateZ by 2 only", layer, t, @[vf(B(t,nil,nil,@2,.25), kCAValueFunctionRotateZ)]);
  run("scale 5 as number", layer, t, @[vf(B(t,@5,@5,nil,.25), kCAValueFunctionScale)]);
  run("from Q by M", layer, t, @[B(t,T(Q),nil,T(M),1)]);
  run("from Q by M at 0", layer, t, @[B(t,T(Q),nil,T(M),0)]);
  run("to Q by M at 0", layer, t, @[B(t,nil,T(Q),T(M),0)]);
  run("by Q at 1", layer, t, @[B(t,nil,nil,T(Q),1)]);
  run("Q then +M", layer, t, @[B(t,T(Q),T(Q),nil,.25), add(B(t,T(M),T(M),nil,.25))]);
  run("+M then +Q", layer, t, @[add(B(t,T(M),T(M),nil,.25)), add(B(t,T(Q),T(Q),nil,.25))]);
  run("rotation.z 1 then M", layer, t, @[B(@"transform.rotation.z",@1,@1,nil,.25), B(t,T(M),T(M),nil,.25)]);
  run("M then rotation.z 1", layer, t, @[B(t,T(M),T(M),nil,.25), B(@"transform.rotation.z",@1,@1,nil,.25)]);
  CATransform3D MQ = CATransform3DConcat(M,Q);
  run("cumulative I..MQ at 1", layer, t, @[cum(B(t,T(CATransform3DIdentity),T(MQ),nil,1),3)]);
  run("cumulative M..Q at 1", layer, t, @[cum(B(t,T(M),T(Q),nil,1),3)]);
  run("cumulative M..Q at 2", layer, t, @[cum(B(t,T(M),T(Q),nil,2),3)]);
  run("cumulative Q..M at 2", layer, t, @[cum(B(t,T(Q),T(M),nil,2),3)]);
  run("blend S(2,3,1)..Rx(1) at .5", layer, t, @[B(t,T(S),T(CATransform3DMakeRotation(1,1,0,0)),nil,.5)]);
  run("blend I..Rz(3) at .5", layer, t, @[B(t,T(CATransform3DIdentity),T(CATransform3DMakeRotation(3,0,0,1)),nil,.5)]);
  CGMutablePathRef p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,0,0); CGPathAddLineToPoint(p,0,10,0); CGPathAddLineToPoint(p,0,10,30);
  for (int i = 0; i < 3; i++) { CAKeyframeAnimation *a = K(@"position",nil,.75); a.path = p; a.rotationMode = kCAAnimationRotateAuto; if (i == 1) a.additive = YES;
    NSArray *l = i == 2 ? @[a, B(t,T(M),T(M),nil,.25)] : @[a]; run(i == 0 ? "path, rotation auto" : i == 1 ? "additive path, rotation auto" : "path rotation auto then M", layer, t, l); }
  { CAKeyframeAnimation *a = K(@"position",nil,.75); a.path = p; a.rotationMode = kCAAnimationRotateAuto; run("M then path rotation auto", layer, t, @[B(t,T(M),T(M),nil,.25), a]);
    a = K(@"position",@[P(0,0),P(0,10)],.5); a.rotationMode = kCAAnimationRotateAuto; run("values, rotation auto", layer, t, @[a]);
    a = K(@"position",nil,.5); a.path = p; a.rotationMode = kCAAnimationRotateAuto; run("path, rotation auto, at corner", layer, t, @[a]);
    a = K(@"position",nil,.25); a.path = p; a.timingFunctions = @[[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseIn],[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]]; run("path timingFunctions easeIn", layer, @"position", @[a]);
    a = K(@"position",nil,.25); a.path = p; a.values = @[P(7,7),P(7,7)]; run("path and values", layer, @"position", @[a]);
    a = K(@"position",nil,1.25); a.path = p; run("path cumulative at 1.25", layer, @"position", @[cum(a,3)]);
    CGMutablePathRef one = CGPathCreateMutable(); CGPathMoveToPoint(one,0,5,6); a = K(@"position",nil,.25); a.path = one; run("path of one point", layer, @"position", @[a]);
    a = K(@"anchorPoint",nil,.25); a.path = p; run("path of anchorPoint", layer, @"anchorPoint", @[a]); }
  SET(CATransform3DIdentity);
  printf("-- order by beginTime? model 10\n");
  { double now = CACurrentMediaTime(); id v[2]; for (int o = 0; o < 2; o++) { for (int i = 0; i < 2; i++) { CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:c]; a.fromValue = a.toValue = i ? @6 : @4; a.duration = 1000; a.beginTime = now - (i ^ o ? 10 : 20); v[i] = a; } run(o ? "4 (later begin) then 6 (earlier)" : "4 (earlier begin) then 6 (later)", layer, c, @[v[0], v[1]]); } }
  { CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:c]; a.fromValue = a.toValue = @4; a.duration = 1000; run("running 4 then paused 6", layer, c, @[a, B(c,@6,@6,nil,.25)]); a = [CABasicAnimation animationWithKeyPath:c]; a.fromValue = a.toValue = @4; a.duration = 1000; run("paused 6 then running 4", layer, c, @[B(c,@6,@6,nil,.25), a]); }
  [layer addAnimation:B(c,@4,@4,nil,.25) forKey:@"a"]; [layer addAnimation:B(c,@6,@6,nil,.25) forKey:@"b"]; [layer addAnimation:B(c,@8,@8,nil,.25) forKey:@"a"]; [CATransaction flush]; show("a 4, b 6, a again 8", [[layer presentationLayer] valueForKey:c]);
  for (NSString *k in [layer animationKeys]) printf("key %s\n", k.UTF8String); [layer removeAllAnimations]; [CATransaction flush];
  printf("-- finished, kept by fillMode forwards: 2..6\n");
  for (int i = 0; i < 4; i++) { CABasicAnimation *a = B(c,@2,@6,nil,0); a.speed = 1; a.beginTime = CACurrentMediaTime() - 100; a.fillMode = kCAFillModeForwards; a.cumulative = i & 1; a.repeatCount = 2.5; a.autoreverses = i >> 1; char s[64]; snprintf(s,64,"repeat 2.5 cumulative %d reverse %d",i&1,i>>1); run(s, layer, c, @[a]); a.repeatCount = 3; snprintf(s,64,"repeat 3 cumulative %d reverse %d",i&1,i>>1); run(s, layer, c, @[a]); }
  { CABasicAnimation *a = B(c,@2,@6,nil,0); a.speed = 1; a.beginTime = CACurrentMediaTime() - 100; run("finished, fillMode removed", layer, c, @[a]); a.beginTime = CACurrentMediaTime() + 100; run("not begun, fillMode removed", layer, c, @[a]); a.fillMode = kCAFillModeBackwards; run("not begun, fillMode backwards", layer, c, @[a]); }
  printf("-- wrong values, model 10\n");
  run("point for a number", layer, c, @[B(c,P(1,2),P(3,4),nil,.25)]); run("number for a point", layer, @"position", @[B(@"position",@1,@2,nil,.25)]); run("string for a number", layer, c, @[B(c,@"3",@"3",nil,.25)]);
} return 0; }
