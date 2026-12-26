// Which sizes and titles a window takes from its content view controller. Public API only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <stdlib.h>
static double t0;
static void spin(void) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.8]]; }
static NSViewController *child(NSString *t, CGFloat w, CGFloat h, CGFloat pw, CGFloat ph) {
    NSViewController *v = [[NSViewController alloc] init]; [v setTitle: t];
    [v setView: [[NSView alloc] initWithFrame: NSMakeRect(0, 0, w, h)]];
    if (pw > 0) [v setPreferredContentSize: NSMakeSize(pw, ph)];
    return v;
}
static void show(const char *tag, NSWindow *w, NSViewController *c) {
    NSRect f = [w frame]; NSSize s = [w contentLayoutRect].size, cs = [[w contentView] frame].size, p = [c preferredContentSize];
    printf("%-34s title '%s' ctl-title '%s' layout %gx%g content %gx%g frame %g,%g top %g pref %gx%g", tag, [[w title] UTF8String], [[c title] UTF8String],
        s.width, s.height, cs.width, cs.height, f.origin.x, f.origin.y, NSMaxY(f), p.width, p.height);
    if ([c isKindOfClass: [NSTabViewController class]]) {
        NSTabViewController *t = (id) c; long i = [t selectedTabViewItemIndex];
        printf(" index %ld", i);
        if (i >= 0) { NSSize z = [[[[[t tabViewItems] objectAtIndex: i] viewController] view] frame].size; printf(" child %gx%g", z.width, z.height); }
    }
    printf("\n"); fflush(stdout);
}
static NSWindow *win(NSUInteger mask) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(200, 300, 400, 300) styleMask: mask backing: NSBackingStoreBuffered defer: YES];
    [w setReleasedWhenClosed: NO]; return w;
}
#define RESIZABLE (NSWindowStyleMaskTitled | NSWindowStyleMaskResizable)
static NSTabViewController *tabs(NSTabViewControllerTabStyle style, NSArray *children) {
    NSTabViewController *t = [[NSTabViewController alloc] init]; [t setTabStyle: style];
    for (NSViewController *c in children) [t addTabViewItem: [NSTabViewItem tabViewItemWithViewController: c]];
    return t;
}
#define STEP(tag, code) do { code; show(tag " (now)", w, c); spin(); show(tag, w, c); } while (0)
static void sizes(NSTabViewControllerTabStyle style, NSUInteger mask) {
    NSViewController *a = child(@"small", 200, 100, 200, 100), *b = child(@"large", 600, 500, 600, 500), *n = child(@"none", 320, 240, 0, 0);
    NSTabViewController *c = tabs(style, @[a, b, n]); NSWindow *w = win(mask);
    STEP("set", [w setContentViewController: c]);
    STEP("shown", [w orderFront: nil]);
    STEP("select large", [c setSelectedTabViewItemIndex: 1]);
    STEP("select none", [c setSelectedTabViewItemIndex: 2]);
    STEP("select small", [c setSelectedTabViewItemIndex: 0]);
    STEP("window set to 700x600", [w setContentSize: NSMakeSize(700, 600)]);
    STEP("select large", [c setSelectedTabViewItemIndex: 1]);
    STEP("window set to 700x600", [w setContentSize: NSMakeSize(700, 600)]);
    STEP("window set to 300x300", [w setContentSize: NSMakeSize(300, 300)]);
    STEP("preferred of large 450x350", [b setPreferredContentSize: NSMakeSize(450, 350)]);
    STEP("preferred of small 250x150", [a setPreferredContentSize: NSMakeSize(250, 150)]);
    STEP("select small", [c setSelectedTabViewItemIndex: 0]);
    STEP("preferred of small zero", [a setPreferredContentSize: NSZeroSize]);
    STEP("preferred of controller 350x250", [c setPreferredContentSize: NSMakeSize(350, 250)]);
    STEP("select large", [c setSelectedTabViewItemIndex: 1]);
}
static void cons(const char *tag, NSView *v) {
    printf("%s: %lu constraints, translates %d\n", tag, (unsigned long) [[v constraints] count], [v translatesAutoresizingMaskIntoConstraints]);
    for (NSLayoutConstraint *k in [v constraints])
        if ([k secondItem] == nil && [k firstItem] == v)
            printf("   attribute %ld relation %ld constant %g priority %g active %d\n", (long) [k firstAttribute], (long) [k relation], [k constant], [k priority], [k isActive]);
}
static void need(NSViewController *c, CGFloat width, float priority) {
    NSView *in = [[NSView alloc] init]; [in setTranslatesAutoresizingMaskIntoConstraints: NO]; [[c view] addSubview: in];
    NSLayoutConstraint *k = [in.widthAnchor constraintGreaterThanOrEqualToConstant: width]; [k setPriority: priority];
    [NSLayoutConstraint activateConstraints: @[k, [in.leadingAnchor constraintEqualToAnchor: c.view.leadingAnchor], [in.trailingAnchor constraintEqualToAnchor: c.view.trailingAnchor],
        [in.topAnchor constraintEqualToAnchor: c.view.topAnchor], [in.bottomAnchor constraintEqualToAnchor: c.view.bottomAnchor]]];
}
static void mouse(CGEventType type, CGPoint p) { CGEventRef e = CGEventCreateMouseEvent(NULL, type, p, kCGMouseButtonLeft); CGEventPost(kCGHIDEventTap, e); CFRelease(e); }
static void wait_(double s) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }
// Another thread moves the mouse, while the main one runs the event loop.
static void drag(NSWindow *w, NSViewController *c, CGFloat dx, CGFloat dy) {
    CGFloat screen = NSMaxY([[[NSScreen screens] objectAtIndex: 0] frame]); NSRect f = [w frame];
    CGPoint from = { NSMaxX(f) - 2, screen - NSMinY(f) - 2 };
    __block BOOL over = NO;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        mouse(kCGEventMouseMoved, from); usleep(300000); mouse(kCGEventLeftMouseDown, from); usleep(200000);
        for (int i = 1; i <= 10; i++) { mouse(kCGEventLeftMouseDragged, CGPointMake(from.x + dx * i / 10, from.y + dy * i / 10)); usleep(60000); }
        usleep(500000); dispatch_async(dispatch_get_main_queue(), ^{ show("  held (main queue)", w, c); }); usleep(300000);
        mouse(kCGEventLeftMouseUp, CGPointMake(from.x + dx, from.y + dy)); usleep(300000); over = YES; });
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow: 6];
    while (!over && [end timeIntervalSinceNow] > 0) { NSEvent *e = [NSApp nextEventMatchingMask: NSEventMaskAny untilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05] inMode: NSDefaultRunLoopMode dequeue: YES]; if (e) [NSApp sendEvent: e]; }
    show("  released", w, c); wait_(0.8); show("  later", w, c);
    [[c view] setNeedsLayout: YES]; wait_(0.5); show("  after another layout", w, c);
}
@interface Live : NSObject <NSWindowDelegate> @end
@implementation Live
- (void) windowDidResize: (NSNotification *) n { static int k; if (k++ < 14) { NSSize s = [[[n object] contentView] frame].size; printf("   did resize %gx%g live %d\n", s.width, s.height, [[n object] inLiveResize]); } }
@end
@interface Own : NSViewController @end
@implementation Own
- (NSSize) preferredContentSize { return NSMakeSize(260, 160); }
@end
int main(int argc, char **argv) {
    @autoreleasepool {
        [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular]; [NSApp finishLaunching]; [NSApp activateIgnoringOtherApps: YES];
        int n = atoi(argv[1]);
        if (n <= 3) {
            printf("## drag of the corner, %s\n", n == 1 ? "no preferred size (control)" : n == 2 ? "preferred 300x200" : "tabs, preferred 300x200 and 500x400");
            NSViewController *c = n < 3 ? child(@"p", 300, 200, n == 2 ? 300 : 0, 200) : tabs(NSTabViewControllerTabStyleUnspecified, @[child(@"A", 300, 200, 300, 200), child(@"B", 500, 400, 500, 400)]);
            NSWindow *w = win(RESIZABLE); [w setDelegate: [[Live alloc] init]]; [w setContentViewController: c]; [w makeKeyAndOrderFront: nil]; wait_(1); show("shown", w, c);
            drag(w, c, 150, 120); if (n == 3) { [(id) c setSelectedTabViewItemIndex: 1]; wait_(0.8); show("select B", w, c); }
        } else if (n == 4) {
            printf("## zoom\n"); NSViewController *c = child(@"p", 300, 200, 300, 200); NSWindow *w = win(RESIZABLE); [w setContentViewController: c]; [w makeKeyAndOrderFront: nil]; wait_(1); show("shown", w, c);
            [w zoom: nil]; show("zoomed (now)", w, c); wait_(1); show("zoomed", w, c); [w zoom: nil]; wait_(1); show("zoomed again", w, c);
        } else if (n == 5) {
            printf("## full screen\n"); NSViewController *c = child(@"p", 300, 200, 300, 200); NSWindow *w = win(RESIZABLE); [w setCollectionBehavior: NSWindowCollectionBehaviorFullScreenPrimary]; [w setContentViewController: c]; [w makeKeyAndOrderFront: nil]; wait_(1); show("shown", w, c);
            [w toggleFullScreen: nil]; wait_(4); printf("full screen %d\n", ([w styleMask] & NSWindowStyleMaskFullScreen) != 0); show("full screen", w, c); NSRect v = [[c view] frame]; printf("view %g,%g %gx%g\n", v.origin.x, v.origin.y, v.size.width, v.size.height);
            [c setPreferredContentSize: NSMakeSize(350, 250)]; wait_(1); show("preferred 350x250", w, c); [w toggleFullScreen: nil]; wait_(4); show("back", w, c);
        } else if (n == 6) {
            printf("## split view panes with preferred sizes\n"); NSViewController *a = child(@"a", 100, 200, 150, 200), *b = child(@"b", 200, 200, 200, 200);
            NSSplitView *sp = [[NSSplitView alloc] initWithFrame: NSMakeRect(0, 0, 400, 300)]; [sp setVertical: YES]; [sp setAutoresizingMask: 18]; [sp addSubview: [a view]]; [sp addSubview: [b view]]; [sp adjustSubviews];
            NSWindow *w = win(RESIZABLE); [w setContentView: sp]; [w orderFront: nil]; wait_(1); show("shown", w, a);
            printf("panes %g %g\n", [[a view] frame].size.width, [[b view] frame].size.width); [sp setPosition: 90 ofDividerAtIndex: 0]; wait_(0.8); show("divider at 90", w, a); printf("panes %g %g\n", [[a view] frame].size.width, [[b view] frame].size.width);
        } else if (n == 7) {
            printf("## windowWithContentViewController: with a preferred size, and the same controller again\n"); NSViewController *c = child(@"p", 300, 200, 500, 400); NSWindow *w = [NSWindow windowWithContentViewController: c]; show("made", w, c); [w orderFront: nil]; wait_(1); show("shown", w, c);
            [w setContentViewController: c]; printf("same controller: bound %d\n", [w infoForBinding: NSTitleBinding] != nil);
        } else if (n == 8) {
            printf("## one view, two controllers\n"); NSViewController *a = child(@"a", 300, 200, 250, 150), *b = child(@"b", 10, 10, 350, 250); NSWindow *w = win(RESIZABLE); [w setContentViewController: a]; [w orderFront: nil]; wait_(1); show("a", w, a);
            [b setView: [a view]]; wait_(0.8); show("b has it too", w, b); cons("view", [a view]);
        } else if (n == 9) {
            printf("## overridden getter\n"); Own *c = [[Own alloc] init]; [c setView: [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 300, 200)]]; NSWindow *w = win(RESIZABLE); [w setContentViewController: c]; [w orderFront: nil]; wait_(1); show("shown", w, c); cons("view", [c view]);
        } else if (n == 10) {
            printf("## popover place\n"); NSViewController *c = child(@"p", 300, 200, 220, 120); NSWindow *w = win(RESIZABLE); [w orderFront: nil]; NSPopover *o = [[NSPopover alloc] init]; [o setAnimates: NO]; [o setContentViewController: c];
            [o showRelativeToRect: NSMakeRect(190, 100, 20, 20) ofView: [w contentView] preferredEdge: NSMaxYEdge]; wait_(1); NSRect r = [w convertRectToScreen: NSMakeRect(190, 100, 20, 20)];
            for (int i = 0; i < 2; i++) { NSRect f = [[[c view] window] convertRectToScreen: [[c view] convertRect: [[c view] bounds] toView: nil]]; printf("anchor mid %g top %g, content mid %g bottom %g size %gx%g\n", NSMidX(r), NSMaxY(r), NSMidX(f), NSMinY(f), f.size.width, f.size.height); [c setPreferredContentSize: NSMakeSize(320, 180)]; wait_(1); }
        }
    }
    return 0;
}
