// Black-box probe of public NSMatrix: which cell is edited, and which messages its delegate gets. Prints names, lengths, indexes.
#import <AppKit/AppKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static BOOL noBegin, noEnd; static NSWindow *w; static NSMatrix *m;
@interface R : NSObject @end
@implementation R
- (BOOL) control: (NSControl *) c textShouldBeginEditing: (NSText *) t { printf(" begin?"); return !noBegin; }
- (BOOL) control: (NSControl *) c textShouldEndEditing: (NSText *) t { printf(" end?"); return !noEnd; }
- (void) controlTextDidBeginEditing: (NSNotification *) n { printf(" began"); }
- (void) controlTextDidChange: (NSNotification *) n { printf(" changed"); }
- (void) controlTextDidEndEditing: (NSNotification *) n { printf(" ended"); }
- (BOOL) control: (NSControl *) c textView: (NSTextView *) v doCommandBySelector: (SEL) s { printf(" command"); return NO; }
- (void) act: (id) s { printf(" ACTION"); }
@end
@interface G : NSObject @end
@implementation G
- (BOOL) control: (NSControl *) c textShouldBeginEditing: (NSText *) t { printf(" GONE-begin?"); return YES; }
- (void) dealloc { printf(" dealloc"); [super dealloc]; }
@end
static R *r;
static int idx(id c) { NSUInteger i = c ? [[m cells] indexOfObjectIdenticalTo: c] : NSNotFound; return i == NSNotFound ? -1 : (int) i; }
static void st(void) {
    NSText *e = [m currentEditor]; NSResponder *f = [w firstResponder];
    printf(" [sel %d key %d edit %d first %s; lengths", idx([m selectedCell]), idx([m keyCell]), e ? (int) [[e string] length] - 1 : -1, f == m ? "matrix" : (e && f == e) ? "editor" : f == w ? "window" : "other");
    for (NSCell *c in [m cells]) printf(" %d", (int) [[c stringValue] length]); printf("]\n");
}
static void type(NSString *s) { [(NSTextView *) [m currentEditor] insertText: s replacementRange: NSMakeRange(NSNotFound, 0)]; }
static NSMatrix *make(int mode) {
    noBegin = noEnd = NO; [w makeFirstResponder: nil]; [m removeFromSuperview]; [m release];
    NSTextFieldCell *p = [[[NSTextFieldCell alloc] initTextCell: @""] autorelease]; [p setEditable: YES]; [p setSelectable: YES];
    m = [[NSMatrix alloc] initWithFrame: NSMakeRect(10, 100, 200, 100) mode: mode prototype: p numberOfRows: 3 numberOfColumns: 2];
    [m setCellSize: NSMakeSize(80, 20)]; [m setDelegate: (id) r]; [m setTarget: r]; [m setAction: @selector(act:)];
    for (int i = 0; i < 6; i++) [[[m cells] objectAtIndex: i] setStringValue: [@"aaaaaaaaa" substringToIndex: i + 1]];
    [[w contentView] addSubview: m]; return m;
}
static void click(int row, int col) {
    NSRect f = [m cellFrameAtRow: row column: col]; NSPoint p = [m convertPoint: NSMakePoint(NSMidX(f), NSMidY(f)) toView: nil];
    NSEvent *d = [NSEvent mouseEventWithType: NSEventTypeLeftMouseDown location: p modifierFlags: 0 timestamp: 0 windowNumber: [w windowNumber] context: nil eventNumber: 0 clickCount: 1 pressure: 1];
    NSEvent *u = [NSEvent mouseEventWithType: NSEventTypeLeftMouseUp location: p modifierFlags: 0 timestamp: 0 windowNumber: [w windowNumber] context: nil eventNumber: 0 clickCount: 1 pressure: 0];
    [NSApp postEvent: u atStart: NO]; [m mouseDown: d];
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; r = [[R alloc] init];
    w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    NSTextField *other = [[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 100, 24)] autorelease]; [[w contentView] addSubview: other];
    for (int mode = 0; mode < 4; mode++) {
        printf("mode %d\n", mode); make(mode); printf("  new:"); st();
        printf("  focus:"); [w makeFirstResponder: m]; st();
        printf("  leave:"); [w makeFirstResponder: nil]; st();
        make(mode); [m selectCellAtRow: 1 column: 1]; printf("  selected 3:"); st(); printf("  focus:"); [w makeFirstResponder: m]; st(); [w makeFirstResponder: nil]; printf("  left:"); st();
        make(mode); [m deselectAllCells]; printf("  deselected:"); st(); [w makeFirstResponder: m]; printf("  focus:"); st();
        make(mode); [m setKeyCell: [[m cells] objectAtIndex: 2]]; printf("  key 2:"); st(); [w makeFirstResponder: m]; printf("  focus:"); st();
        make(mode); [[[m cells] objectAtIndex: 0] setEnabled: NO]; printf("  0 disabled, focus:"); [w makeFirstResponder: m]; st();
        make(mode); [[[m cells] objectAtIndex: 0] setEditable: NO]; printf("  0 not editable, focus:"); [w makeFirstResponder: m]; st();
        make(mode); [[[m cells] objectAtIndex: 0] setEditable: NO]; [[[m cells] objectAtIndex: 0] setSelectable: NO]; printf("  0 not selectable, focus:"); [w makeFirstResponder: m]; st();
        make(mode); for (NSCell *c in [m cells]) { [c setEditable: NO]; [c setSelectable: NO]; } printf("  none selectable, focus:"); BOOL k = [w makeFirstResponder: m]; printf(" ret %d", k); st();
        make(mode); printf("  selectText:"); [m selectText: nil]; st();
        make(mode); [m selectCellAtRow: 1 column: 1]; printf("  selected 3, selectText:"); [m selectText: nil]; st();
        make(mode); printf("  selectText 2 0:"); id c = [m selectTextAtRow: 2 column: 0]; printf(" ret %d", idx(c)); st();
        type(@"bbbbbb"); printf("  typed:"); st(); noEnd = YES; printf("  no end, selectText 0 1:"); c = [m selectTextAtRow: 0 column: 1]; printf(" ret %d", idx(c)); st();
        printf("  no end, selectCell 0:"); [m selectCellAtRow: 0 column: 0]; st();
        noEnd = NO; printf("  end allowed, selectText 0 1:"); c = [m selectTextAtRow: 0 column: 1]; printf(" ret %d", idx(c)); st();
        printf("  selectText 9 9:"); c = [m selectTextAtRow: 9 column: 9]; printf(" ret %d", idx(c)); st();
        make(mode); [m selectTextAtRow: 0 column: 0]; type(@"bbbbbb"); printf("  typed, selectCell 5:"); [m selectCellAtRow: 2 column: 1]; st(); printf("  leave:"); [w makeFirstResponder: nil]; st();
        make(mode); [other setNextKeyView: m]; [m setNextKeyView: other]; [m selectTextAtRow: 0 column: 0]; printf("  Tab:"); [(NSTextView *) [m currentEditor] insertTab: nil]; st();
        type(@"bbbbbb"); printf("  typed:"); st(); noEnd = YES; printf("  no end, Tab:"); [(NSTextView *) [m currentEditor] insertTab: nil]; st(); noEnd = NO; printf("  Tab:"); [(NSTextView *) [m currentEditor] insertTab: nil]; st();
        printf("  Backtab:"); [(NSTextView *) [m currentEditor] insertBacktab: nil]; st(); printf("  Return:"); [(NSTextView *) [m currentEditor] insertNewline: nil]; st();
        make(mode); [m selectTextAtRow: 2 column: 1]; printf("  Tab from the last:"); [(NSTextView *) [m currentEditor] insertTab: nil]; st();
        make(mode); [m selectTextAtRow: 0 column: 0]; printf("  Backtab from the first:"); [(NSTextView *) [m currentEditor] insertBacktab: nil]; st();
        make(mode); [m setTabKeyTraversesCells: NO]; [m selectTextAtRow: 0 column: 0]; printf("  Tab, no traversal:"); [(NSTextView *) [m currentEditor] insertTab: nil]; st();
        make(mode); [m selectTextAtRow: 0 column: 0]; type(@"bbbbbb"); printf("  typed, abortEditing:"); BOOL a = [m abortEditing]; printf(" ret %d", a); st();
    }
    make(0); G *g = [[G alloc] init]; [m setDelegate: (id) g]; printf("delegate released:"); [g release]; printf(" delegate %s", [m delegate] ? "set" : "nil"); if (![m delegate]) { [w makeFirstResponder: m]; type(@"b"); } st();
    printf("mouse, may hang\n");
    for (int mode = 0; mode < 4; mode++) { if (mode == 2) continue;
        make(mode); printf("  mode %d click 3:", mode); click(1, 1); st(); if (![m currentEditor]) continue; type(@"bbbbbb"); printf("  typed:"); st(); noEnd = YES; printf("  no end, click 0:"); click(0, 0); st(); noEnd = NO; printf("  click 0:"); click(0, 0); st(); }
    make(2); printf("  mode 2 click 3:"); click(1, 1); st();
    printf("done\n");
} return 0; }
