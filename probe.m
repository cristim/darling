// nextDrawable on another thread while the main thread does not run its run loop
#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
static double t0;
static void frames(CAMetalLayer *layer, id<MTLCommandQueue> q, const char *name, int n) {
    __block int shown = 0, dropped = 0;
    for (int i = 0; i < n; i++) @autoreleasepool {
        double a = CACurrentMediaTime(); id<CAMetalDrawable> d = [layer nextDrawable]; double b = CACurrentMediaTime();
        printf("%s frame %d: %s wait %.0f ms at %.0f ms\n", name, i, d ? "drawable" : "NIL", (b - a) * 1000, (b - t0) * 1000);
        if (!d) continue;
        [d addPresentedHandler: ^(id<MTLDrawable> x) { @synchronized(layer) { if (x.presentedTime > 0) shown++; else dropped++; } }];
        MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor];
        p.colorAttachments[0].texture = d.texture; p.colorAttachments[0].loadAction = MTLLoadActionClear; p.colorAttachments[0].storeAction = MTLStoreActionStore;
        id<MTLCommandBuffer> c = [q commandBuffer]; [[c renderCommandEncoderWithDescriptor: p] endEncoding]; [c presentDrawable: d]; [c commit];
    }
    usleep(300000); @synchronized(layer) { printf("%s presented handlers: shown %d, dropped %d\n", name, shown, dropped); }
}
static void blocked(CAMetalLayer *layer, id<MTLCommandQueue> q, const char *name) {
    dispatch_semaphore_t s = dispatch_semaphore_create(0); t0 = CACurrentMediaTime();
    [NSThread detachNewThreadWithBlock: ^{ frames(layer, q, name, 12); dispatch_semaphore_signal(s); }];
    dispatch_semaphore_wait(s, DISPATCH_TIME_FOREVER); // the main thread is busy
}
static CAMetalLayer *make(id<MTLDevice> dev, int count) {
    CAMetalLayer *l = [CAMetalLayer layer]; l.device = dev; l.pixelFormat = MTLPixelFormatBGRA8Unorm; l.drawableSize = CGSizeMake(200, 200); l.frame = CGRectMake(0, 0, 200, 200); l.maximumDrawableCount = count; return l;
}
static NSWindow *window(CAMetalLayer *l) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 200, 200) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    NSView *v = w.contentView; v.layer = l; v.wantsLayer = YES; [w orderFrontRegardless]; return w;
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    id<MTLDevice> dev = MTLCreateSystemDefaultDevice(); printf("device %s\n", dev ? dev.name.UTF8String : "none"); if (!dev) return 2;
    id<MTLCommandQueue> q = [dev newCommandQueue];
    CAMetalLayer *a = make(dev, 3); NSWindow *wa = window(a); [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1.5]];
    printf("visible %d\n", (wa.occlusionState & NSWindowOcclusionStateVisible) != 0); blocked(a, q, "shown-3");
    CAMetalLayer *b = make(dev, 2); NSWindow *wb = window(b); [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1.5]]; blocked(b, q, "shown-2");
    CAMetalLayer *c = make(dev, 3); NSWindow *wc = window(c); blocked(c, q, "not-yet-committed");
    CAMetalLayer *e = make(dev, 3); blocked(e, q, "no-window");
    (void)wb; (void)wc; printf("DONE\n"); return 0;
} }
