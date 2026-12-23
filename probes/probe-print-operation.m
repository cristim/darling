// NSPrintOperation defaults and page behaviour. Public AppKit API only. Every job is saved to a PDF file in a
// temporary directory and nothing goes to a printer: a job that is not set to save is not run.
// Build: clang -O2 -fno-objc-arc -framework Cocoa -framework Quartz probe-print-operation.m -o probe
// Run each case by itself: for n in 1 2 3 4 5 6 7; do ./probe $n; echo "exit $?"; done
#import <Cocoa/Cocoa.h>
#import <Quartz/Quartz.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static NSString *directory;

@interface PagesView : NSView {
@public
    NSInteger count;      // pages the view has; 0: it does not know its page range
    BOOL uncounted;       // report NSIntegerMax pages
    NSInteger emptyPage;  // a page with an empty rectangle
    BOOL nestedPDF;
}
@end
@implementation PagesView
- (BOOL) knowsPageRange: (NSRangePointer) range {
    if (count == 0)
        return NO;
    *range = NSMakeRange(1, uncounted ? NSIntegerMax : count);
    return YES;
}
- (NSRect) rectForPage: (NSInteger) page {
    printf("  rectForPage:%ld\n", (long) page);
    if (page > 20) {
        printf("  asked for more than 20 pages, stopping the case\n");
        exit(3);
    }
    if (page < 1 || page > count || page == emptyPage)
        return NSZeroRect;
    return NSMakeRect(0, (page - 1) * 100, 100, 100);
}
- (void) drawRect: (NSRect) rect {
    NSPrintOperation *operation = [NSPrintOperation currentOperation];
    printf("  drawRect: %s currentPage %ld pageRange %s\n", NSStringFromRect(rect).UTF8String,
           (long) operation.currentPage, NSStringFromRange(operation.pageRange).UTF8String);
    if (nestedPDF) {
        nestedPDF = NO;
        NSData *data = [self dataWithPDFInsideRect: NSMakeRect(0, 0, 10, 10)];
        printf("  after dataWithPDFInsideRect: (%lu bytes) currentOperation is %s\n", (unsigned long) data.length,
               [NSPrintOperation currentOperation] == operation ? "the outer one"
               : [NSPrintOperation currentOperation] == nil    ? "nil"
                                                               : "another one");
    }
}
@end

static PagesView *view(NSInteger count, CGFloat height) {
    PagesView *v = [[PagesView alloc] initWithFrame: NSMakeRect(0, 0, 100, height)];
    v->count = count;
    return v;
}

static NSPrintOperation *saving(NSView *v, NSPrintInfo *info, NSString *name) {
    info = [[info copy] autorelease];
    info.jobDisposition = NSPrintSaveJob;
    info.dictionary[NSPrintJobSavingURL] = [NSURL fileURLWithPath: [directory stringByAppendingPathComponent: name]];
    NSPrintOperation *operation = [NSPrintOperation printOperationWithView: v printInfo: info];
    operation.showsPrintPanel = NO;
    operation.showsProgressPanel = NO;
    return operation;
}

static void show(const char *label, NSPrintInfo *info) {
    printf("%s: NSPrintAllPages %s, NSPrintFirstPage %s, NSPrintLastPage %s\n", label,
           [[info.dictionary[NSPrintAllPages] description] UTF8String] ?: "(none)",
           [[info.dictionary[NSPrintFirstPage] description] UTF8String] ?: "(none)",
           [[info.dictionary[NSPrintLastPage] description] UTF8String] ?: "(none)");
}

