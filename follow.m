// What a PDFView reports while its document view is scrolled: public API, values only, pages made here.
#import <Cocoa/Cocoa.h>
#import <PDFKit/PDFKit.h>

static PDFView *view;
static PDFDocument *document;
static int pageNotes, visibleNotes;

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

static void wait_(double seconds) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: seconds]]; }

static void show(const char *when) {
    NSRect b = [[[[view documentView] enclosingScrollView] contentView] bounds];
    PDFDestination *d = [view currentDestination];
    printf("%s: clip %.1f %.1f %.1f %.1f current=%ld destination=%ld %.1f %.1f visible=", when, b.origin.x, b.origin.y,
           b.size.width, b.size.height, indexOf([view currentPage]), indexOf([d page]), [d point].x, [d point].y);
    for (PDFPage *p in [view visiblePages])
        printf("%ld,", indexOf(p));
    printf(" pageNotes=%d visibleNotes=%d\n", pageNotes, visibleNotes);
    pageNotes = visibleNotes = 0;
}

// Soon after a scroll and 1.5 seconds after it.
static void showTwice(const char *how, int step) {
    char label[64];
    wait_(0.05);
    snprintf(label, sizeof label, "%s %d soon", how, step); show(label);
    wait_(1.5);
    snprintf(label, sizeof label, "%s %d later", how, step); show(label);
}

static void scrolls(const char *mode) {
    [view goToPage: [document pageAtIndex: 0]];
    wait_(1.5);
    NSView *d = [view documentView];
    NSScrollView *s = [d enclosingScrollView];
    NSClipView *c = [s contentView];
    CGFloat low = NSMinY([d bounds]), high = MAX(low, NSMaxY([d bounds]) - [c bounds].size.height);
    printf("== %s by code, document %.1f %.1f\n", mode, [d bounds].size.width, [d bounds].size.height);
    show("start");
    for (int step = 1; step <= 10; step++) {
        [c scrollToPoint: NSMakePoint([c bounds].origin.x, high - (high - low) * step / 10)];
        [s reflectScrolledClipView: c];
        showTwice("code", step);
    }
    [view goToPage: [document pageAtIndex: 0]];
    wait_(1.5);
    printf("== %s by mouse wheel\n", mode);
    show("start");
    for (int step = 1; step <= 12; step++) {
        CGEventRef e = CGEventCreateScrollWheelEvent(NULL, kCGScrollEventUnitPixel, 1, -90);
        [s scrollWheel: [NSEvent eventWithCGEvent: e]];
        CFRelease(e);
        showTwice("wheel", step);
    }
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(200);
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
            for (long mode = 1; mode < 4; mode += 2) {
                [view setDisplayMode: mode];
                [view setScaleFactor: 1];
                scrolls(modes[mode]);
            }
            printf("done\n");
        } @catch (NSException *exception) {
            printf("raised %s\n", [[exception name] UTF8String]);
        }
    }
    return 0;
}
