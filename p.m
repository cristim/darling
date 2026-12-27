// Copyright (C) 2026 Lubos Dolezel
//
// The keyboard in an NSPopover: a text field is edited as soon as the popover is shown and gets what is typed, again when
// the popover is shown again, and the window of the popover never becomes the main window. The keys are posted events.
// Passes unchanged on macOS 26.7.3. Needs a display connection.
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;

static void report(const char *name, BOOL ok) {
    printf("%s: %s\n", ok ? "PASS" : "FAIL", name);
    if (!ok)
        failures++;
}

// Dispatches the queued events, as the application's run loop does.
static void pump(double seconds) {
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow: seconds];
    do {
        NSEvent *event = [NSApp nextEventMatchingMask: NSEventMaskAny untilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05]
                                               inMode: NSDefaultRunLoopMode dequeue: YES];
        if (event != nil)
            [NSApp sendEvent: event];
    } while ([end timeIntervalSinceNow] > 0);
}

static void type(NSWindow *window, NSString *character) {
    NSEventType types[] = {NSEventTypeKeyDown, NSEventTypeKeyUp};
    for (int i = 0; i < 2; i++)
        [NSApp postEvent: [NSEvent keyEventWithType: types[i] location: NSZeroPoint modifierFlags: 0 timestamp: 0
                                       windowNumber: [window windowNumber] context: nil characters: character
                        charactersIgnoringModifiers: character isARepeat: NO keyCode: 0]
                 atStart: NO];
    pump(0.3);
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(300, 300, 400, 300) styleMask: NSWindowStyleMaskTitled
                                                         backing: NSBackingStoreBuffered defer: NO];
        [window makeKeyAndOrderFront: nil];
        [NSApp activateIgnoringOtherApps: YES];
        pump(1);

        NSPopover *popover = [[NSPopover alloc] init];
        [popover setAnimates: NO];
        NSString *raised = nil;
        NSViewController *controller = [[NSViewController alloc] init];
        NSView *content = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 200, 80)];
        NSTextField *field = [[NSTextField alloc] initWithFrame: NSMakeRect(20, 30, 160, 24)];
        [content addSubview: field];
        [controller setView: content];
        [popover setContentViewController: controller];
        @try {
            [popover showRelativeToRect: NSZeroRect ofView: [[[NSView alloc] init] autorelease] preferredEdge: NSMinYEdge];
        } @catch (NSException *exception) {
            raised = [exception name];
        }
        report("a view outside a window raises", [raised isEqual: NSInvalidArgumentException]);

        for (int i = 0; i < 2; i++) {
            [field setStringValue: @""];
            [popover showRelativeToRect: NSZeroRect ofView: [window contentView] preferredEdge: NSMinYEdge];
            report("the field is edited at once", [field currentEditor] != nil);
            pump(0.5);
            NSWindow *own = [content window];
            report("the popover can have the keyboard", [own canBecomeKeyWindow] && [own isKeyWindow]);
            report("cannot become main", ![own canBecomeMainWindow]);
            report("does not say it is main", ![own isMainWindow]);
            report("the window is main", [window isMainWindow]);
            report("NSApp mainWindow is the window", [NSApp mainWindow] == window);
            report("NSApp keyWindow is the popover", [NSApp keyWindow] == own);
            report("NSApp keyWindow is the window", [NSApp keyWindow] == window);
            type(own, @"a");
            report("the field gets what is typed", [[field stringValue] isEqual: @"a"]);
            [popover close];
            pump(0.5);
            report("the window has the keyboard after it closed", [window isKeyWindow]);
        }
        printf("failures=%d\n", failures);
        return failures != 0;
    }
}
