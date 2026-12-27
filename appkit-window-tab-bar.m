// CFLAGS: -framework AppKit
// Which keys switch tabs on macOS and which menu items AppKit adds. Public API only.
#import <AppKit/AppKit.h>
static NSWindow *make(NSString *title)
{
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 500, 300)
                                              styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable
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
static const char *known(SEL action)
{
    NSArray *names = @[ @"selectNextTab:", @"selectPreviousTab:", @"moveTabToNewWindow:", @"mergeAllWindows:", @"toggleTabBar:",
                        @"toggleTabOverview:", @"makeKeyAndOrderFront:", @"performMiniaturize:", @"performZoom:", @"arrangeInFront:",
                        @"miniaturizeAll:", @"toggleFullScreen:", @"zoomAll:", @"newWindowForTab:" ];
    if (action == NULL)
        return "none";
    NSString *name = NSStringFromSelector(action);
    return [names containsObject:name] ? name.UTF8String : "(other)";
}
static void menu(const char *what, NSMenu *m)
{
    for (NSMenuItem *item in m.itemArray)
        printf("PASS info %s item '%s' action %s key '%s' modifiers %lx hidden %d alternate %d enabled %d\n", what, item.separatorItem ? "---" : item.title.UTF8String,
               known(item.action), [item.keyEquivalent stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.alphanumericCharacterSet].UTF8String,
               (unsigned long)item.keyEquivalentModifierMask, item.hidden, item.alternate, item.enabled);
}
static void state(const char *what, NSWindow *a, NSWindow *b)
{
    printf("PASS info %s: active %d, a visible %d key %d\n", what, NSApp.active, a.visible, a.keyWindow);
    NSWindowTabGroup *g = a.tabGroup;
#define TRY(text, ...) do { g.selectedWindow = a; spin(0.2); __VA_ARGS__; NSString *now = g.selectedWindow.title; spin(0.4); \
    printf("PASS info   %s: %s, later %s, a visible %d\n", text, now.UTF8String, g.selectedWindow.title.UTF8String, a.visible); } while (0)
    TRY("[a selectNextTab:]", [a selectNextTab:nil]);
    TRY("[a selectPreviousTab:]", [a selectPreviousTab:nil]);
    TRY("[b selectNextTab:] with a selected", [b selectNextTab:nil]);
    TRY("[b selectPreviousTab:] with a selected", [b selectPreviousTab:nil]);
}
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        spin(0.3);
        NSWindow *w[3][3];
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                w[i][j] = make(@[ @"a", @"b", @"d" ][j]);
                w[i][j].tabbingIdentifier = [NSString stringWithFormat:@"G%d", i];
            }
            [w[i][0] addTabbedWindow:w[i][1] ordered:NSWindowAbove];
            [w[i][1] addTabbedWindow:w[i][2] ordered:NSWindowAbove];
        }
        state("never shown, before activation", w[0][0], w[0][1]);
        [w[1][0] orderFront:nil];
        spin(0.4);
        state("shown with orderFront:, before activation", w[1][0], w[1][1]);
        [NSApp activateIgnoringOtherApps:YES];
        spin(1);
        state("never shown, active", w[0][0], w[0][1]);
        state("shown, active, not key", w[1][0], w[1][1]);
        [w[2][0] makeKeyAndOrderFront:nil];
        spin(0.4);
        state("shown, active, key", w[2][0], w[2][1]);
        printf("PASS\n");
    }
    return 0;
}
