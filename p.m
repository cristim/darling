// How Escape closes a panel that has a close button. Numbers only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
static int asked, will, clicks, performs, closes; static BOOL allow;
@interface D : NSObject <NSWindowDelegate> @end
@implementation D - (BOOL)windowShouldClose:(id)w { asked++; return allow; } - (void)windowWillClose:(NSNotification *)n { will++; } - (void)hit:(id)s { clicks++; } @end
@interface P : NSPanel @end
@implementation P - (void)performClose:(id)s { performs++; [super performClose:s]; } - (void)close { closes++; [super close]; } @end
@interface W : NSWindow @end
@implementation W - (void)performClose:(id)s { performs++; [super performClose:s]; } - (void)close { closes++; [super close]; } @end
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching]; D *d = [D new];
    for (int cls = 0; cls < 2; cls++) for (int closable = 0; closable < 2; closable++) for (int how = 0; how < 6; how++) {
        if (!closable && how > 1) continue;
        NSWindow *w = [[(cls ? W.class : P.class) alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200) styleMask:NSWindowStyleMaskTitled | (closable ? NSWindowStyleMaskClosable : 0) backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO; w.delegate = (id)d; allow = how != 2;
        NSTextField *f = [[NSTextField alloc] initWithFrame:NSMakeRect(10, 60, 200, 24)]; [w.contentView addSubview:f];
        if (how == 3) { NSButton *b = [NSButton buttonWithTitle:@"zcancel" target:d action:@selector(hit:)]; b.keyEquivalent = @"\e"; [w.contentView addSubview:b]; }
        if (how == 5) [w standardWindowButton:NSWindowCloseButton].enabled = NO;
        [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:how == 4 ? f : nil]; asked = will = clicks = performs = closes = 0;
        if (how == 1) [w cancelOperation:nil]; else [NSApp sendEvent:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:w.windowNumber context:nil characters:@"\e" charactersIgnoringModifiers:@"\e" isARepeat:NO keyCode:53]];
        const char *n[] = {"key", "direct", "delegate refuses", "cancel button", "field focused", "close button off"};
        printf("%s closable %d %-17s visible %d asked %d willClose %d performClose %d close %d clicks %d\n", cls ? "window" : "panel", closable, n[how], w.visible, asked, will, performs, closes, clicks); [w orderOut:nil]; }
    printf("PASS end\n"); } return 0; }
