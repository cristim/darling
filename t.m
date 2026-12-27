// Copyright (C) 2026 Darling Developers
//
// Presenting and dismissing an NSViewController with an animator, as a sheet, as a modal window and as a popover.
//
// Documented: https://developer.apple.com/documentation/appkit/nsviewcontroller
//             https://developer.apple.com/documentation/appkit/nsviewcontrollerpresentationanimator
// Not documented, observed on macOS 26.7.3: the two exceptions, that presenting a modal window returns at once, that
// closing the window or the popover dismisses the controller, and the order of the calls.
//
// Build: clang -framework AppKit appkit-viewcontroller-presentation.m
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;
#define CHECK(cond) \
    do { \
        if (!(cond)) { \
            fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #cond); \
            failures++; \
        } \
    } while (0)

#define CHECK_RAISES(statement) \
    do { \
        NSString *name = nil; \
        @try { \
            statement; \
        } @catch (NSException *exception) { \
            name = [exception name]; \
        } \
        CHECK([name isEqual: NSInternalInconsistencyException]); \
    } while (0)

static NSMutableString *calls;

@interface Controller : NSViewController
@end

@implementation Controller
- (void) loadView {
    [self setView: [[[NSView alloc] initWithFrame: NSMakeRect(0, 0, 200, 100)] autorelease]];
}
- (void) viewWillAppear {
    [super viewWillAppear];
    [calls appendString: @"willAppear "];
}
- (void) viewDidDisappear {
    [super viewDidDisappear];
    [calls appendString: @"didDisappear "];
}
- (void) presentViewController: (NSViewController *) controller
                      animator: (id<NSViewControllerPresentationAnimator>) animator
{
    [calls appendString: @"present "];
    [super presentViewController: controller animator: animator];
}
- (void) dismissViewController: (NSViewController *) controller {
    [calls appendString: @"dismiss "];
    [super dismissViewController: controller];
}
@end

static int liveAnimators;

@interface Animator : NSObject <NSViewControllerPresentationAnimator>
@end

@implementation Animator
- (instancetype) init {
    liveAnimators++;
    return [super init];
}
- (void) dealloc {
    liveAnimators--;
    [super dealloc];
}
- (void) animatePresentationOfViewController: (NSViewController *) controller
                          fromViewController: (NSViewController *) fromController
{
    CHECK([controller presentingViewController] == fromController);
    CHECK([[fromController presentedViewControllers] containsObject: controller]);
    [[fromController view] addSubview: [controller view]];
}
- (void) animateDismissalOfViewController: (NSViewController *) controller
                       fromViewController: (NSViewController *) fromController
{
    CHECK([controller presentingViewController] == fromController);
    CHECK([[fromController presentedViewControllers] containsObject: controller]);
    [[controller view] removeFromSuperview];
}
@end

static void spin(double seconds) {
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow: seconds];
    while ([end timeIntervalSinceNow] > 0) {
        NSAutoreleasePool *pool = [NSAutoreleasePool new];
        NSEvent *event = [NSApp nextEventMatchingMask: NSEventMaskAny
                                            untilDate: end
                                               inMode: NSDefaultRunLoopMode
                                              dequeue: YES];
        if (event != nil)
            [NSApp sendEvent: event];
        [pool release];
    }
}

static BOOL isPresented(NSViewController *root, NSViewController *controller) {
    return [controller presentingViewController] == root &&
           [[root presentedViewControllers] containsObject: controller];
}

static void testAnimator(NSViewController *root) {
    Controller *controller = [[Controller new] autorelease];
    NSAutoreleasePool *pool = [NSAutoreleasePool new];

    CHECK([[root presentedViewControllers] count] == 0);
    CHECK([controller presentingViewController] == nil);
    [calls setString: @""];
    [root presentViewController: controller animator: [[Animator new] autorelease]];
    CHECK([calls isEqual: @"present willAppear "]);
    CHECK(isPresented(root, controller));
    [pool release];
    CHECK(liveAnimators == 1);

    pool = [NSAutoreleasePool new];
    CHECK_RAISES([root presentViewController: controller animator: [[Animator new] autorelease]]);
    [calls setString: @""];
    [controller dismissController: nil];
    CHECK([calls isEqual: @"dismiss didDisappear "]);
    CHECK([controller presentingViewController] == nil && [[root presentedViewControllers] count] == 0);
    [pool release];
    CHECK(liveAnimators == 0);

    CHECK_RAISES([root dismissViewController: controller]);
    [controller dismissController: nil];
}

