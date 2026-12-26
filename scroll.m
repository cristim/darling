// Black-box probe with public PDFKit and AppKit calls only: how the document view of a PDFView sits in its scroll view.
// Prints numbers, yes/no and nil/not nil. The PDFs are made here.
// Build: clang -fobjc-exceptions -framework Cocoa -framework PDFKit scroll.m
#import <Cocoa/Cocoa.h>
#import <PDFKit/PDFKit.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static PDFView *view;
static PDFDocument *document;

static PDFDocument *makeDocument(int pages) {
    NSMutableData *data = [NSMutableData data];
    CGDataConsumerRef consumer = CGDataConsumerCreateWithCFData((CFMutableDataRef)data);
    CGRect boxes[3] = {{{0, 0}, {200, 300}}, {{0, 0}, {410, 250}}, {{0, 0}, {120, 700}}};
    if (pages == 1) boxes[0] = CGRectMake(0, 0, 612, 792);
    CGContextRef c = CGPDFContextCreate(consumer, &boxes[0], NULL);
    for (int i = 0; i < pages; i++) {
        CGContextBeginPage(c, &boxes[i]);
        CGContextFillRect(c, CGRectMake(20, 20, 50, 50));
        CGContextEndPage(c);
    }
    CGPDFContextClose(c);
    CGContextRelease(c);
    CGDataConsumerRelease(consumer);
    return [[PDFDocument alloc] initWithData: data];
}
static const char *yes(BOOL b) { return b ? "yes" : "no"; }
static void rect(const char *name, NSRect r) { printf("  %s: %.3f %.3f %.3f %.3f\n", name, r.origin.x, r.origin.y, r.size.width, r.size.height); }
static void point(const char *name, NSPoint p) { printf("  %s: %.3f %.3f\n", name, p.x, p.y); }

static void show(const char *when) {
    [view layoutDocumentView];
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05]];
    NSView *d = [view documentView];
    NSScrollView *s = [d enclosingScrollView];
    printf("%s: mode=%ld scale=%.4f current=%ld\n", when, (long)[view displayMode], [view scaleFactor],
           [view currentPage] ? (long)[document indexForPage: [view currentPage]] : -1L);
    printf("  document view: %s, its scroll view: %s, scroll view of the PDF view: %s\n", d ? "not nil" : "nil", s ? "not nil" : "nil",
           [view enclosingScrollView] ? "not nil" : "nil");
    if (s) {
        NSClipView *c = [s contentView];
        printf("  scroll view inside the PDF view: %s, direct subview: %s, its document view is that one: %s, document view flipped: %s\n",
               yes([s isDescendantOf: view]), yes([s superview] == view), yes([s documentView] == d), yes([d isFlipped]));
        printf("  magnification=%.4f allows=%s scrollers: horizontal=%s vertical=%s autohide=%s\n", [s magnification], yes([s allowsMagnification]),
               yes([s hasHorizontalScroller]), yes([s hasVerticalScroller]), yes([s autohidesScrollers]));
        rect("scroll view frame", [s frame]);
        rect("clip frame", [c frame]);
        rect("clip bounds", [c bounds]);
        rect("document visible rect", [s documentVisibleRect]);
        NSEdgeInsets i = [s contentInsets];
        printf("  content insets: %.3f %.3f %.3f %.3f automatic=%s\n", i.top, i.left, i.bottom, i.right, yes([s automaticallyAdjustsContentInsets]));
    }
    if (d) {
        rect("document view frame", [d frame]);
        rect("document view bounds", [d bounds]);
        rect("zero rect of the document view in the PDF view", [view convertRect: NSZeroRect fromView: d]);
        rect("document view bounds in the PDF view", [view convertRect: [d bounds] fromView: d]);
    }
    for (NSUInteger p = 0; p < [document pageCount] && p < 2; p++) {
        PDFPage *page = [document pageAtIndex: p];
        NSRect box = [page boundsForBox: [view displayBox]];
        printf("  page %lu\n", (unsigned long)p);
        rect("  box in the PDF view", [view convertRect: box fromPage: page]);
        point("  0 0 of the PDF view on the page", [view convertPoint: NSMakePoint(0, 0) toPage: page]);
    }
    printf("  scale to fit=%.4f\n", [view scaleFactorForSizeToFit]);
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(30);
    int pages = argc > 1 && !strcmp(argv[1], "one") ? 1 : 3;
    @autoreleasepool {
        [NSApplication sharedApplication];
        @try {
            document = makeDocument(pages);
            NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 500, 600) styleMask: NSWindowStyleMaskTitled
                                                        backing: NSBackingStoreBuffered defer: NO];
            view = [[PDFView alloc] initWithFrame: NSMakeRect(0, 0, 500, 600)];
            show("no document, no window");
            [view setDocument: document];
            show("document, no window");
            [[w contentView] addSubview: view];
            [w orderFrontRegardless];
            show("in a window");
            [view setAutoScales: NO];
            [view setScaleFactor: 1];
            for (long mode = 0; mode < 4; mode++) {
                [view setDisplayMode: mode];
                show("mode");
            }
            [view setDisplayMode: kPDFDisplaySinglePageContinuous];
            [view setScaleFactor: 2]; show("scale 2");
            [view setScaleFactor: 0.25]; show("scale 0.25");
            [view setScaleFactor: 1];
            [view goToPage: [document pageAtIndex: pages - 1]]; show("at the last page");
            [view setDisplayMode: kPDFDisplaySinglePage]; [view setScaleFactor: 2]; show("single page, scale 2");
            [view setDisplayMode: kPDFDisplaySinglePageContinuous];
            [view setAutoScales: YES]; show("autoScales");
            [view setFrameSize: NSMakeSize(300, 200)]; show("autoScales, PDF view 300 x 200");
            [view setDocument: nil]; show("document taken away");
            printf("done\n");
        } @catch (NSException *exception) {
            printf("raised %s\n", [[exception name] UTF8String]);
        }
    }
    return 0;
}
