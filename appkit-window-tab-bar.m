// CFLAGS: -framework AppKit
// What macOS does with a tab that is minimized, has a child window, or is shown and hidden by hand. Public API only.
#import <AppKit/AppKit.h>
static NSWindow *make(NSString *title)
{
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 500, 300)
                                              styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable
                                                backing:NSBackingStoreBuffered defer:NO];
    w.releasedWhenClosed = NO;
    w.title = title;
    w.tabbingIdentifier = @"P";
    return w;
}
static void spin(double seconds)
{
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    NSEvent *event;
    while ((event = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:end inMode:NSDefaultRunLoopMode dequeue:YES]))
        [NSApp sendEvent:event];
}
static NSWindow *a, *b, *d;
static void show(const char *when)
{
    NSArray *listed = [NSWindow windowNumbersWithOptions:0];
    printf("PASS info %s: selected %s, key %s, group", when, a.tabGroup.selectedWindow.title.UTF8String ?: "-", NSApp.keyWindow.title.UTF8String ?: "-");
    for (NSWindow *w in a.tabGroup.windows)
        printf(" %s", w.title.UTF8String);
    printf(";");
    for (NSWindow *w in NSApp.windows)
        if (w.title.length == 1 || [w.title hasPrefix:@"child"] || [w.title isEqual:@"other"])
            printf(" %s:v%d,l%d,m%d", w.title.UTF8String, w.visible, [listed containsObject:@(w.windowNumber)], w.miniaturized);
    printf("\n");
}
static void setup(const char *round)
{
    a = make(@"a"); b = make(@"b"); d = make(@"d");
    [a makeKeyAndOrderFront:nil];
    [a addTabbedWindow:b ordered:NSWindowAbove];
    [b addTabbedWindow:d ordered:NSWindowAbove];
    a.tabGroup.selectedWindow = a;
    spin(0.5);
    printf("PASS round %s\n", round);
    show("start");
}
static void end(void)
{
    for (NSWindow *w in @[ a, b, d ]) { if (w.miniaturized) { [w deminiaturize:nil]; spin(1); } [w close]; }
    spin(0.3);
}
@interface Watch : NSObject @end
@implementation Watch
- (void)observeValueForKeyPath:(NSString *)path ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    printf("PASS info   %s changes %s%s\n", [object isKindOfClass:NSWindow.class] ? [object title].UTF8String : context ? (const char *)context : "group", path.UTF8String,
           [change[NSKeyValueChangeNotificationIsPriorKey] boolValue] ? " (before)" : "");
}
@end
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps:YES];

        setup("miniaturize: the selected tab");
        [a miniaturize:nil]; show("at once"); spin(2); show("later");
        [a deminiaturize:nil]; spin(2); show("back");
        [a miniaturize:nil]; spin(2);
        a.tabGroup.selectedWindow = b; spin(1); show("b selected while miniaturized");
        [b makeKeyAndOrderFront:nil]; spin(2); show("b ordered front");
        end();

        setup("miniaturize: a hidden tab");
        [b miniaturize:nil]; show("at once"); spin(2); show("later");
        end();

        setup("a child window of a tab");
        NSWindow *child = [[NSWindow alloc] initWithContentRect:NSMakeRect(250, 250, 60, 60) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
        child.releasedWhenClosed = NO; child.title = @"child";
        [a addChildWindow:child ordered:NSWindowAbove]; spin(0.3); show("child on the selected tab");
        a.tabGroup.selectedWindow = b; show("b selected, at once"); spin(0.5); show("b selected");
        printf("PASS info child's parent %s\n", child.parentWindow.title.UTF8String ?: "-");
        a.tabGroup.selectedWindow = a; spin(0.5); show("a selected again");
        [a removeChildWindow:child];
        [child orderOut:nil];
        [b addChildWindow:child ordered:NSWindowAbove]; spin(0.5); show("child added to a hidden tab");
        a.tabGroup.selectedWindow = b; spin(0.5); show("that tab selected");
        [b removeChildWindow:child]; [child close];
        end();

        setup("setIsVisible:");
        [b setIsVisible:YES]; spin(0.5); show("hidden tab, YES");
        [b setIsVisible:NO]; spin(0.5); show("hidden tab, NO");
        a.tabGroup.selectedWindow = a; spin(0.3);
        [a setIsVisible:NO]; spin(0.5); show("selected tab, NO");
        end();

        setup("orderBack:");
        NSWindow *other = make(@"other"); other.tabbingMode = NSWindowTabbingModeDisallowed;
        [other orderFront:nil]; [a orderFront:nil]; spin(0.3);
        [b orderBack:nil]; spin(0.5); show("hidden tab ordered back");
        printf("PASS info front %s\n", NSApp.orderedWindows.firstObject.title.UTF8String);
        [a orderBack:nil]; spin(0.5); show("selected tab ordered back");
        printf("PASS info front %s\n", NSApp.orderedWindows.firstObject.title.UTF8String);
        [other close];
        end();

        setup("moveTabToNewWindow:");
        Watch *watch = [Watch new];
        NSWindowTabGroup *group = a.tabGroup;
        NSKeyValueObservingOptions prior = NSKeyValueObservingOptionPrior;
        [group addObserver:watch forKeyPath:@"windows" options:prior context:NULL];
        [group addObserver:watch forKeyPath:@"selectedWindow" options:prior context:NULL];
        [a addObserver:watch forKeyPath:@"tabGroup" options:prior context:NULL];
        [a moveTabToNewWindow:nil];
        printf("PASS info returned\n"); spin(0.5); show("later");
        printf("PASS info b's group: %lu windows, selected %s; a's origin moved %d\n", (unsigned long)b.tabGroup.windows.count, b.tabGroup.selectedWindow.title.UTF8String,
               !NSEqualPoints(a.frame.origin, b.frame.origin));
        [group removeObserver:watch forKeyPath:@"windows"]; [group removeObserver:watch forKeyPath:@"selectedWindow"]; [a removeObserver:watch forKeyPath:@"tabGroup"];
        end();
        printf("PASS\n");
    }
    return 0;
}
