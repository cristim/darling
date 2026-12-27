// SPDX-License-Identifier: MIT
// Copyright (C) 2026 Lubos Dolezel
//
// The frame of a CAOpenGLLayer is upright whatever the geometryFlipped of the layer and of its superlayers is, like the
// contents of any other layer. AppKit sets it on the layer that a flipped view hosts (as a window of JavaFX does). The
// frame is drawn by CARenderer into an offscreen framebuffer, so this needs a GL display (run it under X11); build against
// AppKit, OpenGL and QuartzCore.
#define GL_GLEXT_PROTOTYPES
#define GL_SILENCE_DEPRECATION
#import <AppKit/AppKit.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>
#import <OpenGL/glext.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { kSize = 100 };

static int failures;
static void expect(BOOL condition, const char *what) {
    printf("%s: %s\n", condition ? "PASS" : "FAIL", what);
    failures += !condition;
}

// Red in the upper half of its viewport, green in the lower one.
@interface HalvesLayer : CAOpenGLLayer
@end

@implementation HalvesLayer
// any renderer will do: the default format may want one that a virtual machine does not have
- (CGLPixelFormatObj) copyCGLPixelFormatForDisplayMask: (uint32_t) mask {
    CGLPixelFormatAttribute attributes[] = {kCGLPFAColorSize, 24, kCGLPFAAlphaSize, 8, 0};
    CGLPixelFormatObj format = NULL;
    GLint screens;
    CGLChoosePixelFormat(attributes, &format, &screens);
    return format;
}

