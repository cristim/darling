#import <AppKit/AppKit.h>
#import "pdfkit_text_helpers.h"
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSRect frame = NSMakeRect(0, 0, 700, 500);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:NSWindowStyleMaskTitled
                                                         backing:NSBackingStoreBuffered defer:YES];
        PDFView *view = [[PDFView alloc] initWithFrame:frame];
        [[window contentView] addSubview:view];
        PDFDocument *d = documentOf([PDFDocument class], [NSArray arrayWithObjects:@"", @"", @"", nil], @"");
        [view setDocument:d];
        [view setScaleFactor:6.0];
        PDFPage *page = [d pageAtIndex:0];
        NSRect rects[] = { {{10, 80}, {10, 10}}, {{10, 50}, {10, 10}}, {{10, 50}, {10, 10}}, {{10, 70}, {10, 10}} };
        for (int i = 0; i < 4; i++) {
            NSRect before = [view convertRect:rects[i] fromPage:page];
            [view goToRect:rects[i] onPage:page];
            NSRect after = [view convertRect:rects[i] fromPage:page];
            printf("R 3 rect at %d: bottom before %.1f after %.1f of %.0f\n", (int)rects[i].origin.y,
                before.origin.y, after.origin.y, [view bounds].size.height);
        }
    }
    printf("DONE\n");
    return 0;
}
