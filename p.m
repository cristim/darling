// Black-box probe of public NSMatrix: radio matrices of text cells, clicks, decoded matrices. Numbers only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static NSWindow *w;
static NSCell *cellOf(int kind) { // 0 editable, 1 selectable, 2 disabled editable, 3 plain text, 4 check box
    if (kind == 4) { NSButtonCell *b = [[[NSButtonCell alloc] initTextCell: @"x"] autorelease]; [b setButtonType: NSSwitchButton]; [b setImage: nil]; return b; }
    NSTextFieldCell *c = [[[NSTextFieldCell alloc] initTextCell: @"x"] autorelease]; [c setEditable: kind == 0 || kind == 2]; [c setSelectable: kind < 3]; [c setEnabled: kind != 2]; return c;
}
static NSMatrix *make(NSMatrixMode mode, int kind, int rows, int cols, BOOL inWindow) {
    NSMatrix *m = [[[NSMatrix alloc] initWithFrame: NSMakeRect(0, 0, 200, 100) mode: mode prototype: cellOf(kind) numberOfRows: rows numberOfColumns: cols] autorelease];
    for (NSUInteger i = 0; i < [[m cells] count]; i++) [[[m cells] objectAtIndex: i] setTag: i]; [m setCellSize: NSMakeSize(60, 20)]; if (inWindow) [[w contentView] addSubview: m]; return m;
}
static void show(const char *n, NSMatrix *m) {
    printf("%s: states", n); for (NSCell *c in [m cells]) printf(" %d", (int) [c state]); printf(" lit"); for (NSCell *c in [m cells]) printf("%d", [c isHighlighted]);
    printf(" cell %d key %d editing %d\n", [m selectedCell] ? (int) [[m selectedCell] tag] : -1, [m keyCell] ? (int) [[m keyCell] tag] : -1, [m currentEditor] != nil);
}
static void click(NSMatrix *m, int row, int col) {
    NSRect r = [m cellFrameAtRow: row column: col]; NSPoint p = [m convertPoint: NSMakePoint(NSMinX(r) + 8, NSMidY(r)) toView: nil];
    NSEvent *(^e)(NSEventType) = ^(NSEventType t) { return [NSEvent mouseEventWithType: t location: p modifierFlags: 0 timestamp: 1 windowNumber: [w windowNumber] context: nil eventNumber: 1 clickCount: 1 pressure: 1]; };
    [NSApp postEvent: e(NSLeftMouseUp) atStart: NO]; [m mouseDown: e(NSLeftMouseDown)];
}
static void try(const char *n, void (^b)(void)) { @try { b(); } @catch (NSException *x) { printf("%s raised\n", n); } [w makeFirstResponder: nil]; for (NSView *v in [[[[w contentView] subviews] copy] autorelease]) [v removeFromSuperview]; }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 500, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    for (int in = 0; in < 2; in++) for (int kind = 0; kind < 5; kind++) { printf("radio kind %d window %d\n", kind, in);
        try("new", ^{ NSMatrix *m = make(NSRadioModeMatrix, kind, 3, 1, in); show("  new", m); [m renewRows: 2 columns: 1]; show("  renewed", m); });
        try("remove", ^{ NSMatrix *m = make(NSRadioModeMatrix, kind, 3, 1, in); [m selectCellAtRow: 1 column: 0]; show("  selected 1", m); [m removeRow: 1]; show("  its row removed", m); });
        try("state", ^{ NSMatrix *m = make(NSRadioModeMatrix, kind, 3, 1, in); [m setState: NSOnState atRow: 2 column: 0]; show("  2 on", m); [m setState: NSOffState atRow: 2 column: 0]; show("  2 off", m); });
        try("range", ^{ NSMatrix *m = make(NSRadioModeMatrix, kind, 3, 1, in); [m setSelectionFrom: 0 to: 2 anchor: 0 highlight: YES]; show("  range to 2", m); });
        try("grow", ^{ NSMatrix *m = [[[NSMatrix alloc] initWithFrame: NSMakeRect(0, 0, 200, 100) mode: NSRadioModeMatrix prototype: cellOf(kind) numberOfRows: 0 numberOfColumns: 0] autorelease]; if (in) [[w contentView] addSubview: m]; [m addColumn]; [m addRow]; show("  grown by a row", m); [m addRow]; show("  by another", m); });
    }
    try("mode", ^{ NSMatrix *m = make(NSTrackModeMatrix, 4, 2, 2, YES); [m setMode: NSRadioModeMatrix]; show("set to radio", m); });
    try("on already", ^{ NSMatrix *m = make(NSRadioModeMatrix, 4, 2, 1, YES); NSCell *c = cellOf(4); [c setTag: 9]; [c setState: NSOnState]; [m insertRow: 1 withCells: @[c]]; show("inserted a cell that is on", m); });
    for (int mode = 0; mode < 4; mode++) try("click", ^{ char n[60]; NSMatrix *m = make(mode, 4, 2, 2, YES); [m setCellSize: NSMakeSize(60, 20)]; [[m cellAtRow: 1 column: 0] setState: NSOnState]; [[m cellAtRow: 1 column: 1] setState: NSOnState]; snprintf(n, 60, "click mode %d before", mode); show(n, m); click(m, 0, 1); show("  clicked 1", m); click(m, 0, 1); show("  again", m); click(m, 1, 0); show("  clicked 2", m); });
    for (int mode = 0; mode < 4; mode++) for (int e = 0; e < 2; e++) for (int sel = 0; sel < 3; sel++) try("decoded", ^{ char n[80]; NSMatrix *m = make(mode, 4, 2, 2, NO); [m setAllowsEmptySelection: e]; [m setSelectionByRect: e]; if (sel) { [m selectCellAtRow: 0 column: 1]; if (sel == 2) [[m selectedCell] setState: NSOffState]; } [[m cellAtRow: 1 column: 1] setState: NSOnState]; snprintf(n, 80, "archive mode %d empty %d sel %d", mode, e, sel); show(n, m); NSMatrix *d = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: m]]; printf("  mode %d empty %d rect %d", (int) [d mode], [d allowsEmptySelection], [d isSelectionByRect]); show(" decoded", d); });
    try("table", ^{ NSTextField *f = [[[NSTextField alloc] initWithFrame: NSMakeRect(0, 0, 100, 22)] autorelease]; [[w contentView] addSubview: f]; NSTableView *t = [[[NSTableView alloc] initWithFrame: NSMakeRect(0, 0, 100, 100)] autorelease]; [[w contentView] addSubview: t]; printf("table abort idle %d\n", [t abortEditing]); });
    // The archive for the test: check boxes in highlight mode, two of them on.
    NSMatrix *m = make(NSHighlightModeMatrix, 4, 2, 2, NO); NSColor *plain = [NSColor colorWithDeviceWhite: 1 alpha: 1]; [m setBackgroundColor: plain]; [m setCellBackgroundColor: plain]; NSButtonCell *(^pb)(void) = ^{ NSButtonCell *b = [[[NSButtonCell alloc] initTextCell: @"x"] autorelease]; [b setButtonType: NSPushOnPushOffButton]; return b; };
    for (int i = 0; i < 4; i++) { NSButtonCell *b = pb(); [b setTag: i]; [m putCell: b atRow: i / 2 column: i % 2]; } [m setPrototype: pb()]; [m setAllowsEmptySelection: YES]; [[m cellAtRow: 0 column: 1] setState: NSOnState]; [[m cellAtRow: 1 column: 1] setState: NSOnState];
    NSDictionary *p = [NSPropertyListSerialization propertyListWithData: [NSKeyedArchiver archivedDataWithRootObject: m] options: 0 format: NULL error: NULL]; int bad = 0;
    for (id x in [p objectForKey: @"$objects"]) { if ([x isKindOfClass: [NSData class]] && [x length] > 64) bad++; if ([x isKindOfClass: [NSDictionary class]]) { if ([x objectForKey: @"NSICC"]) bad++; for (id v in [x allValues]) if ([v isKindOfClass: [NSData class]] && [v length] > 64) bad++; } }
    NSData *d = [NSPropertyListSerialization dataWithPropertyList: p format: NSPropertyListBinaryFormat_v1_0 options: 0 error: NULL]; printf("archive bad %d size %d\n", bad, (int) [d length]);
    if (!bad) { NSString *b = [d base64EncodedStringWithOptions: 0]; printf("B64 %s\n", [b UTF8String]); }
    printf("done\n");
} return 0; }
