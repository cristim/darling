#import <AppKit/AppKit.h>
#include <stdio.h>
static NSTextView *view; static NSScrollView *scroll; static CGFloat lineHeight;
static void say(const char *what) {
    NSRange r = [view selectedRange]; NSRect v = [view visibleRect];
    NSString *s = [view string]; NSUInteger line = 0, start = 0;
    for (NSUInteger i = 0; i < r.location; i++) if ([s characterAtIndex: i] == '\n') { line++; start = i + 1; }
    NSUInteger eline = 0, estart = 0;
    for (NSUInteger i = 0; i < NSMaxRange(r); i++) if ([s characterAtIndex: i] == '\n') { eline++; estart = i + 1; }
    printf("R %-34s line %lu col %lu", what, (unsigned long) line, (unsigned long) (r.location - start));
    if (r.length) printf(" .. line %lu col %lu", (unsigned long) eline, (unsigned long) (NSMaxRange(r) - estart));
    printf(" | top %.1f (%.2f lines) height %.1f\n", v.origin.y, v.origin.y / lineHeight, v.size.height);
}
static void cmd(const char *what, SEL c) { [view doCommandBySelector: c]; say(what); }
static NSUInteger at(NSUInteger line, NSUInteger col) {
    NSString *s = [view string]; NSUInteger i = 0; while (line) if ([s characterAtIndex: i++] == '\n') line--; return i + col;
}
static void fill(NSUInteger lines, NSUInteger shortEvery) {
    NSMutableString *s = [NSMutableString string];
    for (NSUInteger i = 0; i < lines; i++) { if (i) [s appendString: @"\n"]; [s appendString: shortEvery && i % shortEvery == 0 ? @"i" : @"WWWWWWWWWW"]; }
    [view setString: s]; [view setFont: [NSFont fontWithName: @"Helvetica" size: 20]]; [view layoutManager];
    [[view layoutManager] ensureLayoutForTextContainer: [view textContainer]]; [view sizeToFit]; [view scrollPoint: NSZeroPoint];
    lineHeight = [[view layoutManager] lineFragmentRectForGlyphAtIndex: 0 effectiveRange: NULL].size.height;
}
static void run(CGFloat height, BOOL tk1) {
    SEL pd = @selector(pageDown:), pu = @selector(pageUp:), pde = @selector(pageDownAndModifySelection:), pue = @selector(pageUpAndModifySelection:);
    SEL d = @selector(moveDown:), u = @selector(moveUp:);
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 400, height) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    scroll = [[NSScrollView alloc] initWithFrame: NSMakeRect(0, 0, 400, height)]; [scroll setHasVerticalScroller: YES];
    view = [[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 385, height)]; [view setVerticallyResizable: YES]; [view setMaxSize: NSMakeSize(1e6, 1e6)];
    [scroll setDocumentView: view]; [[w contentView] addSubview: scroll]; [w makeFirstResponder: view];
    fill(60, 0); printf("R == height %g line height %g pageScroll %g\n", height, lineHeight, [scroll verticalPageScroll]);
    [view setSelectedRange: NSMakeRange(at(2, 5), 0)]; say("start");
    for (int i = 0; i < 3; i++) cmd("page down", pd);
    cmd("page up", pu); cmd("page up", pu); cmd("page up", pu); cmd("page up", pu); cmd("page up at start", pu);
    [view scrollPoint: NSMakePoint(0, 100000)]; [view setSelectedRange: NSMakeRange(at(55, 5), 0)]; say("near the end");
    cmd("page down", pd); cmd("page down", pd); cmd("page up", pu);
    [view scrollPoint: NSZeroPoint]; [view setSelectedRange: NSMakeRange(at(30, 5), 0)]; say("caret out of sight");
    cmd("page down", pd); [view scrollPoint: NSZeroPoint]; [view setSelectedRange: NSMakeRange(at(30, 5), 0)]; cmd("out of sight, page up", pu);
    [view scrollPoint: NSZeroPoint]; [view setSelectedRange: NSMakeRange(at(2, 5), 0)]; say("extend");
    cmd("extend down", pde); cmd("extend down", pde); cmd("extend up", pue); cmd("extend up", pue); cmd("extend up", pue);
    [view scrollPoint: NSZeroPoint]; [view setSelectedRange: NSMakeRange(at(2, 5), 14)]; cmd("selection, page down", pd);
    [view scrollPoint: NSMakePoint(0, 20 * lineHeight)]; [view setSelectedRange: NSMakeRange(at(22, 5), 14)]; cmd("selection, page up", pu);
    [view scrollPoint: NSZeroPoint]; [view setSelectedRange: NSMakeRange(at(2, 5), 0)]; cmd("scroll page down", @selector(scrollPageDown:)); cmd("scroll page up", @selector(scrollPageUp:));
    cmd("scroll to end", @selector(scrollToEndOfDocument:)); cmd("scroll to start", @selector(scrollToBeginningOfDocument:));
    // the x position across short lines: a page lands on some, then go on
    fill(60, 2); [view setSelectedRange: NSMakeRange(at(1, 7), 0)]; say("short lines");
    cmd("page down", pd); cmd("down", d); cmd("down", d); cmd("page down", pd); cmd("page up", pu); cmd("up", u); cmd("up", u);
    // the x position after a resize, a scroll and a font change
    fill(20, 2); [view setSelectedRange: NSMakeRange(at(1, 7), 0)]; cmd("down to short", d); [view setFrameSize: NSMakeSize(300, 2000)]; cmd("resized, down", d);
    [view setAlignment: NSTextAlignmentRight]; [view setSelectedRange: NSMakeRange(at(1, 3), 0)]; cmd("right aligned, down", d); [view setFrameSize: NSMakeSize(380, 2000)]; cmd("resized, down", d);
    [view setSelectedRange: NSMakeRange(at(1, 3), 0)]; cmd("right aligned again, down", d); cmd("down", d);
}
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; run(230, YES); run(75, YES); run(20, YES); } return 0; }
