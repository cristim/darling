#import <AppKit/AppKit.h>
#import "pdfkit_text_helpers.h"

static NSString *const words[] = { @"zero", @"one", @"two", @"three" };

static PDFDocument *book(void)
{
    NSMutableArray *contents = [NSMutableArray array];
    for (int i = 0; i < 4; i++)
        [contents addObject:[NSString stringWithFormat:@"BT /F1 10 Tf 20 50 Td (%@) Tj ET", words[i]]];
    return documentOf([PDFDocument class], contents, @"");
}

static PDFSelection *sel(PDFDocument *d, int page)
{
    NSArray *f = [d findString:words[page] withOptions:NSLiteralSearch];
    return [f count] == 1 ? [f objectAtIndex:0] : nil;
}

static PDFOutline *node(NSString *label, PDFDocument *d, int page, NSArray *children)
{
    PDFOutline *item = [[[PDFOutline alloc] init] autorelease];
    [item setLabel:label];
    if (page >= 0)
        [item setDestination:[[[PDFDestination alloc] initWithPage:[d pageAtIndex:page]
                                                           atPoint:CGPointMake(0, 90)] autorelease]];
    for (PDFOutline *child in children)
        [item insertChild:child atIndex:[item numberOfChildren]];
    return item;
}

static NSSet *ours;

static void show(const char *name, PDFDocument *d, PDFSelection *s)
{
    PDFOutline *item = [d outlineItemForSelection:s], *root = [d outlineRoot];
    if (item == nil) {
        printf("R 1 %s -> nil\n", name);
        return;
    }
    NSString *label = [item label];
    if (label != nil && [ours containsObject:label]) {
        printf("R 1 %s -> %s\n", name, [label UTF8String]);
        return;
    }
    printf("R 1 %s -> object outline=%d label=%s len=%lu index=%lu parent=%d children=%lu destination=%d action=%d "
           "isRoot=%d equalRoot=%d hasRoot=%d document=%d same=%d\n", name,
        [item isKindOfClass:[PDFOutline class]], label ? "other" : "nil", (unsigned long)[label length],
        (unsigned long)[item index], [item parent] != nil, (unsigned long)[item numberOfChildren],
        [item destination] != nil, [item action] != nil, item == root, [item isEqual:root], root != nil,
        [item document] == d, item == [d outlineItemForSelection:s]);
}

static void tree(const char *name, PDFDocument *d, NSArray *items, int page)
{
    [d setOutlineRoot:node(@"root", d, -1, items)];
    char text[80];
    snprintf(text, sizeof text, "%s page %d", name, page);
    show(text, d, sel(d, page));
}

#define A(...) [NSArray arrayWithObjects:__VA_ARGS__, nil]
#define N(l, p) node(@#l, d, p, nil)
#define P(l, p, ...) node(@#l, d, p, A(__VA_ARGS__))

