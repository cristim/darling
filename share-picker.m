// What does a sharing picker tell its delegate when it is closed, cancelled or used? Public AppKit only; prints
// booleans, counts and our own words. Every case runs in its own process with a time limit.
//
// Build: clang -fobjc-arc -framework AppKit -framework CoreGraphics share-picker.m -o share-picker
//
// Codes in "order": A = asked for the services, S = didChooseSharingService with our service, N = with nil,
// O = with another service, F = asked for the service's delegate, H = our service's handler, W = willShareItems,
// D = didShareItems, X = our dismissal (close or Escape), P = our performActionForItemAtIndex.
#import <AppKit/AppKit.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static const char *caseName;
static NSMutableString *order;

// Every event is flushed at once, so that a case that hangs still says how far it came.
static void note(NSString *code) {
    [order appendString:code];
    printf("CASE %s : event=%s\n", caseName, code.UTF8String);
    fflush(stdout);
}

@interface Probe : NSObject <NSSharingServicePickerDelegate, NSSharingServiceDelegate>
@property(strong) NSSharingService *service;
@property BOOL offersService;
@end
@implementation Probe
- (NSArray<NSSharingService *> *)sharingServicePicker:(NSSharingServicePicker *)picker
                              sharingServicesForItems:(NSArray *)items
                              proposedSharingServices:(NSArray<NSSharingService *> *)proposed {
    note(@"A");
    return self.offersService ? @[ self.service ] : @[];
}
- (id<NSSharingServiceDelegate>)sharingServicePicker:(NSSharingServicePicker *)picker
                           delegateForSharingService:(NSSharingService *)service {
    note(@"F");
    return self;
}
- (void)sharingServicePicker:(NSSharingServicePicker *)picker didChooseSharingService:(NSSharingService *)service {
    note(service == nil ? @"N" : (service == self.service ? @"S" : @"O"));
}
- (void)sharingService:(NSSharingService *)service willShareItems:(NSArray *)items {
    note(@"W");
}
- (void)sharingService:(NSSharingService *)service didShareItems:(NSArray *)items {
    note(@"D");
}
@end

// Windows of this process on screen, also those that are not in -[NSApp windows].
static int windowsOnScreen(void) {
    NSArray *all = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID));
    int count = 0;
    for (NSDictionary *info in all)
        if ([info[(id)kCGWindowOwnerPID] intValue] == getpid())
            count++;
    return count;
}

static int countOf(unichar code) {
    int count = 0;
    for (NSUInteger i = 0; i < order.length; i++)
        if ([order characterAtIndex:i] == code)
            count++;
    return count;
}

static void report(BOOL up, int before) {
    printf("CASE %s = up=%d stillUp=%d order=%s didChoose=%d nilService=%d handler=%d\n", caseName, up,
           windowsOnScreen() > before, order.UTF8String, countOf('S') + countOf('N') + countOf('O'), countOf('N'),
           countOf('H'));
    fflush(stdout);
}

static void after(double seconds, void (^block)(void)) {
    NSTimer *timer = [NSTimer timerWithTimeInterval:seconds repeats:NO block:^(NSTimer *t) { block(); }];
    // common modes: also while a menu is being tracked
    [[NSRunLoop currentRunLoop] addTimer:timer forMode:NSRunLoopCommonModes];
}

static void escape(NSWindow *host) {
    NSWindow *target = NSApp.keyWindow ?: host;
    NSString *character = [NSString stringWithFormat:@"%c", 27];
    for (NSEventType type = NSEventTypeKeyDown; type <= NSEventTypeKeyUp; type++)
        [NSApp postEvent:[NSEvent keyEventWithType:type location:NSZeroPoint modifierFlags:0
                                         timestamp:NSProcessInfo.processInfo.systemUptime
                                      windowNumber:target.windowNumber context:nil characters:character
                       charactersIgnoringModifiers:character isARepeat:NO keyCode:53]
                 atStart:NO];
}

