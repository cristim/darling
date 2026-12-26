#import <AppKit/AppKit.h>
#include <stdio.h>

@interface ProbeView : NSView
@property (nonatomic, copy) NSString *label;
@property (nonatomic) int layoutCalls;
@property (nonatomic) int drawCalls;
@end

@implementation ProbeView
- (void)layout {
    self.layoutCalls++;
    printf("  [%s] -layout call #%d\n", self.label.UTF8String, self.layoutCalls);
    [super layout];
}
- (void)drawRect:(NSRect)dirtyRect {
    (void)dirtyRect;
    self.drawCalls++;
    printf("  [%s] -drawRect: call #%d\n", self.label.UTF8String, self.drawCalls);
}
@end

static void spin(NSTimeInterval seconds) {
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]];
}

static void report(const char *stage, ProbeView *view, NSWindow *win) {
    printf("  %s: layout=%d draw=%d visible=%d viewsNeedDisplay=%d\n",
           stage, view.layoutCalls, view.drawCalls,
           (int)win.isVisible, (int)win.viewsNeedDisplay);
}

static NSWindow *makeWindow(const char *label, BOOL defer, BOOL wantsLayer, ProbeView **outView) {
    NSRect frame = NSMakeRect(-10000, -10000, 200, 200);
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable;
    NSWindow *win = [[NSWindow alloc] initWithContentRect:frame
                                                styleMask:style
                                                  backing:NSBackingStoreBuffered
                                                    defer:defer];
    win.alphaValue = 0.0;
    win.releasedWhenClosed = NO;
    ProbeView *view = [[ProbeView alloc] initWithFrame:NSMakeRect(0, 0, 200, 200)];
    view.label = [NSString stringWithUTF8String:label];
    view.wantsLayer = wantsLayer;
    win.contentView = view;
    *outView = view;
    return win;
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        [NSApplication sharedApplication];

        printf("Case A: defer=NO wantsLayer=NO makeKeyAndOrderFront:\n");
        ProbeView *va = nil;
        NSWindow *wa = makeWindow("A", NO, NO, &va);
        report("after init", va, wa);
        [wa makeKeyAndOrderFront:nil];
        report("after makeKeyAndOrderFront (before spin)", va, wa);
        spin(0.2);
        report("after 0.2s spin", va, wa);

        printf("Case B: defer=YES wantsLayer=NO orderFront:\n");
        ProbeView *vb = nil;
        NSWindow *wb = makeWindow("B", YES, NO, &vb);
        report("after init", vb, wb);
        [wb orderFront:nil];
        report("after orderFront (before spin)", vb, wb);
        spin(0.2);
        report("after 0.2s spin", vb, wb);

        printf("Case C: defer=NO wantsLayer=YES makeKeyAndOrderFront:\n");
        ProbeView *vc = nil;
        NSWindow *wc = makeWindow("C", NO, YES, &vc);
        report("after init", vc, wc);
        [wc makeKeyAndOrderFront:nil];
        report("after makeKeyAndOrderFront (before spin)", vc, wc);
        spin(0.2);
        report("after 0.2s spin", vc, wc);

        printf("Case D: re-order-in via orderWindow:NSWindowAbove relativeTo:0:\n");
        [wa orderOut:nil];
        int l0 = va.layoutCalls;
        int d0 = va.drawCalls;
        va.needsDisplay = YES;
        va.needsLayout = YES;
        [wa orderWindow:NSWindowAbove relativeTo:0];
        printf("  after orderWindow (before spin): dlayout=%d ddraw=%d visible=%d viewsNeedDisplay=%d\n",
               va.layoutCalls - l0, va.drawCalls - d0,
               (int)wa.isVisible, (int)wa.viewsNeedDisplay);
        spin(0.2);
        printf("  after 0.2s spin: dlayout=%d ddraw=%d visible=%d viewsNeedDisplay=%d\n",
               va.layoutCalls - l0, va.drawCalls - d0,
               (int)wa.isVisible, (int)wa.viewsNeedDisplay);

        [wa close];
        [wb close];
        [wc close];
    }
    return 0;
}