static void items(void)
{
    ours = [[NSSet alloc] initWithObjects:@"root", @"A", @"A1", @"A11", @"A2", @"B", @"C", @"F", @"N", @"X", @"Y", @"Z", nil];
    PDFDocument *d = book(), *other = book();
    for (int i = 0; i < 4; i++)
        if (sel(d, i) == nil)
            printf("R 1 word %d not found\n", i);

    // nested
    for (int p = 0; p < 3; p++)
        tree("A0(A1:1) B0", d, A(P(A, 0, N(A1, 1)), N(B, 0)), p);
    tree("A0(A1:0)", d, A(P(A, 0, N(A1, 0))), 0);
    tree("A0(A1:0(A11:0) A2:0) B0", d, A(P(A, 0, P(A1, 0, N(A11, 0)), N(A2, 0)), N(B, 0)), 0);
    tree("A0(A1:0(A11:0) A2:1) B0", d, A(P(A, 0, P(A1, 0, N(A11, 0)), N(A2, 1)), N(B, 0)), 0);
    tree("A1(A1:0) B0", d, A(P(A, 1, N(A1, 0)), N(B, 0)), 0);
    tree("A1(A1:0) B0", d, A(P(A, 1, N(A1, 0)), N(B, 0)), 1);

    // earlier page listed after a later one
    for (int p = 0; p < 3; p++)
        tree("X0 Y2 Z1", d, A(N(X, 0), N(Y, 2), N(Z, 1)), p);
    tree("X1 Y0", d, A(N(X, 1), N(Y, 0)), 1);
    tree("X1 Y0", d, A(N(X, 1), N(Y, 0)), 0);
    tree("Y2 Z0", d, A(N(Y, 2), N(Z, 0)), 1);

    // without a destination
    tree("A0 N- B2", d, A(N(A, 0), N(N, -1), N(B, 2)), 1);
    tree("A0 N-", d, A(N(A, 0), N(N, -1)), 1);
    tree("N- A1", d, A(N(N, -1), N(A, 1)), 0);
    tree("N-", d, A(N(N, -1)), 1);
    tree("A0 N-(A1:2) B0", d, A(N(A, 0), P(N, -1, N(A1, 2)), N(B, 0)), 1);
    tree("A0 N-(A1:1) B2", d, A(N(A, 0), P(N, -1, N(A1, 1)), N(B, 2)), 1);
    PDFOutline *web = N(N, -1);
    [web setAction:[[[PDFActionURL alloc] initWithURL:[NSURL URLWithString:@"https://example.org/"]] autorelease]];
    tree("A0 url", d, A(N(A, 0), web), 1);

    // a destination in another document
    PDFOutline *(^foreign)(int) = ^(int p) { return node(@"F", other, p, nil); };
    tree("A0 F:other0", d, A(N(A, 0), foreign(0)), 1);
    tree("A0 F:other1 B2", d, A(N(A, 0), foreign(1), N(B, 2)), 1);
    tree("A0 F:other3 C0", d, A(N(A, 0), foreign(3), N(C, 0)), 1);
    tree("F:other0", d, A(foreign(0)), 1);
    tree("F:other0 A0", d, A(foreign(0), N(A, 0)), 1);

    // before the first item
    tree("A2", d, A(N(A, 2)), 0);
    tree("A2 B3", d, A(N(A, 2), N(B, 3)), 0);

    // several pages
    PDFSelection *(^both)(int, int) = ^(int a, int b) {
        PDFSelection *s = [[sel(d, a) copy] autorelease];
        [s addSelection:sel(d, b)];
        return s;
    };
    [d setOutlineRoot:node(@"root", d, -1, A(N(A, 0), N(B, 1), N(C, 2)))];
    show("A0 B1 C2 pages 0+2", d, both(0, 2));
    show("A0 B1 C2 pages 2+0", d, both(2, 0));
    show("A0 B1 C2 pages 1+2", d, both(1, 2));
    printf("R 1 selection of 2+0 has %lu pages, first is page %lu\n", (unsigned long)[[both(2, 0) pages] count],
        (unsigned long)[d indexForPage:[[both(2, 0) pages] objectAtIndex:0]]);

    // empty and foreign selections
    show("nil selection", d, nil);
    show("empty selection", d, [[[PDFSelection alloc] initWithDocument:d] autorelease]);
    show("selection of another document", d, sel(other, 1));

    // no outline
    PDFDocument *bare = book();
    printf("R 1 bare outlineRoot nil=%d\n", [bare outlineRoot] == nil);
    show("no outline", bare, sel(bare, 1));
    show("no outline, empty selection", bare, [[[PDFSelection alloc] initWithDocument:bare] autorelease]);
    [d setOutlineRoot:nil];
    show("outline set to nil", d, sel(d, 1));
    [d setOutlineRoot:node(@"root", d, -1, nil)];
    show("root without children", d, sel(d, 1));
    [d setOutlineRoot:node(@"root", d, 0, A(N(A, 2)))];
    show("root with destination 0, A2, page 1", d, sel(d, 1));

    // an outline read from the file
    NSMutableArray *objects = [NSMutableArray arrayWithObjects:
        @"<< /Type /Catalog /Pages 2 0 R /Outlines 8 0 R >>", @"<< /Type /Pages /Kids [4 0 R 6 0 R] /Count 2 >>",
        font(@"/Encoding /WinAnsiEncoding"), nil];
    for (int i = 0; i < 2; i++) {
        [objects addObject:[NSString stringWithFormat:@"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 100 100] "
            @"/Resources << /Font << /F1 3 0 R >> >> /Contents %d 0 R >>", 5 + 2 * i]];
        [objects insertObject:stream(@"", [NSString stringWithFormat:@"BT /F1 10 Tf 20 50 Td (%@) Tj ET", words[i]])
                      atIndex:[objects count]];
    }
    [objects addObjectsFromArray:A(@"<< /Type /Outlines /First 9 0 R >>",
        @"<< /Title (A) /Next 11 0 R /First 10 0 R /Count 1 /Dest [4 0 R /Fit] >>",
        @"<< /Title (A1) /Dest [6 0 R /Fit] >>", @"<< /Title (B) /Dest [4 0 R /Fit] >>")];
    PDFDocument *file = [[[PDFDocument alloc] initWithData:fileWithObjects(objects)] autorelease];
    printf("R 1 file pages %lu top %lu\n", (unsigned long)[file pageCount],
        (unsigned long)[[file outlineRoot] numberOfChildren]);
    show("file A0(A1:1) B0 page 0", file, sel(file, 0));
    show("file A0(A1:1) B0 page 1", file, sel(file, 1));
}

