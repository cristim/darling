// What Escape and Command-period do in a modal session, by kind of window. Prints numbers only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
static int session, asked;
@interface W : NSPanel @end
@implementation W
- (void)cancelOperation:(id)s { asked++; }
@end
@interface A : NSApplication { @public int n; } @end
@implementation A
- (void)cancelOperation:(id)s { n++; }
@end
int main(void) { @autoreleasepool {
    A *app = (A *)[A sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    for (int kind = 0; kind < 6; kind++) for (int key = 0; key < 3; key++) {
        Class c = kind < 2 ? NSWindow.class : kind < 4 ? NSPanel.class : W.class;
        NSWindow *w = [[c alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200) styleMask:NSWindowStyleMaskTitled | (kind % 2 ? NSWindowStyleMaskClosable : 0) backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
        if (key == 2) { NSTextField *t = [[NSTextField alloc] initWithFrame:NSMakeRect(10, 10, 100, 24)]; [w.contentView addSubview:t]; [w makeFirstResponder:t]; }
        int mine = ++session; __block int step = 0; asked = 0; app->n = 0; __block BOOL stopped = NO;
        NSTimer *t = [NSTimer timerWithTimeInterval:.4 repeats:YES block:^(NSTimer *x) { if (mine != session) { [x invalidate]; return; } step++;
            if (step == 2) { NSString *ch = key == 1 ? @"." : @"\e"; [NSApp postEvent:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:key == 1 ? NSEventModifierFlagCommand : 0 timestamp:0 windowNumber:w.windowNumber context:nil characters:ch charactersIgnoringModifiers:ch isARepeat:NO keyCode:key == 1 ? 47 : 53] atStart:NO]; }
            if (step == 4) { stopped = YES; [NSApp stopModalWithCode:77]; } }];
        [NSRunLoop.mainRunLoop addTimer:t forMode:NSRunLoopCommonModes];
        NSInteger r = [NSApp runModalForWindow:w]; session++;
        printf("kind %d key %d: returned %ld by timer %d window asked %d app asked %d visible %d\n", kind, key, (long)r, stopped, asked, app->n, w.visible); [w orderOut:nil];
    }
    printf("PASS end\n"); } return 0; }
