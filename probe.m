// What -renderInContext: draws for layers with a standing animation. Public API, own values.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
static void run(double s) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }
static void hold(CALayer *l, NSString *k, id a, id b) { CABasicAnimation *x = [CABasicAnimation animationWithKeyPath: k]; x.fromValue = a; x.toValue = b; x.duration = 100; x.speed = 0; x.timeOffset = 25; [l addAnimation: x forKey: k]; }
static unsigned char bits[200 * 200 * 4];
static int red(int x, int y) { return bits[((199 - y) * 200 + x) * 4]; }
static void draw(CALayer *l, const char *name) {
    memset(bits, 0, sizeof(bits)); CGColorSpaceRef s = CGColorSpaceCreateDeviceRGB();
    CGContextRef c = CGBitmapContextCreate(bits, 200, 200, 8, 800, s, kCGImageAlphaPremultipliedLast); [l renderInContext: c]; CGContextRelease(c);
    int far = 0; for (int y = 160; y < 200; y++) for (int x = 0; x < 200; x++) if (red(x, y) > 100 && x > far) far = x;
    printf("%s: gradient at 10 %d at 50 %d; text reaches %d\n", name, red(10, 135) > 100, red(50, 135) > 100, far);
    printf("%s: stroke at 30 %d at 100 %d; path at 30 %d at 90 %d; opacity box %d; ring drawn %d\n", name, red(30, 10) > 100, red(100, 10) > 100, red(30, 50) > 100, red(90, 50) > 100, red(150, 150), red(150, 50) > 100);
}
@interface Ring : CALayer @property (nonatomic) CGFloat progress; @end
@implementation Ring @dynamic progress;
+ (BOOL) needsDisplayForKey: (NSString *) k { return [k isEqualToString: @"progress"] || [super needsDisplayForKey: k]; }
- (void) drawInContext: (CGContextRef) c { printf("ring draws %g model %d\n", self.progress, self == self.modelLayer); CGContextSetRGBFillColor(c, 1, 0, 0, 1); CGContextFillRect(c, self.bounds); }
@end
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
    [NSApplication sharedApplication];
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 200, 200) styleMask: NSWindowStyleMaskBorderless backing: NSBackingStoreBuffered defer: NO];
    w.contentView.wantsLayer = YES; [w orderFront: nil]; CALayer *root = [CALayer layer]; root.frame = CGRectMake(0, 0, 200, 200); [w.contentView.layer addSublayer: root];
    CGColorRef r = CGColorCreateGenericRGB(1, 0, 0, 1);
    CGMutablePathRef p = CGPathCreateMutable(); CGPathMoveToPoint(p, NULL, 10, 10); CGPathAddLineToPoint(p, NULL, 110, 10);
    CAShapeLayer *s = [CAShapeLayer layer]; s.path = p; s.strokeColor = r; s.fillColor = NULL; s.lineWidth = 10; [root addSublayer: s];
    CGPathRef a = CGPathCreateWithRect(CGRectMake(0, 40, 20, 20), NULL), b = CGPathCreateWithRect(CGRectMake(80, 40, 20, 20), NULL);
    CAShapeLayer *m = [CAShapeLayer layer]; m.path = b; m.fillColor = r; [root addSublayer: m];
    CALayer *box = [CALayer layer]; box.frame = CGRectMake(130, 130, 40, 40); box.backgroundColor = r; [root addSublayer: box];
    Ring *ring = [Ring layer]; ring.frame = CGRectMake(130, 30, 40, 40); ring.progress = 0.5; [root addSublayer: ring]; [ring setNeedsDisplay];
    CAGradientLayer *g = [CAGradientLayer layer]; g.frame = CGRectMake(0, 120, 100, 30); g.startPoint = CGPointMake(0, 0.5); g.endPoint = CGPointMake(1, 0.5);
    CGColorRef k = CGColorCreateGenericRGB(0, 0, 0, 1); g.colors = @[(id) r, (id) k]; g.locations = @[@0.8, @0.8]; [root addSublayer: g];
    CATextLayer *t = [CATextLayer layer]; t.frame = CGRectMake(0, 160, 200, 40); t.string = @"HHHHHHHH"; t.fontSize = 30; t.foregroundColor = r; [root addSublayer: t];
    run(0.5); draw(root, "still");
    hold(s, @"strokeEnd", @0, @1); hold(m, @"path", (id) a, (id) b); hold(box, @"opacity", @0, @1); hold(ring, @"progress", @0, @1);
    hold(g, @"locations", @[@0, @0], @[@0.8, @0.8]); hold(t, @"fontSize", @4, @20);
    run(0.5); draw(root, "animated"); draw(root.presentationLayer, "presentation");
    } return 0; }
