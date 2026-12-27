#import <AppKit/AppKit.h>
@interface Delegate : NSObject <NSWindowDelegate> { @public BOOL allow; int asked, closed; } @end
@implementation Delegate
- (BOOL) windowShouldClose: (NSWindow *) w { asked++; return allow; }
- (void) windowWillClose: (NSNotification *) n { closed++; }
@end
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication]; [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
    // style, then: 0 plain, 1 button disabled, 2 button hidden, 3 style removed later, 4 style added later, 5 as a sheet, 6 not shown
    NSWindowStyleMask titled = NSWindowStyleMaskTitled, all = titled | NSWindowStyleMaskClosable;
    struct { NSWindowStyleMask style; int how; } c[] = {{all,0},{titled,0},{0,0},{NSWindowStyleMaskClosable,0},{all,1},{all,2},{all,3},{titled,4},{all,5},{titled,5},{all,6},
        {titled|NSWindowStyleMaskUtilityWindow,0},{all|NSWindowStyleMaskUtilityWindow,0},{titled|NSWindowStyleMaskResizable|NSWindowStyleMaskMiniaturizable,0}};
    for (int panel = 0; panel < 2; panel++) for (int i = 0; i < (int)(sizeof c / sizeof *c); i++) {
        NSWindow *w = [[(panel ? NSPanel.class : NSWindow.class) alloc] initWithContentRect: NSMakeRect(80,80,300,200) styleMask: c[i].style backing: NSBackingStoreBuffered defer: NO];
        w.releasedWhenClosed = NO; Delegate *d = [Delegate new]; d->allow = YES; w.delegate = d; NSWindow *parent = nil;
        NSButton *b = [w standardWindowButton: NSWindowCloseButton];
        if (c[i].how == 1) b.enabled = NO;
        if (c[i].how == 2) b.hidden = YES;
        if (c[i].how == 3) w.styleMask = titled;
        if (c[i].how == 4) w.styleMask = all;
        if (c[i].how == 5) { parent = [[NSWindow alloc] initWithContentRect: NSMakeRect(80,80,500,400) styleMask: all backing: NSBackingStoreBuffered defer: NO]; parent.releasedWhenClosed = NO; [parent orderFront: nil]; [parent beginSheet: w completionHandler: ^(NSModalResponse r) {}]; }
        else if (c[i].how != 6) [w orderFront: nil];
        NSMenuItem *item = [[NSMenuItem alloc] initWithTitle: @"x" action: @selector(performClose:) keyEquivalent: @""];
        int menu = [w respondsToSelector: @selector(validateMenuItem:)] ? [(id) w validateMenuItem: item] : -1;
        int ui = [w respondsToSelector: @selector(validateUserInterfaceItem:)] ? [w validateUserInterfaceItem: item] : -1;
        b = [w standardWindowButton: NSWindowCloseButton];
        printf("panel %d case %d style %d how %d: button %d enabled %d hidden %d menu %d ui %d", panel, i, (int) c[i].style, c[i].how, b != nil, b.enabled, b.hidden, menu, ui);
        @try { [w performClose: nil]; } @catch (NSException *e) { printf(" raised"); }
        [NSRunLoop.currentRunLoop runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.3]];
        printf(" -> asked %d closed %d visible %d\n", d->asked, d->closed, w.visible); fflush(stdout);
        if (c[i].how == 5 && w.sheetParent) [parent endSheet: w]; [parent close]; w.delegate = nil; [w close];
    }
} return 0; }
