// Copyright (C) 2026 Lubos Dolezel
//
// Which rows of an NSTableView clicks with the Command, Shift and Option keys select. The numbers were observed on macOS 26.7.3
// with clicks delivered by -[NSWindow sendEvent:]. The table delegate protocols declare the notification messages, as Apple
// documents them; this file does not compile if they do not.
// Build: clang -framework AppKit appkit-table-modifier-clicks.m (no ARC)
#pragma clang diagnostic error "-Wobjc-method-access"
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <string.h>

static int failures;
static NSTableView *table;
static NSWindow *window;

void sendTableNote(id<NSTableViewDelegate> delegate, NSNotification *note) { [delegate tableViewSelectionDidChange: note]; }
void sendOutlineNote(id<NSOutlineViewDelegate> delegate, NSNotification *note) { [delegate outlineViewSelectionDidChange: note]; }

@interface Source : NSObject <NSTableViewDataSource, NSTableViewDelegate> {
@public
    int changes;
    NSInteger refused;
}
@end

@implementation Source
- (NSInteger) numberOfRowsInTableView: (NSTableView *) t { return 8; }
- (id) tableView: (NSTableView *) t objectValueForTableColumn: (NSTableColumn *) c row: (NSInteger) row { return @"x"; }
- (BOOL) tableView: (NSTableView *) t shouldSelectRow: (NSInteger) row { return row != refused; }
- (void) tableViewSelectionDidChange: (NSNotification *) note { changes++; }
@end

static Source *source;

static void click(NSInteger row, NSUInteger flags) {
    static NSInteger serial = 1;
    static NSTimeInterval time = 0;
    NSPoint p = [table convertPoint: NSMakePoint(20, NSMidY([table rectOfRow: row])) toView: nil];
    time = MAX(time + 5, [[NSProcessInfo processInfo] systemUptime]);
    // The mouse-up goes in first so that a tracking loop in mouseDown finds it.
    [NSApp postEvent: [NSEvent mouseEventWithType: NSLeftMouseUp location: p modifierFlags: flags timestamp: time + 0.05
                                     windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 0]
             atStart: NO];
    [window sendEvent: [NSEvent mouseEventWithType: NSLeftMouseDown location: p modifierFlags: flags timestamp: time
                                      windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 1]];
    serial++;
    NSEvent *event;
    while ((event = [NSApp nextEventMatchingMask: NSAnyEventMask untilDate: [NSDate dateWithTimeIntervalSinceNow: 0.02]
                                          inMode: NSDefaultRunLoopMode dequeue: YES]) != nil)
        [NSApp sendEvent: event];
}

