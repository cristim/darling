// Black-box probe of the accessory views of NSSplitViewItem (macOS 26). Public AppKit API only; prints values only.
// Build: clang -fobjc-arc -fobjc-exceptions -framework AppKit accessories.m -o accessories
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <unistd.h>

API_AVAILABLE(macos(26.0))
@interface Fixture : NSObject
@property NSWindow *window;
@property NSSplitViewController *split;
@property NSViewController *pane;
@property NSSplitViewItem *item;
- (void) settle;
- (NSString *) place: (NSView *) view; // y and height, in the split view controller's view
@end

@implementation Fixture
- (instancetype) init {
    self = [super init];
    _pane = [[NSViewController alloc] init];
    _pane.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 400, 400)];
    _item = [NSSplitViewItem splitViewItemWithViewController: _pane];
    _split = [[NSSplitViewController alloc] init];
    [_split addSplitViewItem: _item];
    _window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 400, 400) styleMask: NSWindowStyleMaskTitled
                                            backing: NSBackingStoreBuffered defer: NO];
    _window.releasedWhenClosed = NO;
    _window.contentViewController = _split;
    [_window setContentSize: NSMakeSize(400, 400)];
    [_window orderFront: nil];
    [self settle];
    return self;
}
- (void) settle {
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.2]];
    [_window.contentView layoutSubtreeIfNeeded];
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.1]];
}
- (NSString *) place: (NSView *) view {
    if (view.window == nil)
        return @"not in the window";
    NSRect r = [view convertRect: view.bounds toView: _split.view];
    return [NSString stringWithFormat: @"y=%g h=%g", r.origin.y, r.size.height];
}
@end

// A bar whose height comes from its frame.
API_AVAILABLE(macos(26.0))
static NSSplitViewItemAccessoryViewController *frameBar(CGFloat height) {
    NSSplitViewItemAccessoryViewController *bar = [[NSSplitViewItemAccessoryViewController alloc] init];
    bar.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 400, height)];
    return bar;
}

// Puts a view of a constrained height into the bar's view and returns that constraint.
static NSLayoutConstraint *fill(NSView *view, CGFloat height) {
    NSView *child = [[NSView alloc] initWithFrame: NSZeroRect];
    child.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview: child];
    NSLayoutConstraint *constraint = [child.heightAnchor constraintEqualToConstant: height];
    [NSLayoutConstraint activateConstraints: @[
        constraint,
        [child.leadingAnchor constraintEqualToAnchor: view.leadingAnchor],
        [child.trailingAnchor constraintEqualToAnchor: view.trailingAnchor],
        [child.topAnchor constraintEqualToAnchor: view.topAnchor],
        [child.bottomAnchor constraintEqualToAnchor: view.bottomAnchor]]];
    return constraint;
}

static void say(NSString *question, NSString *answer) {
    printf("%s: %s\n", question.UTF8String, answer.UTF8String);
}

// One line per question, also when it raises.
static void ask(NSString *question, NSString *(^answer)(void)) {
    @autoreleasepool {
        @try {
            say(question, answer());
        } @catch (NSException *exception) {
            say(question, [@"raised " stringByAppendingString: exception.name]);
        }
    }
}

API_AVAILABLE(macos(26.0))
static void probe(void) {
    ask(@"height, constraint-based, default autoresizing translation", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *bar = frameBar(0);
        fill(bar.view, 40);
        [f.item addTopAlignedAccessoryViewController: bar];
        [f settle];
        return [f place: bar.view];
    });
    ask(@"height, constraint-based, no autoresizing translation", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *bar = frameBar(0);
        bar.view.translatesAutoresizingMaskIntoConstraints = NO;
        fill(bar.view, 40);
        [f.item addTopAlignedAccessoryViewController: bar];
        [f settle];
        return [f place: bar.view];
    });
    ask(@"height, frame-based 30", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *bar = frameBar(30);
        [f.item addTopAlignedAccessoryViewController: bar];
        [f settle];
        NSString *first = [f place: bar.view];
        [bar.view setFrameSize: NSMakeSize(bar.view.frame.size.width, 50)];
        [f settle];
        return [NSString stringWithFormat: @"%@; frame set to 50: %@", first, [f place: bar.view]];
    });
    ask(@"height, content added later and then changed", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *bar = frameBar(0);
        [f.item addTopAlignedAccessoryViewController: bar];
        [f settle];
        NSString *empty = [f place: bar.view];
        NSLayoutConstraint *height = fill(bar.view, 20);
        [f settle];
        NSString *added = [f place: bar.view];
        height.constant = 55;
        [f settle];
        return [NSString stringWithFormat: @"empty %@; 20 added: %@; constant 55: %@", empty, added, [f place: bar.view]];
    });
    ask(@"order, top A(20) B(30), bottom C(20) D(30)", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *a = frameBar(20), *b = frameBar(30), *c = frameBar(20), *d = frameBar(30);
        [f.item addTopAlignedAccessoryViewController: a];
        [f.item addTopAlignedAccessoryViewController: b];
        [f.item addBottomAlignedAccessoryViewController: c];
        [f.item addBottomAlignedAccessoryViewController: d];
        [f settle];
        return [NSString stringWithFormat: @"A %@; B %@; C %@; D %@", [f place: a.view], [f place: b.view],
                                          [f place: c.view], [f place: d.view]];
    });
    ask(@"item view without and with a top(30) and a bottom(20) bar", ^{
        Fixture *f = [[Fixture alloc] init];
        NSString *(^state)(void) = ^{
            NSEdgeInsets i = f.pane.view.safeAreaInsets;
            return [NSString stringWithFormat: @"%@ insets top=%g left=%g bottom=%g right=%g", [f place: f.pane.view],
                                              i.top, i.left, i.bottom, i.right];
        };
        NSString *without = state();
        [f.item addTopAlignedAccessoryViewController: frameBar(30)];
        [f.item addBottomAlignedAccessoryViewController: frameBar(20)];
        [f settle];
        return [NSString stringWithFormat: @"without: %@; with: %@", without, state()];
    });
    ask(@"parentViewController of an accessory", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *bar = frameBar(30);
        [f.item addTopAlignedAccessoryViewController: bar];
        [f settle];
        NSViewController *parent = bar.parentViewController;
        return parent == nil ? @"none" : parent == f.split ? @"the split view controller"
               : parent == f.pane ? @"the item's view controller" : @"another controller";
    });
    ask(@"a list with the same controller twice", ^{
        Fixture *f = [[Fixture alloc] init];
        NSSplitViewItemAccessoryViewController *bar = frameBar(30);
        f.item.topAlignedAccessoryViewControllers = @[bar, bar];
        [f settle];
        return [NSString stringWithFormat: @"count %lu", (unsigned long) f.item.topAlignedAccessoryViewControllers.count];
    });
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(19); // ends a probe that hangs; the lines printed so far stay
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyAccessory];
        if (@available(macOS 26.0, *))
            probe();
        else
            printf("needs macOS 26\n");
    }
    return 0;
}
