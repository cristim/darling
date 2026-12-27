#import <AppKit/AppKit.h>
#include <stdio.h>
static NSTextView *view; static NSScrollView *scroll;
static NSUInteger at(NSUInteger line, NSUInteger col) { return line * 11 + col; }
static void sweep(const char *name, CGFloat before, CGFloat after, CGFloat spacing, NSUInteger start, SEL c) {
    NSMutableString *s = [NSMutableString string];
    for (int i = 0; i < 40; i++) [s appendString: i ? @"\nWWWWWWWWWW" : @"WWWWWWWWWW"];
    [view setString: s]; [view setFont: [NSFont fontWithName: @"Helvetica" size: 20]];
    NSMutableParagraphStyle *p = [[NSMutableParagraphStyle alloc] init]; [p setParagraphSpacingBefore: before]; [p setParagraphSpacing: after]; [p setLineSpacing: spacing];
    [[view textStorage] addAttribute: NSParagraphStyleAttributeName value: p range: NSMakeRange(0, [s length])];
    NSLayoutManager *m = [view layoutManager]; [m ensureLayoutForTextContainer: [view textContainer]]; [view sizeToFit];
    NSRect f = [m lineFragmentRectForGlyphAtIndex: at(start, 0) effectiveRange: NULL], u = [m lineFragmentUsedRectForGlyphAtIndex: at(start, 0) effectiveRange: NULL];
    NSRect g = [m lineFragmentRectForGlyphAtIndex: at(39, 0) effectiveRange: NULL];
    printf("R %s start line %lu fragment %g..%g used %g..%g last %g..%g\nR  ", name, (unsigned long) start, NSMinY(f), NSMaxY(f), NSMinY(u), NSMaxY(u), NSMinY(g), NSMaxY(g));
    long last = -1;
    for (int h = 60; h < 260; h++) {
        [scroll setFrameSize: NSMakeSize(400, h)]; [view setSelectedRange: NSMakeRange(at(start, 5), 0)]; [view doCommandBySelector: c];
        long now = [view selectedRange].location; if (now != last) printf(" h%d:%ld.%ld", h, now / 11, now % 11); last = now;
    }
    printf("\n");
}
int main(void) { @autoreleasepool { [NSApplication sharedApplication];
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 400, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    scroll = [[NSScrollView alloc] initWithFrame: NSMakeRect(0, 0, 400, 200)]; [scroll setHasVerticalScroller: YES];
    view = [[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 385, 200)]; [view setVerticallyResizable: YES]; [view setMaxSize: NSMakeSize(1e6, 1e6)];
    [scroll setDocumentView: view]; [[w contentView] addSubview: scroll]; [w makeFirstResponder: view];
    SEL d = @selector(pageDown:), u = @selector(pageUp:);
    sweep("plain down", 0, 0, 0, 10, d); sweep("plain up", 0, 0, 0, 20, u);
    sweep("before down", 20, 0, 0, 10, d); sweep("before up", 20, 0, 0, 20, u);
    sweep("after down", 0, 20, 0, 10, d); sweep("after up", 0, 20, 0, 20, u);
    sweep("line down", 0, 0, 20, 10, d); sweep("line up", 0, 0, 20, 20, u);
    sweep("plain end", 0, 0, 0, 36, d); sweep("before end", 20, 0, 0, 37, d); sweep("after end", 0, 20, 0, 37, d); sweep("plain top", 0, 0, 0, 4, u); sweep("before top", 20, 0, 0, 3, u);
} return 0; }
