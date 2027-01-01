// Public AppKit API only. Prints numbers and yes/no only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>

static int writes, otherWrites, actions, notes;

@interface PModel : NSObject {
    double v, w;
    NSColor *color;
}
@property (nonatomic) double v, w;
@property (nonatomic, retain) NSColor *color;
@end

@implementation PModel
@synthesize v, w, color;
- (void)setV:(double)x { writes++; v = x; }
- (void)setW:(double)x { otherWrites++; w = x; }
- (void)setColor:(NSColor *)c { writes++; [color autorelease]; color = [c retain]; }
@end

@interface PTarget : NSObject
@end
@implementation PTarget
- (void)act:(id)sender { actions++; }
- (void)note:(NSNotification *)n { notes++; }
@end

static void spin(void)
{
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow: 0.3];
    while ([end timeIntervalSinceNow] > 0) {
        NSEvent *e = [NSApp nextEventMatchingMask: NSEventMaskAny untilDate: end inMode: NSDefaultRunLoopMode
            dequeue: YES];
        if (e != nil)
            [NSApp sendEvent: e];
    }
}

static NSWindow *window(NSView *view)
{
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 100)
        styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    [[w contentView] addSubview: view];
    [NSApp activateIgnoringOtherApps: YES];
    [w makeKeyAndOrderFront: nil];
    spin();
    return w;
}

static NSEvent *mouse(NSEventType type, NSPoint p, NSWindow *w)
{
    return [NSEvent mouseEventWithType: type location: p modifierFlags: 0
        timestamp: [[NSProcessInfo processInfo] systemUptime] windowNumber: [w windowNumber] context: nil
        eventNumber: 0 clickCount: 1 pressure: 1];
}

static void click(NSView *view, NSPoint inView)
{
    NSPoint p = [view convertPoint: inView toView: nil];
    [NSApp postEvent: mouse(NSEventTypeLeftMouseUp, p, [view window]) atStart: NO];
    [view mouseDown: mouse(NSEventTypeLeftMouseDown, p, [view window])];
}

// slider WHICH INPUT
static void slider(NSString *which, NSString *input, PTarget *target)
{
    PModel *model = [PModel new];
    NSSlider *s = [[NSSlider alloc] initWithFrame: NSMakeRect(20, 30, 200, 24)];
    [s setMinValue: 0];
    [s setMaxValue: 100];
    [s setContinuous: NO];
    [s setTarget: target];
    [s setAction: @selector(act:)];
    window(s);
    if ([which isEqual: @"control"] || [which isEqual: @"both"] || [which isEqual: @"two-keys"])
        [s bind: NSValueBinding toObject: model withKeyPath: @"v" options: nil];
    if ([which isEqual: @"cell"] || [which isEqual: @"both"])
        [[s cell] bind: NSValueBinding toObject: model withKeyPath: @"v" options: nil];
    if ([which isEqual: @"two-keys"])
        [[s cell] bind: NSValueBinding toObject: model withKeyPath: @"w" options: nil];
    spin();
    writes = otherWrites = actions = 0;
    double before = [s doubleValue];
    if ([input isEqual: @"mouse"]) {
        click(s, NSMakePoint(150, 12));
    } else if ([input isEqual: @"accessibility"]) {
        printf("p: performed=%d\n", (int) [s accessibilityPerformIncrement]);
    } else if ([input isEqual: @"key"]) {
        unichar c = NSRightArrowFunctionKey;
        NSString *keys = [NSString stringWithCharacters: &c length: 1];
        [s keyDown: [NSEvent keyEventWithType: NSEventTypeKeyDown location: NSZeroPoint
            modifierFlags: NSEventModifierFlagFunction timestamp: 0 windowNumber: [[s window] windowNumber]
            context: nil characters: keys charactersIgnoringModifiers: keys isARepeat: NO keyCode: 124]];
    } else {
        [s setDoubleValue: 40];
    }
    spin();
    printf("p: changed=%d writes=%d otherWrites=%d actions=%d\n", [s doubleValue] != before, writes, otherWrites,
        actions);
}

// well CASE
static void well(NSString *what, PTarget *target)
{
    NSColor *blue = [NSColor colorWithSRGBRed: 0 green: 0 blue: 1 alpha: 1];
    NSColor *red = [NSColor colorWithSRGBRed: 1 green: 0 blue: 0 alpha: 1];
    NSColor *green = [NSColor colorWithSRGBRed: 0 green: 1 blue: 0 alpha: 1];
    PModel *model = [PModel new];
    [model setColor: blue];
    NSColorWell *w = [[NSColorWell alloc] initWithFrame: NSMakeRect(20, 20, 60, 40)];
    [w setColor: blue];
    [w setTarget: target];
    [w setAction: @selector(act:)];
    window(w);
    if ([what hasPrefix: @"bound"])
        [w bind: NSValueBinding toObject: model withKeyPath: @"color" options: nil];
    NSColorPanel *panel = nil;
    if (![what hasSuffix: @"untouched"] && ![what isEqual: @"click"]) {
        panel = [NSColorPanel sharedColorPanel];
        [panel setColor: [what hasSuffix: @"same"] ? blue : red];
    }
    [[NSNotificationCenter defaultCenter] addObserver: target selector: @selector(note:)
        name: NSColorPanelColorDidChangeNotification object: nil];
    spin();
    writes = actions = notes = 0;

    if ([what isEqual: @"click"]) {
        click(w, NSMakePoint(2, 20));
    } else {
        [w activate: ![what hasPrefix: @"shared"]];
    }
    spin();
    printf("p: activation actions=%d notes=%d writes=%d active=%d colorKept=%d\n", actions, notes, writes,
        (int) [w isActive], (int) [[w color] isEqual: blue]);

    if ([what hasPrefix: @"then-"]) {
        panel = [NSColorPanel sharedColorPanel];
        if ([what hasPrefix: @"then-deactivated"])
            [w deactivate];
        writes = actions = notes = 0;
        if ([what hasPrefix: @"then-well-set"])
            [w setColor: green];
        else if ([what hasPrefix: @"then-same"])
            [panel setColor: [panel color]];
        else
            [panel setColor: green];
        spin();
        printf("p: then actions=%d notes=%d writes=%d wellGreen=%d panelGreen=%d\n", actions, notes, writes,
            (int) [[w color] isEqual: green], (int) [[panel color] isEqual: green]);
    }
}

int main(int argc, char **argv)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        PTarget *target = [PTarget new];
        @try {
            if (argc == 4 && !strcmp(argv[1], "slider"))
                slider(@(argv[2]), @(argv[3]), target);
            else if (argc == 3 && !strcmp(argv[1], "well"))
                well(@(argv[2]), target);
            else
                return 2;
        } @catch (NSException *exception) {
            printf("p: exception\n");
            return 3;
        }
        printf("p: end\n");
    }
    return 0;
}
