// Copyright (C) 2026 Lubos Dolezel
//
// Which selected row -[NSTableView selectedRow] gives. Apple documents "the last selected row"
// (https://developer.apple.com/documentation/appkit/nstableview/selectedrow). The sequences below, with clicks, keys and
// selections by the program, were observed on macOS 26.7.3.
// Build: clang -framework AppKit appkit-table-selected-row.m (no ARC)
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures; static NSInteger rowCount = 8;
static NSTableView *table;
static NSWindow *window;

@interface Source : NSObject <NSTableViewDataSource, NSTableViewDelegate> {
@public
    NSInteger refused, notified;
}
@end

@interface Tree : NSObject <NSOutlineViewDataSource, NSOutlineViewDelegate>
@end
@implementation Tree
- (NSInteger) outlineView: (NSOutlineView *) v numberOfChildrenOfItem: (id) item { return item == nil ? 4 : [item length] == 1 ? 2 : 0; }
- (id) outlineView: (NSOutlineView *) v child: (NSInteger) i ofItem: (id) item {
    static NSArray *top, *sub;
    if (top == nil) {
        top = [[NSArray alloc] initWithObjects: @"A", @"B", @"C", @"D", nil];
        sub = [[NSArray alloc] initWithObjects: @"A1", @"A2", @"B1", @"B2", @"C1", @"C2", @"D1", @"D2", nil];
    }
    return item == nil ? [top objectAtIndex: i] : [sub objectAtIndex: [top indexOfObject: item] * 2 + i];
}
- (BOOL) outlineView: (NSOutlineView *) v isItemExpandable: (id) item { return [item length] == 1; }
- (id) outlineView: (NSOutlineView *) v objectValueForTableColumn: (NSTableColumn *) c byItem: (id) item { return item; }
@end

// steps: +A expands, -A collapses, =A1 adds the item to the selection as the last one, !A1 clicks nothing but selects it alone
static void click(NSInteger row, NSUInteger flags);
static void showOutline(NSOutlineView *v, NSArray *items, const char *steps) {
    [v collapseItem: nil collapseChildren: YES];
    [v deselectAll: nil];
    printf("outline:");
    for (NSString *step in [[NSString stringWithUTF8String: steps] componentsSeparatedByString: @" "]) {
        NSString *name = [step substringFromIndex: 1];
        id item = [items objectAtIndex: [items indexOfObject: name]];
        unichar c = [step characterAtIndex: 0];
        if (c == '+') [v expandItem: item];
        else if (c == '-') [v collapseItem: item];
        else if (c == '@' || c == '&' || c == '^') click([v rowForItem: item], c == '&' ? NSCommandKeyMask : c == '^' ? NSShiftKeyMask : 0);
        else [v selectRowIndexes: [NSIndexSet indexSetWithIndex: [v rowForItem: item]] byExtendingSelection: c == '='];
        printf(" %s={", [step UTF8String]);
        for (NSInteger i = 0; i < [v numberOfRows]; i++)
            if ([v isRowSelected: i]) printf(" %s", [[v itemAtRow: i] UTF8String]);
        printf(" }/%s", [v selectedRow] < 0 ? "none" : [[v itemAtRow: [v selectedRow]] UTF8String]);
    }
    printf("\n");
}

@implementation Source
- (NSInteger) numberOfRowsInTableView: (NSTableView *) t { return rowCount; }
- (id) tableView: (NSTableView *) t objectValueForTableColumn: (NSTableColumn *) c row: (NSInteger) row { return [NSString stringWithFormat: @"%c", (int) ('a' + row)]; }
- (BOOL) tableView: (NSTableView *) t shouldSelectRow: (NSInteger) row { return row != refused; }
- (void) tableViewSelectionDidChange: (NSNotification *) note { notified = [table selectedRow]; }
@end

static Source *source;

