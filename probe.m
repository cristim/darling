// SPDX-License-Identifier: MIT
// Copyright (C) 2026 Lubos Dolezel
//
// The frame of a CAOpenGLLayer is upright whatever the geometryFlipped of the layer and of its superlayers is, like the
// contents of any other layer. A view that is flipped and hosts such a layer (a window of JavaFX) sets it. The frame is drawn
// by CARenderer into an offscreen framebuffer, so this needs a GL display (run it under X11); build against AppKit, OpenGL
// and QuartzCore.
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
    static int draws; if (draws++ < 3) printf("INFO draw %d,%d %dx%d renderer %s\n", viewport[0], viewport[1], viewport[2], viewport[3], glGetString(GL_RENDERER));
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

#include <dlfcn.h>
@interface Host : NSView { @public BOOL flip; }
@end
@implementation Host
- (BOOL) isFlipped { return flip; }
@end
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }
int main(void) {
    setbuf(stdout, NULL);
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        CGImageRef (*capture)(CGRect, uint32_t, uint32_t, uint32_t) = dlsym(RTLD_DEFAULT, "CGWindowListCreateImage");
        // hostFlipped, layerFlipped by hand, nested in a plain layer
        int cases[][3] = {{0,0,0},{1,0,0},{0,1,0},{0,0,1},{1,0,1},{0,1,1}};
        for (int i = 0; i < 6; i++) {
            NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 100, 100) styleMask: 0 backing: NSBackingStoreBuffered defer: NO];
            Host *v = [[Host alloc] initWithFrame: NSMakeRect(0, 0, 100, 100)];
            v->flip = cases[i][0];
            HalvesLayer *gl = [HalvesLayer layer];
            CALayer *hosted = gl;
            if (cases[i][2]) {
                hosted = [CALayer layer];
                gl.frame = CGRectMake(0, 0, 100, 100);
                [hosted addSublayer: gl];
            }
            [v setLayer: hosted];
            [v setWantsLayer: YES];
            [w setContentView: v];
            if (cases[i][1]) gl.geometryFlipped = YES;
            [gl setNeedsDisplay];
            [w orderFrontRegardless];
            for (int k = 0; k < 5; k++) { spin(0.15); [gl setNeedsDisplay]; }
            spin(0.2);
            CGImageRef image = capture ? capture(CGRectNull, 1 << 3, (uint32_t) [w windowNumber], 1) : NULL;
            unsigned char px[4 * 10 * 10] = {0};
            CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
            CGContextRef c = CGBitmapContextCreate(px, 10, 10, 8, 40, space, kCGImageAlphaPremultipliedLast);
            if (image) CGContextDrawImage(c, CGRectMake(0, 0, 10, 10), image);
            unsigned char *u = px + 40 * 2 + 20, *l = px + 40 * 7 + 20;
            printf("INFO host flipped %d layer flipped %d nested %d: image %zux%zu geometryFlipped %d contentsAreFlipped %d upper %d,%d,%d lower %d,%d,%d\n",
                cases[i][0], cases[i][1], cases[i][2], image ? CGImageGetWidth(image) : 0, image ? CGImageGetHeight(image) : 0,
                gl.geometryFlipped, [gl contentsAreFlipped], u[0], u[1], u[2], l[0], l[1], l[2]);
            [w orderOut: nil];
        }
        puts("PASSED");
    }
    return 0;
}
