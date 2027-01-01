// Which item -outlineItemForSelection: returns when the outline is not in page order. Public API only.
// Prints numbers: the 1-based position of the returned item in the outline, 0 for nil, -1 for another object.
#import <AppKit/AppKit.h>
#import "pdfkit_text_helpers.h"

static PDFDocument *pages(void)
{
    return documentOf([PDFDocument class], [NSArray arrayWithObjects:
        @"BT /F1 10 Tf 20 50 Td (word) Tj ET", @"BT /F1 10 Tf 20 50 Td (later) Tj ET", nil], @"");
}

// spec: pairs of page index and y; the items are the root's children in this order
static void run(int number, const char *word, int count, const double *spec)
{
    @autoreleasepool {
        PDFDocument *document = pages();
        PDFOutline *root = [[[PDFOutline alloc] init] autorelease];
        NSMutableArray *items = [NSMutableArray array];
        for (int i = 0; i < count; i++) {
            PDFOutline *item = [[[PDFOutline alloc] init] autorelease];
            [item setLabel:[NSString stringWithFormat:@"%d", i + 1]];
            PDFPage *page = [document pageAtIndex:(NSUInteger)spec[2 * i]];
            [item setDestination:[[[PDFDestination alloc] initWithPage:page
                                                               atPoint:CGPointMake(0, spec[2 * i + 1])] autorelease]];
            [root insertChild:item atIndex:i];
            [items addObject:item];
        }
        [document setOutlineRoot:root];
        NSArray *found = [document findString:[NSString stringWithUTF8String:word] withOptions:NSLiteralSearch];
        if ([found count] != 1) {
            printf("R %d nofind %lu\n", number, (unsigned long)[found count]);
            return;
        }
        PDFOutline *result = [document outlineItemForSelection:[found objectAtIndex:0]];
        NSUInteger at = result == nil ? NSNotFound : [items indexOfObjectIdenticalTo:result];
        printf("R %d %d\n", number, result == nil ? 0 : at == NSNotFound ? -1 : (int)at + 1);
    }
}

#define RUN(n, word, ...) do { const double s[] = { __VA_ARGS__ }; run(n, word, (int)(sizeof s / sizeof *s / 2), s); } while (0)

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        [NSApplication sharedApplication];
        // the word's box on page 0 is about 48 to 58
        RUN(1, "word", 0, 60, 0, 70);
        RUN(2, "word", 0, 70, 0, 60);
        RUN(3, "word", 0, 60);
        RUN(4, "word", 0, 70);
        RUN(5, "word", 0, 20);
        RUN(6, "word", 0, 20, 0, 70);
        RUN(7, "word", 0, 70, 0, 20);
        RUN(8, "later", 1, 60, 0, 60);
        RUN(9, "later", 0, 60, 1, 60);
        RUN(10, "word", 0, 70, 0, 70);
        RUN(11, "later", 0, 20, 0, 70);
        RUN(12, "later", 0, 70, 0, 20);
    }
    printf("DONE\n");
    return 0;
}