static void click(NSInteger row, NSUInteger flags) {
    static NSInteger serial = 1;
    static NSTimeInterval time = 0;
    NSPoint p = [table convertPoint: NSMakePoint([table isKindOfClass: [NSOutlineView class]] ? 100 : 20, NSMidY([table rectOfRow: row])) toView: nil];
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
    NSPoint down = [table convertPoint: NSMakePoint([table isKindOfClass: [NSOutlineView class]] ? 100 : 20, NSMidY([table rectOfRow: from])) toView: nil], up = down;
    for (NSInteger row = from; row != to;) {
        row += to > from ? 1 : -1;
        up = [table convertPoint: NSMakePoint([table isKindOfClass: [NSOutlineView class]] ? 100 : 20, NSMidY([table rectOfRow: row])) toView: nil];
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
    printf("probe m%d refused %d:", multiple, (int) refused);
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
        case 't': { NSString *k = [NSString stringWithFormat: @"%c", (int) ('a' + last)]; [table keyDown: [NSEvent keyEventWithType: NSKeyDown location: NSZeroPoint modifierFlags: 0 timestamp: [[NSProcessInfo processInfo] systemUptime] windowNumber: [window windowNumber] context: nil characters: k charactersIgnoringModifiers: k isARepeat: NO keyCode: 0]]; break; }
        case 'n': rowCount = last; [table noteNumberOfRowsChanged]; break;
        case 'w': [NSThread sleepForTimeInterval: 1.5]; break;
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
        printf(" %s=%s", [what UTF8String], [result UTF8String]);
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
        run(YES, 3, "4 c1 s3 s2"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, 3, "4 c1 s3 s6"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, 3, "4 c2 s3 s1"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, 3, "4 c1 s3 U"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, 3, "4 s3 s1"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, 3, "4 c5 c1 s3 s0"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, -1, "1 c3 c6 n5"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, -1, "1 c4 c3 c6 n5"); rowCount = 8; [table noteNumberOfRowsChanged];
        run(YES, -1, "2 c1 c4 c6 n5"); rowCount = 8; [table noteNumberOfRowsChanged];
        NSOutlineView *v = [[NSOutlineView alloc] initWithFrame: NSMakeRect(0, 0, 200, 300)];
        NSTableColumn *oc = [[[NSTableColumn alloc] initWithIdentifier: @"o"] autorelease]; [oc setWidth: 180]; [oc setEditable: NO];
        [v addTableColumn: oc]; [v setOutlineTableColumn: oc]; [v setAllowsMultipleSelection: YES];
        Tree *tree = [[Tree alloc] init];
        [v setDataSource: tree]; [v setDelegate: tree];
        [[window contentView] addSubview: v]; [v reloadData];
        NSArray *items = [@"A B C D A1 A2 B1 B2 C1 C2 D1 D2" componentsSeparatedByString: @" "];
        [table removeFromSuperview]; table = v; [window makeFirstResponder: v]; click(0, 0);
        showOutline(v, items, "@B &D +A ^A");
        showOutline(v, items, "@B &D +A ^C");
        showOutline(v, items, "@B &D +B ^A");
        showOutline(v, items, "@B +A ^D");
        showOutline(v, items, "@B +A ^A");
        showOutline(v, items, "@C &B +A ^D");
        showOutline(v, items, "+A @C &B -A ^D");
        showOutline(v, items, "+A @B &D -A ^A");
        showOutline(v, items, "+A @A1 &D -A ^C");
        showOutline(v, items, "+A @A2 &C &A1 -A ^B");
        showOutline(v, items, "@B ^C +A ^A");
        showOutline(v, items, "@B ^C +A ^D");
        showOutline(v, items, "+A @B ^C -A ^D");
        showOutline(v, items, "+A @B ^C -A ^A");
        showOutline(v, items, "@A &C +B ^D");
        showOutline(v, items, "@D &B +C ^A");
        showOutline(v, items, "+A +B @D &B1 -B ^A");
        showOutline(v, items, "+A @B &D +C ^A");
        printf("done\n");
    }
    return failures != 0;
}
