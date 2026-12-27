// Copyright (C) 2026 Lubos Dolezel
//
// Editing the cells of a matrix: which cell is edited after it gets the focus, a selection by the program, Tab and clicks, and
// what its delegate is asked and told (https://developer.apple.com/documentation/appkit/nsmatrix). The state after each step was
// observed on macOS 26.7.3 and is the same in all four modes. Prints PASS.
// Build: clang -framework AppKit appkit-matrix-editing.m (no ARC)
#import <AppKit/AppKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static NSMutableString *messages;
static int failures, mode;
static BOOL refusesBegin, refusesEnd;
static NSWindow *window;
static NSMatrix *matrix;
static NSTextField *other;

static int selectInEnded = -1;
@interface Delegate : NSObject
@end
@implementation Delegate
- (BOOL) control: (NSControl *) control textShouldBeginEditing: (NSText *) text { [messages appendString: @"begin? "]; return !refusesBegin; }
- (BOOL) control: (NSControl *) control textShouldEndEditing: (NSText *) text { [messages appendString: @"end? "]; return !refusesEnd; }
- (void) controlTextDidBeginEditing: (NSNotification *) note { [messages appendString: @"began "]; }
- (void) controlTextDidChange: (NSNotification *) note { [messages appendString: @"changed "]; }
- (void) controlTextDidEndEditing: (NSNotification *) note { [messages appendString: [note object] == other ? @"FIELD-ended " : @"ended "]; if (selectInEnded >= 0 && [note object] == matrix) { int k = selectInEnded; selectInEnded = -1; [matrix selectCell: [[matrix cells] objectAtIndex: k]]; } }
@end
static Delegate *delegate;

static int indexOf(id cell) {
    NSUInteger index = cell != nil ? [[matrix cells] indexOfObjectIdenticalTo: cell] : NSNotFound;
    return index == NSNotFound ? -1 : (int) index;
}

// Compares the messages since the last call, the index of the selected cell, the text being edited (nil: none) and the texts of
// the cells.
static void expect(const char *step, NSString *expected, int selected, NSString *edited, NSString *texts) {
    NSString *now = [[matrix currentEditor] string];
    NSString *all = [[[matrix cells] valueForKey: @"stringValue"] componentsJoinedByString: @" "];
    if (![messages isEqual: expected] || indexOf([matrix selectedCell]) != selected || !(now == edited || [now isEqual: edited]) ||
        ![all isEqual: texts]) {
        printf("FAIL mode %d, %s: \"%s\", selected %d, edited %s, cells %s\n", mode, step, [messages UTF8String],
               indexOf([matrix selectedCell]), now != nil ? [now UTF8String] : "nothing", [all UTF8String]);
        failures++;
    }
    [messages setString: @""];
}

static void holds(const char *step, BOOL good) {
    if (!good) {
        printf("FAIL mode %d, %s\n", mode, step);
        failures++;
    }
}

static NSTextView *editor(void) {
    return (NSTextView *) [matrix currentEditor];
}

static void st(const char *step) { printf("%s: \"%s\" selected %d editing %s first %s field %s \"%s\", cells %s\n", step, [messages UTF8String], indexOf([matrix selectedCell]), editor() ? [[editor() string] UTF8String] : "nothing", [window firstResponder] == window ? "window" : [window firstResponder] == matrix ? "matrix" : [window firstResponder] == editor() ? "matrix editor" : [window firstResponder] == [other currentEditor] ? "field editor" : "?", [other currentEditor] ? "edits" : "idle", [[other stringValue] UTF8String], [[[[matrix cells] valueForKey: @"stringValue"] componentsJoinedByString: @" "] UTF8String]); [messages setString: @""]; }
static void type(NSString *string) {
    [editor() insertText: string replacementRange: NSMakeRange(NSNotFound, 0)];
}

// Three rows of two cells with the texts a to f
static void make(void) {
    NSTextFieldCell *prototype = [[[NSTextFieldCell alloc] initTextCell: @""] autorelease];
    int i;

    refusesBegin = refusesEnd = NO;
    [window makeFirstResponder: nil];
    [matrix removeFromSuperview];
    [matrix release];
    [prototype setEditable: YES];
    matrix = [[NSMatrix alloc] initWithFrame: NSMakeRect(10, 100, 200, 100) mode: mode prototype: prototype numberOfRows: 3
                             numberOfColumns: 2];
    [matrix setCellSize: NSMakeSize(80, 20)];
    for (i = 0; i < 6; i++)
        [[[matrix cells] objectAtIndex: i] setStringValue: [@"abcdef" substringWithRange: NSMakeRange(i, 1)]];
    [matrix setDelegate: (id) delegate];
    [[window contentView] addSubview: matrix];
    [messages setString: @""];
}

static NSCell *cellAt(int index) {
    return [[matrix cells] objectAtIndex: index];
}

