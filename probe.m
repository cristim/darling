// Public API only. Prints equal / not equal and numbers of our own values.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
static const char *inInit = "-";
@interface T : CATextLayer @end
@implementation T
- (instancetype) initWithLayer: (id) l { self = [super initWithLayer: l]; printf("text init: string %s size %g\n", [self.string isEqual: @"abc"] ? "there" : "absent", self.fontSize); return self; }
@end
@interface S : CAShapeLayer @end
@implementation S
- (instancetype) initWithLayer: (id) l { self = [super initWithLayer: l]; printf("shape init: path %s lineWidth %g\n", self.path ? "there" : "absent", self.lineWidth); return self; }
@end
static void run(double s) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }
static void hold(CALayer *l, NSString *k, id a, id b) {
    CABasicAnimation *x = [CABasicAnimation animationWithKeyPath: k]; x.fromValue = a; x.toValue = b; x.duration = 100; x.speed = 0; x.timeOffset = 25; [l addAnimation: x forKey: k];
}
int main(void) { setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
    [NSApplication sharedApplication];
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 300, 300) styleMask: NSWindowStyleMaskBorderless backing: NSBackingStoreBuffered defer: NO];
    w.contentView.wantsLayer = YES; [w orderFront: nil]; CALayer *root = w.contentView.layer;
    T *t = [T layer]; S *s = [S layer]; CAReplicatorLayer *r = [CAReplicatorLayer layer]; CAScrollLayer *c = [CAScrollLayer layer];
    CAEmitterLayer *e = [CAEmitterLayer layer]; CAGradientLayer *g = [CAGradientLayer layer]; CATiledLayer *d = [CATiledLayer layer];
    CGColorRef red = CGColorCreateGenericRGB(1, 0, 0, 1);
    for (CALayer *l in @[t, s, r, c, e, g, d]) { l.frame = CGRectMake(0, 0, 100, 100); [root addSublayer: l]; }
    t.string = @"abc"; t.font = (CFTypeRef) @"Courier"; t.fontSize = 12; t.foregroundColor = red; t.wrapped = YES; t.alignmentMode = kCAAlignmentRight; t.truncationMode = kCATruncationEnd; t.allowsFontSubpixelQuantization = YES;
    CGPathRef p = CGPathCreateWithRect(CGRectMake(1, 2, 30, 40), NULL);
    s.path = p; s.fillColor = red; s.fillRule = kCAFillRuleEvenOdd; s.strokeColor = red; s.strokeStart = 0.1; s.strokeEnd = 0.9; s.lineWidth = 3; s.miterLimit = 4; s.lineCap = kCALineCapRound; s.lineJoin = kCALineJoinBevel; s.lineDashPhase = 2; s.lineDashPattern = @[@3, @4];
    r.instanceCount = 3; r.instanceDelay = 0.5; r.preservesDepth = YES; r.instanceColor = red; r.instanceTransform = CATransform3DMakeTranslation(5, 0, 0); r.instanceAlphaOffset = -0.25;
    c.scrollMode = kCAScrollVertically; e.birthRate = 0.5; e.emitterPosition = CGPointMake(3, 4); e.emitterShape = kCAEmitterLayerCircle; e.seed = 7; e.emitterCells = @[[CAEmitterCell emitterCell]];
    g.colors = @[(id) red, (id) red]; g.locations = @[@0, @0.5]; g.startPoint = CGPointMake(0, 0.25); g.type = kCAGradientLayerRadial;
    d.levelsOfDetail = 3; d.levelsOfDetailBias = 2; d.tileSize = CGSizeMake(64, 32);
    run(0.5);
    T *t2 = t.presentationLayer; S *s2 = s.presentationLayer; CAReplicatorLayer *r2 = r.presentationLayer; CAScrollLayer *c2 = c.presentationLayer; CAEmitterLayer *e2 = e.presentationLayer; CAGradientLayer *g2 = g.presentationLayer; CATiledLayer *d2 = d.presentationLayer;
