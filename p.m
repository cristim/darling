// Copyright (C) 2026 Lubos Dolezel
//
// Which selected row -[NSTableView selectedRow] gives. Apple documents "the last selected row"
// (https://developer.apple.com/documentation/appkit/nstableview/selectedrow). The sequences below, with clicks, keys and
// selections by the program, were observed on macOS 26.7.3.
// Build: clang -framework AppKit appkit-table-selected-row.m (no ARC)
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;
static NSTableView *table;
static NSWindow *window;

@interface Source : NSObject <NSTableViewDataSource, NSTableViewDelegate> {
@public
    NSInteger refused, notified;
}
@end

@implementation Source
- (NSInteger) numberOfRowsInTableView: (NSTableView *) t { return 8; }
- (id) tableView: (NSTableView *) t objectValueForTableColumn: (NSTableColumn *) c row: (NSInteger) row { return @"x"; }
- (BOOL) tableView: (NSTableView *) t shouldSelectRow: (NSInteger) row { return row != refused; }
- (void) tableViewSelectionDidChange: (NSNotification *) note { notified = [table selectedRow]; }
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

static void drag(NSInteger from, NSInteger to) {
    static NSInteger serial = 1000;
    static NSTimeInterval offset = 100000;
    NSTimeInterval time = [[NSProcessInfo processInfo] systemUptime] + (offset += 5);
    NSPoint down = [table convertPoint: NSMakePoint(20, NSMidY([table rectOfRow: from])) toView: nil], up = down;
    for (NSInteger row = from; row != to;) {
        row += to > from ? 1 : -1;
        up = [table convertPoint: NSMakePoint(20, NSMidY([table rectOfRow: row])) toView: nil];
        [NSApp postEvent: [NSEvent mouseEventWithType: NSLeftMouseDragged location: up modifierFlags: 0 timestamp: time + 0.1
                                         windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 1]
                 atStart: NO];
    }
    [NSApp postEvent: [NSEvent mouseEventWithType: NSLeftMouseUp location: up modifierFlags: 0 timestamp: time + 0.2
                                     windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 0]
             atStart: NO];
    [window sendEvent: [NSEvent mouseEventWithType: NSLeftMouseDown location: down modifierFlags: 0 timestamp: time
                                      windowNumber: [window windowNumber] context: nil eventNumber: serial clickCount: 1 pressure: 1]];
    serial++;
}

static void key(unichar character, unsigned short code, NSUInteger flags) {
    NSString *text = [NSString stringWithCharacters: &character length: 1];
    [table keyDown: [NSEvent keyEventWithType: NSKeyDown location: NSZeroPoint modifierFlags: flags | NSNumericPadKeyMask | NSFunctionKeyMask
                                    timestamp: [[NSProcessInfo processInfo] systemUptime] windowNumber: [window windowNumber] context: nil
                                   characters: text charactersIgnoringModifiers: text isARepeat: NO keyCode: code]];
}

