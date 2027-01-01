// How do pull-down buttons and context menus behave when the program drives them itself? Public AppKit only; prints
// numbers and our own words. Every case runs in its own process, so a hang loses one line and not the rest.
#import <AppKit/AppKit.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static const char *caseName;
static NSMutableArray *order;
static int firstHighlight = -1, actionTag = -1, needsUpdates, validations, enabledWhileOpen = -1;
static int begins, ends, opens, closes, watchdog, leftDowns, rightDowns;
static NSWindow *window;
static NSMenu *menu;
static NSPopUpButton *popup;
static NSMenuItem *refused;

static BOOL has(const char *part) { return strstr(caseName, part) != NULL; }
static BOOL isOpen(void) { return begins > ends || opens > closes; }

static void after(double seconds, NSString *mode, void (^block)(void)) {
    NSTimer *t = [NSTimer timerWithTimeInterval:seconds repeats:NO block:^(NSTimer *x) { block(); }];
    [[NSRunLoop currentRunLoop] addTimer:t forMode:mode];
}

static void postKey(unsigned short code, unichar c, NSEventModifierFlags flags) {
    NSString *s = [NSString stringWithCharacters:&c length:1];
    for (int up = 0; up < 2; up++)
        [NSApp postEvent:[NSEvent keyEventWithType:up ? NSEventTypeKeyUp : NSEventTypeKeyDown location:NSZeroPoint
            modifierFlags:flags timestamp:[NSProcessInfo processInfo].systemUptime windowNumber:window.windowNumber
            context:nil characters:s charactersIgnoringModifiers:s isARepeat:NO keyCode:code] atStart:NO];
}

static NSEvent *mouseDown(NSView *view, NSEventType type) {
    NSPoint p = [view convertPoint:NSMakePoint(NSMidX(view.bounds), NSMidY(view.bounds)) toView:nil];
    return [NSEvent mouseEventWithType:type location:p modifierFlags:0
        timestamp:[NSProcessInfo processInfo].systemUptime windowNumber:window.windowNumber context:nil
        eventNumber:1 clickCount:1 pressure:1];
}

@interface Probe : NSObject <NSMenuDelegate, NSMenuItemValidation> @end
@implementation Probe
- (void)picked:(id)sender { actionTag = [sender isKindOfClass:[NSMenuItem class]] ? (int)[sender tag] : -2; }
- (BOOL)validateMenuItem:(NSMenuItem *)item {
    if (item != refused) return YES;
    validations++;
    return NO;
}
- (void)menu:(NSMenu *)m willHighlightItem:(NSMenuItem *)item {
    if (item && firstHighlight == -1) firstHighlight = (int)item.tag;
}
- (void)menuNeedsUpdate:(NSMenu *)m {
    needsUpdates++;
    [order addObject:@"needsUpdate"];
    if (has("fill") && m.numberOfItems == 0)
        [m addItemWithTitle:@"filled" action:@selector(picked:) keyEquivalent:@""].target = self;
    if (has("cancel-update")) [m cancelTracking];
}
- (void)menuWillOpen:(NSMenu *)m {
    opens++;
    [order addObject:@"menuWillOpen"];
    if (has("cancel-willopen")) [m cancelTracking];
}
- (void)menuDidClose:(NSMenu *)m { closes++; [order addObject:@"menuDidClose"]; }
- (void)began:(NSNotification *)n { begins++; [order addObject:@"beginTracking"]; }
- (void)ended:(NSNotification *)n { ends++; [order addObject:@"endTracking"]; }
@end

static Probe *probe;

@interface TargetView : NSView @end
@implementation TargetView
- (void)willOpenMenu:(NSMenu *)m withEvent:(NSEvent *)e {
    [order addObject:@"viewWillOpen"];
    if (has("added-refused") && !refused) {
        refused = [m addItemWithTitle:@"refused" action:@selector(picked:) keyEquivalent:@""];
        refused.target = probe;
    }
}
- (void)didCloseMenu:(NSMenu *)m withEvent:(NSEvent *)e { [order addObject:@"viewDidClose"]; }
- (void)mouseDown:(NSEvent *)e { leftDowns++; [super mouseDown:e]; }
- (void)rightMouseDown:(NSEvent *)e { rightDowns++; [super rightMouseDown:e]; }
@end

static void report(void) {
    int active = NSApp.isActive;
    if (has("control-mouse"))
        printf("CASE %s = left=%d right=%d active=%d\n", caseName, leftDowns, rightDowns, active);
    else if (has("control-keys"))
        printf("CASE %s = highlight=%d action=%d watchdog=%d active=%d\n", caseName, firstHighlight, actionTag,
               watchdog, active);
    else if (has("popup"))
        printf("CASE %s = highlight=%d action=%d index=%ld opened=%d watchdog=%d stillOpen=%d active=%d\n", caseName,
               firstHighlight, actionTag, (long)popup.indexOfSelectedItem, opens, watchdog, isOpen(), active);
    else
        printf("CASE %s = order=%s needsUpdate=%d enabled=%d validated=%d watchdog=%d stillOpen=%d active=%d\n",
               caseName, order.count ? [order componentsJoinedByString:@">"].UTF8String : "none", needsUpdates,
               enabledWhileOpen, validations, watchdog, isOpen(), active);
    exit(0);
}

