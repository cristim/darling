// The answer of alerts to Escape, Command-period and Command-D. Prints numbers and "has our key" booleans only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static int session; static BOOL stopped;
static void sendKey(int key) { NSString *ch = key == 1 ? @"." : key == 2 ? @"d" : @"\e"; NSWindow *w = NSApp.modalWindow; [NSApp postEvent:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:key ? NSEventModifierFlagCommand : 0 timestamp:0 windowNumber:w.windowNumber context:nil characters:ch charactersIgnoringModifiers:ch isARepeat:NO keyCode:key == 1 ? 47 : key == 2 ? 2 : 53] atStart:NO]; }
static void arm(int key) { int mine = ++session; stopped = NO; __block int step = 0; NSTimer *t = [NSTimer timerWithTimeInterval:.3 repeats:YES block:^(NSTimer *x) { if (mine != session) { [x invalidate]; return; } if (!NSApp.modalWindow.visible) return; step++; if (step == 3) sendKey(key); if (step == 6) { stopped = YES; [NSApp stopModalWithCode:77]; } }]; [NSRunLoop.mainRunLoop addTimer:t forMode:NSRunLoopCommonModes]; }
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    NSArray *sets = @[@[], @[@"zone"], @[@"zone", @"ztwo"], @[@"zone", @"Cancel"], @[@"zone", @"ztwo", @"Cancel"], @[@"Cancel", @"ztwo"], @[@"Cancel"], @[@"zone", @"cancel"], @[@"zone", @"Don't Save", @"Cancel"], @[@"zone", @"Don\u2019t Save", @"Cancel"]];
    for (int i = 0; i < (int)sets.count; i++) for (int key = 0; key < 3; key++) {
        NSAlert *a = [NSAlert new]; a.messageText = @"zmessage"; for (NSString *t in sets[i]) [a addButtonWithTitle:t];
        if (key == 0) { printf("alert %d keys:", i); [a layout]; for (NSButton *b in a.buttons) printf(" [return %d escape %d d %d mask %lx]", [b.keyEquivalent isEqualToString:@"\r"], [b.keyEquivalent isEqualToString:@"\e"], [b.keyEquivalent isEqualToString:@"d"], (unsigned long)b.keyEquivalentModifierMask); printf("\n"); }
        arm(key); NSInteger r = [a runModal]; session++; printf("alert %d key %d: %ld by timer %d\n", i, key, (long)r, stopped); }
    for (int i = 0; i < 5; i++) for (int key = 0; key < 2; key++) { arm(key);
        NSInteger r = NSRunAlertPanel(@"zt", @"zm", @"zone", i == 0 ? nil : i == 1 || i == 3 ? @"ztwo" : @"Cancel", i == 3 ? @"Cancel" : i == 4 ? @"zthree" : nil); session++; printf("panel %d key %d: %ld by timer %d\n", i, key, (long)r, stopped); }
    printf("PASS end\n"); } return 0; }
