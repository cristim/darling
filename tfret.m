// What Return, Tab, Shift-Tab and Escape do to an edited text control. Public API only; made-up text.
// Prints roles, counts, lengths, ranges and text movement numbers.
#import <AppKit/AppKit.h>

enum { kText, kSecure, kSearch, kCombo, kViewTable, kCellTable, kKinds };
static const char *kindNames[] = { "text", "secure", "search", "combo", "view-table", "cell-table" };
enum { kReturn, kTab, kBacktab, kEscape, kKeys, kFocusNext = kKeys, kFocusNil, kEndEditingFor, kAllEnds };
static const char *keyNames[] = { "return", "tab", "shift-tab", "escape", "focus-to-next-field", "focus-to-nil", "window-endEditingFor" };

static NSMutableArray<NSString *> *events;

// How a key press is delivered: sent directly, queued, or posted to the system as a real press.
enum { kSend, kPost, kPress };
static const char *methodNames[] = { "send", "post", "cg-press" };
static int method;
static BOOL hasTarget = YES;

// What NSApp.currentEvent is at the moment of a call.
static NSString *current(void) {
    NSEvent *event = NSApp.currentEvent;
    if (!event) return @"none";
    if (event.type == NSEventTypeKeyDown) return [NSString stringWithFormat: @"keydown-%hu", event.keyCode];
    if (event.type == NSEventTypeKeyUp) return [NSString stringWithFormat: @"keyup-%hu", event.keyCode];
    return [NSString stringWithFormat: @"type-%lu", (unsigned long) event.type];
}

@interface Probe : NSObject <NSTextFieldDelegate, NSTableViewDataSource, NSTableViewDelegate, NSComboBoxDelegate>
@property (strong) NSWindow *window;
@property (strong) NSTextField *previous, *next, *field;
@property (strong) NSControl *subject;
@property (strong) NSButton *button;
@property (strong) NSTableView *table;
@property BOOL moves, viewBased, sendsOnEnd;
@end

@implementation Probe
// The view method would make the cell table view based.
- (BOOL) respondsToSelector: (SEL) selector {
    if (selector == @selector(tableView:viewForTableColumn:row:) && !self.viewBased) return NO;
    return [super respondsToSelector: selector];
}
- (void) controlTextDidBeginEditing: (NSNotification *) note {
    if (note.object == self.subject) [events addObject: @"begin"];
}
- (void) controlTextDidEndEditing: (NSNotification *) note {
    if (note.object != self.subject) return;
    NSNumber *movement = note.userInfo[@"NSTextMovement"];
    [events addObject: [NSString stringWithFormat: @"end(movement=%@,fieldEditorKey=%s,cur=%@)",
        movement ? movement.stringValue : @"absent", note.userInfo[@"NSFieldEditor"] ? "yes" : "no", current()]];
}
- (void) editorEnded: (NSNotification *) note {
    if (![note.object isKindOfClass: NSText.class] || ![(NSText *) note.object isFieldEditor]) return;
    NSNumber *movement = note.userInfo[@"NSTextMovement"];
    [events addObject: [NSString stringWithFormat: @"editor-end(movement=%@,fieldEditorKey=%s)",
        movement ? movement.stringValue : @"absent", note.userInfo[@"NSFieldEditor"] ? "yes" : "no"]];
}
- (void) act: (id) sender {
    [events addObject: [NSString stringWithFormat: @"field-action(cur=%@)", current()]];
    if (self.moves) [self.window makeFirstResponder: self.next];
}
- (void) press: (id) sender {
    [events addObject: [NSString stringWithFormat: @"button(cur=%@)", current()]];
}
- (NSInteger) numberOfRowsInTableView: (NSTableView *) table { return 2; }
- (id) tableView: (NSTableView *) table objectValueForTableColumn: (NSTableColumn *) column row: (NSInteger) row {
    return @"abc";
}
- (void) tableView: (NSTableView *) table setObjectValue: (id) value
    forTableColumn: (NSTableColumn *) column row: (NSInteger) row {
    [events addObject: [NSString stringWithFormat: @"store(row=%ld)", (long) row]];
}
- (NSView *) tableView: (NSTableView *) table viewForTableColumn: (NSTableColumn *) column row: (NSInteger) row {
    NSTextField *field = [NSTextField textFieldWithString: @"abc"];
    field.identifier = [NSString stringWithFormat: @"row%ld", (long) row];
    field.delegate = self;
    return field;
}
@end

// The application's own run loop, stopped after the given time.
static void spin(double seconds) {
    [NSTimer scheduledTimerWithTimeInterval: seconds repeats: NO block: ^(NSTimer *timer) {
        [NSApp stop: nil];
        [NSApp postEvent: [NSEvent otherEventWithType: NSEventTypeApplicationDefined location: NSZeroPoint
            modifierFlags: 0 timestamp: 0 windowNumber: 0 context: nil subtype: 0 data1: 0 data2: 0] atStart: NO];
    }];
    [NSApp run];
}