static void start(void) {
    TargetView *view = [[TargetView alloc] initWithFrame:NSMakeRect(40, 40, 200, 100)];
    [window.contentView addSubview:view];
    BOOL byMouse = has("mousedown");

    if (has("control-mouse")) {
        [NSApp postEvent:mouseDown(view, NSEventTypeLeftMouseDown) atStart:NO];
        [NSApp postEvent:mouseDown(view, NSEventTypeRightMouseDown) atStart:NO];
        after(2.0, NSDefaultRunLoopMode, ^{ report(); });
        return;
    }

    if (has("popup")) {
        popup = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(80, 180, 160, 30) pullsDown:YES];
        [window.contentView addSubview:popup];
        menu = popup.menu;
        for (int i = 0; i < 3; i++) {
            [popup addItemWithTitle:[NSString stringWithFormat:@"item %d", i]];
            NSMenuItem *item = [popup itemAtIndex:i];
            item.tag = i;
            item.target = probe;
            item.action = @selector(picked:);
        }
        if (has("hidden0")) [popup itemAtIndex:0].hidden = YES;
        NSPopUpButtonCell *cell = popup.cell;
        if (has("ownitem") || has("noitem")) cell.usesItemFromMenu = NO;
        if (has("ownitem"))
            cell.menuItem = [[NSMenuItem alloc] initWithTitle:@"own" action:NULL keyEquivalent:@""];
    } else {
        menu = [[NSMenu alloc] initWithTitle:@"context"];
        if (has("control-keys") || has("added-refused") || has("cancel")) {
            NSMenuItem *item = [menu addItemWithTitle:@"one" action:@selector(picked:) keyEquivalent:@""];
            item.target = probe;
            item.tag = 7;
        }
        view.menu = menu;
    }
    menu.delegate = probe;
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:probe selector:@selector(began:) name:NSMenuDidBeginTrackingNotification object:menu];
    [center addObserver:probe selector:@selector(ended:) name:NSMenuDidEndTrackingNotification object:menu];

    if (has("popup") || has("control-keys")) {
        after(1.0, NSRunLoopCommonModes, ^{ postKey(125, NSDownArrowFunctionKey, NSEventModifierFlagFunction); });
        after(1.6, NSRunLoopCommonModes, ^{ postKey(36, '\r', 0); });
    } else {
        after(1.0, NSRunLoopCommonModes, ^{ if (refused && isOpen()) enabledWhileOpen = refused.isEnabled; });
        after(1.6, NSRunLoopCommonModes, ^{ if (isOpen()) postKey(53, 27, 0); });
    }
    after(3.0, NSRunLoopCommonModes, ^{
        if (isOpen()) { watchdog = 1; [menu cancelTracking]; }
    });
    after(3.5, NSRunLoopCommonModes, ^{
        if (isOpen()) { watchdog = 2; postKey(53, 27, 0); [menu cancelTrackingWithoutAnimation]; }
    });
    // Default mode only, so that it does not fire inside a tracking loop; the second one reports a stuck menu.
    after(4.5, NSDefaultRunLoopMode, ^{ report(); });
    after(8.0, NSRunLoopCommonModes, ^{ report(); });

    if (byMouse) {
        NSView *target = has("popup") ? (NSView *)popup : view;
        [NSApp postEvent:mouseDown(target, has("popup") ? NSEventTypeLeftMouseDown : NSEventTypeRightMouseDown)
                 atStart:NO];
    } else if (has("popup")) {
        [popup performClick:nil];
    } else {
        [NSMenu popUpContextMenu:menu withEvent:mouseDown(view, NSEventTypeRightMouseDown) forView:view];
    }
}

static int runCase(void) {
    alarm(20);
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    order = [NSMutableArray array];
    probe = [Probe new];
    window = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 300, 320, 240)
        styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    [window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
    // Keeps the real pointer off the menus, where it would change the highlighted item.
    CGRect screen = CGDisplayBounds(CGMainDisplayID());
    CGWarpMouseCursorPosition(CGPointMake(CGRectGetMaxX(screen) - 2, CGRectGetMaxY(screen) - 2));
    after(1.0, NSDefaultRunLoopMode, ^{ start(); });
    [NSApp run];
    return 1;
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        if (argc > 1) {
            caseName = argv[1];
            return runCase();
        }
        NSMutableArray *cases = [NSMutableArray arrayWithObjects:@"control-mouse", @"control-keys", nil];
        for (NSString *item in @[@"frommenu", @"ownitem", @"noitem"])
            for (NSString *hidden in @[@"shown", @"hidden0"])
                for (NSString *how in @[@"performclick", @"mousedown"])
                    [cases addObject:[NSString stringWithFormat:@"popup-%@-%@-%@", item, hidden, how]];
        for (NSString *kind in @[@"fill", @"empty", @"added-refused", @"cancel-update", @"cancel-willopen"])
            for (NSString *how in @[@"popupcontext", @"mousedown"])
                [cases addObject:[NSString stringWithFormat:@"context-%@-%@", kind, how]];

        char path[4096];
        uint32_t size = sizeof path;
        if (_NSGetExecutablePath(path, &size) != 0) return 1;
        for (NSString *name in cases) {
            char *args[] = { path, (char *)name.UTF8String, NULL };
            pid_t pid;
            int status = 0;
            if (posix_spawn(&pid, path, NULL, NULL, args, environ) != 0 || waitpid(pid, &status, 0) != pid)
                printf("CASE %s = not-run\n", name.UTF8String);
            else if (WIFSIGNALED(status))
                printf("CASE %s = killed signal=%d\n", name.UTF8String, WTERMSIG(status));
            else if (WEXITSTATUS(status) != 0)
                printf("CASE %s = failed rc=%d\n", name.UTF8String, WEXITSTATUS(status));
        }
        printf("DONE\n");
    }
    return 0;
}
