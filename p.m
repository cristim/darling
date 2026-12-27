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
static void show(int refused, const char *steps) {
    [table setAllowsMultipleSelection: YES]; [table setAllowsEmptySelection: YES]; source->refused = -1; [table deselectAll: nil];
    source->refused = refused; printf("probe refused %d:", refused);
    for (NSString *step in [[NSString stringWithUTF8String: steps] componentsSeparatedByString: @" "]) {
        int a = [step characterAtIndex: [step length] - 1] - '0', b = [step length] > 1 ? [step characterAtIndex: [step length] - 2] - '0' : 0;
        if ([step hasPrefix: @"d"]) drag(b, a);
        else if ([step hasPrefix: @"q"]) { NSMutableIndexSet *set = [NSMutableIndexSet indexSetWithIndex: a]; [set addIndex: b]; [table selectRowIndexes: set byExtendingSelection: NO]; }
        else if ([step hasPrefix: @"p"]) [table selectRowIndexes: [NSIndexSet indexSetWithIndex: a] byExtendingSelection: NO];
        else click(a, [step hasPrefix: @"c"] ? NSCommandKeyMask : [step hasPrefix: @"s"] ? NSShiftKeyMask : 0);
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

        show(-1, "1 c6 c3 c1 s4");
        show(-1, "6 c1 c3 c3 s4");
        show(-1, "1 c6 c3 c3 s4");
        show(-1, "5 c2 c7 c2 s4");
        show(-1, "4 c6 c1 c4 s3");
        show(-1, "1 p4 s6 s2");
        show(-1, "1 q25 s7");
        show(-1, "1 q25 s3");
        show(-1, "1 q25 s0");
        show(-1, "5 q25 s7");
        show(-1, "d14 s6 s2");
        show(-1, "d41 s6 s2");
        show(-1, "d14 s3");
        show(-1, "1 c4 d56 s7");
        show(-1, "3 s5 p3 s1");
        show(-1, "1 c5 s3 s7");
        show(-1, "1 c5 s3 c3 s0");
        show(3, "1 3 s5");
        show(3, "1 c5 3 s6");
        show(3, "1 s5 s4");
        show(3, "1 c3 s5");
        show(3, "1 s3 s5");
        show(3, "1 s3");
        printf("done\n");
        
    }
    return failures != 0;
}