// Each step is what happens, the rows selected then, and -selectedRow: a number is a click on that row, c with Command, s with
// Shift, d14 a drag from row 1 to 4; u and v are the arrow keys up and down, U and V with Shift; the program selects (p), adds (e) or
// deselects (x) rows, selects all (a) or none (z), or reloads the table (r).
static void run(BOOL multiple, NSInteger refused, const char *steps) {
    source->refused = -1;
    [table setAllowsMultipleSelection: multiple];
    [table deselectAll: nil];
    source->refused = refused;
    source->notified = -1;
    for (NSString *step in [[NSString stringWithUTF8String: steps] componentsSeparatedByString: @" "]) {
        NSArray *sides = [step componentsSeparatedByString: @"="];
        NSString *what = [sides objectAtIndex: 0];
        NSMutableIndexSet *set = [NSMutableIndexSet indexSet];
        for (NSUInteger i = 0; i < [what length]; i++)
            if ([what characterAtIndex: i] >= '0' && [what characterAtIndex: i] <= '9')
                [set addIndex: [what characterAtIndex: i] - '0'];
        NSInteger last = [what characterAtIndex: [what length] - 1] - '0';
        switch ([what characterAtIndex: 0]) {
        case 'p': [table selectRowIndexes: set byExtendingSelection: NO]; break;
        case 'e': [table selectRowIndexes: set byExtendingSelection: YES]; break;
        case 'x': [table deselectRow: last]; break;
        case 'a': [table selectAll: nil]; break;
        case 'z': [table deselectAll: nil]; break;
        case 'r': [table reloadData]; break;
        case 'u': key(NSUpArrowFunctionKey, 126, 0); break;
        case 'v': key(NSDownArrowFunctionKey, 125, 0); break;
        case 'U': key(NSUpArrowFunctionKey, 126, NSShiftKeyMask); break;
        case 'V': key(NSDownArrowFunctionKey, 125, NSShiftKeyMask); break;
        case 'c': click(last, NSCommandKeyMask); break;
        case 's': click(last, NSShiftKeyMask); break;
        case 'd': drag([what characterAtIndex: 1] - '0', last); break;
        default: click(last, 0);
        }
        NSMutableString *result = [NSMutableString string];
        for (NSInteger i = 0; i < 8; i++)
            if ([table isRowSelected: i])
                [result appendFormat: @"%d", (int) i];
        [result appendFormat: @"/%d", (int) [table selectedRow]];
        if (![result isEqual: [sides objectAtIndex: 1]]) {
            printf("FAIL multiple %d refused %d \"%s\" at %s: %s\n", multiple, (int) refused, steps, [step UTF8String], [result UTF8String]);
            failures++;
            return;
        }
    }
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

        run(YES, -1, "p5=5/5 p15=15/5 p1=1/1 p15=15/1 p135=135/1");
        run(YES, -1, "p5=5/5 e1=15/1 e3=135/3 x3=15/1 x5=1/1");
        run(YES, -1, "p1=1/1 e35=135/5 e2=1235/2 x2=135/1");
        run(YES, -1, "p35=35/5 e35=35/5 e5=35/5 e3=35/3");
        run(YES, -1, "p26=26/6 x6=2/2 e4=24/4 x4=2/2");
        run(YES, -1, "1=1/1 c4=14/4 e2=124/2 x2=14/1");
        run(YES, -1, "1=1/1 c5=15/5 e3=135/3 x1=35/3");
        run(YES, -1, "a=01234567/7");
        run(YES, -1, "3=3/3 a=01234567/7");
        run(YES, -1, "p3=3/3 a=01234567/7 z=/-1");
        run(YES, -1, "p25=25/5 r=25/5");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 r=135/3");
        run(YES, -1, "3=3/3 u=2/2 u=1/1 v=2/2");
        run(YES, -1, "3=3/3 U=23/2 U=123/1 V=23/2 V=3/3 V=34/4");
        run(YES, -1, "3=3/3 V=34/4 V=345/5 U=34/4 U=3/3 U=23/2");
        run(YES, -1, "p25=25/5 u=4/4");
        run(YES, -1, "p25=25/5 v=6/6");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 u=2/2");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 v=4/4");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 U=1235/1");
        run(YES, -1, "p25=25/5 U=245/4 s0=012345/0");
        run(YES, -1, "3=3/3 V=34/4 V=345/5 s1=123/1");
        run(YES, -1, "3=3/3 U=23/2 s6=3456/6");
        run(YES, -1, "p246=246/6 x4=26/6");
        run(YES, -1, "p246=246/6 x6=24/4 x4=2/2");
        run(YES, -1, "1=1/1 c6=16/6 c5=156/5 c6=15/5 s3=1345/3");
        run(YES, -1, "1=1/1 c3=13/3 c5=135/5 c5=13/3 s0=0123/0");
        run(YES, -1, "2=2/2 c4=24/4 c5=245/5 c5=24/4 s7=24567/7");
        run(NO, -1, "p5=5/5 p1=1/1 e3=13/3");
        run(NO, -1, "3=3/3 U=2/2 V=3/3");
        run(NO, -1, "3=3/3 u=2/2 v=3/3");
        run(NO, -1, "p5=5/5 x5=/-1");
        run(YES, -1, "1=1/1 c6=16/6 c3=136/3 c1=36/3 s4=346/4");
        run(YES, -1, "6=6/6 c1=16/1 c3=136/3 c3=16/6 s4=1456/4");
        run(YES, -1, "1=1/1 c6=16/6 c3=136/3 c3=16/6 s4=1456/4");
        run(YES, -1, "5=5/5 c2=25/2 c7=257/7 c2=57/7 s4=457/4");
        run(YES, -1, "4=4/4 c6=46/6 c1=146/1 c4=16/1 s3=13456/3");
        run(YES, -1, "1=1/1 p4=4/4 s6=456/6 s2=234/2");
        run(YES, -1, "1=1/1 p25=25/5 s7=2567/7");
        run(YES, -1, "1=1/1 p25=25/5 s3=2345/3");
        run(YES, -1, "1=1/1 p25=25/5 s0=012345/0");
        run(YES, -1, "5=5/5 p25=25/5 s7=2567/7");
        run(YES, -1, "d14=1234/4 s6=123456/6 s2=12/2");
        run(YES, -1, "d41=1234/1 s6=456/6 s2=234/2");
        run(YES, -1, "d14=1234/4 s3=123/3");
        run(YES, -1, "1=1/1 c4=14/4 d56=56/6 s7=567/7");
        run(YES, -1, "3=3/3 s5=345/5 p3=3/3 s1=123/1");
        run(YES, -1, "1=1/1 c5=15/5 s3=1345/3 s7=1567/7");
        run(YES, -1, "1=1/1 c5=15/5 s3=1345/3 c3=145/5 s0=01234/0");
        run(YES, 3, "1=1/1 3=1/1 s5=1245/5");
        run(YES, 3, "1=1/1 c5=15/5 3=15/5 s6=156/6");
        run(YES, 3, "1=1/1 s5=1245/5 s4=124/4");
        run(YES, 3, "1=1/1 c3=1/1 s5=1245/5");
        run(YES, 3, "1=1/1 s3=12/1 s5=1245/5");
        run(YES, 3, "1=1/1 s3=12/1");

        // The delegate already sees the new row when it hears of the change.
        source->refused = -1;
        [table deselectAll: nil];
        click(5, 0);
        click(2, NSCommandKeyMask);
        if (source->notified != 2) {
            printf("FAIL the delegate saw row %d\n", (int) source->notified);
            failures++;
        }
        printf("%s\n", failures ? "FAIL" : "PASS");
    }
    return failures != 0;
}
