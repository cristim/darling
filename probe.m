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
  const char *names[] = {"scale","scale.x","scale.y","scale.z","rotation","rotation.x","rotation.y","rotation.z","translation","translation.x","translation.y","translation.z"};
  CATransform3D S = CATransform3DMakeScale(2,3,4), M = CATransform3DMakeTranslation(4,8,12), Z = CATransform3DMakeRotation(.5,0,0,1), X = CATransform3DMakeRotation(.4,1,0,0), Y = CATransform3DMakeRotation(.3,0,1,0);
#define C CATransform3DConcat
  CATransform3D skew = CATransform3DIdentity; skew.m21 = .5; CATransform3D persp = CATransform3DIdentity; persp.m34 = -.01;
  CATransform3D cases[] = {S, C(S,Z), C(Z,S), C(C(S,Z),M), C(M,Z), C(S,X), C(S,Y), C(C(C(X,Y),Z),M), C(C(C(Z,Y),X),M), CATransform3DMakeScale(-2,3,1), CATransform3DMakeScale(2,-3,1), CATransform3DMakeScale(-1,-1,1), skew, persp, CATransform3DMakeScale(0,1,1), CATransform3DMakeRotation(3,0,0,1), CATransform3DMakeRotation(3,1,0,0), CATransform3DMakeRotation(3,0,1,0)};
  const char *cn[] = {"S","SZ","ZS","SZM","MZ","SX","SY","XYZM","ZYXM","S(-2,3)","S(2,-3)","S(-1,-1)","skew","persp","S(0,1)","Rz3","Rx3","Ry3"};
  for (int i = 0; i < 18; i++) { SET(cases[i]); for (int n = 0; n < 12; n++) { char s[64]; snprintf(s,64,"get %s %s",cn[i],names[n]); show(s, [layer valueForKeyPath:[@"transform." stringByAppendingString:@(names[n])]]); } }
  for (int i = 0; i < 15; i++) for (int n = 0; n < 12; n++) { SET(cases[i]); char s[64]; snprintf(s,64,"set %s %s",cn[i],names[n]); [CATransaction begin]; [CATransaction setDisableActions:YES];
    [layer setValue:(n == 8 ? [NSValue valueWithSize:NSMakeSize(5,6)] : @.7) forKeyPath:[@"transform." stringByAppendingString:@(names[n])]]; [CATransaction commit]; show(s, [layer valueForKey:@"transform"]); }
  SET(CATransform3DIdentity);
  printf("-- paths\n"); CGPathRef ps[5]; const char *pn[] = {"rect","ellipse","closed at start","trailing move","zero line"};
  ps[0] = CGPathCreateWithRect(CGRectMake(0,0,40,20), NULL); ps[1] = CGPathCreateWithEllipseInRect(CGRectMake(0,0,40,20), NULL);
  CGMutablePathRef q = CGPathCreateMutable(); CGPathMoveToPoint(q,0,0,0); CGPathAddLineToPoint(q,0,40,0); CGPathAddLineToPoint(q,0,0,0); CGPathCloseSubpath(q); ps[2] = q;
  q = CGPathCreateMutable(); CGPathMoveToPoint(q,0,0,0); CGPathAddLineToPoint(q,0,40,0); CGPathMoveToPoint(q,0,90,90); ps[3] = q;
  q = CGPathCreateMutable(); CGPathMoveToPoint(q,0,0,0); CGPathAddLineToPoint(q,0,0,0); CGPathAddLineToPoint(q,0,40,0); ps[4] = q;
  NSString *modes[] = {kCAAnimationLinear, kCAAnimationPaced, kCAAnimationDiscrete}; const char *mn[] = {"linear","paced","discrete"};
  for (int k = 0; k < 5; k++) for (int m = 0; m < 3; m++) for (int j = 0; j < 7; j++) { double ts[] = {0,.1,.3,.5,.7,.9,.99}; char s[64]; snprintf(s,64,"%s %s %.2f",pn[k],mn[m],ts[j]);
    CAKeyframeAnimation *a = K(@"position",nil,ts[j]); a.path = ps[k]; a.calculationMode = modes[m]; run(s,layer,@"position",@[a]); a = K(@"position",nil,ts[j]); a.path = ps[k]; a.calculationMode = modes[m]; a.rotationMode = kCAAnimationRotateAuto; strcat(s," angle"); run(s,layer,@"transform.rotation.z",@[a]); }
  { CAKeyframeAnimation *a = K(@"position",nil,.3); a.path = ps[0]; a.keyTimes = @[@0,@.6,@.7,@.8,@1]; run("rect keyTimes 5",layer,@"position",@[a]); a = K(@"position",nil,.3); a.path = ps[0]; a.keyTimes = @[@0,@.6,@1]; run("rect keyTimes 3",layer,@"position",@[a]); a = K(@"position",nil,.3); a.path = ps[0]; a.calculationMode = kCAAnimationDiscrete; a.keyTimes = @[@0,@.2,@.7,@.8,@1]; run("rect discrete keyTimes 5",layer,@"position",@[a]);
    a = K(@"transform.rotation.z",@[@0,@1,@3],.5); a.calculationMode = kCAAnimationPaced; run("rotation.z paced 0 1 3",layer,@"transform.rotation.z",@[a]);
    a = K(@"transform",@[@0,@1,@3],.5); a.calculationMode = kCAAnimationPaced; run("rotateZ paced 0 1 3",layer,@"transform.rotation.z",@[vf(a,kCAValueFunctionRotateZ)]);
    a = K(@"transform",@[T(CATransform3DIdentity),T(CATransform3DMakeTranslation(10,0,0)),T(CATransform3DMakeTranslation(40,0,0))],.5); a.calculationMode = kCAAnimationPaced; run("transform paced 0 10 40",layer,@"transform",@[a]);
    a = K(@"transform",@[T(CATransform3DIdentity),T(CATransform3DMakeTranslation(10,0,0)),T(CATransform3DMakeTranslation(40,0,0))],.25); a.calculationMode = kCAAnimationCubic; run("transform cubic 0 10 40",layer,@"transform",@[a]);
    run("translation + (3,4)", layer, @"transform", @[add(B(@"transform.translation",[NSValue valueWithSize:NSMakeSize(3,4)],[NSValue valueWithSize:NSMakeSize(3,4)],nil,.25))]); }
} return 0; }