static void testSheet(NSViewController *root) {
    Controller *controller = [[Controller new] autorelease];

    [controller setPreferredContentSize: NSMakeSize(300, 250)];
    [root presentViewControllerAsSheet: controller];
    spin(1);
    NSWindow *sheet = [[controller view] window];
    CHECK(isPresented(root, controller));
    CHECK(sheet != nil && [[[root view] window] attachedSheet] == sheet);
    CHECK([sheet contentViewController] == controller);
    CHECK([sheet delegate] == (id) controller);
    CHECK(NSEqualSizes([[controller view] frame].size, NSMakeSize(300, 250)));
    [root dismissViewController: controller];
    spin(1);
    CHECK([[[root view] window] attachedSheet] == nil);
    CHECK([controller presentingViewController] == nil && [[root presentedViewControllers] count] == 0);

    Controller *detached = [[Controller new] autorelease];
    CHECK_RAISES([detached presentViewControllerAsSheet: [[Controller new] autorelease]]);
}

static void testModalWindow(NSViewController *root) {
    Controller *controller = [[Controller new] autorelease];
    __block BOOL modal = NO;

    [controller setTitle: @"Title"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        modal = [NSApp modalWindow] == [[controller view] window];
        [root dismissViewController: controller];
    });
    [root presentViewControllerAsModalWindow: controller];
    // The call does not wait for the dismissal.
    NSWindow *window = [[controller view] window];
    CHECK(isPresented(root, controller) && [window isVisible]);
    CHECK([[window title] isEqual: @"Title"] && [window delegate] == (id) controller);
    spin(3);
    CHECK(modal);
    CHECK([NSApp modalWindow] == nil && [controller presentingViewController] == nil);

    Controller *closed = [[Controller new] autorelease];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        CHECK([[[[closed view] window] title] isEqual: @"Untitled"]);
        [[[closed view] window] performClose: nil];
    });
    [root presentViewControllerAsModalWindow: closed];
    spin(3);
    CHECK([NSApp modalWindow] == nil && [closed presentingViewController] == nil);
}

@interface PopoverController : Controller <NSPopoverDelegate> {
@public
    NSPopover *_shown;
}
@end

@implementation PopoverController
- (void) popoverDidShow: (NSNotification *) notification {
    _shown = [notification object];
}
@end

static void testPopover(NSViewController *root) {
    for (int close = 0; close < 2; close++) {
        PopoverController *controller = [[PopoverController new] autorelease];
        [root presentViewController: controller
            asPopoverRelativeToRect: NSMakeRect(10, 10, 20, 20)
                             ofView: [root view]
                      preferredEdge: NSRectEdgeMaxY
                           behavior: NSPopoverBehaviorApplicationDefined];
        spin(1);
        CHECK(isPresented(root, controller));
        CHECK([[[controller view] window] isVisible]);
        CHECK([controller->_shown contentViewController] == controller);
        if (close)
            [controller->_shown performClose: nil];
        else
            [root dismissViewController: controller];
        spin(1);
        CHECK([controller presentingViewController] == nil && [[root presentedViewControllers] count] == 0);
        CHECK(![[[controller view] window] isVisible]);
    }
}

int main(void) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];

    [NSApplication sharedApplication];
    [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
    [NSApp finishLaunching];
    calls = [NSMutableString new];
    Controller *root = [[Controller new] autorelease];
    NSWindow *window = [NSWindow windowWithContentViewController: root];
    [window setReleasedWhenClosed: NO];
    [window setContentSize: NSMakeSize(500, 400)];
    [window makeKeyAndOrderFront: nil];
    spin(0.5);

    testAnimator(root);
    testSheet(root);
    testModalWindow(root);
    testPopover(root);

    fprintf(stderr, failures ? "%d failed\n" : "PASS\n", failures);
    [pool release];
    return failures != 0;
}
