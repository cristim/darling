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
static void frame(const char *n, double at, BOOL draw) {
    char s[80]; [CATransaction flush]; T = at; [R beginFrameAtTime: at timeStamp: NULL];
    snprintf(s, 80, "%s", n); rect(s, [R updateBounds]); tm(s);
    if (draw) { [R render]; snprintf(s, 80, "%s, rendered", n); rect(s, [R updateBounds]); tm(s); }
    [R endFrame]; snprintf(s, 80, "%s, ended", n); rect(s, [R updateBounds]); tm(s);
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
    rect("no layer, no frame", [R updateBounds]); tm("no layer, no frame"); double t = CACurrentMediaTime(); frame("no layer", t, YES);
    root = [CALayer layer]; root.frame = CGRectMake(0, 0, 200, 200); root.backgroundColor = CGColorCreateGenericRGB(0, 0, 1, 1);
    a = [CALayer layer]; a.frame = CGRectMake(10, 20, 30, 40); a.backgroundColor = CGColorCreateGenericRGB(1, 0, 0, 1); [root addSublayer: a];
    b = [CALayer layer]; b.frame = CGRectMake(100, 100, 50, 50); b.backgroundColor = CGColorCreateGenericRGB(0, 1, 0, 1); [root addSublayer: b];
    R.layer = root; R.bounds = CGRectMake(0, 0, 200, 200);
    rect("layer set, no frame", [R updateBounds]);
    frame("first", t += .1, YES); frame("unchanged", t += .1, YES);
    a.backgroundColor = CGColorCreateGenericRGB(1, 1, 0, 1); frame("colour of a", t += .1, YES);
    frame("unchanged 2", t += .1, YES);
    a.position = CGPointMake(65, 40); frame("a moved by 40", t += .1, YES);
    a.backgroundColor = CGColorCreateGenericRGB(1, 0, 1, 1); b.backgroundColor = CGColorCreateGenericRGB(1, 0, 1, 1); frame("colour of a and b", t += .1, YES);
    b.backgroundColor = CGColorCreateGenericRGB(0, 0, 1, 1); frame("colour of b, not rendered", t += .1, NO); frame("after not rendered", t += .1, YES);
    [R addUpdateRect: CGRectMake(1, 2, 3, 4)]; rect("added between frames", [R updateBounds]); frame("added between frames", t += .1, YES); frame("after added", t += .1, YES);
    [CATransaction flush]; [R beginFrameAtTime: t += .1 timeStamp: NULL]; [R addUpdateRect: CGRectMake(5, 5, 10, 10)]; rect("added in frame", [R updateBounds]); [R addUpdateRect: CGRectMake(50, 5, 10, 10)]; rect("added twice in frame", [R updateBounds]); [R render]; [R endFrame]; frame("after added in frame", t += .1, YES);
    [R addUpdateRect: CGRectMake(150, 150, 500, 500)]; frame("added beyond bounds", t += .1, YES);
    a.position = CGPointMake(0, 0); frame("a partly outside", t += .1, YES);
    a.hidden = YES; frame("a hidden", t += .1, YES); a.hidden = NO; frame("a shown", t += .1, YES);
    [a removeFromSuperlayer]; frame("a removed", t += .1, YES); [root addSublayer: a]; a.position = CGPointMake(50, 50); frame("a added", t += .1, YES);
    R.bounds = CGRectMake(0, 0, 100, 100); frame("smaller bounds", t += .1, YES); R.bounds = CGRectMake(0, 0, 200, 200); frame("larger bounds", t += .1, YES); frame("unchanged 3", t += .1, YES);
    [a addAnimation: anim(@"opacity", @0, @1, 1) forKey: @"x"]; frame("opacity animation start", t += .1, YES); frame("opacity animation middle", t += .5, YES); frame("opacity animation over", t += .6, YES); frame("opacity animation after", t += .1, YES);
    [a addAnimation: anim(@"position.x", @50, @150, 1) forKey: @"x"]; frame("move start", t += .1, YES); frame("move 0.5", t += .5, YES); frame("move over", t += .6, YES); frame("move after", t += .1, YES);
    CABasicAnimation *x = anim(@"opacity", @0, @1, 1); x.beginTime = t + 5; [a addAnimation: x forKey: @"x"]; frame("begins 5 s after last", t += .1, YES); frame("begins, later", t += 1, YES);
    x = anim(@"opacity", @0, @1, 1); x.beginTime = t + 3; [b addAnimation: x forKey: @"x"]; frame("two waiting", t += .1, YES); [b removeAllAnimations];
    frame("begins, running", t += 4.5, YES); frame("begins, over", t += 2, YES); frame("begins, after", t += .1, YES);
    x = anim(@"opacity", @0, @1, 1); x.repeatCount = HUGE_VALF; [a addAnimation: x forKey: @"x"]; frame("endless", t += .1, YES); frame("endless later", t += 50, YES);
    a.speed = 0; frame("paused layer", t += .1, YES); a.speed = 1; [a removeAllAnimations]; frame("removed", t += .1, YES);
    x = anim(@"opacity", @0, @1, 1); x.fillMode = kCAFillModeForwards; x.removedOnCompletion = NO; [a addAnimation: x forKey: @"x"]; frame("kept start", t += .1, YES); frame("kept over", t += 2, YES); frame("kept after", t += .1, YES); [a removeAllAnimations];
    a.hidden = YES; [a addAnimation: anim(@"opacity", @0, @1, 1) forKey: @"x"]; frame("hidden animated", t += .1, YES); frame("hidden animated later", t += .2, YES);
    printf("END\n");
} return 0; }
