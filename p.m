// What a choice in a pop-up writes through selection bindings: with a one-way transformer, for a cell that is not the
// one of the view it is shown in, and after a model setter raised. Public AppKit only. Prints numbers only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <unistd.h>

static int reversed;

@interface OneWay : NSValueTransformer
@end
@implementation OneWay
+ (BOOL) allowsReverseTransformation { return NO; }
- (id) transformedValue: (id) value { return value; }
- (id) reverseTransformedValue: (id) value { reversed++; return value; }
@end

@interface Model : NSObject
@property(strong) NSArray *things;
@property(nonatomic, strong) id chosen;
@property int writes;
@property BOOL raises;
@end
@implementation Model
- (void) setChosen: (id) chosen {
    _writes++;
    if (_raises) {
        _raises = NO;
        [NSException raise: @"ProbeRefused" format: @"refused"];
    }
    _chosen = chosen;
}
@end

static NSWindow *window;
static int opened, arrows;
static unichar arrow;
static NSMenu *openMenu;

static void postKey(unichar c, unsigned short code) {
    NSString *s = [NSString stringWithCharacters: &c length: 1];

    [NSApp postEvent: [NSEvent keyEventWithType: NSEventTypeKeyDown location: NSZeroPoint modifierFlags: 0
                                      timestamp: [[NSProcessInfo processInfo] systemUptime]
                                   windowNumber: [window windowNumber] context: nil characters: s
                    charactersIgnoringModifiers: s isARepeat: NO keyCode: code] atStart: NO];
}

@interface Watcher : NSObject
@end
@implementation Watcher
- (void) menuOpened: (NSNotification *) note {
    opened++;
    openMenu = [note object];
    for (int i = 0; i < arrows; i++)
        postKey(arrow, arrow == NSUpArrowFunctionKey ? 126 : 125);
    postKey('\r', 36);
}
- (void) giveUp: (NSTimer *) timer { [openMenu cancelTracking]; }
@end

static Watcher *watcher;

static void spin(void) {
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.1]];
}

// Opens the menu with show and chooses the item one arrow away. Returns whether something was raised out of it.
static int choose(BOOL up, void (^show)(void)) {
    NSTimer *timer = [NSTimer timerWithTimeInterval: 2 target: watcher selector: @selector(giveUp:)
                                           userInfo: nil repeats: NO];
    int raised = 0;

    opened = 0;
    arrows = 1;
    arrow = up ? NSUpArrowFunctionKey : NSDownArrowFunctionKey;
    [[NSRunLoop currentRunLoop] addTimer: timer forMode: NSRunLoopCommonModes];
    @try {
        show();
    } @catch (id ex) {
        raised = 1;
    }
    [timer invalidate];
    spin();
    return raised;
}

static Model *makeModel(id chosen) {
    Model *model = [Model new];

    model.things = @[ @"Alpha", @"Beta", @"Gamma" ];
    model.chosen = chosen;
    model.writes = 0;
    return model;
}

static NSPopUpButton *makeButton(void) {
    NSPopUpButton *button = [[NSPopUpButton alloc] initWithFrame: NSMakeRect(20, 100, 200, 26) pullsDown: NO];

    [[window contentView] addSubview: button];
    return button;
}

static void bindTo(id holder, NSString *binding, Model *model, NSDictionary *options) {
    [holder bind: NSContentBinding toObject: model withKeyPath: @"things" options: nil];
    [holder bind: binding toObject: model withKeyPath: @"chosen" options: options];
}

static int number(id value) {
    if ([value isKindOfClass: [NSNumber class]])
        return [value intValue];
    return value == nil ? -1 : (int) [@[ @"Alpha", @"Beta", @"Gamma" ] indexOfObject: value];
}

// A: holder 0 button, 1 cell; binding 0 selectedIndex, 1 selectedValue; oneway 0 none, 1 one-way transformer.
// prints: opened, selected index, writes, reverse calls, the model's item
static void oneWay(int holder, int binding, int oneway) {
    NSPopUpButton *button = makeButton();
    Model *model = makeModel(binding == 0 ? (id) @0 : (id) @"Alpha");
    id target = holder == 0 ? (id) button : (id) [button cell];

    bindTo(target, binding == 0 ? NSSelectedIndexBinding : NSSelectedValueBinding, model,
           oneway ? @{ NSValueTransformerBindingOption : [OneWay new] } : nil);
    spin();
    model.writes = 0;
    reversed = 0;
    choose(NO, ^{ [button performClick: nil]; });
    printf("R A %d %d %d | %d %ld %d %d %d\n", holder, binding, oneway, opened, (long) [button indexOfSelectedItem],
           model.writes, reversed, number(model.chosen));
    [button removeFromSuperview];
}

