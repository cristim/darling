// What macOS does with the drawables of a CAMetalLayer that is in no window.
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
static double t0;
static double ms(void) { return (CACurrentMediaTime() - t0) * 1000; }
static id<MTLDevice> dev; static id<MTLCommandQueue> q;
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }
static CAMetalLayer *make(void) {
    CAMetalLayer *l = [CAMetalLayer layer]; l.device = dev; l.pixelFormat = MTLPixelFormatBGRA8Unorm; l.framebufferOnly = NO;
    l.frame = CGRectMake(0, 0, 64, 64); l.drawableSize = CGSizeMake(64, 64); return l;
}
static id<CAMetalDrawable> next(CAMetalLayer *l, const char *what) {
    double a = ms(); id<CAMetalDrawable> d = [l nextDrawable];
    printf("INFO %s: %s after %.0f ms id %lu texture %lux%lu layer same %d\n", what, d ? "drawable" : "nil", ms() - a, (unsigned long)d.drawableID, (unsigned long)d.texture.width, (unsigned long)d.texture.height, d.layer == l);
    return d;
}
static void show(id<CAMetalDrawable> d, double r, double g, int direct, const char *what) {
    NSString *w = @(what); double a = ms();
    [d addPresentedHandler: ^(id<MTLDrawable> x) { printf("INFO %s: handler %.0f ms after, presentedTime %s, main %d\n", w.UTF8String, ms() - a, x.presentedTime > 0 ? "set" : "0", [NSThread isMainThread]); }];
    MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor];
    p.colorAttachments[0].texture = d.texture; p.colorAttachments[0].loadAction = MTLLoadActionClear; p.colorAttachments[0].storeAction = MTLStoreActionStore; p.colorAttachments[0].clearColor = MTLClearColorMake(r, g, 0, 1);
    id<MTLCommandBuffer> c = [q commandBuffer]; [[c renderCommandEncoderWithDescriptor: p] endEncoding];
    if (!direct) [c presentDrawable: d];
    [c commit];
    if (direct) { [c waitUntilScheduled]; [d present]; }
    [c waitUntilCompleted];
    uint8_t px[4] = {0}; [d.texture getBytes: px bytesPerRow: 256 fromRegion: MTLRegionMake2D(5, 5, 1, 1) mipmapLevel: 0];
    printf("INFO %s: status %ld pixel bgra %d,%d,%d,%d\n", what, (long)c.status, px[0], px[1], px[2], px[3]);
}
static void look(NSWindow *w, const char *what) {
    CGImageRef (*capture)(CGRect, uint32_t, uint32_t, uint32_t) = dlsym(RTLD_DEFAULT, "CGWindowListCreateImage");
    CGImageRef i = capture ? capture(CGRectNull, 1 << 3, (uint32_t)w.windowNumber, 1) : NULL;
    if (!i) { printf("INFO %s: no capture\n", what); return; }
    uint8_t px[4] = {0}; CGColorSpaceRef s = CGColorSpaceCreateDeviceRGB(); CGContextRef c = CGBitmapContextCreate(px, 1, 1, 8, 4, s, kCGImageAlphaPremultipliedLast);
    CGContextDrawImage(c, CGRectMake(0, 0, 1, 1), i); printf("INFO %s: window average rgba %d,%d,%d,%d\n", what, px[0], px[1], px[2], px[3]);
}
static NSWindow *window(CAMetalLayer *l) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 64, 64) styleMask: NSWindowStyleMaskBorderless backing: NSBackingStoreBuffered defer: NO];
    w.releasedWhenClosed = NO; w.backgroundColor = NSColor.blueColor; NSView *v = w.contentView; if (l) { v.layer = l; } v.wantsLayer = YES; [w orderFrontRegardless]; return w;
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    dev = MTLCreateSystemDefaultDevice(); if (!dev) { puts("SKIP: no Metal device"); return 2; } q = [dev newCommandQueue]; t0 = CACurrentMediaTime();
    CAMetalLayer *l = make(); show(next(l, "one frame"), 1, 0, 0, "one frame"); spin(0.5);
    NSWindow *w = window(l); spin(1); look(w, "one frame, then a window"); show(next(l, "in the window"), 0, 1, 0, "in the window"); spin(0.5); look(w, "in the window");
    w.contentView.layer = [CALayer layer]; spin(0.5); show(next(l, "taken out"), 1, 0, 0, "taken out"); spin(0.5); [w close];
    l = make(); show(next(l, "direct"), 1, 0, 1, "direct"); spin(0.5);
    l = make(); NSMutableArray *held = [NSMutableArray array];
    for (int i = 0; i < 4; i++) { id d = next(l, "held"); if (d) [held addObject: d]; }
    printf("INFO held %lu\n", (unsigned long)held.count); [held removeAllObjects];
    l = make(); double a = ms(); int n = 0; for (int i = 0; i < 60; i++) @autoreleasepool { id<CAMetalDrawable> d = [l nextDrawable]; if (!d) break; n++; id<MTLCommandBuffer> c = [q commandBuffer]; [c presentDrawable: d]; [c commit]; }
    printf("INFO main thread loop: %d frames in %.0f ms\n", n, ms() - a);
    l = make(); id<CAMetalDrawable> d; @autoreleasepool { d = [next(l, "late") retain]; } w = window(l); spin(0.5); show(d, 1, 0, 0, "late: presented after the window"); spin(0.5); look(w, "late"); [w close];
    l = make(); l.drawableSize = CGSizeZero; l.bounds = CGRectZero; next(l, "size zero"); l = make(); l.device = nil; next(l, "no device");
    puts("PASSED"); return 0;
} }
