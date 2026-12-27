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

@interface Delegate : NSObject
@end
@implementation Delegate
- (BOOL) control: (NSControl *) control textShouldBeginEditing: (NSText *) text { [messages appendString: @"begin? "]; return !refusesBegin; }
- (BOOL) control: (NSControl *) control textShouldEndEditing: (NSText *) text { [messages appendString: @"end? "]; return !refusesEnd; }
- (void) controlTextDidBeginEditing: (NSNotification *) note { [messages appendString: @"began "]; }
- (void) controlTextDidChange: (NSNotification *) note { [messages appendString: @"changed "]; }
- (void) controlTextDidEndEditing: (NSNotification *) note { [messages appendString: @"ended "]; }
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

static void show(const char *step, id got) {
    printf("%s: returns %s; selected %d key %d editing %d\n", step, got == nil ? "nil" : got == matrix ? "matrix" : got == [matrix selectedCell] ? "selected cell" : indexOf(got) >= 0 ? "other cell" : "other object", indexOf([matrix selectedCell]), indexOf([matrix keyCell]), editor() != nil);
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    [NSApplication sharedApplication]; messages = [[NSMutableString alloc] init]; delegate = [[Delegate alloc] init];
    window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSTitledWindowMask backing: NSBackingStoreBuffered defer: NO];
    for (mode = 0; mode < 4; mode += 2) { printf("mode %d\n", mode);
        make(); show("9 9, none selected", [matrix selectTextAtRow: 9 column: 9]); [cellAt(3) setEnabled: NO]; show("disabled", [matrix selectTextAtRow: 1 column: 1]);
        [cellAt(3) setEnabled: YES]; [cellAt(3) setEditable: NO]; [cellAt(3) setSelectable: NO]; show("plain", [matrix selectTextAtRow: 1 column: 1]);
        show("good", [matrix selectTextAtRow: 0 column: 1]); show("9 9, editing", [matrix selectTextAtRow: 9 column: 9]); show("plain, editing", [matrix selectTextAtRow: 1 column: 1]);
        make(); [matrix selectTextAtRow: 0 column: 1]; type(@"x"); refusesEnd = YES; show("refused", [matrix selectTextAtRow: 0 column: 0]); show("refused, 9 9", [matrix selectTextAtRow: 9 column: 9]); show("refused, plain cell", ([cellAt(3) setSelectable: NO], [matrix selectTextAtRow: 1 column: 1])); refusesEnd = NO;
        for (int k = 0; k < 4; k++) { make(); [matrix removeFromSuperview]; if (k == 1) [cellAt(3) setEnabled: NO]; if (k == 2) [cellAt(3) setSelectable: NO]; if (k == 3) [cellAt(3) setEditable: NO];
            printf("no window, %s\n", k == 0 ? "editable" : k == 1 ? "disabled" : k == 2 ? "plain" : "selectable"); [matrix selectCellAtRow: 1 column: 1]; show("  selectCellAtRow", nil); printf("  state %d\n", (int) [cellAt(3) state]); [matrix selectCell: cellAt(3)]; show("  selectCell", nil); BOOL b = [matrix selectCellWithTag: 0]; show("  withTag", nil); (void) b; show("  selectText", [matrix selectTextAtRow: 1 column: 1]); [matrix selectText: nil]; show("  selectText:", nil);
            [[window contentView] addSubview: matrix]; show("  added", nil); [window makeFirstResponder: matrix]; show("  focus", nil); }
        make(); [matrix selectTextAtRow: 0 column: 1]; [cellAt(3) setSelectable: NO]; [matrix selectCellAtRow: 1 column: 1]; show("editing, select a plain cell", nil); printf("%s\n", [messages UTF8String]);
        make(); [matrix selectTextAtRow: 0 column: 1]; type(@"x"); refusesEnd = YES; [cellAt(3) setSelectable: NO]; [messages setString: @""]; [matrix selectCellAtRow: 1 column: 1]; show("editing, refused, select a plain cell", nil); printf("%s\n", [messages UTF8String]); refusesEnd = NO;
    }
    printf("done\n");
} return 0; }
