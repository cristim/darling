#import <AppKit/AppKit.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define OUT(...) do { printf(__VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
#define TRY(label, ...) do { @try { __VA_ARGS__; } @catch (NSException *e_) { OUT("%s -> EXCEPTION %s | %s", label, [[e_ name] UTF8String], [[e_ reason] UTF8String]); } } while (0)
#define S(x) ([[NSString stringWithFormat:@"%@", (x)] UTF8String])

static void setup(void) {
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
    NSOperatingSystemVersion v = [[NSProcessInfo processInfo] operatingSystemVersion];
    OUT("macOS %ld.%ld.%ld (%s)", (long)v.majorVersion, (long)v.minorVersion, (long)v.patchVersion,
        [[[NSProcessInfo processInfo] operatingSystemVersionString] UTF8String]);
}
static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
// The title is the window's name in all output; keep titles unique.
static NSWindow *mk(NSString *title, NSString *ident) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable
        backing:NSBackingStoreBuffered defer:NO];
    [w setReleasedWhenClosed:NO];
    [w setTitle:title];
    if (ident) [w setTabbingIdentifier:ident];
    return w;
}
static NSString *nm(NSWindow *w) { return w ? [w title] : @"nil"; }
static NSString *nms(NSArray *a) {
    if (!a) return @"nil";
    NSMutableArray *r = [NSMutableArray array];
    for (NSWindow *w in a) [r addObject:nm(w)];
    return [NSString stringWithFormat:@"[%@]", [r componentsJoinedByString:@","]];
}
static NSMutableArray *gl;
static NSString *gid(id g) {   // stable group names: G0, G1, ...
    if (!g) return @"nil";
    if (!gl) gl = [NSMutableArray array];
    NSUInteger i = [gl indexOfObjectIdenticalTo:g];
    if (i == NSNotFound) { [gl addObject:g]; i = [gl count] - 1; }
    return [NSString stringWithFormat:@"G%lu", (unsigned long)i];
}
static NSString *wst(NSWindow *w) {
    return [NSString stringWithFormat:@"%@: group=%@ tabbedWindows=%@ selected=%@ visible=%d", nm(w), gid([w tabGroup]),
        nms([w tabbedWindows]), nm([[w tabGroup] selectedWindow]), [w isVisible]];
}
static NSString *gst(NSWindowTabGroup *g) {
    if (!g) return @"nil group";
    return [NSString stringWithFormat:@"%@ windows=%@ selected=%@ tabBarVisible=%d overview=%d identifier=%@", gid(g),
        nms([g windows]), nm([g selectedWindow]), [g isTabBarVisible], [g isOverviewVisible], [g identifier]];
}
static NSString *kv(id o, NSString *k) {
    @try { return [NSString stringWithFormat:@"%@", [o valueForKey:k]]; }
    @catch (NSException *e) { return [NSString stringWithFormat:@"EXC(%@)", [e name]]; }
}
