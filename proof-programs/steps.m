// Finds the step at which showing a window hangs on a hosted Mac. steps <variant>
#import "tabs-common.h"
#include <time.h>
static double t0; static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec / 1e9; }
#undef OUT
#define OUT(...) do { printf("%6.2f ", now() - t0); printf(__VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
int main(int argc, char **argv) { @autoreleasepool {
    const char *v = argv[1]; t0 = now();
#define HAS(c) (strchr(v, c) != NULL)
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:HAS('r') ? NSApplicationActivationPolicyRegular : NSApplicationActivationPolicyAccessory];
    if (HAS('f')) [NSApp finishLaunching];
    if (HAS('n')) [NSWindow setAllowsAutomaticWindowTabbing:NO];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | (HAS('z') ? NSWindowStyleMaskResizable : 0) backing:NSBackingStoreBuffered defer:NO];
    [w setReleasedWhenClosed:NO]; [w setTitle:@"A"];
    if (HAS('i')) [w setTabbingIdentifier:@"Docs"];
    OUT("%s made", v);
    if (!HAS('h')) { [w orderFront:nil]; OUT("%s ordered front", v); }
    if (HAS('s')) { spin(0.35); OUT("%s spun", v); }
    OUT("%s visible=%d key=%d mini=%d", v, [w isVisible], [w isKeyWindow], [w isMiniaturized]);
    OUT("%s frame=%s", v, S(NSStringFromRect([w frame])));
    NSWindowTabGroup *g = [w tabGroup]; OUT("%s group=%d", v, g != nil);
    OUT("%s windows=%lu", v, (unsigned long)[[g windows] count]);
    OUT("%s selected=%d", v, [g selectedWindow] == w);
    OUT("%s tabBarVisible=%d", v, [g isTabBarVisible]);
    OUT("%s overview=%d", v, [g isOverviewVisible]);
    OUT("%s tabbedWindows=%lu", v, (unsigned long)[[w tabbedWindows] count]);
    NSWindow *b = mk(@"B", @"Docs"); [w addTabbedWindow:b ordered:NSWindowAbove]; OUT("%s added", v);
    if (HAS('s')) { spin(0.35); OUT("%s spun again", v); }
    OUT("%s DONE bar=%d windows=%lu", v, [[w tabGroup] isTabBarVisible], (unsigned long)[[w tabbedWindows] count]);
}}
