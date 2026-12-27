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
static NSWindow *small(NSString *title)
{
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(250, 250, 60, 60) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
    w.releasedWhenClosed = NO; w.title = title;
    return w;
}
static void kids(const char *when, NSWindow *w, NSWindow *child, NSWindow *grand)
{
    NSArray *l = [NSWindow windowNumbersWithOptions:0];
    printf("PASS info %s: w v%d l%d m%d; child v%d l%d parent %d; grandchild v%d l%d parent %d; children %lu\n", when, w.visible, [l containsObject:@(w.windowNumber)], w.miniaturized,
           child.visible, [l containsObject:@(child.windowNumber)], child.parentWindow == w, grand.visible, [l containsObject:@(grand.windowNumber)], grand.parentWindow == child, (unsigned long)w.childWindows.count);
}
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps:YES];

        NSWindow *w = make(@"w"), *child = small(@"child1"), *grand = small(@"child2");
        w.tabbingMode = NSWindowTabbingModeDisallowed;
        [w makeKeyAndOrderFront:nil]; [w addChildWindow:child ordered:NSWindowAbove]; [child addChildWindow:grand ordered:NSWindowAbove]; spin(0.5);
        kids("lone window", w, child, grand);
        [w miniaturize:nil]; spin(2); kids("miniaturized", w, child, grand);
        [w deminiaturize:nil]; spin(2); kids("back", w, child, grand);
        [child orderOut:nil]; spin(0.3); kids("child ordered out", w, child, grand);
        [w close]; [child close]; [grand close]; spin(0.3);

        for (NSNotificationName n in @[ NSWindowWillMiniaturizeNotification, NSWindowDidMiniaturizeNotification, NSWindowDidDeminiaturizeNotification ])
            [NSNotificationCenter.defaultCenter addObserverForName:n object:nil queue:nil usingBlock:^(NSNotification *x) {
                printf("PASS info   %s %s\n", [n isEqual:NSWindowWillMiniaturizeNotification] ? "will" : [n isEqual:NSWindowDidMiniaturizeNotification] ? "did" : "back", [[x.object title] UTF8String]);
            }];
        setup("notifications of a group");
        [b miniaturize:nil]; spin(1.5); printf("PASS info after a hidden tab\n");
        [a miniaturize:nil]; spin(2); printf("PASS info after the shown tab\n");
        [d deminiaturize:nil]; spin(2); printf("PASS info after restoring by a hidden tab\n");
        end();

        setup("grandchildren and ordering a child of a hidden tab");
        child = small(@"child1"); grand = small(@"child2");
        [a addChildWindow:child ordered:NSWindowAbove]; [child addChildWindow:grand ordered:NSWindowAbove]; spin(0.4);
        a.tabGroup.selectedWindow = b; spin(0.6); kids("tab hidden", a, child, grand);
        [child orderFront:nil]; spin(0.6); kids("child ordered front", a, child, grand); show("then");
        a.tabGroup.selectedWindow = b; spin(0.5);
        [a removeChildWindow:child]; spin(0.5); kids("child removed from the hidden tab", a, child, grand);
        [child close]; [grand close];
        end();

        setup("child added to a tab never shown");
        child = small(@"child1"); grand = small(@"child2");
        [d addChildWindow:child ordered:NSWindowAbove]; spin(0.5); kids("added", d, child, grand);
        a.tabGroup.selectedWindow = d; spin(0.5); kids("tab selected", d, child, grand);
        [a miniaturize:nil]; [d miniaturize:nil]; spin(2); kids("group miniaturized", d, child, grand);
        [d deminiaturize:nil]; spin(2); kids("back", d, child, grand);
        [child close]; end();
        printf("PASS\n");
    }
    return 0;
}
