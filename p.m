// Which cells a list matrix reports after drags and modifier clicks; radio cells switched off; a rectangle step without an anchor.
#import <AppKit/AppKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static NSWindow *window;
static NSMatrix *make(NSMatrixMode mode, NSInteger rows, NSInteger cols, BOOL empty)
{
    NSButtonCell *cell = [[[NSButtonCell alloc] initTextCell:@"x"] autorelease];
    [cell setButtonType:NSPushOnPushOffButton];
    NSMatrix *m = [[[NSMatrix alloc] initWithFrame:NSMakeRect(0, 0, 300, 200) mode:mode prototype:cell numberOfRows:rows numberOfColumns:cols] autorelease];
    [m setCellSize:NSMakeSize(60, 20)];
    [m setAllowsEmptySelection:empty];
    for (NSUInteger i = 0; i < [[m cells] count]; i++) [[[m cells] objectAtIndex:i] setTag:i];
    [[window contentView] addSubview:m];
    return m;
}
static void show(const char *what, NSMatrix *m)
{
    printf("%-34s states ", what);
    for (NSCell *c in [m cells]) printf("%d", (int)[c state]);
    printf(" lit "); for (NSCell *c in [m cells]) printf("%d", [c isHighlighted]);
    printf(" selected %d, selectedCells", [m selectedCell] ? (int)[[m selectedCell] tag] : -1);
    for (NSCell *c in [m selectedCells]) printf(" %d", (int)[c tag]);
    printf("\n");
}
// Mouse down on the first cell of the path, drag along it, up on the last one.
static void drag(NSMatrix *m, NSUInteger flags, const char *path)
{
    size_t n = strlen(path);
    NSEvent *down = nil;
    NSPoint p = NSZeroPoint;
    NSTimeInterval t = [[NSProcessInfo processInfo] systemUptime];
    for (size_t i = 0; i <= n; i++) {
        if (i < n) { NSInteger k = path[i] - '0', c = [m numberOfColumns]; NSRect r = [m cellFrameAtRow:k / c column:k % c]; p = [m convertPoint:NSMakePoint(NSMidX(r), NSMidY(r)) toView:nil]; }
        NSEvent *e = [NSEvent mouseEventWithType:i == 0 ? NSLeftMouseDown : i < n ? NSLeftMouseDragged : NSLeftMouseUp location:p modifierFlags:flags timestamp:t + 0.01 * i
                                    windowNumber:[window windowNumber] context:nil eventNumber:1 clickCount:1 pressure:i < n];
        if (i == 0) down = e; else [NSApp postEvent:e atStart:NO];
    }
    [m mouseDown:down];
}
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 500, 300) styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:NO];
        NSMatrix *m = make(NSListModeMatrix, 5, 1, YES);
        drag(m, 0, "0"); show("list click 0", m);
        drag(m, 0, "010"); show("list drag 0 1 0", m);
        drag(m, 0, "0121"); show("list drag 0 1 2 1", m);
        drag(m, 0, "3210"); show("list drag 3 to 0", m);
        const struct { const char *name; NSUInteger flags; } mods[] = {{"control", NSControlKeyMask}, {"command", NSCommandKeyMask}, {"shift", NSShiftKeyMask}};
        for (int i = 0; i < 3; i++) {
            char s[64];
            drag(m, 0, "01"); show("list drag 0 1", m);
            drag(m, mods[i].flags, "1"); snprintf(s, 64, "then %s click 1", mods[i].name); show(s, m);
            drag(m, mods[i].flags, "3"); snprintf(s, 64, "then %s click 3", mods[i].name); show(s, m);
            drag(m, mods[i].flags, "0"); snprintf(s, 64, "then %s click 0", mods[i].name); show(s, m);
        }
        [[m cellAtRow:1 column:0] setEnabled:NO];
        drag(m, 0, "0123"); show("list drag over disabled 1", m);
        drag(m, 0, "01"); show("list drag onto disabled 1", m);
        for (int empty = 0; empty < 2; empty++) {
            NSMatrix *r = make(NSRadioModeMatrix, 1, 3, empty);
            [r selectCellAtRow:0 column:0]; [[r cellAtRow:0 column:1] setState:1]; show("radio, 1 also on", r);
            [r setState:0 atRow:0 column:1]; show("radio, 1 set off", r);
            [r setState:0 atRow:0 column:0]; show("radio, 0 set off", r);
        }
        for (int from = 0; from < 3; from++) {
            NSMatrix *b = make(NSListModeMatrix, 3, 3, YES); [b setSelectionByRect:YES];
            @try { [b setSelectionFrom:from to:2 * from + 2 anchor:-1 highlight:YES]; show("rect, anchor -1", b); }
            @catch (NSException *e) { printf("rect, anchor -1 raised, range exception %d\n", [[e name] isEqual:NSRangeException]); }
        }
        printf("PASS end\n");
    }
    return 0;
}