#define P(x) printf("%s: %s\n", #x, (x) ? "yes" : "no")
    P([t2.string isEqual: @"abc"]); P([(id) t2.font isEqual: @"Courier"]); P(t2.fontSize == 12); P(CGColorEqualToColor(t2.foregroundColor, red)); P(t2.wrapped); P([t2.alignmentMode isEqual: t.alignmentMode]); P([t2.truncationMode isEqual: t.truncationMode]); P(t2.allowsFontSubpixelQuantization);
    P(s2.path && CGPathEqualToPath(s2.path, p)); P(CGColorEqualToColor(s2.fillColor, red)); P([s2.fillRule isEqual: s.fillRule]); P(CGColorEqualToColor(s2.strokeColor, red)); P(s2.strokeStart == 0.1); P(s2.strokeEnd == 0.9); P(s2.lineWidth == 3); P(s2.miterLimit == 4); P([s2.lineCap isEqual: s.lineCap]); P([s2.lineJoin isEqual: s.lineJoin]); P(s2.lineDashPhase == 2); P([s2.lineDashPattern isEqual: s.lineDashPattern]);
    P(r2.instanceCount == 3); P(r2.instanceDelay == 0.5); P(r2.preservesDepth); P(CGColorEqualToColor(r2.instanceColor, red)); P(r2.instanceTransform.m41 == 5); P(r2.instanceAlphaOffset == -0.25f);
    P([c2.scrollMode isEqual: c.scrollMode]); P(e2.birthRate == 0.5); P(e2.emitterPosition.x == 3); P([e2.emitterShape isEqual: e.emitterShape]); P(e2.seed == 7); P(e2.emitterCells.count == 1);
    P(g2.colors.count == 2); P([g2.locations isEqual: g.locations]); P(g2.startPoint.y == 0.25); P([g2.type isEqual: g.type]);
    P(d2.levelsOfDetail == 3); P(d2.levelsOfDetailBias == 2); P(d2.tileSize.width == 64);
    T *plain = [[T alloc] initWithLayer: t]; P(plain.string == nil); P(plain.fontSize == 36);
    S *plain2 = [[S alloc] initWithLayer: s]; P(plain2.path == NULL); P(plain2.lineWidth == 1);
    CAGradientLayer *plain3 = [[CAGradientLayer alloc] initWithLayer: g]; P(plain3.colors == nil);
    CGPathRef q = CGPathCreateWithRect(CGRectMake(5, 2, 34, 40), NULL); CGColorRef blue = CGColorCreateGenericRGB(0, 0, 1, 1);
    hold(s, @"strokeEnd", @0, @1); hold(s, @"lineWidth", @0, @8); hold(s, @"path", (id) p, (id) q); hold(s, @"fillColor", (id) red, (id) blue); hold(s, @"lineDashPhase", @0, @4); hold(t, @"fontSize", @10, @50); hold(t, @"foregroundColor", (id) red, (id) blue); hold(t, @"string", @"a", @"b");
    hold(g, @"startPoint", [NSValue valueWithPoint: NSMakePoint(0, 0)], [NSValue valueWithPoint: NSMakePoint(1, 0)]); hold(g, @"locations", @[@0, @0], @[@0, @1]); hold(r, @"instanceDelay", @0, @4); hold(r, @"instanceTransform", [NSValue valueWithCATransform3D: CATransform3DIdentity], [NSValue valueWithCATransform3D: CATransform3DMakeTranslation(8, 0, 0)]); hold(e, @"birthRate", @0, @4);
    run(0.5); s2 = s.presentationLayer; t2 = t.presentationLayer; g2 = g.presentationLayer; r2 = r.presentationLayer; e2 = e.presentationLayer;
    CGRect b = CGPathGetBoundingBox(s2.path);
    printf("animated: strokeEnd %g lineWidth %g path x %g w %g fill red %g dashPhase %g fontSize %g text red %g string own %d a %d b %d\n", s2.strokeEnd, s2.lineWidth, b.origin.x, b.size.width, CGColorGetComponents(s2.fillColor)[0], s2.lineDashPhase, t2.fontSize, CGColorGetComponents(t2.foregroundColor)[0], [t2.string isEqual: @"abc"], [t2.string isEqual: @"a"], [t2.string isEqual: @"b"]);
    printf("animated: start x %g location %g delay %g m41 %g birthRate %g\n", g2.startPoint.x, [g2.locations[1] doubleValue], r2.instanceDelay, r2.instanceTransform.m41, e2.birthRate);
    } return 0; }
