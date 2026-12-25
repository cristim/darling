// Does -[NSWindow tabGroup] return once the application runs? loop <variant>: r regular, a accessory, d after a delay, n no app loop
#import "tabs-common.h"
static const char *v;
static void body(void) {
    NSWindow *w = mk(@"A", @"Docs"), *b = mk(@"B", @"Docs");
    if (!strchr(v, 'h')) [w orderFront:nil];
    OUT("%s before group", v);
    NSWindowTabGroup *g = [w tabGroup]; OUT("%s group=%d", v, g != nil);
    [w addTabbedWindow:b ordered:NSWindowAbove];
    OUT("%s DONE bar=%d windows=%lu", v, [[w tabGroup] isTabBarVisible], (unsigned long)[[w tabbedWindows] count]);
    exit(0);
}
int main(int argc, char **argv) { @autoreleasepool {
    v = argv[1]; setup();
    if (strchr(v, 'r')) [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    if (strchr(v, 'n')) body();
    [NSTimer scheduledTimerWithTimeInterval:strchr(v, 'd') ? 8 : 0.5 repeats:NO block:^(NSTimer *t) { body(); }];
    [NSApp run];
}}
