// Modifier clicks and drags in a list matrix, step by step.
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
static void run(NSMatrixMode mode, NSInteger rows, NSInteger cols, BOOL byRect, BOOL empty, const char *steps)
{
    NSMatrix *m = make(mode, rows, cols, empty);
    [m setSelectionByRect:byRect];
    char s[64];
    snprintf(s, 64, "== %dx%d rect %d empty %d", (int)rows, (int)cols, byRect, empty); show(s, m);
    for (NSString *step in [[NSString stringWithUTF8String:steps] componentsSeparatedByString:@" "]) {
        const char *t = [step UTF8String];
        NSUInteger f = *t == 'c' ? NSCommandKeyMask : *t == 's' ? NSShiftKeyMask : *t == 'k' ? NSControlKeyMask : *t == 'b' ? NSCommandKeyMask | NSShiftKeyMask : 0;
        drag(m, f, f ? t + 1 : t); show(t, m);
    }
    [m removeFromSuperview];
}
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 500, 300) styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:NO];
        run(NSListModeMatrix, 8, 1, YES, YES, "7 1 c4 c6 c4 c1 c6");
        run(NSListModeMatrix, 8, 1, YES, YES, "7 1 c3 c5 c7 c3 c7 c1");
        run(NSListModeMatrix, 8, 1, YES, YES, "7 2 s5 s3 s6 s0 s2");
        run(NSListModeMatrix, 8, 1, YES, YES, "7 1 c4 s6 s2 s4");
        run(NSListModeMatrix, 8, 1, YES, YES, "7 1 c4 c4 s6");
        run(NSListModeMatrix, 8, 1, YES, YES, "7 123 c345 c1 c234 c56 s7");
        run(NSListModeMatrix, 8, 1, YES, YES, "7 25 s76 c0 b3 k1 s3");
        run(NSListModeMatrix, 8, 1, YES, NO, "7 1 c1 c3 c1 c3");
        run(NSListModeMatrix, 8, 1, NO, YES, "7 2 s5 s3 c0 c3 s6");
        run(NSListModeMatrix, 3, 3, YES, YES, "8 0 s4 c8 s5 c4 c0");
        run(NSListModeMatrix, 3, 3, NO, YES, "8 1 s5 s3 c8 c4");
        NSMatrix *l = make(NSListModeMatrix, 8, 1, YES); drag(l, 0, "7"); [l deselectAllCells]; show("none", l); drag(l, NSShiftKeyMask, "3"); show("s3 with none selected", l);
        NSMatrix *r = make(NSRadioModeMatrix, 1, 5, YES);
        [r selectCellAtRow:0 column:2]; [[r cellAtRow:0 column:1] setState:1]; [[r cellAtRow:0 column:3] setState:1]; [r deselectSelectedCell]; show("radio, 2 off, 1 3 on", r);
        [r deselectSelectedCell]; show("radio, off again", r); [r deselectSelectedCell]; show("radio, off again", r);
        printf("PASS end\n");
    }
    return 0;
}
