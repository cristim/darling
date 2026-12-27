// CFLAGS: -framework AppKit
// Which keys switch tabs on macOS and which menu items AppKit adds. Public API only.
#import <AppKit/AppKit.h>
@interface Win : NSWindow { @public int next, previous; BOOL eats; }
@end
@implementation Win
- (void)selectNextTab:(id)sender { next++; if (!eats) [super selectNextTab:sender]; }
- (void)selectPreviousTab:(id)sender { previous++; if (!eats) [super selectPreviousTab:sender]; }
@end
@interface Eater : NSView { @public int seen; BOOL eats; }
@end
@implementation Eater
- (BOOL)acceptsFirstResponder { return YES; }
- (BOOL)performKeyEquivalent:(NSEvent *)event { seen++; return eats; }
@end
static NSWindow *make(NSString *title)
{
    NSWindow *w = [[Win alloc] initWithContentRect:NSMakeRect(200, 200, 500, 300)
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
static NSString *sel(void) { return a.tabGroup.selectedWindow.title; }
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        NSMenu *bar = [NSMenu new], *win = [[NSMenu alloc] initWithTitle:@"Window"];
        [bar addItemWithTitle:@"Window" action:NULL keyEquivalent:@""].submenu = win;
        NSApp.mainMenu = bar;
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps:YES];
        a = make(@"a");
        NSWindow *b = make(@"b"), *d = make(@"d");
        [a makeKeyAndOrderFront:nil];
        NSEventModifierFlags s = NSEventModifierFlagShift, m = NSEventModifierFlagCommand;
        [a selectNextTab:nil];
        printf("PASS info alone: tabbedWindows %lu\n", (unsigned long)a.tabbedWindows.count);
        [a addTabbedWindow:b ordered:NSWindowAbove];
        [b addTabbedWindow:d ordered:NSWindowAbove];
        spin(1);
        Win *w = (Win *)a;
        w->next = w->previous = 0;
        press("cmd-shift-]", @"}", @"}", 30, m | s, 0);
        printf("PASS info the window was asked: next %d previous %d\n", w->next, w->previous);
        w->eats = YES;
        press("cmd-shift-] with an override that does nothing", @"}", @"}", 30, m | s, 0);
        w->eats = NO;
        press("cmd-shift-] at the last", @"}", @"}", 30, m | s, 2);
        press("cmd-shift-[ at the first", @"{", @"{", 33, m | s, 0);
        press("cmd-} without shift", @"}", @"}", 30, m, 0);
        press("cmd-]", @"]", @"]", 30, m, 0);
        press("cmd-shift with chars ] ignoring }", @"]", @"}", 30, m | s, 0);
        press("cmd-shift with the characters on another key", @"}", @"}", 0, m | s, 0);
        press("cmd-shift with the key code and other characters", @"x", @"X", 30, m | s, 0);
        press("cmd-shift-] and caps lock", @"}", @"}", 30, m | s | NSEventModifierFlagCapsLock, 0);
        press("cmd-shift-] and option", @"}", @"}", 30, m | s | NSEventModifierFlagOption, 0);
        Eater *view = [[Eater alloc] initWithFrame:NSMakeRect(0, 0, 10, 10)];
        [a.contentView addSubview:view];
        view->eats = YES;
        press("cmd-shift-] taken by a view", @"}", @"}", 30, m | s, 0);
        printf("PASS info the view saw %d\n", view->seen);
        view->eats = NO;
        NSMenuItem *item = [win addItemWithTitle:@"Mine" action:@selector(performZoom:) keyEquivalent:@"}"];
        item.keyEquivalentModifierMask = m;
        press("cmd-shift-] with a menu item of its own", @"}", @"}", 30, m | s, 0);
        [win removeItem:item];
        a.tabGroup.selectedWindow = b;
        spin(0.3);
        [a selectNextTab:nil];
        printf("PASS info selectNextTab: sent to a while b is selected: %s, key %s\n", sel().UTF8String, NSApp.keyWindow.title.UTF8String ?: "-");
        a.tabGroup.selectedWindow = b;
        spin(0.3);
        [d selectPreviousTab:nil];
        printf("PASS info selectPreviousTab: sent to d while b is selected: %s, key %s\n", sel().UTF8String, NSApp.keyWindow.title.UTF8String ?: "-");
        NSWindow *other = make(@"other");
        other.tabbingMode = NSWindowTabbingModeDisallowed;
        a.tabGroup.selectedWindow = a;
        [other makeKeyAndOrderFront:nil];
        spin(0.3);
        [a selectNextTab:nil];
        spin(0.3);
        printf("PASS info selectNextTab: while another window is key: %s, key %s, front %s\n", sel().UTF8String, NSApp.keyWindow.title.UTF8String ?: "-",
               NSApp.orderedWindows.firstObject.title.UTF8String);
        printf("PASS\n");
    }
    return 0;
}
