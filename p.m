// Black-box probe of public NSMatrix selection. Prints numbers only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static NSWindow *w; static int sent;
@interface T : NSObject @end
@implementation T - (void) hit: (id) s { sent++; } - (void) sel: (id) s { sent += 100; } @end
@interface C : NSButtonCell @end
@implementation C - (NSComparisonResult) backwards: (NSCell *) o { return [o tag] < [self tag] ? NSOrderedAscending : NSOrderedDescending; } @end
static NSMatrix *make(NSMatrixMode mode, int rows, int cols) {
    C *p = [[[C alloc] initTextCell: @"x"] autorelease]; [p setButtonType: NSPushOnPushOffButton];
    NSMatrix *m = [[[NSMatrix alloc] initWithFrame: NSMakeRect(0, 0, 300, 200) mode: mode prototype: p numberOfRows: rows numberOfColumns: cols] autorelease];
    for (NSUInteger i = 0; i < [[m cells] count]; i++) [[[m cells] objectAtIndex: i] setTag: i]; [[w contentView] addSubview: m]; static T *t; if (!t) t = [T new]; [m setTarget: t]; [m setAction: @selector(hit:)]; return m;
}
static void show(const char *n, NSMatrix *m) {
    printf("%s: states", n); for (NSCell *c in [m cells]) printf(" %d", (int) [c state]); printf(" lit"); for (NSCell *c in [m cells]) printf("%d", [c isHighlighted]);
    printf(" selected"); for (NSCell *c in [m selectedCells]) printf(" %d", (int) [c tag]); printf(" cell %d at %d,%d sent %d\n", [m selectedCell] ? (int) [[m selectedCell] tag] : -1, (int) [m selectedRow], (int) [m selectedColumn], sent); sent = 0;
}
static void try(const char *n, void (^b)(void)) { @try { b(); } @catch (NSException *x) { printf("%s raised\n", n); } }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 500, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    int r[][4] = {{1, 5, 1, 0}, {1, 5, 1, 1}, {5, 1, 5, 0}, {5, 1, 1, 0}, {3, 7, 0, 0}, {3, 4, 8, 0}, {4, 4, 4, 0}, {2, 6, 2, 0}, {0, 8, -1, 0}, {1, 5, 3, 0}};
    for (int rect = 0; rect < 2; rect++) for (int i = 0; i < 10; i++) { int *q = r[i]; char nb[80], *n = nb; snprintf(n, 80, "list rect %d from %d to %d anchor %d lit %d", rect, q[0], q[1], q[2], q[3]); try(n, ^{ NSMatrix *m = make(NSListModeMatrix, 3, 3); [m setSelectionByRect: rect]; [m setSelectionFrom: q[0] to: q[1] anchor: q[2] highlight: q[3]]; show(n, m); [m removeFromSuperview]; }); }
    for (int mode = 0; mode < 4; mode++) { char nb[80], *n = nb; snprintf(n, 80, "mode %d from 1 to 3", mode); try(n, ^{ NSMatrix *m = make(mode, 3, 3); [m setSelectionFrom: 1 to: 3 anchor: 1 highlight: NO]; show(n, m); [m removeFromSuperview]; }); }
    try("extend", ^{ NSMatrix *m = make(NSListModeMatrix, 3, 3); [m setSelectionFrom: 0 to: 1 anchor: 0 highlight: NO]; [m setSelectionFrom: 0 to: 4 anchor: 0 highlight: NO]; show("then 0 to 4", m); [m setSelectionFrom: 7 to: 8 anchor: 7 highlight: NO]; show("then 7 to 8", m); [m setSelectionFrom: 7 to: 20 anchor: 7 highlight: NO]; show("then 7 to 20", m); [m removeFromSuperview]; });
    for (int mode = 0; mode < 4; mode++) try("moves", ^{ char n[80]; NSMatrix *m = make(mode, 3, 2); [m selectCellAtRow: 1 column: 1]; snprintf(n, 80, "mode %d selected 1,1", mode); show(n, m);
        [m insertRow: 0]; show("  row inserted before", m); [m insertColumn: 0]; show("  column inserted before", m); [m removeRow: 0]; show("  row removed before", m); [m removeColumn: 0]; show("  column removed before", m); [m sortUsingSelector: @selector(backwards:)]; show("  sorted backwards", m); [m removeRow: [m selectedRow] >= 0 ? [m selectedRow] : 1]; show("  its row removed", m); [m renewRows: 1 columns: 1]; show("  renewed 1x1", m); [m renewRows: 0 columns: 0]; show("  renewed 0x0", m); [m removeFromSuperview]; });
    for (int mode = 0; mode < 4; mode++) try("state", ^{ char n[80]; NSMatrix *m = make(mode, 2, 2); [m selectCellAtRow: 0 column: 0]; [m setState: NSOnState atRow: 1 column: 1]; snprintf(n, 80, "mode %d on at 1,1", mode); show(n, m); [m setState: NSOffState atRow: 1 column: 1]; show("  off at 1,1", m); [m deselectSelectedCell]; show("  deselectSelectedCell", m); [m selectCellAtRow: 1 column: 0]; [m deselectAllCells]; show("  deselectAllCells", m); [m setAllowsEmptySelection: YES]; [m deselectAllCells]; show("  allowed", m); [m selectAll: nil]; show("  selectAll", m); [m selectCellAtRow: -1 column: -1]; show("  select -1", m); printf("  select tag 3: %d, 9: %d\n", [m selectCellWithTag: 3], [m selectCellWithTag: 9]); show("  after", m); [m removeFromSuperview]; });
    NSTextField *f = [[[NSTextField alloc] initWithFrame: NSMakeRect(0, 0, 100, 22)] autorelease]; [[w contentView] addSubview: f]; [f setStringValue: @"old"]; printf("abort idle %d\n", [f abortEditing]); [w makeFirstResponder: f]; [(NSTextView *) [f currentEditor] insertText: @"new" replacementRange: NSMakeRange(NSNotFound, 0)];
    BOOL a = [f abortEditing]; printf("abort %d old %d editor %d first is window %d field %d again %d\n", a, [[f stringValue] isEqual: @"old"], [f currentEditor] != nil, [w firstResponder] == w, [w firstResponder] == f, [f abortEditing]);
    printf("done\n");
} return 0; }
