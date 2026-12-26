// What do the PDFKit methods that Preview calls and Darling lacks do? Each is called by name on objects made here, with a
// two-page PDF made here. Prints type encodings of exactly these methods and plain values. Reads no Apple code, lists
// no classes or methods. One question per process, so that a crash ends only that one.
#import <Cocoa/Cocoa.h>
#import <PDFKit/PDFKit.h>
#import <objc/message.h>
#import <objc/runtime.h>

static PDFDocument *makeDocument(void) {
    NSMutableData *data = [NSMutableData data];
    CGDataConsumerRef consumer = CGDataConsumerCreateWithCFData((__bridge CFMutableDataRef)data);
    CGRect box = CGRectMake(0, 0, 200, 300);
    CGContextRef c = CGPDFContextCreate(consumer, &box, NULL);
    for (int i = 0; i < 2; i++) {
        CGPDFContextBeginPage(c, NULL);
        CGContextFillRect(c, CGRectMake(20, 20, 50 + 50 * i, 50));
        CGPDFContextEndPage(c);
    }
    CGPDFContextClose(c);
    CGContextRelease(c);
    CGDataConsumerRelease(consumer);
    return [[PDFDocument alloc] initWithData:data];
}
static const char *kind(id o) {
    if (o == nil) return "nil";
    return [[NSString stringWithFormat:@"%@ view=%d scrollView=%d array=%d dictionary=%d", [o class], [o isKindOfClass:[NSView class]],
             [o isKindOfClass:[NSScrollView class]], [o isKindOfClass:[NSArray class]], [o isKindOfClass:[NSDictionary class]]] UTF8String];
}
static void encoding(Class c, const char *name) {
    Method m = class_getInstanceMethod(c, sel_registerName(name));
    printf("encoding -[%s %s] %s\n", class_getName(c), name, m ? method_getTypeEncoding(m) : "none");
}

// A call only happens when the method has the types it is called with here.
static BOOL has(Class c, const char *name, const char *result, const char *argument) {
    Method m = class_getInstanceMethod(c, sel_registerName(name));
    if (!m) { printf("%s: none\n", name); return NO; }
    char *r = method_copyReturnType(m), *a = argument ? method_copyArgumentType(m, method_getNumberOfArguments(m) - 1) : NULL;
    BOOL ok = !strncmp(r, result, strlen(result)) && (!argument || (a && !strncmp(a, argument, strlen(argument))));
    if (!ok) printf("%s: not called, types are %s\n", name, method_getTypeEncoding(m));
    free(r); free(a);
    return ok;
}

// setDocument:waitDuration: with the number type the method has.
static BOOL setWaiting(PDFView *v, PDFDocument *d, double seconds) {
    SEL s = sel_registerName("setDocument:waitDuration:");
    Method m = class_getInstanceMethod([PDFView class], s);
    char *t = m ? method_copyArgumentType(m, 3) : NULL;
    char c = t ? t[0] : 0;
    free(t);
    if (c == 'd') ((void (*)(id, SEL, id, double))objc_msgSend)(v, s, d, seconds);
    else if (c == 'f') ((void (*)(id, SEL, id, float))objc_msgSend)(v, s, d, (float)seconds);
    else if (c && strchr("qQlLiI", c)) ((void (*)(id, SEL, id, long))objc_msgSend)(v, s, d, (long)seconds);
    else { printf("setDocument:waitDuration: not called, type %c\n", c ? c : '-'); return NO; }
    return YES;
}

// Preview has a subclass; this one tells whether setDocument:waitDuration: goes through setDocument:.
@interface ProbeView : PDFView
@end
@implementation ProbeView
- (void)setDocument:(PDFDocument *)document { printf("override setDocument: %s\n", document ? "document" : "nil"); [super setDocument:document]; }
@end

static void spin(double seconds) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; }
static void state(const char *when, PDFView *v, PDFDocument *d) {
    printf("%s: document=%s currentPage=%lu scale=%.3f\n", when, v.document == nil ? "nil" : v.document == d ? "same" : "other",
           v.currentPage ? (unsigned long)[d indexForPage:v.currentPage] : 999UL, v.scaleFactor);
}

