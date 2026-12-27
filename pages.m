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
static void run(CGFloat height, CGFloat keep, BOOL inScroll) {
    SEL pd = @selector(pageDown:), pu = @selector(pageUp:);
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 400, height) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    view = [[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 385, height)]; [view setVerticallyResizable: YES]; [view setMaxSize: NSMakeSize(1e6, 1e6)];
    if (inScroll) { scroll = [[NSScrollView alloc] initWithFrame: NSMakeRect(0, 0, 400, height)]; [scroll setHasVerticalScroller: YES]; [scroll setVerticalPageScroll: keep]; [scroll setDocumentView: view]; [[w contentView] addSubview: scroll]; }
    else [[w contentView] addSubview: view];
    [w makeFirstResponder: view]; fill(60, 0); printf("R == height %g keep %g in scroll %d\n", height, keep, inScroll);
    [view setSelectedRange: NSMakeRange(at(0, 5), 0)]; cmd("page down from 0", pd); cmd("page down", pd); cmd("page up", pu);
    [view scrollPoint: NSZeroPoint]; cmd("scroll page down", @selector(scrollPageDown:)); cmd("scroll page down", @selector(scrollPageDown:)); cmd("scroll page up", @selector(scrollPageUp:));
    [view scrollPoint: NSZeroPoint]; cmd("scroll line down", @selector(scrollLineDown:));
    // a page that stays in sight, and moves to and out of an edge that is half in sight
    [view scrollPoint: NSMakePoint(0, 10)]; [view setSelectedRange: NSMakeRange(at(5, 5), 0)]; [view scrollRangeToVisible: NSMakeRange(at(3, 0), 0)]; say("visible already");
    [view scrollRangeToVisible: NSMakeRange(at(0, 0), 0)]; say("half above");
    [view scrollPoint: NSMakePoint(0, 10)]; [view scrollRangeToVisible: NSMakeRange(at(9, 0), 0)]; say("just below or in");
    [view scrollPoint: NSMakePoint(0, 10)]; [view scrollRangeToVisible: NSMakeRange(at(10, 0), 0)]; say("below");
    [view scrollPoint: NSMakePoint(0, 10)]; [view scrollRangeToVisible: NSMakeRange(at(30, 0), 0)]; say("far below");
    [view scrollRangeToVisible: NSMakeRange(at(20, 0), 0)]; say("far above");
    [view scrollPoint: NSZeroPoint]; [view scrollRangeToVisible: NSMakeRange(at(12, 0), 40)]; say("four lines");
    [view scrollPoint: NSZeroPoint]; [view scrollRangeToVisible: NSMakeRange(at(12, 0), 200)]; say("nineteen lines");
}
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; run(230, 10, YES); run(230, 30, YES); run(240, 0, YES); run(230, 0, NO); } return 0; }
