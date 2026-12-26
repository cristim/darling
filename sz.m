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
int main(int argc, char **argv) {
    @autoreleasepool {
        [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        switch (atoi(argv[1])) {
        case 1: { printf("## plain controller, frame 300x200, preferred 500x400\n");
            NSViewController *c = child(@"plain", 300, 200, 500, 400); NSWindow *w = win(RESIZABLE);
            STEP("set", [w setContentViewController: c]); STEP("shown", [w orderFront: nil]);
            STEP("preferred 250x150", [c setPreferredContentSize: NSMakeSize(250, 150)]);
            STEP("window set to 700x600", [w setContentSize: NSMakeSize(700, 600)]);
            STEP("preferred 350x250", [c setPreferredContentSize: NSMakeSize(350, 250)]);
            STEP("preferred zero", [c setPreferredContentSize: NSZeroSize]);
            STEP("title", [c setTitle: @"other"]); break; }
        case 2: { printf("## plain controller without preferred size\n");
            NSViewController *c = child(@"plain", 300, 200, 0, 0); NSWindow *w = win(RESIZABLE);
            STEP("set", [w setContentViewController: c]); STEP("shown", [w orderFront: nil]);
            STEP("window set to 700x600", [w setContentSize: NSMakeSize(700, 600)]);
            STEP("preferred 350x250", [c setPreferredContentSize: NSMakeSize(350, 250)]); break; }
        case 3: printf("## tabs, toolbar style\n"); sizes(NSTabViewControllerTabStyleToolbar, RESIZABLE); break;
        case 4: printf("## tabs, segmented style\n"); sizes(NSTabViewControllerTabStyleSegmentedControlOnTop, RESIZABLE); break;
        case 5: printf("## tabs, unspecified style\n"); sizes(NSTabViewControllerTabStyleUnspecified, RESIZABLE); break;
        case 6: printf("## tabs, toolbar style, fixed window\n"); sizes(NSTabViewControllerTabStyleToolbar, NSWindowStyleMaskTitled); break;
        case 7: { printf("## tabs without preferred sizes\n");
            NSTabViewController *c = tabs(NSTabViewControllerTabStyleToolbar, @[child(@"A", 200, 100, 0, 0), child(@"B", 600, 500, 0, 0)]); NSWindow *w = win(RESIZABLE);
            STEP("set", [w setContentViewController: c]); STEP("shown", [w orderFront: nil]);
            STEP("select B", [c setSelectedTabViewItemIndex: 1]); STEP("select A", [c setSelectedTabViewItemIndex: 0]); break; }
        case 8: { printf("## tabs whose views have size constraints\n");
            NSViewController *a = child(@"A", 10, 10, 0, 0), *b = child(@"B", 10, 10, 0, 0);
            for (NSViewController *v in @[a, b]) {
                NSView *in = [[NSView alloc] init]; [in setTranslatesAutoresizingMaskIntoConstraints: NO]; [[v view] addSubview: in];
                CGFloat k = v == a ? 220 : 520;
                [NSLayoutConstraint activateConstraints: @[[in.widthAnchor constraintEqualToConstant: k], [in.heightAnchor constraintEqualToConstant: k / 2],
                    [in.leadingAnchor constraintEqualToAnchor: v.view.leadingAnchor], [in.trailingAnchor constraintEqualToAnchor: v.view.trailingAnchor],
                    [in.topAnchor constraintEqualToAnchor: v.view.topAnchor], [in.bottomAnchor constraintEqualToAnchor: v.view.bottomAnchor]]];
            }
            NSTabViewController *c = tabs(NSTabViewControllerTabStyleToolbar, @[a, b]); NSWindow *w = win(RESIZABLE);
            STEP("set", [w setContentViewController: c]); STEP("shown", [w orderFront: nil]);
            STEP("select B", [c setSelectedTabViewItemIndex: 1]); STEP("select A", [c setSelectedTabViewItemIndex: 0]); break; }
        case 9: { printf("## titles: window with a title\n");
            NSViewController *a = child(@"A", 200, 100, 0, 0), *b = child(@"B", 200, 100, 0, 0);
            NSTabViewController *c = tabs(NSTabViewControllerTabStyleToolbar, @[a, b]); NSWindow *w = win(RESIZABLE); [w setTitle: @"T"];
            STEP("set", [w setContentViewController: c]); STEP("shown", [w orderFront: nil]);
            STEP("select B", [c setSelectedTabViewItemIndex: 1]); STEP("title of B", [b setTitle: @"B2"]); STEP("title of controller", [c setTitle: @"C"]); break; }
        case 10: { printf("## titles: windowWithContentViewController, tabs\n");
            NSViewController *a = child(@"A", 200, 100, 0, 0), *b = child(@"B", 200, 100, 0, 0);
            NSTabViewController *c = tabs(NSTabViewControllerTabStyleToolbar, @[a, b]); NSWindow *w = [NSWindow windowWithContentViewController: c];
            STEP("made", ); STEP("shown", [w orderFront: nil]);
            STEP("select B", [c setSelectedTabViewItemIndex: 1]); STEP("title of B", [b setTitle: @"B2"]); STEP("title of controller", [c setTitle: @"C"]);
            STEP("title of window", [w setTitle: @"mine"]); STEP("select A", [c setSelectedTabViewItemIndex: 0]);
            STEP("title of A", [a setTitle: @"A2"]); break; }
        case 11: { printf("## titles: windowWithContentViewController, plain\n");
            NSViewController *c = child(@"A", 200, 100, 0, 0); NSWindow *w = [NSWindow windowWithContentViewController: c];
            STEP("made", ); STEP("shown", [w orderFront: nil]); STEP("title", [c setTitle: @"A2"]); STEP("title nil", [c setTitle: nil]);
            STEP("title again", [c setTitle: @"A3"]); STEP("title of window", [w setTitle: @"mine"]); STEP("title again", [c setTitle: @"A4"]);
            STEP("other controller", [w setContentViewController: child(@"X", 200, 100, 0, 0)]); STEP("old one's title", [c setTitle: @"A5"]);
            STEP("new one's title", [[w contentViewController] setTitle: @"X2"]); break; }
        case 12: { printf("## tabs inside another controller, and as a plain subview\n");
            NSTabViewController *c = tabs(NSTabViewControllerTabStyleToolbar, @[child(@"small", 200, 100, 200, 100), child(@"large", 600, 500, 600, 500)]);
            NSViewController *o = child(@"outer", 400, 300, 0, 0); [o addChildViewController: c]; [[c view] setFrame: [[o view] bounds]];
            [[c view] setAutoresizingMask: NSViewWidthSizable | NSViewHeightSizable]; [[o view] addSubview: [c view]];
            NSWindow *w = win(RESIZABLE);
            STEP("set", [w setContentViewController: o]); STEP("shown", [w orderFront: nil]); STEP("select large", [c setSelectedTabViewItemIndex: 1]);
            w = win(RESIZABLE); STEP("subview", [[w contentView] addSubview: [c view]]); STEP("shown", [w orderFront: nil]);
            STEP("select small", [c setSelectedTabViewItemIndex: 0]); break; }
        case 13: { printf("## setContentView: with the tabs' view\n");
            NSTabViewController *c = tabs(NSTabViewControllerTabStyleToolbar, @[child(@"small", 200, 100, 200, 100), child(@"large", 600, 500, 600, 500)]);
            NSWindow *w = win(RESIZABLE); STEP("set", [w setContentView: [c view]]); STEP("shown", [w orderFront: nil]); STEP("select large", [c setSelectedTabViewItemIndex: 1]); break; }
        }
    }
    return 0;
}
