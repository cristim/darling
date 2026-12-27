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
static BOOL viaWindow; static void click(int row, int col) {
    NSRect f = [m cellFrameAtRow: row column: col]; NSPoint p = [m convertPoint: NSMakePoint(NSMidX(f), NSMidY(f)) toView: nil];
    NSEvent *d = [NSEvent mouseEventWithType: NSEventTypeLeftMouseDown location: p modifierFlags: 0 timestamp: 0 windowNumber: [w windowNumber] context: nil eventNumber: 0 clickCount: 1 pressure: 1];
    NSEvent *u = [NSEvent mouseEventWithType: NSEventTypeLeftMouseUp location: p modifierFlags: 0 timestamp: 0 windowNumber: [w windowNumber] context: nil eventNumber: 0 clickCount: 1 pressure: 0];
    [NSApp postEvent: u atStart: NO]; if (viaWindow) [w sendEvent: d]; else [m mouseDown: d];
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; r = [[R alloc] init];
    w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    NSTextField *other = [[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 100, 24)] autorelease]; [[w contentView] addSubview: other];
    #define EACH for (NSCell *c in [m cells])
    for (int mode = 0; mode < 4; mode += 2) { printf("mode %d\n", mode);
        make(mode); [[[m cells] objectAtIndex: 3] setEnabled: NO]; printf("  select disabled 3:"); [m selectCellAtRow: 1 column: 1]; st(); printf("  focus:"); [w makeFirstResponder: m]; st(); printf("  selectText disabled 3:"); id c = [m selectTextAtRow: 1 column: 1]; printf(" ret %d", idx(c)); st();
        make(mode); { NSCell *c = [[m cells] objectAtIndex: 3]; [c setEditable: NO]; printf("  flags %d %d", [c isEditable], [c isSelectable]); [c setSelectable: YES]; printf(" %d %d", [c isEditable], [c isSelectable]); } printf("  select selectable 3:"); [m selectCellAtRow: 1 column: 1]; st(); printf("  focus:"); [w makeFirstResponder: m]; st(); c = [m selectTextAtRow: 1 column: 1]; printf("  selectText selectable 3: ret %d", idx(c)); st();
        make(mode); { NSCell *c = [[m cells] objectAtIndex: 3]; [c setEditable: NO]; [c setSelectable: NO]; } printf("  selectText plain 3:"); c = [m selectTextAtRow: 1 column: 1]; printf(" ret %d", idx(c)); st(); printf("  select plain 3:"); [m selectCellAtRow: 1 column: 1]; st(); printf("  focus:"); [w makeFirstResponder: m]; st();
        make(mode); [m selectCellAtRow: 0 column: 0]; type(@"bbbbbb"); printf("  typed, select the same:"); [m selectCellAtRow: 0 column: 0]; st(); type(@"cc"); printf("  typed, deselectAll:"); [m deselectAllCells]; st(); type(@"dd"); printf("  typed, deselectSelected:"); [m deselectSelectedCell]; st();
        make(mode); [m setAllowsEmptySelection: YES]; [m selectCellAtRow: 0 column: 0]; type(@"bbbbbb"); printf("  typed, select none:"); [m selectCellAtRow: -1 column: -1]; st();
        make(mode); [m selectCellAtRow: 0 column: 0]; type(@"bbbbbb"); printf("  typed, setState 3:"); [m setState: NSOnState atRow: 1 column: 1]; st(); printf("  selectAll:"); [m selectAll: nil]; st();
        make(mode); [[[m cells] objectAtIndex: 1] setEditable: NO]; [[[m cells] objectAtIndex: 1] setSelectable: NO]; [[[m cells] objectAtIndex: 2] setEnabled: NO]; [m selectTextAtRow: 0 column: 0]; printf("  Tab over plain 1, disabled 2:"); [(NSTextView *) [m currentEditor] insertTab: nil]; st(); printf("  Backtab:"); [(NSTextView *) [m currentEditor] insertBacktab: nil]; st();
        make(mode); [other setNextKeyView: m]; [m setNextKeyView: other]; [m selectTextAtRow: 2 column: 1]; printf("  Tab from the last, next view:"); [(NSTextView *) [m currentEditor] insertTab: nil]; printf(" other %d", [other currentEditor] != nil); st();
        make(mode); [other setNextKeyView: m]; [m setNextKeyView: other]; [m selectTextAtRow: 0 column: 0]; printf("  Backtab from the first, next view:"); [(NSTextView *) [m currentEditor] insertBacktab: nil]; printf(" other %d", [other currentEditor] != nil); st();
        make(mode); [other setNextKeyView: m]; [m setNextKeyView: other]; [m setTabKeyTraversesCells: NO]; [m selectTextAtRow: 0 column: 0]; printf("  Tab, no traversal, next view:"); [(NSTextView *) [m currentEditor] insertTab: nil]; printf(" other %d", [other currentEditor] != nil); st(); [other setNextKeyView: nil];
        make(mode); [m setHidden: YES]; [m selectCellAtRow: 1 column: 1]; printf("  hidden, select 3:"); st(); [m setHidden: NO];
        [w makeFirstResponder: nil]; [m removeFromSuperview]; [m selectCellAtRow: 1 column: 1]; printf("  no window, select 3:"); st(); c = [m selectTextAtRow: 1 column: 0]; printf("  no window, selectText 2: ret %d", idx(c)); st();
        for (int sel = 0; sel < 2; sel++) { make(mode); [m removeFromSuperview]; [m release]; NSBrowserCell *p = [[[NSBrowserCell alloc] initTextCell: @"a"] autorelease]; [p setEditable: YES]; [p setLeaf: YES]; m = [[NSMatrix alloc] initWithFrame: NSMakeRect(10, 100, 200, 100) mode: mode prototype: p numberOfRows: 3 numberOfColumns: 2]; [m setCellSize: NSMakeSize(80, 20)]; [m setDelegate: (id) r]; [[w contentView] addSubview: m]; printf("  browser cells, %s:", sel ? "select 3" : "focus"); if (sel) [m selectCellAtRow: 1 column: 1]; else [w makeFirstResponder: m]; st(); }
    }
    NSForm *f = [[NSForm alloc] initWithFrame: NSMakeRect(10, 100, 200, 100)]; [w makeFirstResponder: nil]; [m removeFromSuperview]; m = f; [f addEntry: @"x"]; [f addEntry: @"yy"]; [[f cellAtIndex: 1] setStringValue: @"aa"]; [[f cellAtIndex: 0] setStringValue: @"a"]; [f setDelegate: (id) r]; [[w contentView] addSubview: f];
    printf("form\n  selectTextAtIndex 1:"); [f selectTextAtIndex: 1]; st(); printf("  7:"); @try { [f selectTextAtIndex: 7]; } @catch (id e) { printf(" RAISED"); } st(); m = [f retain];
    printf("clicks\n");
    for (int v = 0; v < 2; v++) for (int mode = 0; mode < 4; mode++) { viaWindow = v; make(mode); printf("  mode %d %s click 3:", mode, v ? "window" : "matrix"); click(1, 1); st(); }
    for (int d = 0; d < 2; d++) { viaWindow = YES; make(2); if (d) [m setDelegate: nil]; [m setTarget: nil]; [m setAction: NULL]; [w makeKeyAndOrderFront: nil]; printf("  mode 2 shown window, delegate %d, click 3:", !d); click(1, 1); st(); }
    printf("done\n");
} return 0; }
