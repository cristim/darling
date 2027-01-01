// What is written, and announced, through pop-up selection bindings held by the button, by the cell or by both.
// Public AppKit only. Prints numbers only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <unistd.h>

@interface Model : NSObject
@property(strong) NSArray *things;
@property(nonatomic, strong) id chosen;
@property int writes;
@end
@implementation Model
- (void) setChosen: (id) chosen {
    _writes++;
    _chosen = chosen;
}
@end

static NSWindow *window;
static int opened;
static BOOL postKeys;
static NSMenu *openMenu;
static unichar arrow; // the arrow to post before Return
static int arrows;

static void postKey(unichar c, unsigned short code) {
    NSString *s = [NSString stringWithCharacters: &c length: 1];

    [NSApp postEvent: [NSEvent keyEventWithType: NSEventTypeKeyDown location: NSZeroPoint modifierFlags: 0
                                      timestamp: [[NSProcessInfo processInfo] systemUptime]
                                   windowNumber: [window windowNumber] context: nil characters: s
                    charactersIgnoringModifiers: s isARepeat: NO keyCode: code] atStart: NO];
}

@interface Watcher : NSObject {
    @public
    int announced;
}
@end
@implementation Watcher
- (void) menuOpened: (NSNotification *) note {
    opened++;
    if (!postKeys)
        return;
    for (int i = 0; i < arrows; i++)
        postKey(arrow, arrow == NSUpArrowFunctionKey ? 126 : 125);
    postKey('\r', 36);
}
- (void) giveUp: (NSTimer *) timer {
    [openMenu cancelTracking];
}
- (void) observeValueForKeyPath: (NSString *) path ofObject: (id) object change: (NSDictionary *) change
                        context: (void *) context {
    announced++;
}
@end

static id valueFor(int binding, NSInteger item) {
    return binding < 2 ? @(item) : @[ @"Alpha", @"Beta", @"Gamma" ][item];
}

// the item a model's value stands for, -1 when it is none of them
static int itemOf(int binding, Model *model) {
    for (int i = 0; i < 3; i++)
        if ([model.chosen isEqual: valueFor(binding, i)])
            return i;
    return -1;
}

static void spin(void) {
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.1]];
}

static Model *makeModel(int binding, NSInteger item) {
    Model *model = [Model new];

    model.things = @[ @"Alpha", @"Beta", @"Gamma" ];
    model.chosen = valueFor(binding, item);
    model.writes = 0;
    return model;
}

static void bindTo(id holder, NSString *binding, Model *model) {
    [holder bind: NSContentBinding toObject: model withKeyPath: @"things" options: nil];
    [holder bind: binding toObject: model withKeyPath: @"chosen" options: nil];
}

// what has happened since the last call: writes to the first and second model, announcements, then where things stand
static void report(NSPopUpButton *button, int binding, Model *first, Model *second, Watcher *watcher) {
    spin();
    printf(" | %d %d %d %ld %d %d", first.writes, second.writes, watcher->announced,
           (long) [button indexOfSelectedItem], itemOf(binding, first), itemOf(binding, second));
    first.writes = second.writes = 0;
    watcher->announced = 0;
}

