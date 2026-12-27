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
static void run(BOOL multiple, BOOL empty, const char *steps, int changes) {
    [table setAllowsMultipleSelection: multiple];
    [table setAllowsEmptySelection: YES];
    [table deselectAll: nil];
    [table setAllowsEmptySelection: empty];
    source->changes = 0;
    for (NSString *step in [[NSString stringWithUTF8String: steps] componentsSeparatedByString: @" "]) {
        NSArray *sides = [step componentsSeparatedByString: @"="];
        NSString *keys = [sides objectAtIndex: 0];
        NSInteger row = [[keys substringFromIndex: [keys length] - 1] integerValue];
        NSUInteger flags = 0;
        if ([keys rangeOfString: @"c"].length) flags |= NSCommandKeyMask;
        if ([keys rangeOfString: @"s"].length) flags |= NSShiftKeyMask;
        if ([keys rangeOfString: @"o"].length) flags |= NSAlternateKeyMask;
        if ([keys hasPrefix: @"p"])
            [table selectRowIndexes: [NSIndexSet indexSetWithIndex: row] byExtendingSelection: NO];
        else
            click(row, flags);
        NSMutableString *rows = [NSMutableString string];
        for (NSInteger i = 0; i < 8; i++)
            if ([table isRowSelected: i])
                [rows appendFormat: @"%d", (int) i];
        if (![rows isEqual: [sides objectAtIndex: 1]]) {
            printf("FAIL multiple %d empty %d \"%s\" at %s: rows {%s}\n", multiple, empty, steps, [step UTF8String], [rows UTF8String]);
            failures++;
            return;
        }
    }
    if (changes >= 0 && source->changes != changes) {
        printf("FAIL multiple %d empty %d \"%s\": %d changes, not %d\n", multiple, empty, steps, source->changes, changes);
        failures++;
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

        for (int empty = 0; empty < 2; empty++) {
            run(YES, empty, "1=1 o3=3 o3=3 o5=5", 3);
            run(YES, empty, "3=3 s5=345 s1=123 s2=23 s6=3456 1=1", 6);
            run(YES, empty, "s4=01234 s6=0123456", 2);
            run(YES, empty, "1=1 c3=13 s5=1345 s4=134 cs7=1347 c4=137 s6=1367", 7);
            run(YES, empty, "5=5 s3=345 s1=12345 s7=567", 4);
            run(YES, empty, "1=1 c4=14 c6=146 c4=16 s2=123456", 5);
            run(NO, empty, "1=1 c3=3 s5=5 s4=4 cs7=7 c4=4 s6=6", 7);
            run(NO, empty, "1=1 o3=3 o3=3 o5=5", 3);
        }
        run(YES, YES, "c2=2 c2= c4=4", 3);
        run(YES, NO, "c2=2 c2=2 c4=24", 2);
        run(NO, YES, "c2=2 c2= c4=4", 3);
        run(NO, NO, "c2=2 c2=2 c4=4", 2);
        // The program selects a row between the clicks.
        run(YES, YES, "1=1 p4=4 s6=456", -1);
        // The delegate refuses a row in the middle.
        source->refused = 3;
        run(YES, YES, "1=1 s5=1245 s4=124 c3=124", -1);
        printf("%s\n", failures ? "FAIL" : "PASS");
    }
    return failures != 0;
}
