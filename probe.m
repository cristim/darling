// What does the annotation controller of a PDFDocument answer to the messages macOS Preview sends it? The names come from the log of
// a stand-in object of ours in Darling. Each is called by name on objects made here, with a two-page PDF made here. Prints the
// type encodings of exactly these methods, and values. Reads no Apple code, lists no classes or methods.
#import <Cocoa/Cocoa.h>
#import <PDFKit/PDFKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <dlfcn.h>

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

static const char *str(id o) { return o ? [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String] : "nil"; }
static const char *cls(id o) { return o ? class_getName([o class]) : "nil"; }
static Method method(id o, const char *name) { return o ? class_getInstanceMethod(object_getClass(o), sel_registerName(name)) : NULL; }
static void encoding(id o, const char *name) { Method m = method(o, name); printf("encoding %s: %s\n", name, m ? method_getTypeEncoding(m) : "none"); }
// Only a method that returns an object and takes nothing is called this way.
static id object(id o, const char *name) {
    Method m = method(o, name);
    char *r = m ? method_copyReturnType(m) : NULL;
    BOOL ok = r && r[0] == '@' && method_getNumberOfArguments(m) == 2;
    free(r);
    if (!ok) { printf("%s: not called\n", name); return nil; }
    return ((id (*)(id, SEL))objc_msgSend)(o, sel_registerName(name));
}
static void number(id o, const char *name) {
    Method m = method(o, name);
    char *r = m ? method_copyReturnType(m) : NULL;
    BOOL plain = r && method_getNumberOfArguments(m) == 2;
    if (plain && strchr("qQlL", r[0])) printf("%s = %ld\n", name, ((long (*)(id, SEL))objc_msgSend)(o, sel_registerName(name)));
    else if (plain && strchr("iI", r[0])) printf("%s = %d\n", name, ((int (*)(id, SEL))objc_msgSend)(o, sel_registerName(name)));
    else printf("%s: not called\n", name);
    free(r);
}
// The nearest public class, not the private one.
static const char *publicClass(NSView *v) {
    for (Class c in @[[NSSegmentedControl class], [NSPopUpButton class], [NSButton class], [NSTextField class], [NSImageView class], [NSStackView class], [NSControl class]])
        if ([v isKindOfClass:c]) return class_getName(c);
    return "NSView";
}
static void views(NSView *v, int depth) {
    printf("%*sview %s frame %s hidden %d tip %s accessibility %s", depth * 2 + 2, "", publicClass(v), NSStringFromRect(v.frame).UTF8String, v.hidden, str(v.toolTip), str(v.accessibilityLabel));
    if ([v isKindOfClass:[NSSegmentedControl class]]) {
        NSSegmentedControl *s = (NSSegmentedControl *)v;
        printf(" segments %ld tracking %ld", (long)s.segmentCount, (long)s.trackingMode);
        for (NSInteger i = 0; i < s.segmentCount; i++) printf(" [image %s menu %d width %.1f]", str([s imageForSegment:i].name), [s menuForSegment:i] != nil, [s widthForSegment:i]);
    }
    if ([v isKindOfClass:[NSButton class]]) printf(" image %s title '%s'", str(((NSButton *)v).image.name), ((NSButton *)v).title.UTF8String);
    if ([v isKindOfClass:[NSControl class]]) printf(" tag %ld target %d action %d enabled %d", (long)((NSControl *)v).tag, ((NSControl *)v).target != nil, ((NSControl *)v).action != NULL, ((NSControl *)v).enabled);
    puts("");
    if (depth < 3) for (NSView *s in v.subviews) views(s, depth + 1);
}
static void describe(id o) {
    if ([o isKindOfClass:[NSView class]]) { puts("returned a view"); views(o, 0); return; }
    if ([o isKindOfClass:[NSToolbarItem class]]) {
        NSToolbarItem *t = o;
        printf("returned a toolbar item '%s' label '%s' tip '%s'\n", str(t.itemIdentifier), str(t.label), str(t.toolTip));
        if (t.view) views(t.view, 0);
        return;
    }
    printf("returned %s\n", cls(o));
}

