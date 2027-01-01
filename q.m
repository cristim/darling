// Which value a pop-up shows after a content change, with a selection binding on the button and one on the cell
// to two models.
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

// what is shown and what the models hold, the writes and announcements since the last call
static void report(NSPopUpButton *button, int binding, Model *forButton, Model *forCell, Watcher *watcher) {
    spin();
    printf(" | %ld %ld %d %d %d %d %d", (long) [button indexOfSelectedItem], (long) [button numberOfItems],
           itemOf(binding, forButton), itemOf(binding, forCell), forButton.writes, forCell.writes, watcher->announced);
    forButton.writes = forCell.writes = 0;
    watcher->announced = 0;
}

// order: 0 the button bound first, 1 the cell first. content: 0 on both, each from its own model; 1 on the button
// only; 2 on the cell only. changed: whose array changes, 0 the button's model, 1 the cell's.
static void run(Watcher *watcher, int binding, int order, int content, int changed) {
    NSString *names[] = { NSSelectedIndexBinding, NSSelectedTagBinding, NSSelectedObjectBinding,
                          NSSelectedValueBinding };
    NSString *keys[] = { @"selectedIndex", @"selectedTag", @"selectedObject", @"selectedValue" };
    NSPopUpButton *button = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(20, 100, 200, 26) pullsDown: NO];
    Model *forButton = makeModel(binding, 0), *forCell = makeModel(binding, 1);

    [[window contentView] addSubview: button];
    watcher->announced = 0;
    [button addObserver: watcher forKeyPath: keys[binding] options: 0 context: NULL];
    printf("R %d %d %d %d", binding, order, content, changed);
    for (int step = 0; step < 2; step++) {
        BOOL cell = step != order;
        id holder = cell ? (id) [button cell] : (id) button;
        Model *model = cell ? forCell : forButton;

        if (content == 0 || content == (cell ? 2 : 1))
            [holder bind: NSContentBinding toObject: model withKeyPath: @"things" options: nil];
        [holder bind: names[binding] toObject: model withKeyPath: @"chosen" options: nil];
    }
    report(button, binding, forButton, forCell, watcher);
    (changed ? forCell : forButton).things = @[ @"Alpha", @"Beta", @"Gamma", @"Delta" ];
    report(button, binding, forButton, forCell, watcher);
    printf("\n");
    fflush(stdout);
    [button removeObserver: watcher forKeyPath: keys[binding]];
    for (id holder in @[ [button cell], button ]) {
        [holder unbind: names[binding]];
        [holder unbind: NSContentBinding];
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

        Watcher *watcher = [Watcher new];

        for (int binding = 0; binding < 4; binding++)
            for (int order = 0; order < 2; order++)
                for (int content = 0; content < 3; content++)
                    for (int changed = content == 2; changed < (content == 1 ? 1 : 2); changed++)
                        @autoreleasepool {
                            @try {
                                run(watcher, binding, order, content, changed);
                            } @catch (id raised) { // the other combinations still answer
                                printf(" | raised\n");
                                fflush(stdout);
                            }
                        }
        printf("step: done\n");
    }
    return 0;
}
