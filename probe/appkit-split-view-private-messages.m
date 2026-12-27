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
    }
    puts(failures ? "FAILED" : "PASS");
    return failures != 0;
}