int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    [NSApplication sharedApplication];
    NSString *what = argc > 1 ? @(argv[1]) : @"";
    if (!class_getClassMethod([PDFView class], sel_registerName("EnableAnnotationKit"))) { puts("no EnableAnnotationKit"); return 0; }
    ((void (*)(id, SEL))objc_msgSend)([PDFView class], sel_registerName("EnableAnnotationKit"));
    PDFDocument *d = makeDocument();
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 400, 500) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    PDFView *v = [[PDFView alloc] initWithFrame:NSMakeRect(0, 0, 400, 500)];
    [w.contentView addSubview:v];
    [w orderFrontRegardless];
    v.document = d;
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.3]];
    id ak = object(d, "akController");
    if (!ak) { puts("no controller"); return 0; }
    @try {
        if ([what isEqual:@"encodings"]) {
            for (NSString *n in @[@"modelController", @"setAuthor:", @"currentPageIndex", @"beginLogging:documentType:", @"toolbarButtonItemOfType:style:"]) encoding(ak, n.UTF8String);
            encoding(object(ak, "modelController"), "pageModelControllers");
        } else if ([what isEqual:@"model"]) {
            id m = object(ak, "modelController");
            printf("modelController %s, same object twice %d\n", cls(m), m == object(ak, "modelController"));
            id p = object(m, "pageModelControllers");
            printf("pageModelControllers is an array %d, count %ld for %lu pages\n", [p isKindOfClass:[NSArray class]], [p isKindOfClass:[NSArray class]] ? (long)[(NSArray *)p count] : -1L, (unsigned long)d.pageCount);
            if ([p isKindOfClass:[NSArray class]]) for (id one in p) printf("element %s\n", cls(one));
        } else if ([what isEqual:@"page"]) {
            number(ak, "currentPageIndex");
            [v goToPage:[d pageAtIndex:1]];
            [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.3]];
            printf("the view shows page %lu\n", (unsigned long)[d indexForPage:v.currentPage]);
            number(ak, "currentPageIndex");
        } else if ([what isEqual:@"button"] && argc > 3) {
            Method m = method(ak, "toolbarButtonItemOfType:style:");
            char *r = m ? method_copyReturnType(m) : NULL, *a = m ? method_copyArgumentType(m, 2) : NULL, *b = m ? method_copyArgumentType(m, 3) : NULL;
            BOOL ok = r && a && b && r[0] == '@' && strchr("qQlLiI", a[0]) && strchr("qQlLiI", b[0]);
            if (r && a && b && r[0] == '@' && a[0] == '@' && strchr("qQlLiI", b[0])) {
                // The name is the one in Preview's own message.
                void *p = dlsym(RTLD_DEFAULT, "AKToolbarButtonItemTypeHighlight");
                if (!p) { puts("the type is an object; no such symbol"); return 0; }
                id type = *(__unsafe_unretained id *)p;
                printf("type %s\n", str(type));
                describe(((id (*)(id, SEL, id, long))objc_msgSend)(ak, sel_registerName("toolbarButtonItemOfType:style:"), type, atol(argv[3])));
                return 0;
            }
            if (!ok) { printf("not called, types %s\n", m ? method_getTypeEncoding(m) : "none"); return 0; }
            SEL s = sel_registerName("toolbarButtonItemOfType:style:");
            id one = ((id (*)(id, SEL, long, long))objc_msgSend)(ak, s, atol(argv[2]), atol(argv[3]));
            describe(one);
            if (one) printf("same object twice %d\n", one == ((id (*)(id, SEL, long, long))objc_msgSend)(ak, s, atol(argv[2]), atol(argv[3])));
        }
    } @catch (NSException *e) { printf("exception %s: %s\n", e.name.UTF8String, str(e.reason)); }
    return 0;
} }
