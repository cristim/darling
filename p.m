// Each case in its own process: a hidden button, and buttons that send cancelOperation: themselves.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <sys/wait.h>
#include <spawn.h>
extern char **environ;
static int clicks;
@interface T : NSObject @end
@implementation T - (void)hit:(id)s { clicks++; } @end
int main(int argc, char **argv) { @autoreleasepool {
    if (argc < 2) { for (int i = 0; i < 8; i++) { char n[4]; snprintf(n, 4, "%d", i); char *a[] = {argv[0], n, NULL}; pid_t p; int st; posix_spawn(&p, argv[0], NULL, NULL, a, environ); waitpid(p, &st, 0); printf("case %d: signal %d\n", i, WIFSIGNALED(st) ? WTERMSIG(st) : 0); fflush(stdout); } printf("PASS end\n"); return 0; }
    int k = atoi(argv[1]); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
    NSPanel *w = [[NSPanel alloc] initWithContentRect:NSMakeRect(100, 100, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
    NSView *box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 60)]; [w.contentView addSubview:box];
    NSButton *b = [NSButton buttonWithTitle:@"zcancel" target:[T new] action:@selector(hit:)]; static T *t; t = [T new]; b.target = t; b.keyEquivalent = @"\e"; [box addSubview:b]; [w makeKeyAndOrderFront:nil];
    int kind = k / 2; if (kind == 0) b.hidden = YES; if (kind == 1) box.hidden = YES; if (kind == 2) { b.target = nil; b.action = @selector(cancelOperation:); } if (kind == 3) { b.target = w; b.action = @selector(cancelOperation:); }
    if (k % 2) [NSApp sendEvent:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:w.windowNumber context:nil characters:@"\e" charactersIgnoringModifiers:@"\e" isARepeat:NO keyCode:53]]; else [w cancelOperation:nil];
    printf("kind %d %s: clicks %d\n", kind, k % 2 ? "key" : "direct", clicks); fflush(stdout); } return 0; }