// "choose": the only public way to a picker's entry without synthesized clicks is the submenu, if there is one, of
// -standardShareMenuItem.
static void choose(NSSharingServicePicker *picker, NSString *title) {
    if (@available(macOS 13.0, *)) {
        NSMenu *submenu = picker.standardShareMenuItem.submenu;
        [submenu update];
        NSInteger index = submenu ? [submenu indexOfItemWithTitle:title] : -1;
        printf("CASE %s : submenu=%d ourItem=%d\n", caseName, submenu != nil, index >= 0);
        fflush(stdout);
        if (index >= 0) {
            note(@"P");
            [submenu performActionForItemAtIndex:index];
        }
    }
}

static void run(void) {
    // "what:services", see the list in main
    NSString *name = @(caseName);
    NSString *what = [name componentsSeparatedByString:@":"][0];
    NSString *title = @"Probe service";

    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    [NSApp finishLaunching];
    NSWindow *host = [[NSWindow alloc] initWithContentRect:NSMakeRect(300, 300, 500, 400)
                                                styleMask:NSWindowStyleMaskTitled
                                                  backing:NSBackingStoreBuffered
                                                    defer:NO];
    [host makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];

    order = [NSMutableString string];
    Probe *probe = [Probe new];
    probe.offersService = [name hasSuffix:@":one"];
    probe.service = [[NSSharingService alloc] initWithTitle:title
                                                     image:[[NSImage alloc] initWithSize:NSMakeSize(16, 16)]
                                            alternateImage:nil
                                                   handler:^{ note(@"H"); }];
    NSSharingServicePicker *picker = [[NSSharingServicePicker alloc] initWithItems:@[ @"probe item" ]];
    picker.delegate = probe;

    __block BOOL up = NO;
    __block int before = 0;
    after(1.0, ^{
        before = windowsOnScreen();
        if ([what isEqualToString:@"choose"]) {
            choose(picker, title);
            return;
        }
        if ([what isEqualToString:@"closeUnshown"]) {
            [picker close];
            return;
        }
        [picker showRelativeToRect:NSMakeRect(200, 150, 60, 30) ofView:host.contentView preferredEdge:NSMinYEdge];
        printf("CASE %s : showReturned=1\n", caseName);
        fflush(stdout);
    });
    after(4.0, ^{
        up = windowsOnScreen() > before;
        if ([what isEqualToString:@"close"] || [what isEqualToString:@"closeTwice"]) {
            note(@"X");
            [picker close];
        } else if ([what isEqualToString:@"escape"]) {
            note(@"X");
            escape(host);
        }
    });
    if ([what isEqualToString:@"closeTwice"])
        after(5.0, ^{
            note(@"X");
            [picker close];
        });
    after(8.0, ^{
        report(up, before);
        _exit(0);
    });
    [NSApp run];
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc > 1) {
            caseName = argv[1];
            alarm(20);
            run();
            return 0;
        }
        // what:how many services the delegate offers
        static const char *cases[] = {
            // controls: nothing is shown
            "closeUnshown:one",
            // 1: -close once the picker is up
            "close:one",
            "closeTwice:one",
            // 2: Escape
            "escape:one",
            // 3: left alone, to see whether anything is sent without a dismissal
            "leave:one",
            // 4: an empty list from the delegate
            "close:none",
            "escape:none",
            // 5: a choice, against the handler
            "choose:one",
        };
        char path[4096];
        uint32_t size = sizeof path;
        if (_NSGetExecutablePath(path, &size) != 0)
            return 2;
        for (size_t i = 0; i < sizeof cases / sizeof cases[0]; i++) {
            char *arguments[] = {path, (char *)cases[i], NULL};
            pid_t child;
            int status = 0;
            fflush(stdout);
            if (posix_spawn(&child, path, NULL, NULL, arguments, environ) != 0 || waitpid(child, &status, 0) != child) {
                printf("CASE %s = notRun=1\n", cases[i]);
                continue;
            }
            // 14 is the alarm
            if (WIFSIGNALED(status))
                printf("\nCASE %s = signal=%d\n", cases[i], WTERMSIG(status));
        }
    }
    return 0;
}
