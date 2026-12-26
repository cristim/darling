// Which thread runs the presented handler of a dropped or shown frame, and can it run inside another thread's nextDrawable?
#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#include <pthread.h>
static pthread_t renderer; static _Atomic int inside, onRenderer, onMain, other, during, total, dropped;
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; id<MTLDevice> dev = MTLCreateSystemDefaultDevice(); if (!dev) return 2; id<MTLCommandQueue> q = [dev newCommandQueue];
    for (int shown = 0; shown < 2; shown++) {
        CAMetalLayer *l = [CAMetalLayer layer]; l.device = dev; l.drawableSize = CGSizeMake(200, 200); l.frame = CGRectMake(0, 0, 200, 200);
        if (shown) { NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 200, 200) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO]; w.contentView.layer = l; w.contentView.wantsLayer = YES; [w orderFrontRegardless]; [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]]; }
        onRenderer = onMain = other = during = total = dropped = 0; dispatch_semaphore_t s = dispatch_semaphore_create(0);
        [NSThread detachNewThreadWithBlock: ^{ renderer = pthread_self();
            for (int i = 0; i < 20; i++) @autoreleasepool { inside = 1; id<CAMetalDrawable> d = [l nextDrawable]; inside = 0; if (!d) { printf("NIL\n"); continue; }
                [d addPresentedHandler: ^(id<MTLDrawable> x) { total++; if (x.presentedTime == 0) dropped++; if (inside) during++; if (pthread_equal(pthread_self(), renderer)) onRenderer++; else if (pthread_main_np()) onMain++; else other++; }];
                MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor renderPassDescriptor]; p.colorAttachments[0].texture = d.texture; p.colorAttachments[0].loadAction = MTLLoadActionClear; p.colorAttachments[0].storeAction = MTLStoreActionStore;
                id<MTLCommandBuffer> c = [q commandBuffer]; [[c renderCommandEncoderWithDescriptor: p] endEncoding]; [c presentDrawable: d]; [c commit]; }
            usleep(300000); dispatch_semaphore_signal(s); }];
        dispatch_semaphore_wait(s, DISPATCH_TIME_FOREVER);
        printf("%s: handlers %d, dropped %d, on the render thread %d, main %d, other %d, while nextDrawable ran %d\n", shown ? "window" : "no window", total, dropped, onRenderer, onMain, other, during);
    }
    printf("DONE\n"); return 0; } }