static void key(Probe *p, NSString *characters, unsigned short code, NSEventModifierFlags flags) {
    NSEvent *event = [NSEvent keyEventWithType: NSEventTypeKeyDown location: NSZeroPoint modifierFlags: flags
        timestamp: NSProcessInfo.processInfo.systemUptime windowNumber: p.window.windowNumber context: nil
        characters: characters charactersIgnoringModifiers: characters isARepeat: NO keyCode: code];
    if (method == kSend) [NSApp sendEvent: event];
    else if (method == kPost) [NSApp postEvent: event atStart: NO];
    else {
        for (int down = 1; down >= 0; down--) {
            CGEventRef press = CGEventCreateKeyboardEvent(NULL, code, down);
            CGEventSetFlags(press, flags ? kCGEventFlagMaskShift : 0);
            CGEventPost(kCGHIDEventTap, press);
            CFRelease(press);
        }
    }
    spin(0.3);
}

static NSString *state(Probe *p) {
    id first = p.window.firstResponder;
    NSText *editor = p.subject.currentEditor;
    NSString *who = @"other";
    if (first == p.window) who = @"window";
    else if (first == p.subject) who = @"subject";
    else if (p.next.currentEditor && first == p.next.currentEditor) who = @"editor-of-next";
    else if (p.previous.currentEditor && first == p.previous.currentEditor) who = @"editor-of-previous";
    else if (editor && first == editor) who = @"editor-of-subject";
    else if (first == p.button) who = @"button";
    else if (first == p.next) who = @"next";
    else if (first == p.previous) who = @"previous";
    else if (first == p.table) who = @"table";
    else if ([first isKindOfClass: NSText.class] && [(NSText *) first isFieldEditor]) who = @"other-field-editor";
    NSString *selection = @"";
    if ([first isKindOfClass: NSText.class]) {
        NSText *text = first;
        selection = [NSString stringWithFormat: @" len=%lu sel={%lu,%lu}", text.string.length,
            text.selectedRange.location, text.selectedRange.length];
    }
    return [NSString stringWithFormat: @"first=%@%@ subject-editor=%s", who, selection, editor ? "yes" : "no"];
}

static NSString *taken(void) {
    NSString *all = events.count ? [events componentsJoinedByString: @","] : @"-";
    [events removeAllObjects];
    return all;
}

// Controls for the default button: explicit sets the window's default cell, idle edits nothing.
static BOOL explicitDefault, idle;