// holder: 0 button, 1 cell, 2 both on one model, 3 both on two models.
// method: 1 -performActionForItemAtIndex:, 2 -accessibilityPerformPress of the item, 3 the menu opened and given keys.
static void run(Watcher *watcher, int binding, int holder, int observe, int method) {
    NSString *names[] = { NSSelectedIndexBinding, NSSelectedTagBinding, NSSelectedObjectBinding,
                          NSSelectedValueBinding };
    NSString *keys[] = { @"selectedIndex", @"selectedTag", @"selectedObject", @"selectedValue" };
    NSPopUpButton *button = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(20, 100, 200, 26) pullsDown: NO];
    Model *first = makeModel(binding, holder == 3 ? 0 : 1);
    Model *second = holder == 3 ? makeModel(binding, 1) : [Model new];
    Model *cells = holder == 3 ? second : first;

    [[window contentView] addSubview: button];
    watcher->announced = 0;
    if (observe)
        [button addObserver: watcher forKeyPath: keys[binding] options: 0 context: NULL];
    printf("R %d %d %d %d", binding, holder, observe, method);
    if (holder != 1)
        bindTo(button, names[binding], first);
    if (holder != 0)
        bindTo([button cell], names[binding], cells);
    report(button, binding, first, second, watcher); // after binding

    cells.chosen = valueFor(binding, 2);
    cells.writes--; // the change itself
    report(button, binding, first, second, watcher); // after a change by code

    int pressed = -1;

    opened = 0;
    if (method == 1) {
        [[button menu] performActionForItemAtIndex: 1];
    } else if (method == 2) {
        pressed = [[button itemAtIndex: 1] accessibilityPerformPress];
    } else {
        NSInteger from = [button indexOfSelectedItem];
        NSTimer *timer = [NSTimer timerWithTimeInterval: 2 target: watcher selector: @selector(giveUp:)
                                               userInfo: nil repeats: NO];

        arrow = from > 1 ? NSUpArrowFunctionKey : NSDownArrowFunctionKey;
        arrows = (int) labs(from - 1);
        openMenu = [button menu];
        postKeys = YES;
        [[NSRunLoop currentRunLoop] addTimer: timer forMode: NSRunLoopCommonModes];
        [button performClick: nil];
        [timer invalidate];
        postKeys = NO;
        openMenu = nil;
    }
    report(button, binding, first, second, watcher); // after the choice
    printf(" | %d %d %s\n", opened, pressed,
           holder != 3 ? "-" : [first.chosen isEqual: second.chosen] ? "equal" : "notequal");
    fflush(stdout);
    if (observe)
        [button removeObserver: watcher forKeyPath: keys[binding]];
    if (holder != 0) {
        [[button cell] unbind: names[binding]];
        [[button cell] unbind: NSContentBinding];
    }
    if (holder != 1) {
        [button unbind: names[binding]];
        [button unbind: NSContentBinding];
    }
    [button removeFromSuperview];
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        alarm(150);
        window = [[NSWindow alloc] initWithContentRect: NSMakeRect(300, 300, 300, 200) styleMask: NSWindowStyleMaskTitled
                                               backing: NSBackingStoreBuffered defer: NO];
        [window makeKeyAndOrderFront: nil];
        [NSApp activateIgnoringOtherApps: YES];

        Watcher *watcher = [Watcher new];

        [[NSNotificationCenter defaultCenter] addObserver: watcher selector: @selector(menuOpened:)
                                                     name: NSMenuDidBeginTrackingNotification object: nil];
        // control: the observer does hear of the button's keys when they are announced
        for (NSString *key in @[ @"selectedIndex", @"selectedTag", @"selectedObject", @"selectedValue" ]) {
            NSPopUpButton *button = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(20, 100, 200, 26) pullsDown: NO];

            watcher->announced = 0;
            [button addObserver: watcher forKeyPath: key options: 0 context: NULL];
            [button willChangeValueForKey: key];
            [button didChangeValueForKey: key];
            printf("step: control %d\n", watcher->announced);
            [button removeObserver: watcher forKeyPath: key];
        }
        watcher->announced = 0;
        for (int method = 1; method <= 3; method++)
            for (int binding = 0; binding < 4; binding++)
                for (int holder = 0; holder < 4; holder++)
                    for (int observe = 0; observe < 2; observe++)
                        @autoreleasepool {
                            @try {
                                run(watcher, binding, holder, observe, method);
                            } @catch (id raised) { // the other combinations still answer
                                printf(" | raised\n");
                                fflush(stdout);
                            }
                        }
        printf("step: done\n");
    }
    return 0;
}
