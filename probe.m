// When a layer with +needsDisplayForKey: is redrawn while the property is animated in a window, in real time. Numbers only.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
static double T; static int draws, displays, inits, modeldraws; static int verbose;
@interface Ring : CALayer @property (nonatomic) CGFloat progress; @end
@implementation Ring @dynamic progress;
+ (BOOL)needsDisplayForKey:(NSString *)k { return [k isEqualToString:@"progress"] || [super needsDisplayForKey:k]; }
- (id)initWithLayer:(id)l { inits++; return [super initWithLayer:l]; }
- (void)display { displays++; if (verbose) printf("  display %.2f model %d\n", CACurrentMediaTime()-T, self == self.modelLayer); [super display]; }
- (void)drawInContext:(CGContextRef)c { draws++; modeldraws += self == self.modelLayer; if (verbose) printf("  draw at %.2f progress %.3f model %d bounds %.1f has contents %d\n", CACurrentMediaTime()-T, self.progress, self == self.modelLayer, self.bounds.size.width, self.contents != nil); }
@end
@interface Own : CALayer @property (nonatomic) CGFloat progress; @end static int owndisplays;
@implementation Own @dynamic progress; + (BOOL)needsDisplayForKey:(NSString *)k { return [k isEqualToString:@"progress"] || [super needsDisplayForKey:k]; }
- (void)display { owndisplays++; if (verbose) printf("  own display at %.2f model %d, own %.3f presented %.3f\n", CACurrentMediaTime()-T, self == self.modelLayer, self.progress, [(Own *)self.presentationLayer progress]); } @end
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
static void phase(const char *n, double s, int v) { draws = displays = inits = modeldraws = owndisplays = 0; verbose = v; T = CACurrentMediaTime(); [CATransaction flush]; spin(s); verbose = 0; printf("%-34s displays %d draws %d (model %d) copies %d own displays %d\n", n, displays, draws, modeldraws, inits, owndisplays); }
static CABasicAnimation *A(NSString *k, id f, id t, double d) { CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:k]; a.fromValue = f; a.toValue = t; a.duration = d; a.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]; return a; }
int main(void) { @autoreleasepool {
  setvbuf(stdout,NULL,_IOLBF,0); [NSApplication sharedApplication]; [NSApp finishLaunching];
  NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,200,200) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO]; NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(0,0,200,200)]; CALayer *root = [CALayer layer]; v.layer = root; v.wantsLayer = YES; w.contentView = v; [w orderFront:nil];
  [CATransaction setDisableActions:YES]; Ring *r = [Ring layer]; r.frame = CGRectMake(0,0,64,64); [root addSublayer:r]; [CATransaction flush]; phase("nothing", .1, 1);
  r.progress = .5; phase("value set", .1, 1);
  [r addAnimation:A(@"progress",@0,@1,.2) forKey:@"p"]; phase("animated .2 s", .4, 1);
  CABasicAnimation *a = A(@"progress",@0,@1,.1); a.beginTime = CACurrentMediaTime() + .2; [r addAnimation:a forKey:@"p"]; phase("starts in .2 s", .5, 1);
  a = A(@"progress",@0,@1,1); a.speed = 0; a.timeOffset = .3; [r addAnimation:a forKey:@"p"]; phase("still animation", .2, 1); [r removeAllAnimations]; phase("removed", .1, 1);
  a = A(@"progress",@0,@1,.1); a.fillMode = kCAFillModeForwards; a.removedOnCompletion = NO; [r addAnimation:a forKey:@"p"]; phase("filled forwards", .3, 1); phase("filled, later", .2, 1); [r removeAllAnimations]; phase("removed", .1, 1);
  [r addAnimation:A(@"opacity",@0,@1,.2) forKey:@"p"]; phase("opacity animated", .3, 1); [r addAnimation:A(@"bounds.size.width",@0,@40,.2) forKey:@"p"]; phase("width animated", .3, 1); r.needsDisplayOnBoundsChange = YES; [r addAnimation:A(@"bounds.size.width",@0,@40,.1) forKey:@"p"]; phase("width animated, redraws on bounds", .3, 1); r.needsDisplayOnBoundsChange = NO;
  CAAnimationGroup *g = [CAAnimationGroup animation]; g.animations = @[A(@"progress",@0,@1,.1)]; g.duration = .1; [r addAnimation:g forKey:@"p"]; phase("group", .3, 1);
  [CATransaction setDisableActions:NO]; [CATransaction setAnimationDuration:.1]; r.progress = .9; [CATransaction setDisableActions:YES]; printf("implicit animation %d\n", [r animationForKey:@"progress"] != nil); phase("implicit", .3, 1);
  r.hidden = YES; [r addAnimation:A(@"progress",@0,@1,.1) forKey:@"p"]; phase("hidden", .3, 0); r.hidden = NO; phase("shown", .1, 0);
  Own *o = [Own layer]; o.frame = r.frame; [root addSublayer:o]; o.progress = .5; phase("own set", .1, 1); [o addAnimation:A(@"progress",@0,@1,.1) forKey:@"p"]; phase("own animated", .3, 1);
  printf("LASTLINE\n");
} return 0; }
