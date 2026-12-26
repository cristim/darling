// CFLAGS: -framework Foundation -framework AppKit
/*
 * A TextKit 2 text view does not send -layoutManager to its text container: Apple Notes' container
 * forbids it. A container in a TextKit 1 stack is still asked, and lays the text out.
 */
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;
static void expect(BOOL ok, const char *what)
{
    printf("%s %s\n", ok ? "PASS" : "FAIL", what);
    if (!ok) failures++;
}

static int calls;
static id asked;

@interface ForbiddingContainer : NSTextContainer
@end
@implementation ForbiddingContainer
- (NSLayoutManager *)layoutManager { calls++; asked = self; return nil; }
@end

@interface CountingContainer : NSTextContainer
@end
@implementation CountingContainer
- (NSLayoutManager *)layoutManager { calls++; return [super layoutManager]; }
@end

static void report(const char *tag, const char *name)
{
    printf("count %s %s: %d\n", tag, name, calls);
    calls = 0;
}

static void step(const char *tag, const char *name)
{
    char what[128];
    snprintf(what, sizeof what, "%s: %s sends no -layoutManager to the container", tag, name);
    if (tag[2] == '2')
        expect(calls == 0, what);
    report(tag, name);
}

static void exercise(const char *tag, NSTextView *view)
{
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 300, 200) styleMask:NSWindowStyleMaskTitled
                                                     backing:NSBackingStoreBuffered defer:NO];
    [window setReleasedWhenClosed:NO];
    NSScrollView *scroll = [[[NSScrollView alloc] initWithFrame:NSMakeRect(0, 0, 300, 200)] autorelease];
    [scroll setHasVerticalScroller:YES];
    [view setVerticallyResizable:YES];
    [view setMaxSize:NSMakeSize(1e7, 1e7)];
    [view setAutoresizingMask:NSViewWidthSizable];
    calls = 0;
    [scroll setDocumentView:view];
    [[window contentView] addSubview:scroll];
    step(tag, "into scroll view");
    [scroll tile];
    [scroll setFrame:NSMakeRect(0, 0, 260, 160)];
    [scroll tile];
    step(tag, "tile");
    [view sizeToFit];
    step(tag, "sizeToFit");
    NSMutableString *text = [NSMutableString string];
    for (int i = 0; i < 40; i++)
        [text appendFormat:@"line %d\n", i];
    [view setString:text];
    [view sizeToFit];
    step(tag, "set text");
    [window makeFirstResponder:view];
    [view setSelectedRange:NSMakeRange(2, 9)];
    [view setSelectedRange:NSMakeRange(3, 0)];
    step(tag, "select");
    [view insertText:@"x" replacementRange:NSMakeRange(NSNotFound, 0)];
    [view moveDown:nil];
    [view moveToEndOfLine:nil];
    [view scrollRangeToVisible:[view selectedRange]];
    step(tag, "type and move");
    NSBitmapImageRep *rep = [view bitmapImageRepForCachingDisplayInRect:[view visibleRect]];
    [view cacheDisplayInRect:[view visibleRect] toBitmapImageRep:rep];
    step(tag, "draw");
    [view drawInsertionPointInRect:NSMakeRect(5, 0, 1, 14) color:[NSColor blackColor] turnedOn:YES];
    [view characterIndexForInsertionAtPoint:NSMakePoint(10, 10)];
    step(tag, "insertion point");
    [view setTextContainerInset:NSMakeSize(3, 3)];
    step(tag, "inset");
    expect([view frame].size.height > 300, "the view grew to hold the text");
    [window close];
}

static NSTextContainer *textKit2Container(void)
{
    NSTextContentStorage *content = [[NSTextContentStorage alloc] init];
    NSTextLayoutManager *layout = [[NSTextLayoutManager alloc] init];
    NSTextContainer *container = [[ForbiddingContainer alloc] initWithContainerSize:NSMakeSize(300, 1e7)];
    [container setWidthTracksTextView:YES];
    calls = 0;
    [content addTextLayoutManager:layout];
    [layout setTextContainer:container];
    printf("count TK2 build stack: %d\n", calls);
    calls = 0;
    return container;
}

static NSTextContainer *textKit1Container(void)
{
    NSTextStorage *storage = [[NSTextStorage alloc] init];
    NSLayoutManager *layout = [[NSLayoutManager alloc] init];
    NSTextContainer *container = [[CountingContainer alloc] initWithContainerSize:NSMakeSize(300, 1e7)];
    [container setWidthTracksTextView:YES];
    [storage addLayoutManager:layout];
    [layout addTextContainer:container];
    calls = 0;
    return container;
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        [NSApplication sharedApplication];
        if (![NSTextContainer instancesRespondToSelector:@selector(textLayoutManager)]) {
            puts("SKIP: NSTextContainer has no -textLayoutManager");
            return 0;
        }
        NSTextContainer *first = textKit2Container();
        NSTextView *view = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 300, 200) textContainer:first];
        step("TK2", "init");
        exercise("TK2", view);

        NSTextContainer *set = textKit2Container();
        [view setTextContainer:set];
        [view sizeToFit];
        step("TK2", "setTextContainer:");
        expect([view textLayoutManager] == [set textLayoutManager], "setTextContainer: the view is on the new stack");

        NSTextContainer *replaced = textKit2Container();
        asked = nil;
        [view replaceTextContainer:replaced];
        [view sizeToFit];
        // macOS 26.7.3 asks a container once here, so no count is demanded.
        printf("replaceTextContainer: asked the old container %d, the new one %d\n", asked == set, asked == replaced);
        report("TK2", "replaceTextContainer:");
        printf("after replaceTextContainer: view container is new %d, has text layout manager %d\n",
               [view textContainer] == replaced, [view textLayoutManager] != nil);

        NSTextContainer *plain = textKit1Container();
        NSTextView *old = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 300, 200) textContainer:plain];
        step("TK1", "init");
        exercise("TK1", old);
        NSLayoutManager *layout = [old layoutManager];
        [layout ensureLayoutForTextContainer:plain];
        expect(layout != nil && [layout usedRectForTextContainer:plain].size.height > 300, "TK1: the text is laid out");

        NSTextView *switching = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 300, 200) textContainer:textKit2Container()];
        calls = 0;
        NSTextContainer *back = textKit1Container();
        [switching setTextContainer:back];
        [switching setString:@"back"];
        [switching sizeToFit];
        step("TK1", "switch from TK2");
        expect([switching textLayoutManager] == nil && [[[switching textStorage] string] isEqualToString:@"back"],
               "a TextKit 1 container takes the view back to TextKit 1");
        NSTextContainer *again = textKit2Container();
        [switching setTextContainer:again];
        [switching sizeToFit];
        step("TK2", "switch from TK1");

        NSTextView *asked = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 300, 200) textContainer:textKit2Container()];
        calls = 0;
        (void)[asked layoutManager];
        printf("count TK2 view -layoutManager: %d\n", calls);
    }
    printf(failures ? "%d failures\n" : "all passed\n", failures);
    return failures ? 1 : 0;
}
