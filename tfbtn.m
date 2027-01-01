// Whether a real Return press in an edited control reaches the default button, by what the control's action
// is, also in tables. Public API only; made-up text. Prints roles and event names.
#import <AppKit/AppKit.h>

static NSMutableArray<NSString *> *events;
enum { kNoAction, kNilAnswered, kNilUnanswered, kTargetAnswers, kTargetDeaf, kActions };
static const char *actionNames[] = { "none", "nil-target-answered", "nil-target-unanswered",
                                     "target-answers", "target-does-not-respond" };
enum { kText, kSearch, kCombo, kViewTable, kCellTable, kKinds };
static const char *kindNames[] = { "text", "search", "combo", "view-table", "cell-table" };

@interface Deaf : NSObject
@end
@implementation Deaf
@end

@interface Probe : NSObject <NSTextFieldDelegate, NSTableViewDataSource, NSTableViewDelegate, NSWindowDelegate>
@property (strong) NSWindow *window;
@property (strong) NSControl *subject;
@property (strong) NSTableView *table;
@property BOOL viewBased, answers;
@end

@implementation Probe
- (BOOL) respondsToSelector: (SEL) selector {
    if (selector == @selector(tableView:viewForTableColumn:row:) && !self.viewBased) return NO;
    // The window's delegate answers the untargeted action only in the case that says so.
    if (selector == @selector(act:) && !self.answers) return NO;
    return [super respondsToSelector: selector];
}
- (void) controlTextDidEndEditing: (NSNotification *) note { [events addObject: @"end"]; }
- (void) act: (id) sender { [events addObject: @"field-action"]; }
- (void) press: (id) sender {
    id first = self.window.firstResponder;
    NSText *editor = self.subject.currentEditor;
    [events addObject: [NSString stringWithFormat: @"button(editing=%s)", editor && first == editor ? "yes" : "no"]];
}
- (NSInteger) numberOfRowsInTableView: (NSTableView *) table { return 2; }
- (id) tableView: (NSTableView *) table objectValueForTableColumn: (NSTableColumn *) column row: (NSInteger) row {
    return @"abc";
}
- (void) tableView: (NSTableView *) table setObjectValue: (id) value
    forTableColumn: (NSTableColumn *) column row: (NSInteger) row {
}
- (NSView *) tableView: (NSTableView *) table viewForTableColumn: (NSTableColumn *) column row: (NSInteger) row {
    NSTextField *field = [NSTextField textFieldWithString: @"abc"];
    field.delegate = self;
    return field;
}
@end

static void spin(double seconds) {
    [NSTimer scheduledTimerWithTimeInterval: seconds repeats: NO block: ^(NSTimer *timer) {
        [NSApp stop: nil];
        [NSApp postEvent: [NSEvent otherEventWithType: NSEventTypeApplicationDefined location: NSZeroPoint
            modifierFlags: 0 timestamp: 0 windowNumber: 0 context: nil subtype: 0 data1: 0 data2: 0] atStart: NO];
    }];
    [NSApp run];
}

static void run(int kind, int action, BOOL sends) {
    @autoreleasepool {
        Probe *p = [Probe new];
        Deaf *deaf = [Deaf new];
        p.answers = action != kNilUnanswered;
        p.window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 320, 240)
            styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
        p.window.releasedWhenClosed = NO;
        p.window.delegate = p;
        NSView *content = p.window.contentView;
        NSRect frame = NSMakeRect(20, 100, 200, 26);
        NSTextFieldCell *cell = nil;
        NSTextField *field = nil;
        if (kind >= kViewTable) {
            p.table = [[NSTableView alloc] initWithFrame: frame];
            NSTableColumn *column = [[NSTableColumn alloc] initWithIdentifier: @"c"];
            column.width = 180;
            [p.table addTableColumn: column];
            p.viewBased = kind == kViewTable;
            p.table.dataSource = p;
            p.table.delegate = p;
            NSScrollView *scroll = [[NSScrollView alloc] initWithFrame: NSMakeRect(20, 60, 220, 100)];
            scroll.documentView = p.table;
            [content addSubview: scroll];
            if (kind == kCellTable) {
                cell = [[NSTextFieldCell alloc] initTextCell: @""];
                cell.editable = YES;
                column.dataCell = cell;
            }
            [p.table reloadData];
        } else {
            field = kind == kSearch ? [[NSSearchField alloc] initWithFrame: frame]
                : kind == kCombo ? [[NSComboBox alloc] initWithFrame: frame]
                : [[NSTextField alloc] initWithFrame: frame];
            field.stringValue = @"abc";
            field.delegate = p;
            [content addSubview: field];
        }
        NSButton *button = [NSButton buttonWithTitle: @"b" target: p action: @selector(press:)];
        button.frame = NSMakeRect(220, 20, 80, 30);
        button.keyEquivalent = @"\r";
        [content addSubview: button];
        [p.window makeKeyAndOrderFront: nil];
        spin(0.4);
        if (kind == kViewTable) {
            [p.table layoutSubtreeIfNeeded];
            field = [p.table viewAtColumn: 0 row: 0 makeIfNecessary: YES];
        }
        p.subject = kind == kCellTable ? p.table : field;
        if (cell) cell.sendsActionOnEndEditing = sends;
        else ((NSTextFieldCell *) field.cell).sendsActionOnEndEditing = sends;
        if (action != kNoAction) {
            p.subject.action = @selector(act:);
            if (action == kTargetAnswers) p.subject.target = p;
            if (action == kTargetDeaf) p.subject.target = deaf;
        }
        if (kind == kCellTable) {
            [p.window makeFirstResponder: p.table];
            [p.table selectRowIndexes: [NSIndexSet indexSetWithIndex: 0] byExtendingSelection: NO];
            [p.table editColumn: 0 row: 0 withEvent: nil select: YES];
        } else {
            [p.window makeFirstResponder: field];
        }
        spin(0.7);
        BOOL edited = p.subject.currentEditor != nil;
        [events removeAllObjects];
        int key = p.window.isKeyWindow;
        for (int down = 1; down >= 0; down--) {
            CGEventRef event = CGEventCreateKeyboardEvent(NULL, 36, down);
            CGEventPost(kCGHIDEventTap, event);
            CFRelease(event);
        }
        spin(0.7);
        NSText *editor = p.subject.currentEditor;
        printf("sends-on-end=%d kind=%s action=%s key-window=%d edited-before=%d events=%s editing-after=%s selected=%lu\n",
            sends, kindNames[kind], actionNames[action], key, edited,
            events.count ? [events componentsJoinedByString: @","].UTF8String : "-",
            editor ? "yes" : "no", editor ? editor.selectedRange.length : 0UL);
        fflush(stdout);
        [p.window makeFirstResponder: nil];
        p.table.delegate = nil;
        p.table.dataSource = nil;
        [p.window orderOut: nil];
        [events removeAllObjects];
        spin(0.3);
    }
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps: YES];
        events = [NSMutableArray array];
        printf("may-post-events=%d\n", CGPreflightPostEventAccess());
        for (int sends = 0; sends < 2; sends++)
            for (int kind = 0; kind < kKinds; kind++)
                for (int action = 0; action < kActions; action++)
                    // A target without the method raises when the action is also sent at the end of editing.
                    if (!sends || action != kTargetDeaf) run(kind, action, sends);
        printf("done\n");
    }
    return 0;
}
