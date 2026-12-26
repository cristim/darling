// Black-box probe: calls contentSizeWithCurrentPage:, a message that macOS Preview sends to the object of -[PDFView PDFLayout]
// (seen in the log of Darling's own stub), and prints the value or class that comes back, next to public PDFView values.
// Its types are not known and not looked up, so each assumption runs in a process of its own. The PDF is made here.
// Build: clang -fobjc-exceptions -framework Cocoa -framework PDFKit size.m
#import <Cocoa/Cocoa.h>
#import <PDFKit/PDFKit.h>
#import <objc/message.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static PDFView *view;
static PDFDocument *document;
static const char *part;

static PDFDocument *makeDocument(void) {
    NSMutableData *data = [NSMutableData data];
    CGDataConsumerRef consumer = CGDataConsumerCreateWithCFData((CFMutableDataRef)data);
    CGRect boxes[3] = {{{0, 0}, {200, 300}}, {{0, 0}, {410, 250}}, {{0, 0}, {120, 700}}};
    CGContextRef c = CGPDFContextCreate(consumer, &boxes[0], NULL);
    for (int i = 0; i < 3; i++) {
        CGContextBeginPage(c, &boxes[i]);
        CGContextFillRect(c, CGRectMake(20, 20, 50, 50));
        CGContextEndPage(c);
    }
    CGPDFContextClose(c);
    CGContextRelease(c);
    CGDataConsumerRelease(consumer);
    return [[PDFDocument alloc] initWithData: data];
}

static void ask(const char *what, uintptr_t argument) {
    id layout = ((id (*)(id, SEL))objc_msgSend)(view, NSSelectorFromString(@"PDFLayout"));
    SEL name = NSSelectorFromString(@"contentSizeWithCurrentPage:");
    if (!layout) { printf("  %s: no layout object\n", what); return; }
    if (!strncmp(part, "word", 4)) {
        uintptr_t raw = ((uintptr_t (*)(id, SEL, uintptr_t))objc_msgSend)(layout, name, argument);
        if (raw < 65536) { printf("  %s: nil or number %lu\n", what, (unsigned long)raw); return; }
        printf("  %s: not a small number\n", what); // stays if the next line crashes: then it is not an object
        printf("  %s: class %s\n", what, [NSStringFromClass([(id)raw class]) UTF8String]);
    } else {
        NSSize s = ((NSSize (*)(id, SEL, uintptr_t))objc_msgSend)(layout, name, argument);
        printf("  %s: %.3f x %.3f\n", what, s.width, s.height);
    }
}

static void show(const char *when) {
    [view layoutDocumentView];
    NSSize d = [[view documentView] frame].size;
    printf("%s: mode=%ld scale=%.3f current=%ld documentView=%.3f x %.3f\n", when, (long)[view displayMode], [view scaleFactor],
           [view currentPage] ? (long)[document indexForPage: [view currentPage]] : -1L, d.width, d.height);
    if (strstr(part, "page")) {
        for (NSUInteger i = 0; i < [document pageCount]; i++) {
            PDFPage *page = [document pageAtIndex: i];
            NSSize r = [view rowSizeForPage: page];
            printf("  rowSizeForPage %lu: %.3f x %.3f\n", (unsigned long)i, r.width, r.height);
            ask([[NSString stringWithFormat: @"page %lu", (unsigned long)i] UTF8String], (uintptr_t)page);
        }
    } else if (strstr(part, "nil")) {
        ask("0", 0);
    } else {
        ask("1", 1);
        ask("2", 2);
    }
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(20);
    part = argc > 1 ? argv[1] : "size-page";
    @autoreleasepool {
        [NSApplication sharedApplication];
        @try {
            document = makeDocument();
            NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 500, 600) styleMask: NSWindowStyleMaskTitled
                                                        backing: NSBackingStoreBuffered defer: NO];
            view = [[PDFView alloc] initWithFrame: NSMakeRect(0, 0, 500, 600)];
            [[w contentView] addSubview: view];
            [w orderFrontRegardless];
            if (!strstr(part, "page"))
                show("no document");
            [view setDocument: document];
            [view setAutoScales: NO];
            [view setScaleFactor: 1];
            [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.3]];
            for (long mode = 0; mode < 4; mode++) {
                [view setDisplayMode: mode];
                show("plain");
            }
            [view setDisplayMode: kPDFDisplaySinglePageContinuous];
            [view goToPage: [document pageAtIndex: 1]]; show("on page 1");
            [view setScaleFactor: 2]; show("scale 2");
            [view setScaleFactor: 1];
            [view setDisplaysPageBreaks: NO]; show("no page breaks");
            [view setDisplayMode: kPDFDisplaySinglePage]; show("no page breaks");
            [view setDisplaysPageBreaks: YES];
            [view setPageBreakMargins: NSEdgeInsetsMake(1, 20, 300, 4000)]; show("margins top 1 left 20 bottom 300 right 4000");
            [view setDisplayMode: kPDFDisplaySinglePageContinuous]; show("margins top 1 left 20 bottom 300 right 4000");
            [view setPageBreakMargins: NSEdgeInsetsMake(4, 4, 4, 4)]; show("margins 4");
            [view setDisplayDirection: kPDFDisplayDirectionHorizontal]; show("horizontal");
            [view setDisplayDirection: kPDFDisplayDirectionVertical];
            [view setDisplayMode: kPDFDisplayTwoUpContinuous];
            [view setDisplaysAsBook: YES]; show("book");
            [view setDisplaysAsBook: NO];
            [view setDisplayMode: kPDFDisplaySinglePageContinuous];
            [[document pageAtIndex: 0] setRotation: 90]; show("page 0 turned by 90");
            [view setAutoScales: YES]; show("autoScales");
            printf("done %s\n", part);
        } @catch (NSException *exception) {
            printf("raised %s\n", [[exception name] UTF8String]);
        }
    }
    return 0;
}
