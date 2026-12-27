#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <PDFKit/PDFKit.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <sys/resource.h>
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
    for (long i = 0; i < count && i < 12 && depth < 12; i++) dump(((Child)SYM(CGPDFNodeGetChild))(n, i), depth + 1);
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

// A one page file written by hand, so that the page can have /Rotate and any content.
static CGPDFPageRef raw(const char *content, int rotate) {
    NSString *s = [NSString stringWithFormat:@"%%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 612 792]/Rotate %d/Resources<</Font<</F 5 0 R>>>>/Contents 4 0 R>>endobj\n4 0 obj<</Length %zu>>stream\n%s\nendstream endobj\n5 0 obj<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>endobj\ntrailer<</Root 1 0 R>>\n%%%%EOF\n", rotate, strlen(content), content];
    CGDataProviderRef p = CGDataProviderCreateWithCFData((CFDataRef)[s dataUsingEncoding:NSASCIIStringEncoding]);
    return CGPDFDocumentGetPage(CGPDFDocumentCreateWithProvider(p), 1);
}
static void rawtree(const char *tag, const char *content, int rotate) {
    printf("-- %s\n", tag);
    CFTypeRef l = ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)raw(content, rotate));
    dump(((P1)SYM(CGPDFLayoutGetRootNode))(l), 0);
    R("c0", ((RI)SYM(CGPDFLayoutGetCharacterBounds))(l, 0)); R("c1", ((RI)SYM(CGPDFLayoutGetCharacterBounds))(l, 1)); puts("");
}
static void sel(const char *tag, CGPDFPageRef pg, CGFloat x, CGFloat y, CGFloat w, CGFloat h) { sel1(tag, (CFTypeRef)pg, CGRectMake(x, y, w, h)); }
#define ONE "BT /F 100 Tf 100 300 Td (HHHH) Tj ET"
static void t_words(void) { rawtree("two words", "BT /F 12 Tf 72 700 Td (ab cd) Tj ET", 0); }
static void t_rot90(void) { rawtree("page rotate 90", "BT /F 12 Tf 72 700 Td (ab cd) Tj ET", 90); }
static void t_turned(void) { rawtree("text turned 90", "BT /F 12 Tf 0 1 -1 0 300 300 Tm (ab cd) Tj ET", 0); }
static void t_slant(void) { rawtree("text turned 45", "BT /F 12 Tf .7071 .7071 -.7071 .7071 300 300 Tm (ab cd) Tj ET", 0); }
static void t_down(void) { rawtree("text upside down", "BT /F 12 Tf -1 0 0 -1 300 300 Tm (ab cd) Tj ET", 0); }
static void t_order(void) {
    const char *c = "BT /F 12 Tf 72 100 Td (low) Tj 0 600 Td (higher) Tj ET";
    rawtree("lower line drawn first", c, 0);
    sel("order all", raw(c, 0), 0, 0, 612, 792); sel("order top", raw(c, 0), 0, 650, 612, 100);
}
// H is 72.2 wide at 100 points, glyphs at x = 100, 172.2, 244.4, 316.6; baseline 300.
static void t_edges(void) {
    CGPDFPageRef p = raw(ONE, 0);
    sel("x to 171", p, 90, 250, 81, 150); sel("x to 175", p, 90, 250, 85, 150); sel("x to 205", p, 90, 250, 115, 150);
    sel("x to 212", p, 90, 250, 122, 150); sel("x from 130", p, 130, 250, 400, 150); sel("x from 140", p, 140, 250, 400, 150);
    sel("x from 170", p, 170, 250, 400, 150);
    sel("y to 290", p, 0, 0, 612, 290); sel("y to 310", p, 0, 0, 612, 310); sel("y to 340", p, 0, 0, 612, 340);
    sel("y from 340", p, 0, 340, 612, 200); sel("y from 370", p, 0, 370, 612, 200);
    sel("inside one", p, 110, 310, 10, 10); sel("zero", p, 130, 330, 0, 0); sel("negative", p, 500, 450, -500, -250);
}
static void t_ret(void) {
    CFTypeRef l = ((P1)SYM(CGPDFPageGetLayout))((CFTypeRef)raw(ONE, 0));
    CFTypeRef root = ((P1)SYM(CGPDFLayoutGetRootNode))(l);
    printf("retain returns same=%d root same=%d\n", ((P1)SYM(CGPDFNodeRetain))(root) == root, root == ((P1)SYM(CGPDFLayoutGetRootNode))(l));
    printf("child same=%d\n", ((Child)SYM(CGPDFNodeGetChild))(root, 0) == ((Child)SYM(CGPDFNodeGetChild))(root, 0));
    printf("child -1=%d\n", ((Child)SYM(CGPDFNodeGetChild))(root, -1) != NULL);
}
#define NUL(f) static void t_##f(void) { ((void (*)(CFTypeRef))SYM(f))(NULL); puts(#f "(NULL) returns"); }
NUL(CGPDFNodeRetain) NUL(CGPDFNodeRelease) NUL(CGPDFSelectionRelease) NUL(CGPDFPageRemoveLayout) NUL(CGPDFNodeGetType) NUL(CGPDFSelectionGetNumberOfTextRanges)
static void t_selnull(void) { printf("sel(null page)=%d\n", ((SelR)SYM(CGPDFSelectionCreateInRect))(NULL, CGRectMake(0,0,1,1)) != NULL); }
static void t_rangebad(void) {
    CFTypeRef s = ((SelR)SYM(CGPDFSelectionCreateInRect))((CFTypeRef)raw(ONE, 0), CGRectMake(0, 0, 612, 792));
    CFRange g = ((RGI)SYM(CGPDFSelectionGetTextRange))(s, 7); printf("range 7=%ld,%ld\n", (long)g.location, (long)g.length);
}
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    struct rlimit core = {0, 0}; setrlimit(RLIMIT_CORE, &core);
    @autoreleasepool {
        void (*t[])(void) = {t_words, t_rot90, t_turned, t_slant, t_down, t_order, t_edges, t_ret, t_CGPDFNodeRetain, t_CGPDFNodeRelease,
            t_CGPDFSelectionRelease, t_CGPDFPageRemoveLayout, t_CGPDFNodeGetType, t_CGPDFSelectionGetNumberOfTextRanges, t_selnull, t_rangebad};
        for (int i = 0; i < 16; i++) {
            if (fork() == 0) { alarm(20); @try { t[i](); } @catch (id e) { puts("exception"); } _exit(0); }
            int s; wait(&s);
            if (!WIFEXITED(s)) printf("test %d signal %d\n", i, WTERMSIG(s));
        }
    }
    return 0;
}