- (void) drawInCGLContext: (CGLContextObj) context
              pixelFormat: (CGLPixelFormatObj) format
             forLayerTime: (CFTimeInterval) time
              displayTime: (const CVTimeStamp *) stamp
{
    GLint viewport[4];
    glGetIntegerv(GL_VIEWPORT, viewport);
    glClearColor(0, 1, 0, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glEnable(GL_SCISSOR_TEST);
    glScissor(0, viewport[3] / 2, viewport[2], viewport[3]);
    glClearColor(1, 0, 0, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glDisable(GL_SCISSOR_TEST);
    [super drawInCGLContext: context pixelFormat: format forLayerTime: time displayTime: stamp];
}
@end

static void place(CALayer *layer, CGRect frame) {
    layer.anchorPoint = CGPointZero;
    layer.position = frame.origin;
    layer.bounds = CGRectMake(0, 0, frame.size.width, frame.size.height);
}

static void one(CGLContextObj context, NSString *gravity, CGSize to, BOOL flipped, CGFloat scale, CGRect part, BOOL redraw) {
    static GLubyte px[4 * kSize * kSize];
    CALayer *root = [CALayer layer];
    HalvesLayer *layer = [HalvesLayer layer];
    place(root, CGRectMake(0, 0, kSize, kSize));
    root.geometryFlipped = flipped;
    place(layer, CGRectMake(10, 10, 40, 40));
    layer.contentsGravity = gravity;
    layer.contentsScale = scale;
    layer.contentsRect = part;
    [root addSublayer: layer];
    CARenderer *renderer = [CARenderer rendererWithCGLContext: context options: nil];
    renderer.layer = root;
    renderer.bounds = CGRectMake(0, 0, kSize, kSize);
    for (int frame = 0; frame < 6; frame++) {
        if (frame < 3) [layer setNeedsDisplay];
        if (frame == 3) {
            [CATransaction begin];
            [CATransaction setDisableActions: YES];
            place(layer, CGRectMake(10, 10, to.width, to.height));
            [CATransaction commit];
            if (redraw) [layer setNeedsDisplay];
        }
        [layer displayIfNeeded];
        [CATransaction flush];
        CGLSetCurrentContext(context);
        glViewport(0, 0, kSize, kSize);
        glMatrixMode(GL_PROJECTION); glLoadIdentity(); glOrtho(0, kSize, 0, kSize, -1, 1);
        glMatrixMode(GL_MODELVIEW); glLoadIdentity();
        glClearColor(0, 0, 1, 1); glClear(GL_COLOR_BUFFER_BIT);
        [renderer beginFrameAtTime: CACurrentMediaTime() timeStamp: NULL];
        if ([renderer respondsToSelector: @selector(addUpdateRect:)]) [renderer addUpdateRect: renderer.bounds];
        [renderer render];
        [renderer endFrame];
        glFinish();
    }
    glReadPixels(0, 0, kSize, kSize, GL_RGBA, GL_UNSIGNED_BYTE, px);
    // boxes of the red and the green pixels: x from the left, y from the bottom of the picture
    int b[2][4] = {{kSize, kSize, -1, -1}, {kSize, kSize, -1, -1}};
    for (int y = 0; y < kSize; y++) for (int x = 0; x < kSize; x++) {
        const GLubyte *p = px + 4 * (y * kSize + x);
        int c = p[0] > 128 && p[1] < 128 ? 0 : p[1] > 128 && p[0] < 128 ? 1 : -1;
        if (c < 0) continue;
        if (x < b[c][0]) b[c][0] = x; if (y < b[c][1]) b[c][1] = y; if (x > b[c][2]) b[c][2] = x; if (y > b[c][3]) b[c][3] = y;
    }
    printf("INFO %-16s to %gx%g flipped %d scale %g part %g,%g,%g,%g redraw %d: red %d,%d..%d,%d green %d,%d..%d,%d\n", [gravity UTF8String], to.width, to.height, flipped, scale,
           part.origin.x, part.origin.y, part.size.width, part.size.height, redraw, b[0][0], b[0][1], b[0][2], b[0][3], b[1][0], b[1][1], b[1][2], b[1][3]);
    renderer.layer = nil;
}

int main(void) {
    setbuf(stdout, NULL);
    @autoreleasepool {
        [NSApplication sharedApplication]; // registers the window system's display with CGL

        CGLPixelFormatAttribute attributes[] = {0};
        CGLPixelFormatObj format = NULL;
        GLint screens;
        CGLContextObj context = NULL;
        GLuint framebuffer, colorbuffer;

        if (CGLChoosePixelFormat(attributes, &format, &screens) != kCGLNoError ||
            CGLCreateContext(format, NULL, &context) != kCGLNoError || CGLSetCurrentContext(context) != kCGLNoError) {
            puts("FAIL: no OpenGL context");
            return 1;
        }
        glGenFramebuffers(1, &framebuffer);
        glBindFramebuffer(GL_FRAMEBUFFER, framebuffer);
        glGenRenderbuffers(1, &colorbuffer);
        glBindRenderbuffer(GL_RENDERBUFFER, colorbuffer);
        glRenderbufferStorage(GL_RENDERBUFFER, GL_RGBA8, kSize, kSize);
        glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, colorbuffer);
        expect(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE, "offscreen framebuffer");

        CGRect all = CGRectMake(0, 0, 1, 1);
        printf("INFO default gravity %s\n", [[[HalvesLayer layer] contentsGravity] UTF8String]);
        NSArray *g = @[kCAGravityResize, kCAGravityTopLeft, kCAGravityBottomLeft, kCAGravityTop, kCAGravityCenter, kCAGravityBottomRight, kCAGravityResizeAspect, kCAGravityResizeAspectFill];
        for (NSString *gravity in g)
            for (int f = 0; f < 2; f++) {
                one(context, gravity, CGSizeMake(80, 60), f, 1, all, NO);
                one(context, gravity, CGSizeMake(20, 30), f, 1, all, NO);
            }
        one(context, kCAGravityTopLeft, CGSizeMake(80, 60), NO, 2, all, NO);
        one(context, kCAGravityTopLeft, CGSizeMake(80, 60), NO, 1, all, YES);
        one(context, kCAGravityResize, CGSizeMake(40, 40), NO, 1, CGRectMake(0, 0, 1, 0.5), NO);
        one(context, kCAGravityResize, CGSizeMake(40, 40), YES, 1, CGRectMake(0, 0, 1, 0.5), NO);
        one(context, kCAGravityResize, CGSizeMake(40, 40), NO, 1, CGRectMake(0, 0, 1, 0.5), YES);
    }
    puts(failures ? "FAILED" : "PASSED");
    return failures != 0;
}
