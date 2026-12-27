// What a PDFView reports while its document view is scrolled: public API, values only, pages made here.
#import <Cocoa/Cocoa.h>
#import <PDFKit/PDFKit.h>

static PDFView *view;
static PDFDocument *document;
static int pageNotes, visibleNotes;

static void spin(void) {
    [view layoutDocumentView];
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05]];
}
static long indexOf(PDFPage *p) { return p ? (long)[document indexForPage: p] : -1L; }

static PDFDocument *makeDocument(void) {
    NSMutableData *data = [NSMutableData data];
    CGDataConsumerRef consumer = CGDataConsumerCreateWithCFData((CFMutableDataRef)data);
    CGRect boxes[5] = {{{0, 0}, {200, 300}}, {{0, 0}, {410, 250}}, {{0, 0}, {120, 700}}, {{0, 0}, {300, 100}}, {{0, 0}, {250, 150}}};
    CGContextRef c = CGPDFContextCreate(consumer, &boxes[0], NULL);
    for (int i = 0; i < 5; i++) {
        CGContextBeginPage(c, &boxes[i]);
        CGContextFillRect(c, CGRectMake(20, 20, 50, 50));
        CGContextEndPage(c);
    }
    CGPDFContextClose(c);
    CGContextRelease(c);
    CGDataConsumerRelease(consumer);
    return [[PDFDocument alloc] initWithData: data];
}

static void show(const char *when) {
    spin();
    NSScrollView *s = [[view documentView] enclosingScrollView];
    NSRect b = [[s contentView] bounds];
    PDFDestination *d = [view currentDestination];
    printf("%s: clip %.1f %.1f %.1f %.1f current=%ld destination=%ld %.1f %.1f visible=", when, b.origin.x, b.origin.y,
           b.size.width, b.size.height, indexOf([view currentPage]), indexOf([d page]), [d point].x, [d point].y);
    for (PDFPage *p in [view visiblePages])
        printf("%ld,", indexOf(p));
    printf(" pageNotes=%d visibleNotes=%d\n", pageNotes, visibleNotes);
    pageNotes = visibleNotes = 0;
}

static void scrolls(const char *mode) {
    spin();
    NSView *d = [view documentView];
    NSClipView *c = [[d enclosingScrollView] contentView];
    CGFloat low = NSMinY([d bounds]), high = MAX(low, NSMaxY([d bounds]) - [c bounds].size.height);
    printf("== %s document %.1f %.1f\n", mode, [d bounds].size.width, [d bounds].size.height);
    show("start");
    for (int step = 0; step <= 64; step++) {
        char label[32];
        snprintf(label, sizeof label, "scroll %d/64 down", step);
        [c scrollToPoint: NSMakePoint([c bounds].origin.x, high - (high - low) * step / 64)];
        [[d enclosingScrollView] reflectScrolledClipView: c];
        show(label);
    }
    [view goToPage: [document pageAtIndex: 0]]; show("goToPage first");
    [view goToPage: [document pageAtIndex: 4]]; show("goToPage last");
    [view goToPage: [document pageAtIndex: 4]]; show("goToPage last again");
    [view goToPage: [document pageAtIndex: 2]]; show("goToPage middle");
}

static void points(const char *mode) {
    [view goToPage: [document pageAtIndex: 0]];
    spin();
    printf("== points %s\n", mode);
    for (int i = 0; i < 3; i++) {
        NSRect r = [view convertRect: [[document pageAtIndex: i] boundsForBox: [view displayBox]] fromPage: [document pageAtIndex: i]];
        NSPoint at[] = {{NSMidX(r), NSMidY(r)}, {NSMidX(r), NSMaxY(r) + 1}, {NSMidX(r), NSMinY(r) - 1},
                        {NSMidX(r), NSMinY(r) - 7}, {NSMinX(r) - 2, NSMidY(r)}, {NSMaxX(r) + 2, NSMidY(r)}};
        const char *names[] = {"centre", "1 above", "1 below", "7 below", "left", "right"};
        for (int j = 0; j < 6; j++)
            printf("page %d %s at %.1f %.1f: point=%ld nearest=%ld\n", i, names[j], at[j].x, at[j].y,
                   indexOf([view pageForPoint: at[j] nearest: NO]), indexOf([view pageForPoint: at[j] nearest: YES]));
    }
    NSPoint far[] = {{-50, -50}, {250, -5000}, {250, 5000}, {5000, 300}};
    for (int j = 0; j < 4; j++)
        printf("outside %.0f %.0f: point=%ld nearest=%ld\n", far[j].x, far[j].y,
               indexOf([view pageForPoint: far[j] nearest: NO]), indexOf([view pageForPoint: far[j] nearest: YES]));
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(60);
    @autoreleasepool {
        [NSApplication sharedApplication];
        @try {
            document = makeDocument();
            NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 500, 600) styleMask: NSWindowStyleMaskTitled
                                                        backing: NSBackingStoreBuffered defer: NO];
            view = [[PDFView alloc] initWithFrame: NSMakeRect(0, 0, 500, 600)];
            [[w contentView] addSubview: view];
            [w orderFrontRegardless];
            NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
            [center addObserverForName: PDFViewPageChangedNotification object: view queue: nil
                            usingBlock: ^(NSNotification *n) { pageNotes++; }];
            [center addObserverForName: PDFViewVisiblePagesChangedNotification object: view queue: nil
                            usingBlock: ^(NSNotification *n) { visibleNotes++; }];
            [view setDocument: document];
            show("setDocument");
            const char *modes[] = {"single", "single continuous", "two up", "two up continuous"};
            for (long mode = 0; mode < 4; mode++) {
                [view setDisplayMode: mode];
                [view setScaleFactor: mode & 1 ? 1 : 2];
                scrolls(modes[mode]);
                points(modes[mode]);
            }
            printf("done\n");
        } @catch (NSException *exception) {
            printf("raised %s\n", [[exception name] UTF8String]);
        }
    }
    return 0;
}
