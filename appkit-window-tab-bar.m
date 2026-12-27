// CFLAGS: -framework AppKit
// What macOS does with a sheet begun on a tab that is not the selected one. Public API only.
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
static BOOL listed(NSWindow *w)
{
    return [[NSWindow windowNumbersWithOptions:0] containsObject:@(w.windowNumber)];
}
static void show(const char *when, NSWindow *a, NSWindow *b, NSWindow *sheet)
{
    printf("PASS info %s: selected %s; a visible %d listed %d; b visible %d listed %d; sheet visible %d listed %d attached %d; key %s main %s active %d\n",
           when, a.tabGroup.selectedWindow.title.UTF8String ?: "-", a.visible, listed(a), b.visible, listed(b), sheet.visible, listed(sheet),
           b.attachedSheet == sheet, NSApp.keyWindow.title.UTF8String ?: "-", NSApp.mainWindow.title.UTF8String ?: "-", NSApp.active);
}
@interface Asks : NSObject <NSWindowDelegate> { @public NSWindow *sheet; int asked; }
@end
@implementation Asks
- (BOOL)windowShouldClose:(NSWindow *)w { asked++; [w beginSheet:sheet completionHandler:^(NSModalResponse r) {}]; return NO; }
- (void)windowWillBeginSheet:(NSNotification *)n { printf("PASS info windowWillBeginSheet, selected %s\n", ((NSWindow *)n.object).tabGroup.selectedWindow.title.UTF8String ?: "-"); }
@end
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps:YES];
        for (int round = 0; round < 2; round++) {
            NSWindow *a = make(@"a"), *b = make(@"b"), *sheet = make(@"sheet");
            sheet.tabbingMode = NSWindowTabbingModeDisallowed;
            Asks *asks = [Asks new];
            asks->sheet = sheet;
            b.delegate = asks;
            [a makeKeyAndOrderFront:nil];
            [a addTabbedWindow:b ordered:NSWindowAbove];
            a.tabGroup.selectedWindow = a;
            spin(1);
            printf("PASS round %s\n", round ? "performClose: of a hidden tab that asks" : "beginSheet: on a hidden tab");
            show("before", a, b, sheet);
            if (round)
                [b performClose:nil];
            else
                [b beginSheet:sheet completionHandler:^(NSModalResponse r) {}];
            show("at once", a, b, sheet);
            spin(1.5);
            show("later", a, b, sheet);
            a.tabGroup.selectedWindow = b;
            spin(1);
            show("tab selected", a, b, sheet);
            [b endSheet:sheet];
            spin(1);
            show("ended", a, b, sheet);
            b.delegate = nil;
            [a close];
            [b close];
            spin(0.3);
        }
        printf("PASS\n");
    }
    return 0;
}