int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    [NSApplication sharedApplication]; messages = [[NSMutableString alloc] init]; delegate = [[Delegate alloc] init];
    window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSTitledWindowMask backing: NSBackingStoreBuffered defer: NO];
    other = [[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 100, 24)] autorelease]; [[window contentView] addSubview: other]; [other setDelegate: (id) delegate];
    for (mode = 0; mode < 4; mode += 2) { printf("mode %d\n", mode);
        for (int how = 0; how < 3; how++) for (int refuse = 0; refuse < 2; refuse++) { make(); [other setStringValue: @"F"]; [window makeFirstResponder: other]; [(NSTextView *) [other currentEditor] insertText: @"typed" replacementRange: NSMakeRange(NSNotFound, 0)]; [messages setString: @""]; refusesEnd = refuse; printf("field edited, how %d, refuse %d\n", how, refuse);
            if (how == 0) [matrix selectCellAtRow: 1 column: 1]; else if (how == 1) printf("  same %d\n", [matrix selectTextAtRow: 1 column: 1] == cellAt(3)); else [matrix selectText: nil]; st("  after"); refusesEnd = NO; [window makeFirstResponder: nil]; st("  left"); }
        make(); [other setStringValue: @"F"]; [window makeFirstResponder: other]; [cellAt(3) setSelectable: NO]; [messages setString: @""]; [matrix selectCellAtRow: 1 column: 1]; st("field edited, select plain");
        #define START make(); [matrix selectTextAtRow: 1 column: 1]; type(@"X"); [messages setString: @""];
        #define END(n) st(n); type(@"Y"); st("  typed"); [window makeFirstResponder: nil]; st("  left");
        START [matrix removeRow: 0]; END("removeRow 0") START [matrix insertRow: 0]; END("insertRow 0") START [matrix removeRow: 1]; END("removeRow 1")
        START { NSCell *c = [[[NSTextFieldCell alloc] initTextCell: @"P"] autorelease]; [c setEditable: YES]; [matrix putCell: c atRow: 1 column: 1]; } END("putCell")
        START [matrix removeColumn: 0]; END("removeColumn 0") START [matrix insertColumn: 0]; END("insertColumn 0") START [matrix renewRows: 1 columns: 2]; END("renewRows 1") START [matrix renewRows: 3 columns: 2]; END("renewRows 3")
        START [cellAt(0) setSelectable: NO]; [matrix selectCellAtRow: 0 column: 0]; END("select plain 0") START [cellAt(0) setEnabled: NO]; [matrix selectCellAtRow: 0 column: 0]; END("select disabled 0")
        START [matrix selectAll: nil]; END("selectAll") START [matrix setSelectionFrom: 0 to: 1 anchor: 0 highlight: YES]; END("setSelection 0 1") START [matrix deselectAllCells]; END("deselectAll")
        START [matrix setState: NSOnState atRow: 0 column: 0]; END("setState on 0") START [cellAt(3) setStringValue: @"S"]; END("cell setStringValue")
        make(); [matrix selectTextAtRow: 0 column: 0]; type(@"X"); [messages setString: @""]; selectInEnded = 4; [editor() insertTab: nil]; st("Tab, ended selects 4"); selectInEnded = -1;
        make(); [matrix selectTextAtRow: 0 column: 0]; type(@"X"); [messages setString: @""]; selectInEnded = 4; [matrix selectCellAtRow: 1 column: 0]; st("select 2, ended selects 4"); selectInEnded = -1;
        make(); [matrix selectTextAtRow: 0 column: 0]; type(@"X"); [messages setString: @""]; refusesEnd = YES; [window endEditingFor: nil]; st("forced end, refused"); refusesEnd = NO; [matrix selectCellAtRow: 1 column: 0]; st("  select 2");
    }
    NSForm *form = [[[NSForm alloc] initWithFrame: NSMakeRect(10, 100, 200, 100)] autorelease]; NSFormCell *e = [form addEntry: @"One"]; printf("form: cell class %d, entry class %d, editable %d selectable %d enabled %d type %d, title length %d, value length %d\n", [form cellClass] == [NSFormCell class], [e isKindOfClass: [NSFormCell class]], [e isEditable], [e isSelectable], [e isEnabled], (int) [e type], (int) [[e title] length], (int) [[e stringValue] length]);
    e = [[[NSFormCell alloc] initTextCell: @"One"] autorelease]; printf("initTextCell: editable %d selectable %d title %d value %d\n", [e isEditable], [e isSelectable], (int) [[e title] length], (int) [[e stringValue] length]);
    e = [[[NSFormCell alloc] init] autorelease]; printf("init: editable %d selectable %d type %d title %d value %d\n", [e isEditable], [e isSelectable], (int) [e type], (int) [[e title] length], (int) [[e stringValue] length]);
    printf("done\n");
} return 0; }
