// Copyright (C) 2026 Darling Team
//
// The Escape key in a modal session. It does not end the session by itself; the window gets it, and a button titled
// "Cancel" in an alert has it as its key equivalent (documented for NSAlert).
// clang -framework AppKit tests/appkit-modal-escape.m
#import <AppKit/AppKit.h>
#include <stdio.h>

enum { StillOpen = 77 };
static int failures, session, asked;

static void holds(const char *what, int index, BOOL condition) {
    if (!condition) {
        printf("FAIL %s %d\n", what, index);
        failures++;
    }
}

// Presses the key once the modal window is on screen, and stops the session with StillOpen if that did not end it.
static void press(NSString *characters, NSUInteger modifiers, unsigned short code) {
    int mine = ++session;
    __block int ticks = 0;
    NSTimer *timer = [NSTimer timerWithTimeInterval: .2 repeats: YES block: ^(NSTimer *t) {
        NSWindow *window = [NSApp modalWindow];
        if (mine != session) {
            [t invalidate];
            return;
        }
        if (![window isVisible])
            return;
        if (++ticks == 3)
            [NSApp postEvent: [NSEvent keyEventWithType: NSKeyDown location: NSZeroPoint modifierFlags: modifiers timestamp: 0
                                           windowNumber: [window windowNumber] context: nil characters: characters
                            charactersIgnoringModifiers: characters isARepeat: NO keyCode: code]
                     atStart: NO];
        if (ticks == 7)
            [NSApp stopModalWithCode: StillOpen];
    }];
    [[NSRunLoop mainRunLoop] addTimer: timer forMode: NSRunLoopCommonModes];
}

static void pressEscape(void) {
    press(@"\e", 0, 53);
}

@interface Asked : NSPanel
@end
@implementation Asked
- (void) cancelOperation: (id) sender {
    asked++;
}
@end

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];

        Class kinds[] = {[NSWindow class], [NSPanel class], [Asked class]};
        for (int i = 0; i < 3; i++) {
            NSWindow *window = [[kinds[i] alloc] initWithContentRect: NSMakeRect(100, 100, 300, 200) styleMask: NSTitledWindowMask
                                                             backing: NSBackingStoreBuffered defer: NO];
            [window setReleasedWhenClosed: NO];
            pressEscape();
            holds("window stays open", i, [NSApp runModalForWindow: window] == StillOpen);
            session++;
            [window orderOut: nil];
        }
        holds("the window is asked", 0, asked == 1);

        // The focused view gets the key first, and the window clicks the button when the view passes the command on.
        for (int i = 0; i < 3; i++) {
            NSAlert *alert = [[NSAlert alloc] init];
            NSTextField *field = [[NSTextField alloc] initWithFrame: NSMakeRect(0, 0, 200, 24)];
            [alert setMessageText: @"message"];
            [alert addButtonWithTitle: @"One"];
            [alert addButtonWithTitle: i == 2 ? @"Two" : @"Cancel"];
            [alert setAccessoryView: field];
            [alert layout];
            [[alert window] setInitialFirstResponder: i == 1 ? (NSView *) [[alert buttons] objectAtIndex: 0] : field];
            pressEscape();
            holds("alert with a focused view", i, [alert runModal] == (i == 2 ? StillOpen : NSAlertSecondButtonReturn));
            session++;
            [[alert window] orderOut: nil];
        }

        struct { NSArray *titles; NSInteger escape, commandD; } alerts[] = {
            {@[], StillOpen, StillOpen},
            {@[@"One"], StillOpen, StillOpen},
            {@[@"One", @"Two"], StillOpen, StillOpen},
            {@[@"One", @"Cancel"], NSAlertSecondButtonReturn, StillOpen},
            {@[@"One", @"cancel"], StillOpen, StillOpen},
            {@[@"Cancel", @"Two"], NSAlertFirstButtonReturn, StillOpen},
            {@[@"One", @"Don't Save", @"Cancel"], NSAlertThirdButtonReturn, NSAlertSecondButtonReturn},
            {@[@"Don't Save", @"Two"], StillOpen, NSAlertFirstButtonReturn},
            {@[@"One", @"Don\u2019t Save", @"Cancel"], NSAlertThirdButtonReturn, NSAlertSecondButtonReturn},
        };
        for (int i = 0; i < 9; i++)
            for (int command = 0; command < 2; command++) {
                NSAlert *alert = [[NSAlert alloc] init];
                [alert setMessageText: @"message"];
                for (NSString *title in alerts[i].titles)
                    [alert addButtonWithTitle: title];
                if (command)
                    press(@"d", NSCommandKeyMask, 2);
                else
                    pressEscape();
                holds(command ? "alert, Command-D" : "alert, Escape", i, [alert runModal] == (command ? alerts[i].commandD : alerts[i].escape));
                session++;
                [[alert window] orderOut: nil];
            }

        struct { NSString *alternate, *other; NSInteger escape; } panels[] = {
            {nil, nil, StillOpen},
            {@"Two", nil, StillOpen},
            {@"Cancel", nil, NSAlertAlternateReturn},
            {@"Two", @"Cancel", NSAlertOtherReturn},
        };
        for (int i = 0; i < 4; i++) {
            pressEscape();
            holds("alert panel, Escape", i, NSRunAlertPanel(@"title", @"message", @"One", panels[i].alternate, panels[i].other) == panels[i].escape);
            session++;
        }
    }
    printf(failures ? "FAIL %d\n" : "PASS\n", failures);
    return failures != 0;
}
