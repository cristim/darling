// Private split view messages that an application sends. Also passes on macOS 26.
// Prints PASS, or the failures with a non-zero exit status.
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { printf("FAIL line %d: %s\n", __LINE__, #__VA_ARGS__); failures++; } } while (0)

@interface NSSplitViewController (Probed)
- (BOOL) hidesLastDivider;
- (void) setHidesLastDivider: (BOOL) flag;
- (BOOL) splitView: (NSSplitView *) splitView shouldHideDividerAtIndex: (int) index;
@end
@interface NSSplitViewItem (Probed)
- (BOOL) _hasBaseVibrancyEffect;
- (void) _setHasBaseVibrancyEffect: (BOOL) flag;
@end

static void spin(void) {
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.3]];
}

static CGFloat leadingWidth(NSSplitViewController *controller) {
    NSView *view = [[[controller splitViewItems] firstObject] viewController].view;
    return NSWidth([view convertRect: [view bounds] toView: [controller splitView]]);
}

static CGFloat paneStart(NSSplitViewController *controller, NSUInteger i) {
    NSView *view = [[[controller splitViewItems] objectAtIndex: i] viewController].view;
    return NSMinX([view convertRect: [view bounds] toView: [controller splitView]]);
}

@interface WideDividers : NSSplitView
@end
@implementation WideDividers
- (CGFloat) dividerThickness { return 5; }
@end

// A controller of collapsible panes with thin dividers, 600 wide, in a window.
static NSSplitViewController *makeController(int panes, NSSplitView *splitView, NSWindow **window) {
    NSSplitViewController *controller = [[NSSplitViewController new] autorelease];
    if (splitView != nil) {
        [splitView setVertical: YES];
        [controller setSplitView: splitView];
    }
    [[controller splitView] setDividerStyle: NSSplitViewDividerStyleThin];
    for (int i = 0; i < panes; i++) {
        NSViewController *child = [[NSViewController new] autorelease];
        [child setView: [[[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 300)] autorelease]];
        NSSplitViewItem *item = [NSSplitViewItem splitViewItemWithViewController: child];
        [item setCanCollapse: YES];
        [controller addSplitViewItem: item];
    }
    *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 600, 300) styleMask: NSWindowStyleMaskTitled
                                            backing: NSBackingStoreBuffered defer: NO];
    [*window setReleasedWhenClosed: NO];
    [[controller view] setFrame: NSMakeRect(0, 0, 600, 300)];
    [[*window contentView] addSubview: [controller view]];
    [*window makeKeyAndOrderFront: nil];
    [[*window contentView] layoutSubtreeIfNeeded];
    spin();
    return controller;
}

static void testHiddenDividers(void) {
    NSWindow *window;
    NSSplitViewController *controller = makeController(2, nil, &window);

    // A collapsed last pane stays collapsed, and the other keeps its width.
    [[[controller splitViewItems] lastObject] setCollapsed: YES];
    spin();
    [[controller splitView] setPosition: 600 ofDividerAtIndex: 0];
    CGFloat first = leadingWidth(controller);
    [[controller splitView] setPosition: 600 ofDividerAtIndex: 0];
    CGFloat second = leadingWidth(controller);
    printf("moved %g %g\n", first, second);
    CHECK(first == 600 && second == 600);
    [window close];

    // The divider beside a collapsed first pane takes no room either.
    controller = makeController(3, nil, &window);
    [[[controller splitViewItems] firstObject] setCollapsed: YES];
    spin();
    printf("leading %g\n", paneStart(controller, 1));
    CHECK(paneStart(controller, 1) == 0);
    [window close];

    // A kept thin divider takes the thickness the split view reports.
    controller = makeController(2, [[[WideDividers alloc] initWithFrame: NSMakeRect(0, 0, 600, 300)] autorelease], &window);
    [controller setHidesLastDivider: NO];
    [[[controller splitViewItems] lastObject] setCollapsed: YES];
    spin();
    printf("kept %g\n", leadingWidth(controller));
    CHECK(leadingWidth(controller) == 595);
    [window close];
}

static void testSplit(void) {
    NSSplitViewController *controller = [[NSSplitViewController new] autorelease];
    [[controller splitView] setDividerStyle: NSSplitViewDividerStyleThin];
    for (int i = 0; i < 2; i++) {
        NSViewController *child = [[NSViewController new] autorelease];
        [child setView: [[[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 300)] autorelease]];
        NSSplitViewItem *item = [NSSplitViewItem splitViewItemWithViewController: child];
        [item setCanCollapse: YES];
        CHECK(![item _hasBaseVibrancyEffect]);
        [item _setHasBaseVibrancyEffect: YES];
        CHECK([item _hasBaseVibrancyEffect] && [item canCollapse]);
        [controller addSplitViewItem: item];
    }
    NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 600, 300) styleMask: NSWindowStyleMaskTitled
                                                     backing: NSBackingStoreBuffered defer: NO];
    [window setReleasedWhenClosed: NO];
    [[controller view] setFrame: NSMakeRect(0, 0, 600, 300)];
    [[window contentView] addSubview: [controller view]];
    [window makeKeyAndOrderFront: nil];
    [[window contentView] layoutSubtreeIfNeeded];
    spin();

    CHECK([controller hidesLastDivider]);
    CHECK([controller splitView: [controller splitView] shouldHideDividerAtIndex: 0]);
    [[[controller splitViewItems] lastObject] setCollapsed: YES];
    spin();
    CHECK(leadingWidth(controller) == 600);
    [controller setHidesLastDivider: NO];
    spin();
    CHECK(![controller hidesLastDivider]);
    CHECK(![controller splitView: [controller splitView] shouldHideDividerAtIndex: 0]);
    CHECK(leadingWidth(controller) == 599);
    [controller setHidesLastDivider: YES];
    spin();
    CHECK(leadingWidth(controller) == 600);

    // Only thin dividers are hidden.
    [[controller splitView] setDividerStyle: NSSplitViewDividerStyleThick];
    CHECK(![controller splitView: [controller splitView] shouldHideDividerAtIndex: 0]);
    [window close];
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        testSplit();
        testHiddenDividers();
    }
    puts(failures ? "FAILED" : "PASS");
    return failures != 0;
}
