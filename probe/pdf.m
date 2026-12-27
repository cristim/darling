#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <PDFKit/PDFKit.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>

#define SYM(n) dlsym(RTLD_DEFAULT, #n)
typedef CFTypeRef (*P1)(CFTypeRef);
typedef long (*L1)(CFTypeRef);
typedef double (*D1)(CFTypeRef);
typedef CFTypeRef (*Child)(CFTypeRef, long);
typedef CGRect (*R1)(CFTypeRef);
typedef CGRect (*RI)(CFTypeRef, long);
typedef CFRange (*RG1)(CFTypeRef);
typedef CFRange (*RGI)(CFTypeRef, long);
typedef CFTypeRef (*SelR)(CFTypeRef, CGRect);

static void line(CGContextRef c, NSString *s, CGFloat x, CGFloat y, CGFloat size, CGFloat angle) {
    CTFontRef f = CTFontCreateWithName(CFSTR("Helvetica"), size, NULL);
    NSAttributedString *a = [[NSAttributedString alloc] initWithString:s attributes:@{(id)kCTFontAttributeName: (id)f}];
    CTLineRef l = CTLineCreateWithAttributedString((CFAttributedStringRef)a);
    CGContextSaveGState(c);
    CGContextTranslateCTM(c, x, y); CGContextRotateCTM(c, angle);
    CGContextSetTextPosition(c, 0, 0); CTLineDraw(l, c);
    CGContextRestoreGState(c);
}
static NSData *makePDF(int kind) {
    NSMutableData *d = [NSMutableData data];
    CGDataConsumerRef dc = CGDataConsumerCreateWithCFData((CFMutableDataRef)d);
    CGRect box = CGRectMake(0, 0, 612, 792);
    CGContextRef c = CGPDFContextCreate(dc, &box, NULL);
    CGPDFContextBeginPage(c, NULL);
    if (kind == 1) line(c, @"Hello world", 72, 700, 12, 0);
    if (kind == 2) {
        line(c, @"Alpha beta gamma", 72, 700, 12, 0);
        line(c, @"delta epsilon zeta", 72, 686, 12, 0);
        line(c, @"Second block here", 72, 600, 12, 0);
        line(c, @"Right column", 400, 700, 12, 0);
    }
    if (kind == 3) line(c, @"Turned words", 300, 300, 12, M_PI_2);
    if (kind == 4) { CGContextFillRect(c, CGRectMake(100, 100, 50, 50)); }
    CGPDFContextEndPage(c); CGPDFContextClose(c); CGContextRelease(c);
    return d;
}
static CGPDFPageRef page(int kind) {
    CGDataProviderRef p = CGDataProviderCreateWithCFData((CFDataRef)makePDF(kind));
    return CGPDFDocumentGetPage(CGPDFDocumentCreateWithProvider(p), 1);
}
static void R(const char *t, CGRect r) { printf(" %s=%.2f,%.2f,%.2f,%.2f", t, r.origin.x, r.origin.y, r.size.width, r.size.height); }
static void dump(CFTypeRef n, int depth) {
    long count = ((L1)SYM(CGPDFNodeGetChildCount))(n);
    CFRange g = ((RG1)SYM(CGPDFNodeGetTextRange))(n);
    printf("%*snode type=%ld children=%ld range=%ld,%ld", depth * 2, "", ((L1)SYM(CGPDFNodeGetType))(n), count, (long)g.location, (long)g.length);
    R("bounds", ((R1)SYM(CGPDFNodeGetBounds))(n));
    printf(" rotL=%ld rotD=%g", ((L1)SYM(CGPDFNodeGetRotation))(n), ((D1)SYM(CGPDFNodeGetRotation))(n));
    printf(" zL=%ld zD=%g\n", ((L1)SYM(CGPDFNodeGetZ))(n), ((D1)SYM(CGPDFNodeGetZ))(n));
    for (long i = 0; i < count && i < 12 && depth < 6; i++) dump(((Child)SYM(CGPDFNodeGetChild))(n, i), depth + 1);
}
static void tree(int kind) {
    CGPDFPageRef pg = page(kind);
    PDFDocument *doc = [[PDFDocument alloc] initWithData:makePDF(kind)];
    printf("kind %d pdfkit chars=%lu\n", kind, (unsigned long)[[doc pageAtIndex:0] numberOfCharacters]);
    CFTypeRef l = ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)pg);
    printf("layout nonnull=%d same=%d\n", l != NULL, l == ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)pg));
    CFTypeRef root = ((P1)SYM(CGPDFLayoutGetRootNode))(l);
    printf("root nonnull=%d\n", root != NULL);
    if (root) dump(root, 0);
    for (long i = 0; i < 4; i++) { printf("char %ld", i); R("b", ((RI)SYM(CGPDFLayoutGetCharacterBounds))(l, i)); R("pk", [[doc pageAtIndex:0] characterBoundsAtIndex:i]); puts(""); }
}
static void sel1(const char *tag, CFTypeRef target, CGRect rect) {
    CFTypeRef s = ((SelR)SYM(CGPDFSelectionCreateInRect))(target, rect);
    printf("%s sel nonnull=%d", tag, s != NULL);
    if (s) {
        long n = ((L1)SYM(CGPDFSelectionGetNumberOfTextRanges))(s);
        printf(" n=%ld", n);
        for (long i = 0; i < n && i < 8; i++) { CFRange g = ((RGI)SYM(CGPDFSelectionGetTextRange))(s, i); printf(" [%ld,%ld]", (long)g.location, (long)g.length); }
    }
    puts("");
    if (s) { ((void (*)(CFTypeRef))SYM(CGPDFSelectionRelease))(s); puts("released"); }
}
static void rects(CFTypeRef target) {
    sel1("all", target, CGRectMake(0, 0, 612, 792));
    sel1("none", target, CGRectMake(500, 100, 20, 20));
    sel1("top", target, CGRectMake(60, 695, 200, 14));
    sel1("part", target, CGRectMake(72, 690, 30, 30));
    sel1("sliver", target, CGRectMake(73, 703, 1, 1));
    sel1("two", target, CGRectMake(60, 590, 100, 130));
}
static void t_tree1(void) { tree(1); }
static void t_tree2(void) { tree(2); }
static void t_tree3(void) { tree(3); }
static void t_tree4(void) { tree(4); }
static void t_selpage(void) { puts("select by page"); rects((CFTypeRef)page(2)); }
static void t_sellayout(void) { puts("select by layout"); rects(((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)page(2))); }
static void t_life(void) {
    CGPDFPageRef pg = page(1);
    CFTypeRef l = ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)pg);
    CFStringRef d = CFCopyTypeIDDescription(CFGetTypeID(l));
    printf("layout type equal CGPDFLayout=%d rc=%ld\n", d && CFEqual(d, CFSTR("CGPDFLayout")), (long)CFGetRetainCount(l));
    CFTypeRef root = ((P1)SYM(CGPDFLayoutGetRootNode))(l);
    d = CFCopyTypeIDDescription(CFGetTypeID(root));
    printf("node type equal CGPDFNode=%d rc=%ld\n", d && CFEqual(d, CFSTR("CGPDFNode")), (long)CFGetRetainCount(root));
    ((P1)SYM(CGPDFNodeRetain))(root); printf("after retain rc=%ld\n", (long)CFGetRetainCount(root));
    ((void (*)(CFTypeRef))SYM(CGPDFNodeRelease))(root); printf("after release rc=%ld\n", (long)CFGetRetainCount(root));
    CFRetain(l);
    ((void (*)(CFTypeRef))SYM(CGPDFPageRemoveLayout))((CFTypeRef)pg);
    printf("layout rc after remove=%ld\n", (long)CFGetRetainCount(l));
    printf("new layout differs=%d\n", ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)pg) != l);
}
static void t_null1(void) { printf("layout(null)=%d\n", ((P1)SYM(CGPDFPageGetLayout))(NULL) != NULL); }
static void t_null2(void) { printf("root(null)=%d\n", ((P1)SYM(CGPDFLayoutGetRootNode))(NULL) != NULL); }
static void t_null3(void) { printf("count(null)=%ld\n", ((L1)SYM(CGPDFNodeGetChildCount))(NULL)); }
static void t_null4(void) { ((void (*)(CFTypeRef))SYM(CGPDFNodeRelease))(NULL); ((void (*)(CFTypeRef))SYM(CGPDFSelectionRelease))(NULL); ((void (*)(CFTypeRef))SYM(CGPDFPageRemoveLayout))(NULL); puts("null releases ok"); }
static void t_range(void) {
    CFTypeRef l = ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)page(1));
    R("char 1000", ((RI)SYM(CGPDFLayoutGetCharacterBounds))(l, 1000)); R("char -1", ((RI)SYM(CGPDFLayoutGetCharacterBounds))(l, -1)); puts("");
    CFTypeRef root = ((P1)SYM(CGPDFLayoutGetRootNode))(l);
    printf("child 99=%d\n", ((Child)SYM(CGPDFNodeGetChild))(root, 99) != NULL);
}
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        void (*t[])(void) = {t_tree1, t_tree2, t_tree3, t_tree4, t_selpage, t_sellayout, t_life, t_null1, t_null2, t_null3, t_null4, t_range};
        for (int i = 0; i < 12; i++) {
            if (fork() == 0) { alarm(20); @try { t[i](); } @catch (id e) { puts("exception"); } _exit(0); }
            int s; wait(&s);
            if (!WIFEXITED(s)) printf("test %d signal %d\n", i, WTERMSIG(s));
        }
    }
    return 0;
}
