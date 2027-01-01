// A cross-reference section that lists one object number twice: a lookup after the autorelease pool of the open has
// drained, and one for a generation that neither entry has. The files are our own, written below.
// CFLAGS: -framework Foundation -framework CoreGraphics
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

static int failures;

// Object 4, the information dictionary, is written twice ("first", then "second") and listed twice.
static NSData *duplicated(int firstGeneration, int secondGeneration) {
    NSMutableData *data = [NSMutableData data];
    const char *bodies[5] = {"<< /Type /Catalog /Pages 2 0 R >>", "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
                             "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 10 10] >>", "<< /Title (first) >>",
                             "<< /Title (second) >>"};
    int generations[5] = {0, 0, 0, firstGeneration, secondGeneration};
    unsigned offsets[5];
    char line[128];
    int i;

#define APPEND(...) [data appendBytes: line length: snprintf(line, sizeof(line), __VA_ARGS__)]
    APPEND("%%PDF-1.4\n");
    for (i = 0; i < 5; i++) {
        offsets[i] = [data length];
        APPEND("%d %d obj\n%s\nendobj\n", i < 4 ? i + 1 : 4, generations[i], bodies[i]);
    }
    unsigned xref = [data length];
    APPEND("xref\n0 5\n0000000000 65535 f \n");
    for (i = 0; i < 4; i++)
        APPEND("%010u %05d n \n", offsets[i], generations[i]);
    APPEND("4 1\n%010u %05d n \n", offsets[4], generations[4]);
    APPEND("trailer\n<< /Size 5 /Root 1 0 R /Info 4 0 R >>\nstartxref\n%u\n%%%%EOF\n", xref);
#undef APPEND
    return data;
}

static void expect(const char *name, int firstGeneration, int secondGeneration, NSString *expected) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef) duplicated(firstGeneration, secondGeneration));
    CGPDFDocumentRef document = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    [pool drain];

    pool = [NSAutoreleasePool new];
    // Reuses what the drain freed.
    for (int i = 0; i < 1000; i++)
        [NSMutableArray arrayWithObject: @"other"];

    NSString *title = nil;
    CGPDFStringRef string;
    CGPDFDictionaryRef info = document == NULL ? NULL : CGPDFDocumentGetInfo(document);
    if (info != NULL && CGPDFDictionaryGetString(info, "Title", &string))
        title = [(NSString *) CGPDFStringCopyTextString(string) autorelease];

    BOOL ok = document != NULL && (expected == nil ? title == nil : [title isEqualToString: expected]);
    printf("%s %s: title %s\n", ok ? "ok  " : "FAIL", name, title == nil ? "(none)" : [title UTF8String]);
    failures += !ok;
    CGPDFDocumentRelease(document);
    [pool drain];
}

int main(void) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];

    expect("the same generation twice: the first entry", 0, 0, @"first");
    expect("two generations: the one referred to", 0, 1, @"first");
    expect("neither generation: no object", 1, 2, nil);
    printf("%s\n", failures ? "FAILED" : "PASSED");
    [pool drain];
    return failures != 0;
}
