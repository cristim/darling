#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
typedef const void *Ref;
static Ref (*GetLayout)(CGPDFPageRef), (*GetRootNode)(Ref), (*GetChild)(Ref, CFIndex);
static CFIndex (*GetType)(Ref), (*GetChildCount)(Ref), (*GetZ)(Ref);
static CFRange (*GetTextRange)(Ref);

static NSString *stream(NSString *data) {
    return [NSString stringWithFormat:@"<< /Length %lu >>\nstream\n%@\nendstream", (unsigned long)[data length], data];
}
static NSData *file(NSArray *objects) {
    NSMutableData *data = [NSMutableData dataWithData:[@"%PDF-1.4\n" dataUsingEncoding:NSASCIIStringEncoding]];
    NSMutableString *table = [NSMutableString stringWithFormat:@"xref\n0 %lu\n0000000000 65535 f \n",
        (unsigned long)[objects count] + 1];
    for (NSUInteger i = 0; i < [objects count]; i++) {
        [table appendFormat:@"%010lu 00000 n \n", (unsigned long)[data length]];
        [data appendData:[[NSString stringWithFormat:@"%lu 0 obj\n%@\nendobj\n", (unsigned long)i + 1,
            [objects objectAtIndex:i]] dataUsingEncoding:NSASCIIStringEncoding]];
    }
    NSUInteger xref = [data length];
    [data appendData:[[NSString stringWithFormat:@"%@trailer\n<< /Size %lu /Root 1 0 R >>\nstartxref\n%lu\n%%%%EOF\n",
        table, (unsigned long)[objects count] + 1, (unsigned long)xref] dataUsingEncoding:NSASCIIStringEncoding]];
    return data;
}
static NSString *font(NSString *entries) {
    NSMutableString *widths = [NSMutableString string];
    for (int code = 0; code < 256; code++)
        [widths appendString:code == 32 ? @"250 " : @"500 "];
    return [NSString stringWithFormat:@"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /FirstChar 0 "
        @"/LastChar 255 /Widths [%@] /FontDescriptor << /Ascent 800 /Descent -200 >> %@ >>", widths, entries];
}
static Ref find(Ref node, CFIndex type) {
    if (node == NULL || GetType(node) == type)
        return node;
    for (CFIndex i = 0; i < GetChildCount(node); i++) {
        Ref found = find(GetChild(node, i), type);
        if (found != NULL)
            return found;
    }
    return NULL;
}
static void run(char variant, NSString *content, NSArray *extra) {
    NSMutableArray *objects = [NSMutableArray arrayWithObjects:@"<< /Type /Catalog /Pages 2 0 R >>",
        @"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        @"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 100 100] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>",
        stream(content), nil];
    [objects addObjectsFromArray:extra];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef)file(objects));
    CGPDFDocumentRef pdf = CGPDFDocumentCreateWithProvider(provider);
    Ref line = find(GetRootNode(GetLayout(CGPDFDocumentGetPage(pdf, 1))), 514);
    if (line == NULL)
        printf("variant %c: no line\n", variant);
    else
        printf("variant %c: characters %ld z %ld\n", variant, (long)GetTextRange(line).length, (long)GetZ(line));
}
int main(void) {
#ifdef OURS
    void *corepdf = RTLD_DEFAULT;
#else
    void *corepdf = dlopen("/System/Library/PrivateFrameworks/CorePDF.framework/CorePDF", RTLD_NOW);
#endif
    GetLayout = dlsym(corepdf, "CGPDFPageGetLayout");
    GetRootNode = dlsym(corepdf, "CGPDFLayoutGetRootNode");
    GetType = dlsym(corepdf, "CGPDFNodeGetType");
    GetChildCount = dlsym(corepdf, "CGPDFNodeGetChildCount");
    GetChild = dlsym(corepdf, "CGPDFNodeGetChild");
    GetZ = dlsym(corepdf, "CGPDFNodeGetZ");
    GetTextRange = dlsym(corepdf, "CGPDFNodeGetTextRange");
    @autoreleasepool {
        run('a', @"BT /F1 10 Tf 10 20 Td <0102> Tj ET", [NSArray arrayWithObjects:font(@"/ToUnicode 6 0 R"),
            stream(@"1 begincodespacerange <00> <FF> endcodespacerange\n2 beginbfchar <01> <00660069> <02> <D835DC00> endbfchar"), nil]);
        run('b', @"BT /F1 10 Tf 10 20 Td (AB) Tj ET", [NSArray arrayWithObject:
            font(@"/Encoding << /BaseEncoding /WinAnsiEncoding /Differences [65 /f_i /u1D400] >>")]);
        run('c', @"BT /F1 10 Tf 10 20 Td <00010002> Tj ET", [NSArray arrayWithObjects:
            @"<< /Type /Font /Subtype /Type0 /BaseFont /X /Encoding /Identity-H /DescendantFonts [6 0 R] /ToUnicode 7 0 R >>",
            @"<< /Type /Font /Subtype /CIDFontType2 /BaseFont /X /DW 800 /W [] /FontDescriptor << /Ascent 800 /Descent -200 >> >>",
            stream(@"1 begincodespacerange <0000> <FFFF> endcodespacerange\n2 beginbfchar <0001> <00660069> <0002> <D835DC00> endbfchar"), nil]);
    }
    return 0;
}
