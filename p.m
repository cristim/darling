// Who gets Escape when a button has it as key equivalent and something else has the focus. Prints numbers only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static int clicked, winAsked, viewAsked, keyDowns;
@interface T : NSObject @end
@implementation T - (void)hit:(id)s { clicked++; } @end
@interface W : NSPanel @end
@implementation W - (void)cancelOperation:(id)s { winAsked++; } @end
@interface V : NSView @end
@implementation V - (BOOL)acceptsFirstResponder { return YES; } - (void)keyDown:(NSEvent *)e { keyDowns++; [self interpretKeyEvents:@[e]]; } - (void)cancelOperation:(id)s { viewAsked++; } @end
@interface K : NSView @end
@implementation K - (BOOL)acceptsFirstResponder { return YES; } - (void)keyDown:(NSEvent *)e { keyDowns++; } @end
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching]; T *t = [T new];
    const char *names[] = {"nothing", "button", "text field", "search field with text", "search field empty", "text view", "view with cancelOperation", "view that eats keys", "field with completions"};
    for (int own = 0; own < 2; own++) for (int has = 0; has < 2; has++) for (int f = 0; f < 8; f++) for (int modal = 0; modal < 2; modal++) {
        NSWindow *w = [[(own ? W.class : NSPanel.class) alloc] initWithContentRect:NSMakeRect(100, 100, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
        NSButton *b = [NSButton buttonWithTitle:@"zcancel" target:t action:@selector(hit:)], *o = [NSButton buttonWithTitle:@"zother" target:nil action:NULL]; b.frame = NSMakeRect(10, 10, 90, 30); o.frame = NSMakeRect(110, 10, 90, 30); if (has) b.keyEquivalent = @"\e"; o.refusesFirstResponder = NO; [w.contentView addSubview:b]; [w.contentView addSubview:o];
        NSView *v = nil; NSRect r = NSMakeRect(10, 60, 200, 24);
        switch (f) { case 1: v = o; break; case 2: v = [[NSTextField alloc] initWithFrame:r]; break; case 3: case 4: v = [[NSSearchField alloc] initWithFrame:r]; if (f == 3) ((NSSearchField *)v).stringValue = @"zz"; break; case 5: v = [[NSTextView alloc] initWithFrame:r]; break; case 6: v = [[V alloc] initWithFrame:r]; break; case 7: v = [[K alloc] initWithFrame:r]; break; }
        if (v && v != o) [w.contentView addSubview:v];
        [w makeKeyAndOrderFront:nil]; BOOL focus = [w makeFirstResponder:v]; clicked = winAsked = viewAsked = keyDowns = 0;
        NSEvent *e = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:w.windowNumber context:nil characters:@"\e" charactersIgnoringModifiers:@"\e" isARepeat:NO keyCode:53];
        if (modal) { NSModalSession s = [NSApp beginModalSessionForWindow:w]; [w makeFirstResponder:v]; [NSApp postEvent:e atStart:NO]; for (int i = 0; i < 8; i++) { [NSApp runModalSession:s]; [NSThread sleepForTimeInterval:.01]; } [NSApp endModalSession:s]; } else [NSApp sendEvent:e];
        printf("own %d key %d modal %d %-26s focus %d: clicked %d window %d view %d keydown %d text left %d\n", own, has, modal, names[f], focus, clicked, winAsked, viewAsked, keyDowns, f == 3 ? (int)((NSSearchField *)v).stringValue.length : -1);
        [w orderOut:nil]; }
    { NSPanel *w = [[NSPanel alloc] initWithContentRect:NSMakeRect(100, 100, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; NSButton *b = [NSButton buttonWithTitle:@"zcancel" target:t action:@selector(hit:)]; b.keyEquivalent = @"\e"; [w.contentView addSubview:b]; [w makeKeyAndOrderFront:nil]; clicked = 0; [w cancelOperation:nil]; printf("direct cancelOperation: clicked %d\n", clicked); [w doCommandBySelector:@selector(cancelOperation:)]; printf("doCommand: clicked %d\n", clicked); }
    { NSAlert *a = [NSAlert new]; [a addButtonWithTitle:@"Don't Save"]; [a addButtonWithTitle:@"ztwo"]; [a layout]; NSButton *b = a.buttons[0]; printf("first dont save: return %d d %d mask %lx default %d\n", [b.keyEquivalent isEqualToString:@"\r"], [b.keyEquivalent isEqualToString:@"d"], (unsigned long)b.keyEquivalentModifierMask, a.window.defaultButtonCell == b.cell); }
    printf("PASS end\n"); } return 0; }
