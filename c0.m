// Lookups in a cross-reference section that lists one object number twice, after the autorelease pool of the open has
// drained, and for a generation that no entry has. The files are our own, written below.
// CFLAGS: -framework Foundation -framework CoreGraphics
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

static int failures;

// Object 4 is written twice ("first", then "second") and listed with these generations, the second one not at all
// if it is negative. The trailer refers to it as Info, the catalog as Probe.
static NSData *duplicated(int firstGeneration, int secondGeneration, int infoGeneration, int probeGeneration) {
    NSMutableData *data = [NSMutableData data];
    char catalog[64];
    snprintf(catalog, sizeof(catalog), "<< /Type /Catalog /Pages 2 0 R /Probe 4 %d R >>", probeGeneration);
    const char *bodies[5] = {catalog, "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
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
    if (secondGeneration >= 0)
        APPEND("4 1\n%010u %05d n \n", offsets[4], generations[4]);
    APPEND("trailer\n<< /Size 5 /Root 1 0 R /Info 4 %d R >>\nstartxref\n%u\n%%%%EOF\n", infoGeneration, xref);
#undef APPEND
    return data;
}

static NSString *titleOf(CGPDFDictionaryRef dictionary) {
    CGPDFStringRef string;
    if (dictionary == NULL || !CGPDFDictionaryGetString(dictionary, "Title", &string))
        return nil;
    return [(NSString *) CGPDFStringCopyTextString(string) autorelease];
}

static BOOL same(NSString *title, NSString *expected) {
    return expected == nil ? title == nil : [title isEqualToString: expected];
}

// Reads Info first, then Probe.
static void expect(const char *name, int firstGeneration, int secondGeneration, int infoGeneration,
                   int probeGeneration, NSString *info, NSString *probe) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData(
            (CFDataRef) duplicated(firstGeneration, secondGeneration, infoGeneration, probeGeneration));
    CGPDFDocumentRef document = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    [pool drain];

    pool = [NSAutoreleasePool new];
    // Reuses what the drain freed.
    for (int i = 0; i < 1000; i++)
        [NSMutableArray arrayWithObject: @"other"];

    NSString *infoTitle = nil, *probeTitle = nil;
    CGPDFDictionaryRef dictionary = NULL;
    if (document != NULL) {
        infoTitle = titleOf(CGPDFDocumentGetInfo(document));
        CGPDFDictionaryGetDictionary(CGPDFDocumentGetCatalog(document), "Probe", &dictionary);
        probeTitle = titleOf(dictionary);
    }

    BOOL ok = document != NULL && same(infoTitle, info) && same(probeTitle, probe);
    printf("%s %s: Info %s, Probe %s\n", ok ? "ok  " : "FAIL", name,
           infoTitle == nil ? "(none)" : [infoTitle UTF8String],
           probeTitle == nil ? "(none)" : [probeTitle UTF8String]);
    failures += !ok;
    CGPDFDocumentRelease(document);
    [pool drain];
}

int main(void) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];

    expect("the same generation twice: the first entry", 0, 0, 0, 0, @"first", @"first");
    expect("two generations: the one referred to", 0, 1, 1, 0, @"second", @"first");
    expect("neither generation: no object, and no trace of it", 0, 1, 2, 0, nil, @"first");
    expect("one entry, another generation: the same", 0, -1, 2, 0, nil, @"first");
    expect("two other generations: neither referred to", 1, 2, 0, 0, nil, nil);
    printf("%s\n", failures ? "FAILED" : "PASSED");
    [pool drain];
    return failures != 0;
}