static void run(int kind, int which, BOOL changed, BOOL hasAction, BOOL sendsOnEnd, BOOL moves, BOOL hasButton) {
    @autoreleasepool {
        Probe *p = [Probe new];
        p.moves = moves;
        [[NSNotificationCenter defaultCenter] addObserver: p selector: @selector(editorEnded:)
            name: NSTextDidEndEditingNotification object: nil];
        p.window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 320, 240)
            styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
        p.window.releasedWhenClosed = NO;
        NSView *content = p.window.contentView;
        p.previous = [NSTextField textFieldWithString: @"p"];
        p.previous.frame = NSMakeRect(20, 200, 200, 24);
        p.next = [NSTextField textFieldWithString: @"n"];
        p.next.frame = NSMakeRect(20, 20, 200, 24);
        [content addSubview: p.previous];
        [content addSubview: p.next];
        NSRect frame = NSMakeRect(20, 100, 200, 26);
        NSCell *actionCell = nil;
        if (kind == kViewTable || kind == kCellTable) {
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
                NSTextFieldCell *cell = [[NSTextFieldCell alloc] initTextCell: @""];
                cell.editable = YES;
                column.dataCell = cell;
                actionCell = cell;
            }
            [p.table reloadData];
        } else {
            NSTextField *field = kind == kSecure ? [[NSSecureTextField alloc] initWithFrame: frame]
                : kind == kSearch ? [[NSSearchField alloc] initWithFrame: frame]
                : kind == kCombo ? [[NSComboBox alloc] initWithFrame: frame]
                : [[NSTextField alloc] initWithFrame: frame];
            field.stringValue = @"abc";
            field.delegate = p;
            p.field = field;
            [content addSubview: field];
        }
        if (hasButton) {
            p.button = [NSButton buttonWithTitle: @"b" target: p action: @selector(press:)];
            p.button.frame = NSMakeRect(220, 20, 80, 30);
            if (!explicitDefault) p.button.keyEquivalent = @"\r";
            [content addSubview: p.button];
        }
        if (hasButton && explicitDefault) p.window.defaultButtonCell = p.button.cell;
        [p.window makeKeyAndOrderFront: nil];
        spin(0.05);
        if (idle) {
            [p.window makeFirstResponder: nil];
            key(p, @"\r", 36, 0);
            printf("idle method=%s button-by=%s default-cell-is-button=%d events=%s\n", methodNames[method],
                explicitDefault ? "cell" : "key",
                p.window.defaultButtonCell == p.button.cell, taken().UTF8String);
            [p.window orderOut: nil];
            return;
        }
        if (kind == kViewTable) {
            [p.table layoutSubtreeIfNeeded];
            p.field = [p.table viewAtColumn: 0 row: 0 makeIfNecessary: YES];
        }
        p.subject = kind == kCellTable ? p.table : p.field;
        p.previous.nextKeyView = p.subject;
        p.subject.nextKeyView = p.next;
        p.next.nextKeyView = p.previous;
        // Without a target the action goes up the responder chain, to the window's delegate.
        p.window.delegate = (id) p;
        if (hasTarget) p.subject.target = p;
        if (hasAction) p.subject.action = @selector(act:);
        if (actionCell) actionCell.sendsActionOnEndEditing = sendsOnEnd;
        else ((NSTextFieldCell *) p.field.cell).sendsActionOnEndEditing = sendsOnEnd;
        if (kind == kCellTable) {
            [p.window makeFirstResponder: p.table];
            [p.table selectRowIndexes: [NSIndexSet indexSetWithIndex: 0] byExtendingSelection: NO];
            [p.table editColumn: 0 row: 0 withEvent: nil select: YES];
        } else {
            [p.window makeFirstResponder: p.field];
        }
        NSText *editor = p.subject.currentEditor;
        printf("case method=%s target=%d button-by=%s kind=%s key=%s changed=%d action=%d sendsOnEnd=%d actionMoves=%d defaultButton=%d\n",
            methodNames[method], hasTarget, explicitDefault ? "cell" : "key",
            kindNames[kind], keyNames[which], changed, hasAction, sendsOnEnd, moves, hasButton);
        if (!editor) {
            printf("  no-editor\n");
        } else {
            if (changed) [(NSTextView *) editor insertText: @"abcd" replacementRange: editor.selectedRange];
            spin(kind == kSearch ? 0.7 : 0.05);
            printf("  before: key-window=%d events=%s %s\n", p.window.isKeyWindow,
                taken().UTF8String, state(p).UTF8String);
            if (which == kReturn) key(p, @"\r", 36, 0);
            else if (which == kTab) key(p, @"\t", 48, 0);
            else if (which == kBacktab) key(p, [NSString stringWithFormat: @"%C", (unichar) 0x19], 48,
                NSEventModifierFlagShift);
            else if (which == kEscape) key(p, [NSString stringWithFormat: @"%C", (unichar) 0x1b], 53, 0);
            else {
                if (which == kFocusNext) [p.window makeFirstResponder: p.next];
                else if (which == kFocusNil) [p.window makeFirstResponder: nil];
                else [p.window endEditingFor: p.subject];
                spin(0.05);
            }
            NSText *now = p.subject.currentEditor;
            printf("  after: events=%s %s editor-object=%s\n", taken().UTF8String, state(p).UTF8String,
                now == nil ? "none" : now == editor ? "same" : "other");
            key(p, @"z", 6, 0);
            spin(kind == kSearch ? 0.7 : 0);
            printf("  typed-one: events=%s %s\n", taken().UTF8String, state(p).UTF8String);
        }
        fflush(stdout);
        [p.window makeFirstResponder: nil];
        spin(0.02);
        [events removeAllObjects];
        p.table.delegate = nil;
        p.table.dataSource = nil;
        [p.window orderOut: nil];
        [[NSNotificationCenter defaultCenter] removeObserver: p];
    }
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];
        [NSApp activateIgnoringOtherApps: YES];
        events = [NSMutableArray array];
        BOOL mayPost = CGPreflightPostEventAccess();
        printf("may-post-events=%d\n", mayPost);
        for (method = kSend; method <= kPress; method++) {
            if (method == kPress && !mayPost) break;
            for (explicitDefault = 0; explicitDefault < 2; explicitDefault++) {
                idle = YES;
                run(kText, kReturn, NO, NO, NO, NO, YES);
                idle = NO;
                for (int kind = kText; kind <= kCombo; kind++)
                    for (int action = 0; action < 2; action++)
                        for (int target = 0; target < 2; target++) {
                            if (kind != kText && action != target) continue;
                            hasTarget = target;
                            run(kind, kReturn, YES, action, NO, NO, YES);
                        }
                hasTarget = YES;
            }
        }
        explicitDefault = 0;
        method = kPost;
        int keys[] = { kReturn, kTab, kEscape };
        for (int kind = 0; kind < kKinds; kind++)
            for (int which = 0; which < 3; which++)
                for (int changed = 0; changed < 2; changed++)
                    for (int ends = 0; ends < 2; ends++)
                        run(kind, keys[which], changed, YES, ends, NO, NO);
        printf("done\n");
    }
    return 0;
}
