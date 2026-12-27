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
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps:YES];

        setup("a tab with a sheet, another selected");
        NSWindow *sheet = make(@"child-sheet"); sheet.tabbingMode = NSWindowTabbingModeDisallowed;
        [a beginSheet:sheet completionHandler:^(NSModalResponse r) {}]; spin(1); show("sheet on the selected tab");
        a.tabGroup.selectedWindow = b; show("b selected, at once"); spin(0.7); show("b selected");
        printf("PASS info sheet attached to a %d\n", a.attachedSheet == sheet);
        [b makeKeyAndOrderFront:nil]; spin(0.3); [b selectPreviousTab:nil]; spin(0.7); show("selectPreviousTab: back to a");
        a.tabGroup.selectedWindow = b; spin(0.5);
        [a endSheet:sheet]; spin(0.7); show("ended while hidden");
        end();

        setup("deminiaturize: a hidden tab of a miniaturized group");
        [a miniaturize:nil]; spin(2); show("miniaturized");
        [b deminiaturize:nil]; spin(2); show("b deminiaturized");
        if (a.miniaturized) { [a deminiaturize:nil]; spin(2); }
        a.tabGroup.selectedWindow = a; spin(0.5);
        [a miniaturize:nil]; spin(2);
        [b orderFront:nil]; spin(2); show("b ordered front while miniaturized");
        if (a.miniaturized) { [a deminiaturize:nil]; spin(2); }
        a.tabGroup.selectedWindow = a; spin(0.5);
        [a miniaturize:nil]; spin(2);
        NSWindow *e = make(@"e"); [a addTabbedWindow:e ordered:NSWindowAbove]; spin(1); show("a window added while miniaturized");
        [e close];
        end();

        setup("setIsVisible:YES, a hidden tab shown before");
        a.tabGroup.selectedWindow = b; spin(0.3); a.tabGroup.selectedWindow = a; spin(0.3); show("b was shown");
        [b setIsVisible:YES]; spin(0.5); show("b setIsVisible:YES");
        end();
        printf("PASS\n");
    }
    return 0;
}
