// Escape in a text or search field of a window or a sheet that has a button with Escape as its key equivalent.
// Public API only; made-up text. Prints roles, lengths and event names.
#import <AppKit/AppKit.h>

static NSMutableArray<NSString *> *events;

@interface Probe : NSObject <NSTextFieldDelegate>
@end
@implementation Probe
- (void) controlTextDidEndEditing: (NSNotification *) note {
    [events addObject: [NSString stringWithFormat: @"end(movement=%@)", note.userInfo[@"NSTextMovement"]]];
}
- (void) act: (id) sender { [events addObject: @"field-action"]; }
- (void) press: (id) sender { [events addObject: @"button"]; }
@end

static void spin(double seconds) {
    [NSTimer scheduledTimerWithTimeInterval: seconds repeats: NO block: ^(NSTimer *timer) {
        [NSApp stop: nil];
        [NSApp postEvent: [NSEvent otherEventWithType: NSEventTypeApplicationDefined location: NSZeroPoint
            modifierFlags: 0 timestamp: 0 windowNumber: 0 context: nil subtype: 0 data1: 0 data2: 0] atStart: NO];
    }];
    [NSApp run];
}

static NSString *taken(void) {
    NSString *all = events.count ? [events componentsJoinedByString: @","] : @"-";
    [events removeAllObjects];
    return all;
}

static void run(BOOL press, BOOL sheet, int kind, int content, BOOL hasAction) {
    @autoreleasepool {
        Probe *p = [Probe new];
        NSWindow *parent = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 400, 300)
            styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
        NSWindow *window = sheet ? [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 320, 200)
            styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO] : parent;
        parent.releasedWhenClosed = window.releasedWhenClosed = NO;
        NSTextField *field = nil;
        if (kind < 2) {
            field = [[kind ? NSSearchField.class : NSTextField.class alloc] initWithFrame: NSMakeRect(20, 100, 200, 26)];
            field.stringValue = content ? @"abc" : @"";
            field.delegate = p;
            if (hasAction) { field.target = p; field.action = @selector(act:); }
            [window.contentView addSubview: field];
        }
        NSButton *button = [NSButton buttonWithTitle: @"b" target: p action: @selector(press:)];
        button.frame = NSMakeRect(220, 20, 80, 30);
        button.keyEquivalent = [NSString stringWithFormat: @"%C", (unichar) 0x1b];
        [window.contentView addSubview: button];
        [parent makeKeyAndOrderFront: nil];
        if (sheet) [parent beginSheet: window completionHandler: nil];
        spin(0.4);
        [window makeFirstResponder: field];
        spin(0.7);
        [events removeAllObjects];
        int key = window.isKeyWindow;
        if (press) {
            for (int down = 1; down >= 0; down--) {
                CGEventRef event = CGEventCreateKeyboardEvent(NULL, 53, down);
                CGEventPost(kCGHIDEventTap, event);
                CFRelease(event);
            }
        } else {
            NSString *escape = [NSString stringWithFormat: @"%C", (unichar) 0x1b];
            [NSApp postEvent: [NSEvent keyEventWithType: NSEventTypeKeyDown location: NSZeroPoint modifierFlags: 0
                timestamp: NSProcessInfo.processInfo.systemUptime windowNumber: window.windowNumber context: nil
                characters: escape charactersIgnoringModifiers: escape isARepeat: NO keyCode: 53] atStart: NO];
        }
        spin(0.7);
        printf("method=%s in=%s field=%s content=%s action=%d key-window=%d events=%s length=%ld editor=%s\n",
            press ? "cg-press" : "post", sheet ? "sheet" : "window",
            kind == 0 ? "text" : kind == 1 ? "search" : "none", content ? "abc" : "empty", hasAction, key,
            taken().UTF8String, field ? (long) field.stringValue.length : -1L, field.currentEditor ? "yes" : "no");
        fflush(stdout);
        if (sheet) [parent endSheet: window];
        [window orderOut: nil];
        [parent orderOut: nil];
        spin(0.4);
    }
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps: YES];
        events = [NSMutableArray array];
        BOOL mayPost = CGPreflightPostEventAccess();
        printf("may-post-events=%d\n", mayPost);
        for (int press = 0; press <= mayPost; press++)
            for (int sheet = 0; sheet < 2; sheet++) {
                run(press, sheet, 2, 0, NO);
                for (int kind = 0; kind < 2; kind++)
                    for (int content = 0; content < 2; content++)
                        for (int action = 0; action < 2; action++)
                            run(press, sheet, kind, content, action);
            }
        printf("done\n");
    }
    return 0;
}
