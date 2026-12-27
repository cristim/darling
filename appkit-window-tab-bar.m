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
static NSWindow *a;
static void press(const char *what, NSString *chars, NSString *plain, unsigned short code, NSEventModifierFlags flags, int start)
{
    NSArray *windows = a.tabGroup.windows;
    a.tabGroup.selectedWindow = windows[start];
    [windows[start] makeKeyAndOrderFront:nil];
    spin(0.4);
    NSWindow *key = NSApp.keyWindow;
    for (int up = 0; up < 2; up++) {
        [NSApp postEvent:[NSEvent keyEventWithType:up ? NSEventTypeKeyUp : NSEventTypeKeyDown location:NSZeroPoint modifierFlags:flags
                                         timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:key.windowNumber context:nil
                                        characters:chars charactersIgnoringModifiers:plain isARepeat:NO keyCode:code] atStart:NO];
    }
    spin(0.5);
    printf("PASS info %s: from %s (key %s) to %s, key %s\n", what, [windows[start] title].UTF8String, key.title.UTF8String ?: "-",
           a.tabGroup.selectedWindow.title.UTF8String, NSApp.keyWindow.title.UTF8String ?: "-");
}
static void keys(const char *round)
{
    printf("PASS round %s, active %d\n", round, NSApp.active);
    NSEventModifierFlags c = NSEventModifierFlagControl, s = NSEventModifierFlagShift, m = NSEventModifierFlagCommand, o = NSEventModifierFlagOption;
    press("ctrl-tab", @"\t", @"\t", 48, c, 0);
    press("ctrl-tab at the last", @"\t", @"\t", 48, c, 2);
    press("ctrl-shift-tab", @"\x19", @"\x19", 48, c | s, 1);
    press("ctrl-shift-tab at the first", @"\x19", @"\x19", 48, c | s, 0);
    press("cmd-shift-]", @"}", @"}", 30, m | s, 0);
    press("cmd-shift-[", @"{", @"{", 33, m | s, 1);
    press("cmd-2", @"2", @"2", 19, m, 0);
    press("cmd-opt-right", @"\uF703", @"\uF703", 124, m | o | NSEventModifierFlagFunction, 0);
}
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        NSMenu *bar = [NSMenu new], *app = [NSMenu new], *view = [[NSMenu alloc] initWithTitle:@"View"], *win = [[NSMenu alloc] initWithTitle:@"Window"];
        for (NSMenu *sub in @[ app, view, win ]) {
            NSMenuItem *item = [bar addItemWithTitle:sub.title ?: @"" action:NULL keyEquivalent:@""];
            item.submenu = sub;
        }
        [app addItemWithTitle:@"Quit" action:@selector(terminate:) keyEquivalent:@"q"];
        [view addItemWithTitle:@"Mine" action:@selector(toggleToolbarShown:) keyEquivalent:@""];
        [win addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
        NSApp.mainMenu = bar;
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps:YES];
        a = make(@"a");
        NSWindow *b = make(@"b"), *d = make(@"d");
        [a makeKeyAndOrderFront:nil];
        [a addTabbedWindow:b ordered:NSWindowAbove];
        [b addTabbedWindow:d ordered:NSWindowAbove];
        spin(1);
        keys("without a windows menu");
        NSApp.windowsMenu = win;
        spin(1);
        [view update];
        [win update];
        menu("View", view);
        menu("Window", win);
        keys("with a windows menu");
        a.tabGroup.selectedWindow = a;
        [a selectPreviousTab:nil];
        printf("PASS info selectPreviousTab: at the first: %s\n", a.tabGroup.selectedWindow.title.UTF8String);
        [a.tabGroup.selectedWindow selectNextTab:nil];
        printf("PASS info selectNextTab: after it: %s\n", a.tabGroup.selectedWindow.title.UTF8String);
        printf("PASS\n");
    }
    return 0;
}