// The view checks of the old test, as numbers.
static PDFDocument *tall(void)
{
    NSArray *contents = [NSArray arrayWithObjects:
        @"BT /F1 10 Tf 20 250 Td (Preface) Tj 0 -50 Td (Alpha) Tj 0 -20 Td (body) Tj "
        @"0 -80 Td (Beta) Tj 0 -20 Td (more) Tj ET",
        @"BT /F1 10 Tf 20 250 Td (carried) Tj 0 -100 Td (Gamma) Tj ET",
        @"BT /F1 10 Tf 20 250 Td (last) Tj ET", nil];
    NSMutableArray *objects = [NSMutableArray arrayWithObjects:
        @"<< /Type /Catalog /Pages 2 0 R /Outlines 10 0 R >>",
        @"<< /Type /Pages /Kids [4 0 R 6 0 R 8 0 R] /Count 3 >>", font(@"/Encoding /WinAnsiEncoding"), nil];
    for (NSUInteger i = 0; i < 3; i++) {
        [objects addObject:[NSString stringWithFormat:@"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 300] "
            @"/Resources << /Font << /F1 3 0 R >> >> /Contents %lu 0 R >>", (unsigned long)(5 + 2 * i)]];
        [objects addObject:stream(@"", [contents objectAtIndex:i])];
    }
    [objects addObjectsFromArray:[NSArray arrayWithObjects:
        @"<< /Type /Outlines /First 11 0 R >>",                                                 // 10
        @"<< /Title (Alpha) /Next 13 0 R /First 12 0 R /Count 1 /Dest [4 0 R /XYZ 20 208 0] >>",
        @"<< /Title (Alpha inner) /Dest [4 0 R /XYZ 20 208 0] >>",                              // 12
        @"<< /Title (Beta) /Next 14 0 R /Dest [4 0 R /XYZ 20 100 0] >>",
        @"<< /Title (No destination) /Next 16 0 R /First 15 0 R /Count 1 >>",                   // 14
        @"<< /Title (Gamma) /Dest [6 0 R /FitH 158] >>",
        @"<< /Title (Last) /Dest [8 0 R /Fit] >>",                                              // 16
        nil]];
    return [[[PDFDocument alloc] initWithData:fileWithObjects(objects)] autorelease];
}

static void state(const char *name, PDFView *view, NSRect rect, int page, int posted)
{
    PDFDocument *d = [view document];
    NSPoint o = [[[[view documentView] enclosingScrollView] contentView] bounds].origin;
    NSRect r = [view convertRect:rect fromPage:[d pageAtIndex:page]], b = [view bounds];
    printf("R 2 %s current=%ld posted=%d origin=%.1f,%.1f rect=%.1f,%.1f,%.1f,%.1f view=%.0fx%.0f insight=%d\n", name,
        [view currentPage] ? (long)[d indexForPage:[view currentPage]] : -1L, posted, o.x, o.y, r.origin.x, r.origin.y,
        r.size.width, r.size.height, b.size.width, b.size.height, NSContainsRect(NSInsetRect(b, -1, -1), r));
}

static void spin(void)
{
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.3]];
}

static void view(void)
{
    NSRect frame = NSMakeRect(0, 0, 700, 500);
    NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:NSWindowStyleMaskTitled
                                                     backing:NSBackingStoreBuffered defer:YES];
    PDFView *v = [[PDFView alloc] initWithFrame:frame];
    [[window contentView] addSubview:v];
    PDFDocument *d = tall();
    [v setDocument:d];
    [v setScaleFactor:3.0];
    [v goToFirstPage:nil];
    __block int posted = 0;
    [[NSNotificationCenter defaultCenter] addObserverForName:PDFViewPageChangedNotification object:v
        queue:nil usingBlock:^(NSNotification *n){ (void)n; posted++; }];
    NSRect high = NSMakeRect(20, 250, 20, 20), low = NSMakeRect(20, 10, 20, 20);
#define STEP(name, rect, page, call) do { call; state(name, v, rect, page, posted); spin(); \
        state(name " later", v, rect, page, posted); } while (0)
    STEP("first", high, 0, (void)0);
    STEP("high on 0", high, 0, [v goToRect:high onPage:[d pageAtIndex:0]]);
    STEP("low on 0", low, 0, [v goToRect:low onPage:[d pageAtIndex:0]]);
    STEP("low on 2", low, 2, [v goToRect:low onPage:[d pageAtIndex:2]]);
    STEP("nil page", low, 2, [v goToRect:high onPage:(PDFPage * _Nonnull)nil]);
    STEP("foreign page", low, 2, [v goToRect:high onPage:[pages() pageAtIndex:0]]);
    STEP("null rect", low, 2, [v goToRect:NSRectFromCGRect(CGRectNull) onPage:[d pageAtIndex:0]]);
    STEP("infinite rect", low, 2, [v goToRect:NSRectFromCGRect(CGRectInfinite) onPage:[d pageAtIndex:0]]);
    STEP("nan rect", low, 2, [v goToRect:NSMakeRect(NAN, 0, 10, 10) onPage:[d pageAtIndex:0]]);
    STEP("infinite width", low, 2, [v goToRect:NSMakeRect(0, 0, INFINITY, 10) onPage:[d pageAtIndex:0]]);
    [v setScaleFactor:0.4];
    [v goToFirstPage:nil];
    spin();
    posted = 0;
    STEP("small first", high, 1, (void)0);
    STEP("small high on 1", high, 1, [v goToRect:high onPage:[d pageAtIndex:1]]);
    [v setDisplayMode:kPDFDisplaySinglePage];
    [v goToFirstPage:nil];
    spin();
    posted = 0;
    STEP("single high on 1", high, 1, [v goToRect:high onPage:[d pageAtIndex:1]]);
}

int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        items();
        view();
    }
    printf("DONE\n");
    return 0;
}