int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    [NSApplication sharedApplication];
    NSString *what = argc > 1 ? @(argv[1]) : @"";
    if ([what isEqual:@"encodings"]) {
        for (NSString *n in @[@"setDocument:waitDuration:", @"documentView", @"documentMargins", @"setDocumentMargins:", @"PDFLayout",
                              @"autoScaleFactorForPageWithSize:", @"setEnableTileUpdates:", @"enableSwipeGestures:",
                              @"setAllowsDarkAppearanceContent:", @"setFormDetectionEnabled:"]) encoding([PDFView class], n.UTF8String);
        for (NSString *n in @[@"akController", @"setPDFAKControllerDelegate:", @"bookmarkedPages"]) encoding([PDFDocument class], n.UTF8String);
        Method m = class_getClassMethod([PDFView class], sel_registerName("EnableAnnotationKit"));
        printf("encoding +[PDFView EnableAnnotationKit] %s\n", m ? method_getTypeEncoding(m) : "none");
        return 0;
    }
    PDFDocument *d = makeDocument();
    printf("pages=%lu\n", (unsigned long)d.pageCount);
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 400, 500) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    ProbeView *v = [[ProbeView alloc] initWithFrame:NSMakeRect(0, 0, 400, 500)];
    [w.contentView addSubview:v];
    [w orderFrontRegardless];
    spin(0.2);
    [[NSNotificationCenter defaultCenter] addObserverForName:PDFViewDocumentChangedNotification object:v queue:nil
        usingBlock:^(NSNotification *n) { printf("PDFViewDocumentChangedNotification\n"); }];
    if ([what hasPrefix:@"wait"]) {
        double seconds = argc > 2 ? atof(argv[2]) : 0;
        state("before", v, d);
        NSDate *t = [NSDate date];
        if (!setWaiting(v, d, seconds)) return 0;
        printf("returned after %.1f s (asked %.1f)\n", -[t timeIntervalSinceNow], seconds);
        state("right after", v, d);
        spin(1.5);
        state("1.5 s later", v, d);
        setWaiting(v, nil, seconds);
        state("after nil", v, d);
        return 0;
    }
    // When does a document have its annotation controller? Order as in Preview: class switch, view, document, controller.
    if ([what isEqual:@"controller"]) {
        const char *how = argc > 2 ? argv[2] : "";
        if (!has([PDFDocument class], "akController", "@", NULL)) return 0;
        id (*get)(id, SEL) = (id (*)(id, SEL))objc_msgSend;
        SEL ak = sel_registerName("akController"), enable = sel_registerName("EnableAnnotationKit");
        printf("alone: %s\n", kind(get(d, ak)));
        if (strstr(how, "enable")) {
            Method m = class_getClassMethod([PDFView class], enable);
            if (!m) { puts("no EnableAnnotationKit"); return 0; }
            ((void (*)(id, SEL))objc_msgSend)([PDFView class], enable);
            v = [[ProbeView alloc] initWithFrame:NSMakeRect(0, 0, 400, 500)];
            [w.contentView addSubview:v];
            printf("after EnableAnnotationKit: %s\n", kind(get(d, ak)));
        }
        if (strstr(how, "wait")) {
            if (!setWaiting(v, d, 0)) return 0;
        } else v.document = d;
        id first = get(d, ak);
        printf("right after the view has it: %s\n", kind(first));
        spin(1);
        printf("1 s later: %s, same object: %d\n", kind(get(d, ak)), get(d, ak) == first);
        v.document = nil;
        printf("after the view gave it up: %s\n", kind(get(d, ak)));
        return 0;
    }
    BOOL with = argc > 2 && !strcmp(argv[2], "document");
    if (with) { v.document = d; spin(0.5); }
    SEL s = sel_registerName(argv[1]);
    if ([what isEqual:@"documentView"] || [what isEqual:@"PDFLayout"]) {
        if (!has([PDFView class], argv[1], "@", NULL)) return 0;
        id one = ((id (*)(id, SEL))objc_msgSend)(v, s), two = ((id (*)(id, SEL))objc_msgSend)(v, s);
        printf("%s: %s, same object twice: %d\n", argv[1], kind(one), one == two);
        if ([one isKindOfClass:[NSView class]]) printf("frame %s inside the view: %d\n", NSStringFromRect([(NSView *)one frame]).UTF8String, [one isDescendantOf:v]);
    } else if ([what isEqual:@"akController"] || [what isEqual:@"bookmarkedPages"]) {
        if (!has([PDFDocument class], argv[1], "@", NULL)) return 0;
        id r = ((id (*)(id, SEL))objc_msgSend)(d, s);
        printf("%s: %s, same object twice: %d\n", argv[1], kind(r), r == ((id (*)(id, SEL))objc_msgSend)(d, s));
        if ([r isKindOfClass:[NSArray class]]) printf("count %lu\n", (unsigned long)[(NSArray *)r count]);
    } else if ([what isEqual:@"documentMargins"]) {
        if (!has([PDFView class], "documentMargins", "{NSEdgeInsets=", NULL) || !has([PDFView class], "setDocumentMargins:", "v", "{NSEdgeInsets=")) return 0;
        NSEdgeInsets m = ((NSEdgeInsets (*)(id, SEL))objc_msgSend)(v, s);
        printf("margins %.1f %.1f %.1f %.1f\n", m.top, m.left, m.bottom, m.right);
        ((void (*)(id, SEL, NSEdgeInsets))objc_msgSend)(v, sel_registerName("setDocumentMargins:"), NSEdgeInsetsMake(1, 2, 3, 4));
        m = ((NSEdgeInsets (*)(id, SEL))objc_msgSend)(v, s);
        printf("after setting 1 2 3 4: %.1f %.1f %.1f %.1f\n", m.top, m.left, m.bottom, m.right);
    } else if ([what isEqual:@"autoScaleFactorForPageWithSize:"]) {
        if (!has([PDFView class], argv[1], "d", "{CGSize=dd}")) return 0;
        printf("fit=%.4f\n", v.scaleFactorForSizeToFit);
        for (NSValue *z in @[@(NSMakeSize(200, 300)), @(NSMakeSize(400, 300)), @(NSMakeSize(1000, 1000))])
            printf("size %.0fx%.0f factor %.4f\n", z.sizeValue.width, z.sizeValue.height, ((double (*)(id, SEL, NSSize))objc_msgSend)(v, s, z.sizeValue));
    } else return 64;
    return 0;
} }