// steps: "c3=13" is a click with Command on row 3, after which rows 1 and 3 are selected; s is Shift, o Option, p a program that
// selects this one row.
static void drag(NSInteger from, NSInteger to) {
    static NSInteger serial = 1000; static NSTimeInterval time = 100000; time += 5;
    NSTimeInterval t = [[NSProcessInfo processInfo] systemUptime] + time;
    for (NSInteger r = from; r != to; r += to > from ? 1 : -1) {
        NSPoint q = [table convertPoint: NSMakePoint(20, NSMidY([table rectOfRow: r + (to > from ? 1 : -1)])) toView: nil];
        [NSApp postEvent: [NSEvent mouseEventWithType: NSLeftMouseDragged location: q modifierFlags: 0 timestamp: t + 0.1 windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 1] atStart: NO];
    }
    NSPoint q = [table convertPoint: NSMakePoint(20, NSMidY([table rectOfRow: to])) toView: nil], p = [table convertPoint: NSMakePoint(20, NSMidY([table rectOfRow: from])) toView: nil];
    [NSApp postEvent: [NSEvent mouseEventWithType: NSLeftMouseUp location: q modifierFlags: 0 timestamp: t + 0.2 windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 0] atStart: NO];
    [window sendEvent: [NSEvent mouseEventWithType: NSLeftMouseDown location: p modifierFlags: 0 timestamp: t windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 1]];
    serial++;
    NSEvent *event;
    while ((event = [NSApp nextEventMatchingMask: NSAnyEventMask untilDate: [NSDate dateWithTimeIntervalSinceNow: 0.02] inMode: NSDefaultRunLoopMode dequeue: YES]) != nil) [NSApp sendEvent: event];
}
static void key(unichar c, unsigned short code, NSUInteger flags) {
    NSString *t = [NSString stringWithCharacters: &c length: 1];
    [table keyDown: [NSEvent keyEventWithType: NSKeyDown location: NSZeroPoint modifierFlags: flags | NSNumericPadKeyMask | NSFunctionKeyMask timestamp: [[NSProcessInfo processInfo] systemUptime] windowNumber: [window windowNumber] context: nil characters: t charactersIgnoringModifiers: t isARepeat: NO keyCode: code]];
}
static void show(BOOL multiple, const char *steps) {
    source->refused = -1; [table setAllowsMultipleSelection: multiple]; [table setAllowsEmptySelection: YES]; [table deselectAll: nil];
    printf("probe m%d:", multiple);
    for (NSString *step in [[NSString stringWithUTF8String: steps] componentsSeparatedByString: @" "]) {
        NSMutableIndexSet *set = [NSMutableIndexSet indexSet];
        for (NSUInteger k = 1; k < [step length]; k++) if ([step characterAtIndex: k] >= '0' && [step characterAtIndex: k] <= '9') [set addIndex: [step characterAtIndex: k] - '0'];
        switch ([step characterAtIndex: 0]) {
            case 'p': [table selectRowIndexes: set byExtendingSelection: NO]; break;
            case 'e': [table selectRowIndexes: set byExtendingSelection: YES]; break;
            case 'x': [table deselectRow: [set firstIndex]]; break;
            case 'a': [table selectAll: nil]; break;
            case 'z': [table deselectAll: nil]; break;
            case 'r': [table reloadData]; break;
            case 'u': key(NSUpArrowFunctionKey, 126, 0); break;
            case 'v': key(NSDownArrowFunctionKey, 125, 0); break;
            case 'U': key(NSUpArrowFunctionKey, 126, NSShiftKeyMask); break;
            case 'V': key(NSDownArrowFunctionKey, 125, NSShiftKeyMask); break;
            case 'c': click([set firstIndex], NSCommandKeyMask); break;
            case 's': click([set firstIndex], NSShiftKeyMask); break;
            default: click([step characterAtIndex: 0] - '0', 0);
        }
        printf(" %s={", [step UTF8String]); for (int k = 0; k < 8; k++) if ([table isRowSelected: k]) printf("%d", k); printf("}/%d", (int) [table selectedRow]);
    }
    printf("\n");
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSBorderlessWindowMask
                                               backing: NSBackingStoreBuffered defer: NO];
        table = [[NSTableView alloc] initWithFrame: NSMakeRect(0, 0, 300, 300)];
        NSTableColumn *column = [[[NSTableColumn alloc] initWithIdentifier: @"a"] autorelease];
        [column setWidth: 250];
        [column setEditable: NO];
        [table addTableColumn: column];
        source = [[Source alloc] init];
        source->refused = -1;
        [table setDataSource: source];
        [table setDelegate: source];
        [[window contentView] addSubview: table];
        [window orderFront: nil];
        [table reloadData];
        click(0, 0); // the first click may only bring the window to the front

        [window makeFirstResponder: table];
        show(1, "p5 p15 p1 p15 p135");
        show(1, "p5 e1 e3 x3 x5");
        show(1, "p1 e35 e2 x2");
        show(1, "p35 e35 e5 e3");
        show(1, "p26 x6 e4 x4");
        show(1, "1 c4 e2 x2");
        show(1, "1 c5 e3 x1");
        show(1, "a");
        show(1, "3 a");
        show(1, "p3 a z");
        show(1, "p25 r");
        show(1, "1 c5 c3 r");
        show(1, "3 u u v");
        show(1, "3 U U V V V");
        show(1, "3 V V U U U");
        show(1, "p25 u");
        show(1, "p25 v");
        show(1, "1 c5 c3 u");
        show(1, "1 c5 c3 v");
        show(1, "1 c5 c3 U");
        show(1, "p25 U s0");
        show(1, "3 V V s1");
        show(1, "3 U s6");
        show(1, "p246 x4");
        show(1, "p246 x6 x4");
        show(1, "1 c6 c5 c6 s3");
        show(1, "1 c3 c5 c5 s0");
        show(1, "2 c4 c5 c5 s7");
        show(0, "p5 p1 e3");
        show(0, "3 U V");
        show(0, "3 u v");
        show(0, "p5 x5");
        printf("done\n");
        
    }
    return failures != 0;
}
