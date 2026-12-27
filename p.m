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
    // Which cells keep their state: cells 0, 4 and 8 are on before.
    int r[][5] = {{1, 5, 1, 1, 0}, {1, 5, 1, 0, 0}, {5, 2, 1, 1, 0}, {5, 2, 1, 0, 0}, {1, 5, 3, 1, 1}, {2, 3, 4, 1, 1}, {5, 3, 1, 1, 1}, {0, 8, 4, 1, 1}, {0, 8, 4, 1, 0}, {8, 0, 4, 0, 1}, {4, 4, 4, 1, 0}, {0, 2, -1, 1, 0}, {-1, 5, 2, 1, 0}, {3, -1, 2, 1, 0}};
    for (int i = 0; i < 14; i++) { int *q = r[i]; char nb[90], *n = nb; snprintf(n, 90, "from %d to %d anchor %d lit %d rect %d", q[0], q[1], q[2], q[3], q[4]); try(n, ^{ NSMatrix *m = make(NSListModeMatrix, 3, 3); [m setSelectionByRect: q[4]]; for (int k = 0; k < 9; k += 4) { [[[m cells] objectAtIndex: k] setState: 1]; [[[m cells] objectAtIndex: k] setHighlighted: YES]; } [m setSelectionFrom: q[0] to: q[1] anchor: q[2] highlight: q[3]]; show(n, m); [m removeFromSuperview]; }); }
    for (int mode = 0; mode < 4; mode++) { char nb[90], *n = nb; snprintf(n, 90, "mode %d from 1 to 3 lit", mode); try(n, ^{ NSMatrix *m = make(mode, 3, 3); show("  new", m); [m setSelectionFrom: 1 to: 3 anchor: 1 highlight: YES]; show(n, m); [m setSelectionFrom: 3 to: 2 anchor: 1 highlight: YES]; show("  then 3 to 2", m); [m removeFromSuperview]; }); }
    for (int mode = 0; mode < 4; mode++) try("select", ^{ NSMatrix *m = make(mode, 2, 2); printf("mode %d\n", mode); [m selectCellAtRow: 0 column: 0]; [m selectCellAtRow: 1 column: 1]; show("  0 then 3", m); [m selectCellAtRow: 1 column: 1]; show("  3 again", m); [m selectCellAtRow: 5 column: 1]; show("  no such row", m); [m setState: NSOnState atRow: 0 column: 1]; show("  1 on", m); [m setState: NSOffState atRow: 0 column: 1]; show("  1 off", m); [m selectCellAtRow: 0 column: 1]; [m setState: NSOffState atRow: 0 column: 1]; show("  selected, off", m);
        [m setAllowsEmptySelection: YES]; [m selectCellAtRow: 0 column: 1]; [m setState: NSOffState atRow: 0 column: 1]; show("  empty allowed, off", m); [m selectAll: nil]; show("  all", m); [m deselectSelectedCell]; show("  deselectSelectedCell", m); [m removeFromSuperview]; });
    for (int mode = 0; mode < 4; mode++) try("renew", ^{ printf("renew mode %d\n", mode); int to[][2] = {{3, 3}, {2, 2}, {4, 4}, {1, 3}, {3, 1}}; for (int k = 0; k < 5; k++) { NSMatrix *m = make(mode, 3, 3); [m selectCellAtRow: 1 column: 1]; [m renewRows: to[k][0] columns: to[k][1]]; char n[40]; snprintf(n, 40, "  %dx%d", to[k][0], to[k][1]); show(n, m); [m removeFromSuperview]; } });
    for (int e = 0; e < 2; e++) for (int mode = 0; mode < 4; mode++) try("remove", ^{ NSMatrix *m = make(mode, 3, 3); [m setAllowsEmptySelection: e]; [m selectCellAtRow: 1 column: 1]; [m removeColumn: 1]; printf("empty %d mode %d", e, mode); show(" its column removed", m); C *c = [[[C alloc] initTextCell: @"n"] autorelease]; [c setTag: 50]; [m selectCellAtRow: 1 column: 1]; [m putCell: c atRow: 1 column: 1]; show("  replaced", m); [m removeFromSuperview]; });
    printf("done\n");
} return 0; }