static void run(NSPrintOperation *operation, NSString *name) {
    if (![operation.printInfo.jobDisposition isEqualToString: NSPrintSaveJob]) {
        printf("not a saving job, not run\n");
        exit(2);
    }
    printf(" pageRange before %s\n", NSStringFromRange(operation.pageRange).UTF8String);
    show(" print info before", operation.printInfo);
    @try {
        printf(" runOperation %d\n", [operation runOperation]);
    } @catch (NSException *e) {
        printf(" exception %s: %s\n", e.name.UTF8String, e.reason.UTF8String);
    }
    printf(" pageRange after %s\n", NSStringFromRange(operation.pageRange).UTF8String);
    show(" print info after", operation.printInfo);
    NSString *path = [directory stringByAppendingPathComponent: name];
    PDFDocument *pdf = [[[PDFDocument alloc] initWithURL: [NSURL fileURLWithPath: path]] autorelease];
    printf(" file %s, pages %lu\n", [[NSFileManager defaultManager] fileExistsAtPath: path] ? "exists" : "missing",
           (unsigned long) pdf.pageCount);
}

static void select_pages(NSPrintInfo *info, BOOL all, NSInteger first, NSInteger last) {
    info.dictionary[NSPrintAllPages] = @(all);
    info.dictionary[NSPrintFirstPage] = @(first);
    if (last > 0)
        info.dictionary[NSPrintLastPage] = @(last);
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(60);
    @autoreleasepool {
        [NSApplication sharedApplication];
        char name[] = "/tmp/probe-print.XXXXXX";
        if (argc != 2 || mkdtemp(name) == NULL)
            return 1;
        directory = [NSString stringWithUTF8String: name];
        NSPrintInfo *info = [[[NSPrintInfo alloc] initWithDictionary: @{}] autorelease];
        int c = atoi(argv[1]);
        printf("case %d, output in a new directory under /tmp\n", c);

        if (c == 1) { // defaults
            NSPrintOperation *print = saving(view(1, 100), info, @"a.pdf");
            NSPrintOperation *pdf = [NSPrintOperation PDFOperationWithView: view(1, 100)
                                                                insideRect: NSMakeRect(0, 0, 100, 100)
                                                                    toData: [NSMutableData data]];
            for (NSPrintOperation *o in @[ print, pdf ])
                printf("pageOrder %ld canSpawnSeparateThread %d pageRange %s currentPage %ld\n", (long) o.pageOrder,
                       o.canSpawnSeparateThread, NSStringFromRange(o.pageRange).UTF8String, (long) o.currentPage);
        } else if (c == 2) { // the last page left by an automatically paginated run, and a later selection
            NSPrintOperation *first = saving(view(0, 2000), info, @"a.pdf");
            run(first, @"a.pdf");
            NSPrintInfo *left = first.printInfo;
            left.dictionary[NSPrintAllPages] = @NO;
            run(saving(view(0, 2000), left, @"b.pdf"), @"b.pdf");
            NSPrintInfo *only = [[info copy] autorelease];
            only.dictionary[NSPrintAllPages] = @NO;
            only.dictionary[NSPrintFirstPage] = @2;
            printf("selection with a first page only\n");
            run(saving(view(0, 2000), only, @"c.pdf"), @"c.pdf");
        } else if (c == 3) { // first and last page while all pages are selected
            select_pages(info, YES, 2, 2);
            run(saving(view(3, 300), info, @"a.pdf"), @"a.pdf");
        } else if (c == 4) { // uncounted view with an empty rectangle after page 3
            PagesView *v = view(3, 300);
            v->uncounted = YES;
            run(saving(v, info, @"a.pdf"), @"a.pdf");
        } else if (c == 5) { // counted view with an empty rectangle for page 2
            PagesView *v = view(3, 300);
            v->emptyPage = 2;
            run(saving(v, info, @"a.pdf"), @"a.pdf");
        } else if (c == 6) { // a selection with no pages
            select_pages(info, NO, 9, 9);
            run(saving(view(3, 300), info, @"a.pdf"), @"a.pdf");
        } else if (c == 7) { // a PDF operation inside drawRect:
            PagesView *v = view(2, 200);
            v->nestedPDF = YES;
            run(saving(v, info, @"a.pdf"), @"a.pdf");
        }
        printf("DONE\n");
    }
    return 0;
}
