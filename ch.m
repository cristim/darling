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
static void chain(const char *tag, NSView *v) {
    printf("%s\n", tag);
    for (; v != nil && v != [[v window] contentView].superview; v = [v superview]) {
        NSRect f = [v frame];
        printf("   %s mask %lu translates %d frame %g,%g %gx%g own constraints %lu\n", [v isKindOfClass: [NSTabView class]] ? "tab view" : [[v window] contentView] == v ? "content view" : "view",
            (unsigned long) [v autoresizingMask], [v translatesAutoresizingMaskIntoConstraints], f.origin.x, f.origin.y, f.size.width, f.size.height, (unsigned long) [[v constraints] count]);
    }
    fflush(stdout);
}
static NSTabViewItem *item(NSViewController *c) { NSTabViewItem *i = [[NSTabViewItem alloc] initWithIdentifier: [c title]]; [i setLabel: [c title]]; [i setView: [c view]]; return i; }
int main(int argc, char **argv) {
    @autoreleasepool {
        [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
        int n = atoi(argv[1]);
        if (n == 1 || n == 2) {
            printf("## tab view controller, tabs %s\n", n == 1 ? "with a preferred size" : "without one");
            NSViewController *a = child(@"A", 200, 100, n == 1 ? 200 : 0, 100), *b = child(@"B", 600, 500, n == 1 ? 600 : 0, 500);
            NSTabViewController *t = tabs(NSTabViewControllerTabStyleUnspecified, @[a, b]); chain("before", [a view]);
            NSWindow *w = win(RESIZABLE); [w setContentViewController: t]; chain("set", [a view]); [w orderFront: nil]; spin(); chain("shown", [a view]);
            [t setSelectedTabViewItemIndex: 1]; chain("B selected, A", [a view]); chain("B", [b view]); spin(); chain("later, B", [b view]);
        } else if (n >= 3 && n <= 6) {
            BOOL pref = n == 3 || n == 5, fills = n <= 4;
            printf("## plain tab view, %s, %s\n", pref ? "views with a preferred size" : "views with constraints", fills ? "is the content view" : "resizable subview");
            NSViewController *a = child(@"A", 200, 100, pref ? 200 : 0, 100), *b = child(@"B", 600, 500, pref ? 600 : 0, 500);
            if (!pref) { need(a, 350, 1000); need(b, 650, 1000); }
            NSTabView *t = [[NSTabView alloc] initWithFrame: NSMakeRect(0, 0, 400, 300)]; [t setTabViewType: NSNoTabsNoBorder]; [t setAutoresizingMask: NSViewWidthSizable | NSViewHeightSizable];
            [t addTabViewItem: item(a)]; [t addTabViewItem: item(b)];
            NSWindow *w = win(RESIZABLE); if (fills) [w setContentView: t]; else [[w contentView] addSubview: t];
            chain("set", [a view]); [w orderFront: nil]; spin(); show("shown", w, a); chain("shown", [a view]);
            [t selectTabViewItemAtIndex: 1]; spin(); show("B selected", w, b); chain("B", [b view]);
        } else if (n == 7) {
            printf("## plain subview that is not resizable, its controller has a preferred size\n");
            NSViewController *a = child(@"A", 200, 100, 0, 0); NSWindow *w = win(RESIZABLE); [[w contentView] addSubview: [a view]]; [w orderFront: nil]; spin(); show("shown", w, a);
            [a setPreferredContentSize: NSMakeSize(300, 250)]; spin(); show("preferred 300x250", w, a); chain("view", [a view]);
        }
    }
    return 0;
}
