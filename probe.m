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
  NSString *c = @"cornerRadius";
  for (int a = 0; a < 2; a++) { // model 10, a quarter of the way
    printf("-- cornerRadius model 10 t .25 additive %d\n", a);
    #define A(x) (a ? add(x) : (x))
    run("none", layer, c, @[A(B(c,nil,nil,nil,.25))]); run("from 2", layer, c, @[A(B(c,@2,nil,nil,.25))]);
    run("to 30", layer, c, @[A(B(c,nil,@30,nil,.25))]); run("by 8", layer, c, @[A(B(c,nil,nil,@8,.25))]);
    run("from 2 to 30", layer, c, @[A(B(c,@2,@30,nil,.25))]); run("from 2 by 8", layer, c, @[A(B(c,@2,nil,@8,.25))]);
    run("to 30 by 8", layer, c, @[A(B(c,nil,@30,@8,.25))]); run("from 2 to 30 by 8", layer, c, @[A(B(c,@2,@30,@8,.25))]);
    run("keyframes 2 30", layer, c, @[A(K(c,@[@2,@30],.25))]); run("keyframe single 2", layer, c, @[A(K(c,@[@2],.25))]);
  }
  printf("-- several at once\n");
  run("4..4 then 6..6", layer, c, @[B(c,@4,@4,nil,.25), B(c,@6,@6,nil,.25)]);
  run("4 then +6", layer, c, @[B(c,@4,@4,nil,.25), add(B(c,@6,@6,nil,.25))]);
  run("+6 then 4", layer, c, @[add(B(c,@6,@6,nil,.25)), B(c,@4,@4,nil,.25)]);
  run("+6 then +4", layer, c, @[add(B(c,@6,@6,nil,.25)), add(B(c,@4,@4,nil,.25))]);
  run("4 then to 30", layer, c, @[B(c,@4,@4,nil,.25), B(c,nil,@30,nil,.25)]);
  printf("-- cumulative, duration 1, repeat 3\n");
  for (int i = 0; i < 6; i++) { double t[] = {.25, 1.25, 2.25, 2.999, 3, 5}; char s[64]; snprintf(s, 64, "2..6 at %.3f", t[i]);
    run(s, layer, c, @[cum(B(c,@2,@6,nil,t[i]),3)]); snprintf(s, 64, "keyframes 2 5 6 at %.3f", t[i]); run(s, layer, c, @[cum(K(c,@[@2,@5,@6],t[i]),3)]);
    snprintf(s, 64, "additive 2..6 at %.3f", t[i]); run(s, layer, c, @[add(cum(B(c,@2,@6,nil,t[i]),3))]);
    CABasicAnimation *r = cum(B(c,@2,@6,nil,t[i]),3); r.autoreverses = YES; snprintf(s, 64, "autoreverses 2..6 at %.3f", t[i]); run(s, layer, c, @[r]); }
  run("position (0,0)..(4,8) at 1.25", layer, @"position", @[cum(B(@"position",P(0,0),P(4,8),nil,1.25),3)]);
  run("rotation.z 0..1 at 1.25", layer, @"transform.rotation.z", @[cum(B(@"transform.rotation.z",@0,@1,nil,1.25),3)]);
  run("transform rot 0..1 at 1.25", layer, @"transform", @[cum(B(@"transform",T(CATransform3DIdentity),T(CATransform3DMakeRotation(1,0,0,1)),nil,1.25),3)]);
  run("opacity .1...3 at 1.25", layer, @"opacity", @[cum(B(@"opacity",@.1,@.3,nil,1.25),3)]);
  printf("-- structs, position (50,60) bounds 20x30\n");
  run("position to", layer, @"position", @[B(@"position",nil,P(90,80),nil,.25)]); run("position by", layer, @"position", @[B(@"position",nil,nil,P(8,4),.25)]);
  run("position + 4,8", layer, @"position", @[add(B(@"position",P(4,8),P(4,8),nil,.25))]);
  run("position.x to 90", layer, @"position", @[B(@"position.x",nil,@90,nil,.25)]); run("position.x by 8", layer, @"position", @[B(@"position.x",nil,nil,@8,.25)]);
  run("position.x +4..8", layer, @"position", @[add(B(@"position.x",@4,@8,nil,.25))]);
  run("position.y keyframes +0 8 0", layer, @"position", @[add(K(@"position.y",@[@0,@8,@0],.25))]);
  run("position then position.x", layer, @"position", @[B(@"position",P(1,2),P(1,2),nil,.25), B(@"position.x",@7,@7,nil,.25)]);
  run("position.x then position", layer, @"position", @[B(@"position.x",@7,@7,nil,.25), B(@"position",P(1,2),P(1,2),nil,.25)]);
  run("bounds to", layer, @"bounds", @[B(@"bounds",nil,R(4,4,40,50),nil,.25)]); run("bounds.size to", layer, @"bounds", @[B(@"bounds.size",nil,[NSValue valueWithSize:NSMakeSize(40,50)],nil,.25)]);
  run("bounds.size.width to 40", layer, @"bounds", @[B(@"bounds.size.width",nil,@40,nil,.25)]); run("bounds.origin.y to 8", layer, @"bounds", @[B(@"bounds.origin.y",nil,@8,nil,.25)]);
  run("bounds.origin to", layer, @"bounds", @[B(@"bounds.origin",nil,P(8,4),nil,.25)]); run("anchorPoint.x to 1", layer, @"anchorPoint", @[B(@"anchorPoint.x",nil,@1,nil,.25)]);
  run("frame to", layer, @"frame", @[B(@"frame",nil,R(0,0,40,50),nil,.25)]); run("contentsRect.origin.x to 1", layer, @"contentsRect", @[B(@"contentsRect.origin.x",nil,@1,nil,.25)]);
  printf("-- colours, model .2 .4 .6 .5\n"); NSString *g = @"backgroundColor";
  run("to 1 1 1 1", layer, g, @[B(g,nil,col(1,1,1,1),nil,.25)]); run("from 1 1 1 1", layer, g, @[B(g,col(1,1,1,1),nil,nil,.25)]); run("by .4 .4 .4 .4", layer, g, @[B(g,nil,nil,col(.4,.4,.4,.4),.25)]);
  run("0 0 0 0 .. 1 1 1 1", layer, g, @[B(g,col(0,0,0,0),col(1,1,1,1),nil,.25)]); run("+ .1 .1 .1 .1", layer, g, @[add(B(g,col(.1,.1,.1,.1),col(.1,.1,.1,.1),nil,.25))]);
  printf("-- transforms\n"); NSString *t = @"transform";
  run("rotateZ 0..2", layer, t, @[vf(B(t,@0,@2,nil,.25), kCAValueFunctionRotateZ)]); run("rotateZ 0..8", layer, t, @[vf(B(t,@0,@8,nil,.25), kCAValueFunctionRotateZ)]);
  run("rotateX 0..2", layer, t, @[vf(B(t,@0,@2,nil,.25), kCAValueFunctionRotateX)]); run("rotateY 0..2", layer, t, @[vf(B(t,@0,@2,nil,.25), kCAValueFunctionRotateY)]);
  run("scaleX 1..3", layer, t, @[vf(B(t,@1,@3,nil,.25), kCAValueFunctionScaleX)]); run("scale 1 1 1..3 5 9", layer, t, @[vf(B(t,@[@1,@1,@1],@[@3,@5,@9],nil,.25), kCAValueFunctionScale)]);
  run("translateY 0..8", layer, t, @[vf(B(t,@0,@8,nil,.25), kCAValueFunctionTranslateY)]); run("translate 0..4 8 12", layer, t, @[vf(B(t,@[@0,@0,@0],@[@4,@8,@12],nil,.25), kCAValueFunctionTranslate)]);
  run("rotateZ to 2 only", layer, t, @[vf(B(t,nil,@2,nil,.25), kCAValueFunctionRotateZ)]); run("rotateZ keyframes 0 2 4", layer, t, @[vf(K(t,@[@0,@2,@4],.25), kCAValueFunctionRotateZ)]);
  run("rotateZ cumulative 0..2 at 1.25", layer, t, @[cum(vf(B(t,@0,@2,nil,1.25), kCAValueFunctionRotateZ),3)]);
  layer.transform = CATransform3DMakeScale(2,3,1); [CATransaction flush];
  run("model scale 2 3: rotateZ 1", layer, t, @[vf(B(t,@1,@1,nil,.25), kCAValueFunctionRotateZ)]); run("additive rotateZ 1", layer, t, @[add(vf(B(t,@1,@1,nil,.25), kCAValueFunctionRotateZ))]);
  run("additive translate 4 8", layer, t, @[add(B(t,T(CATransform3DMakeTranslation(4,8,0)),T(CATransform3DMakeTranslation(4,8,0)),nil,.25))]);
  run("by translate 4 8", layer, t, @[B(t,nil,nil,T(CATransform3DMakeTranslation(4,8,0)),.25)]);
  run("translation.x to 8", layer, t, @[B(@"transform.translation.x",nil,@8,nil,.25)]); run("+translation.x 8", layer, t, @[add(B(@"transform.translation.x",@8,@8,nil,.25))]);
  run("+scale .5", layer, t, @[add(B(@"transform.scale",@.5,@.5,nil,.25))]); run("scale.x to 4", layer, t, @[B(@"transform.scale.x",nil,@4,nil,.25)]); run("translation to 8 4", layer, t, @[B(@"transform.translation",nil,[NSValue valueWithSize:NSMakeSize(8,4)],nil,.25)]);
  run("rotation.z to 1", layer, t, @[B(@"transform.rotation.z",nil,@1,nil,.25)]); run("rotation.z by 1", layer, t, @[B(@"transform.rotation.z",nil,nil,@1,.25)]);
  layer.transform = CATransform3DIdentity; [CATransaction flush];
  printf("-- paths\n"); CGMutablePathRef p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,0,0); CGPathAddLineToPoint(p,0,10,0); CGPathAddLineToPoint(p,0,10,30);
  CGMutablePathRef q = CGPathCreateMutable(); CGPathMoveToPoint(q,0,0,0); CGPathAddCurveToPoint(q,0,0,40,40,40,40,0); CGPathAddQuadCurveToPoint(q,0,60,0,80,0); CGPathCloseSubpath(q);
  CGMutablePathRef m2 = CGPathCreateMutable(); CGPathMoveToPoint(m2,0,0,0); CGPathAddLineToPoint(m2,0,10,0); CGPathMoveToPoint(m2,0,50,50); CGPathAddLineToPoint(m2,0,50,90);
  NSString *modes[] = {kCAAnimationLinear, kCAAnimationPaced, kCAAnimationDiscrete, kCAAnimationCubic, kCAAnimationCubicPaced}; const char *mn[] = {"linear","paced","discrete","cubic","cubicPaced"};
  for (int i = 0; i < 5; i++) for (int j = 0; j < 4; j++) { double ts[] = {.125,.375,.625,.875}; char s[64];
    CGPathRef ps[] = {p,q,m2}; const char *pn[] = {"lines","curves","two parts"};
    for (int k = 0; k < 3; k++) { snprintf(s,64,"%s %s %.3f",pn[k],mn[i],ts[j]); CAKeyframeAnimation *a = K(@"position",nil,ts[j]); a.path = ps[k]; a.calculationMode = modes[i]; run(s,layer,@"position",@[a]); } }
  NSString *rm[] = {kCAAnimationRotateAuto, kCAAnimationRotateAutoReverse};
  for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) { char s[64]; snprintf(s,64,"rotation mode %d at %d",i,j); CAKeyframeAnimation *a = K(@"position",nil,j?.75:.125); a.path = j?p:q; a.rotationMode = rm[i]; run(s,layer,@"transform",@[a]); }
  { CAKeyframeAnimation *a = K(@"position",nil,.75); a.path = p; a.rotationMode = kCAAnimationRotateAuto; layer.transform = CATransform3DMakeScale(2,3,1); [CATransaction flush]; run("rotation mode, model scale 2 3",layer,@"transform",@[a]); layer.transform = CATransform3DIdentity; [CATransaction flush]; a = K(@"position",@[P(0,0),P(0,10)],.5); a.rotationMode = kCAAnimationRotateAuto; run("rotation mode, values",layer,@"transform",@[a]);
    a = K(@"position",nil,.25); a.path = p; a.keyTimes = @[@0,@.75,@1]; run("path keyTimes 0 .75 1",layer,@"position",@[a]); a = K(@"position",nil,.25); a.path = p; run("path additive",layer,@"position",@[add(a)]); }
  printf("-- other properties\n");
  run("strokeEnd 0..1", shape, @"strokeEnd", @[B(@"strokeEnd",@0,@1,nil,.25)]); run("strokeEnd to 0", shape, @"strokeEnd", @[B(@"strokeEnd",nil,@0,nil,.25)]); run("lineWidth to 7", shape, @"lineWidth", @[B(@"lineWidth",nil,@7,nil,.25)]);
  run("strokeColor", shape, @"strokeColor", @[B(@"strokeColor",col(0,0,0,1),col(1,1,1,1),nil,.25)]); run("lineDashPhase", shape, @"lineDashPhase", @[B(@"lineDashPhase",@0,@8,nil,.25)]);
  run("gradient locations", gradient, @"locations", @[B(@"locations",@[@0,@.2],@[@.4,@1],nil,.25)]); run("gradient locations to", gradient, @"locations", @[B(@"locations",nil,@[@.4,@.8],nil,.25)]); run("startPoint to", gradient, @"startPoint", @[B(@"startPoint",nil,P(1,1),nil,.25)]);
  run("shadowOpacity 0..1", layer, @"shadowOpacity", @[B(@"shadowOpacity",@0,@1,nil,.25)]); run("shadowOffset to 4 8", layer, @"shadowOffset", @[B(@"shadowOffset",nil,[NSValue valueWithSize:NSMakeSize(4,8)],nil,.25)]);
  run("hidden 0..1 at .25", layer, @"hidden", @[B(@"hidden",@NO,@YES,nil,.25)]); run("hidden 0..1 at .75", layer, @"hidden", @[B(@"hidden",@NO,@YES,nil,.75)]);
  run("sublayerTransform.rotation.z", layer, @"sublayerTransform", @[B(@"sublayerTransform.rotation.z",@0,@2,nil,.25)]);
  CGImageRef im[3]; for (int i = 0; i < 3; i++) { CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB(); CGContextRef x = CGBitmapContextCreate(NULL,4+i,4,8,0,cs,kCGImageAlphaPremultipliedLast); im[i] = CGBitmapContextCreateImage(x); }
  for (int d = 0; d < 2; d++) for (int j = 0; j < 4; j++) { double ts[] = {.2,.4,.6,.9}; CAKeyframeAnimation *a = K(@"contents",@[(id)im[0],(id)im[1],(id)im[2]],ts[j]); if (d) a.calculationMode = kCAAnimationDiscrete; [layer addAnimation:a forKey:@"c"]; [CATransaction flush]; id got = [[layer presentationLayer] contents]; int n = -1; for (int i = 0; i < 3; i++) if (got == (id)im[i]) n = i; printf("contents discrete %d at %.1f: image %d%s\n", d, ts[j], n, got ? "" : " (nil)"); [layer removeAllAnimations]; [CATransaction flush]; }
} return 0; }
