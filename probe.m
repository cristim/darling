// What CARenderer reports about a frame: nextFrameTime (relative to the frame's time) and updateBounds. Numbers only.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>
#include <stdio.h>
static CARenderer *R; static CALayer *root, *a, *b; static double T;
static void rect(const char *n, CGRect r) {
    if (CGRectIsNull(r)) printf("BOUNDS %-34s null\n", n);
    else if (CGRectIsInfinite(r)) printf("BOUNDS %-34s infinite\n", n);
    else printf("BOUNDS %-34s %g %g %g %g\n", n, r.origin.x, r.origin.y, r.size.width, r.size.height);
}
static void tm(const char *n) { double t = [R nextFrameTime]; if (isinf(t)) printf("TIME %-36s inf\n", n); else printf("TIME %-36s %+.4f%s\n", n, t - T, t == 0 ? " (zero)" : ""); }
static void frame(const char *n) { // real time, begin and drawn only
    [CATransaction flush]; [CATransaction setDisableActions: YES];
    T = CACurrentMediaTime(); [R beginFrameAtTime: T timeStamp: NULL]; rect(n, [R updateBounds]); tm(n); [R render]; [R endFrame];
}
static CABasicAnimation *anim(NSString *key, id from, id to, double dur) { CABasicAnimation *x = [CABasicAnimation animationWithKeyPath: key]; x.fromValue = from; x.toValue = to; x.duration = dur; return x; }
int main(void) { @autoreleasepool {
    CGLPixelFormatAttribute at[] = {kCGLPFAAccelerated, kCGLPFAColorSize, 24, 0}, at2[] = {kCGLPFAColorSize, 24, 0};
    CGLPixelFormatObj pf = NULL; GLint n = 0; CGLContextObj c = NULL;
    if (CGLChoosePixelFormat(at, &pf, &n) || !pf) CGLChoosePixelFormat(at2, &pf, &n);
    CGLCreateContext(pf, NULL, &c); CGLSetCurrentContext(c); printf("INFO context %d\n", c != NULL);
    GLuint tex, fbo; glGenTextures(1, &tex); glBindTexture(GL_TEXTURE_RECTANGLE_ARB, tex);
    glTexImage2D(GL_TEXTURE_RECTANGLE_ARB, 0, GL_RGBA8, 200, 200, 0, GL_BGRA, GL_UNSIGNED_BYTE, NULL);
    glGenFramebuffersEXT(1, &fbo); glBindFramebufferEXT(GL_FRAMEBUFFER_EXT, fbo);
    glFramebufferTexture2DEXT(GL_FRAMEBUFFER_EXT, GL_COLOR_ATTACHMENT0_EXT, GL_TEXTURE_RECTANGLE_ARB, tex, 0);
    glViewport(0, 0, 200, 200); glMatrixMode(GL_PROJECTION); glLoadIdentity(); glOrtho(0, 200, 0, 200, -1, 1);
    [CATransaction setDisableActions: YES];
    R = [CARenderer rendererWithCGLContext: c options: nil];
    root = [CALayer layer]; root.frame = CGRectMake(0, 0, 200, 200);
    a = [CALayer layer]; a.frame = CGRectMake(10, 20, 30, 40); a.backgroundColor = CGColorCreateGenericRGB(1, 0, 0, 1); [root addSublayer: a];
    b = [CALayer layer]; b.frame = CGRectMake(100, 100, 50, 50); b.backgroundColor = CGColorCreateGenericRGB(0, 1, 0, 1); [root addSublayer: b];
    R.layer = root; R.bounds = CGRectMake(0, 0, 200, 200);
    frame("first"); frame("unchanged");
#define COL(l, r, g) l.backgroundColor = CGColorCreateGenericRGB(r, g, .5, 1)
    COL(a, 1, 1); frame("colour of a"); frame("unchanged");
    a.position = CGPointMake(65, 40); frame("a moved"); frame("unchanged");
    COL(a, 0, 1); COL(b, 0, 1); frame("colour of a and b");
    COL(b, 1, 1); [CATransaction flush]; [CATransaction setDisableActions: YES]; COL(a, 1, .5); frame("two commits");
    a.position = CGPointMake(0, 0); frame("a partly outside"); a.hidden = YES; frame("a hidden"); COL(a, .1, .2); frame("hidden a coloured"); a.hidden = NO; frame("a shown"); frame("unchanged");
    a.position = CGPointMake(-100, -100); frame("a fully outside"); COL(a, .3, .3); frame("outside coloured"); a.position = CGPointMake(50, 50); frame("a back");
    [a removeFromSuperlayer]; frame("a removed"); [root addSublayer: a]; frame("a added");
    COL(a, 1, 1); a.backgroundColor = a.backgroundColor; frame("a coloured again"); a.name = @"x"; frame("a named"); a.position = a.position; frame("same position set");
    [a setNeedsDisplay]; frame("a needs display"); a.zPosition = 3; frame("a zPosition"); a.opacity = .5; frame("a opacity"); a.opacity = 0; frame("a opacity 0"); COL(a, .7, .2); frame("transparent a coloured"); a.opacity = 1; frame("a opacity 1");
    a.transform = CATransform3DMakeRotation(M_PI / 4, 0, 0, 1); frame("a rotated"); a.transform = CATransform3DIdentity; frame("a not rotated");
    a.shadowOpacity = 1; a.shadowRadius = 4; a.shadowOffset = CGSizeMake(10, 0); frame("a shadow"); a.shadowOpacity = 0; frame("a no shadow");
    CALayer *k = [CALayer layer]; k.frame = CGRectMake(20, 30, 40, 40); COL(k, 1, 0); [a addSublayer: k]; frame("child added"); COL(a, 0, 0); frame("parent coloured"); a.position = CGPointMake(60, 50); frame("parent moved"); a.masksToBounds = YES; frame("parent clips"); COL(k, 0, 1); frame("clipped child coloured"); a.masksToBounds = NO; [k removeFromSuperlayer]; frame("child removed");
    COL(root, .1, .1); frame("root coloured"); root.position = CGPointMake(110, 100); frame("root moved"); root.position = CGPointMake(100, 100); frame("root back");
    R.bounds = CGRectMake(0, 0, 100, 100); frame("smaller bounds"); COL(b, .2, .9); frame("b coloured, outside bounds"); R.bounds = CGRectMake(0, 0, 200, 200); frame("larger bounds"); frame("unchanged");
    [CATransaction flush]; [R beginFrameAtTime: CACurrentMediaTime() timeStamp: NULL]; [R addUpdateRect: CGRectMake(150, 150, 500, 500)]; rect("added beyond bounds", [R updateBounds]); [R addUpdateRect: CGRectNull]; rect("added null", [R updateBounds]); [R addUpdateRect: CGRectMake(10, 10, 0, 0)]; rect("added empty", [R updateBounds]); [R addUpdateRect: CGRectMake(20.3, 20.6, 1, 1)]; rect("added fractions", [R updateBounds]); [R endFrame];
    a.position = CGPointMake(50.25, 50.5); frame("a at a fraction"); a.position = CGPointMake(50, 50); frame("a at integers");
    [CATransaction flush]; [R beginFrameAtTime: CACurrentMediaTime() timeStamp: NULL]; COL(a, .9, .9); [CATransaction flush]; rect("changed in frame", [R updateBounds]); [R render]; rect("changed in frame, rendered", [R updateBounds]); [R endFrame]; frame("after changed in frame");
    [CATransaction setDisableActions: YES]; CALayer *root2 = [CALayer layer]; root2.frame = CGRectMake(20, 20, 60, 60); COL(root2, 1, 1); R.layer = root2; frame("other root"); R.layer = root; frame("first root back"); frame("unchanged");
    [a addAnimation: anim(@"opacity", @0, @1, .4) forKey: @"x"]; frame("opacity start"); usleep(100000); frame("opacity middle"); usleep(400000); frame("opacity over"); frame("opacity after");
    [a addAnimation: anim(@"position.x", @50, @150, .4) forKey: @"x"]; frame("move start"); usleep(100000); frame("move middle"); usleep(400000); frame("move over"); frame("move after");
    CABasicAnimation *x = anim(@"opacity", @0, @1, .4); x.beginTime = CACurrentMediaTime() + 5; [a addAnimation: x forKey: @"x"]; frame("begins in 5"); frame("begins in 5, next");
    x = anim(@"opacity", @0, @1, .4); x.beginTime = CACurrentMediaTime() + 3; [b addAnimation: x forKey: @"x"]; frame("begins in 3 and 5"); COL(b, 0, 0); frame("begins in 3 and 5, change"); a.speed = 2; [b removeAllAnimations]; frame("a speed 2"); a.speed = 1; [a removeAllAnimations]; frame("removed"); frame("unchanged");
    x = anim(@"opacity", @0, @1, .4); x.repeatCount = HUGE_VALF; [a addAnimation: x forKey: @"x"]; frame("endless"); usleep(500000); frame("endless later"); a.speed = 0; frame("paused layer"); frame("paused layer next"); a.speed = 1; [a removeAllAnimations]; frame("removed"); 
    x = anim(@"opacity", @0, @1, .2); x.fillMode = kCAFillModeForwards; x.removedOnCompletion = NO; [a addAnimation: x forKey: @"x"]; frame("kept start"); usleep(300000); frame("kept over"); frame("kept after"); [a removeAllAnimations]; frame("removed");
    x = anim(@"opacity", @0, @1, .4); x.repeatCount = HUGE_VALF; a.hidden = YES; [a addAnimation: x forKey: @"x"]; frame("hidden animated"); frame("hidden animated next"); a.hidden = NO; a.position = CGPointMake(-100, -100); frame("outside animated"); frame("outside animated next"); a.position = CGPointMake(50, 50); [a removeAllAnimations]; frame("removed");
    x = anim(@"opacity", @0, @1, .4); x.repeatCount = HUGE_VALF; [root addAnimation: x forKey: @"x"]; frame("root animated"); frame("root animated next"); [root removeAllAnimations]; frame("removed");
    CATransition *tr = [CATransition animation]; tr.duration = .4; [a addAnimation: tr forKey: kCATransition]; COL(a, 0, .4); frame("transition"); frame("transition next"); [a removeAllAnimations]; frame("removed");
    printf("END\n");
} return 0; }