static NSPopUpButtonCell *makeCell(void) {
    NSPopUpButtonCell *cell = [[NSPopUpButtonCell alloc] initTextCell: @"" pullsDown: NO];

    [cell addItemsWithTitles: @[ @"One", @"Two", @"Three" ]];
    [cell selectItemAtIndex: 0];
    return cell;
}

static void foreign(void) {
    NSView *plain = [[NSView alloc] initWithFrame: NSMakeRect(20, 20, 200, 26)];
    [[window contentView] addSubview: plain];

    // B1: a cell without a control, bound, shown in a plain view. opened, cell's index, writes, model
    NSPopUpButtonCell *cell = [[NSPopUpButtonCell alloc] initTextCell: @"" pullsDown: NO];
    Model *model = makeModel(@0);
    bindTo(cell, NSSelectedIndexBinding, model, nil);
    spin();
    model.writes = 0;
    choose(NO, ^{ [cell performClickWithFrame: [plain bounds] inView: plain]; });
    printf("R B 1 | %d %ld %d %d\n", opened, (long) [cell indexOfSelectedItem], model.writes, number(model.chosen));

    // B2: a button's own cell, bound, shown in a plain view
    NSPopUpButton *button = makeButton();
    model = makeModel(@0);
    bindTo([button cell], NSSelectedIndexBinding, model, nil);
    spin();
    model.writes = 0;
    choose(NO, ^{ [[button cell] performClickWithFrame: [plain bounds] inView: plain]; });
    printf("R B 2 | %d %ld %d %d\n", opened, (long) [button indexOfSelectedItem], model.writes, number(model.chosen));
    [button removeFromSuperview];

    // B3, B4: another cell shown in a button whose cell holds the binding; code selected item 2 there (3) or not (4).
    // opened, button's index, other cell's index, writes, model
    for (int selected = 1; selected >= 0; selected--) {
        button = makeButton();
        model = makeModel(@0);
        bindTo([button cell], NSSelectedIndexBinding, model, nil);
        if (selected)
            [button selectItemAtIndex: 2];
        spin();
        model.writes = 0;
        NSPopUpButtonCell *other = makeCell();
        choose(NO, ^{ [other performClickWithFrame: [button bounds] inView: button]; });
        printf("R B %d | %d %ld %ld %d %d\n", selected ? 3 : 4, opened, (long) [button indexOfSelectedItem],
               (long) [other indexOfSelectedItem], model.writes, number(model.chosen));
        [button removeFromSuperview];
    }
    [plain removeFromSuperview];
}

// C: a choice whose write raises, then a change of the model, then another choice.
// prints: opened, raised, writes, index | index after the model changed to item 2 | opened, writes, model
static void afterRaise(int holder) {
    NSPopUpButton *button = makeButton();
    Model *model = makeModel(@0);

    bindTo(holder == 0 ? (id) button : (id) [button cell], NSSelectedIndexBinding, model, nil);
    spin();
    model.writes = 0;
    model.raises = YES;
    int raised = choose(NO, ^{ [button performClick: nil]; });
    printf("R C %d | %d %d %d %ld", holder, opened, raised, model.writes, (long) [button indexOfSelectedItem]);
    model.raises = NO;
    model.chosen = @2;
    spin();
    printf(" | %ld", (long) [button indexOfSelectedItem]);
    model.writes = 0;
    choose(YES, ^{ [button performClick: nil]; });
    printf(" | %d %d %d\n", opened, model.writes, number(model.chosen));
    [button removeFromSuperview];
}

int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        alarm(150);
        window = [[NSWindow alloc] initWithContentRect: NSMakeRect(300, 300, 300, 200) styleMask: NSWindowStyleMaskTitled
                                               backing: NSBackingStoreBuffered defer: NO];
        [window makeKeyAndOrderFront: nil];
        watcher = [Watcher new];
        [[NSNotificationCenter defaultCenter] addObserver: watcher selector: @selector(menuOpened:)
                                                     name: NSMenuDidBeginTrackingNotification object: nil];
        for (int holder = 0; holder < 2; holder++)
            for (int binding = 0; binding < 2; binding++)
                for (int oneway = 0; oneway < 2; oneway++)
                    @autoreleasepool {
                        @try { oneWay(holder, binding, oneway); }
                        @catch (id ex) { printf("R A %d %d %d | raised\n", holder, binding, oneway); }
                    }
        @try { foreign(); } @catch (id ex) { printf("R B | raised\n"); }
        for (int holder = 0; holder < 2; holder++)
            @try { afterRaise(holder); } @catch (id ex) { printf("R C %d | raised\n", holder); }
        printf("step: done\n");
    }
    return 0;
}
