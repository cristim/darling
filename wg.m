// The cross-reference table lists object 4 with generation 1; the object's header and the reference in the trailer
// say 0. A question, not an expectation: does the reference read the object? The file is our own, written below.
// CFLAGS: -framework Foundation -framework CoreGraphics
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

static NSData *file(void) {
    NSMutableData *data = [NSMutableData data];
    const char *bodies[4] = {"<< /Type /Catalog /Pages 2 0 R >>", "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
                             "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 10 10] >>", "<< /Title (first) >>"};
    unsigned offsets[4];
    char line[128];
    int i;

#define APPEND(...) [data appendBytes: line length: snprintf(line, sizeof(line), __VA_ARGS__)]
    APPEND("%%PDF-1.4\n");
    for (i = 0; i < 4; i++) {
        offsets[i] = [data length];
        APPEND("%d 0 obj\n%s\nendobj\n", i + 1, bodies[i]);
    }
    unsigned xref = [data length];
    APPEND("xref\n0 5\n0000000000 65535 f \n");
    for (i = 0; i < 4; i++)
        APPEND("%010u %05d n \n", offsets[i], i == 3 ? 1 : 0);
    APPEND("trailer\n<< /Size 5 /Root 1 0 R /Info 4 0 R >>\nstartxref\n%u\n%%%%EOF\n", xref);
#undef APPEND
    return data;
}

int main(void) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef) file());
    CGPDFDocumentRef document = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);

    NSString *title = nil;
    CGPDFStringRef string;
    CGPDFDictionaryRef info = document == NULL ? NULL : CGPDFDocumentGetInfo(document);
    if (info != NULL && CGPDFDictionaryGetString(info, "Title", &string))
        title = [(NSString *) CGPDFStringCopyTextString(string) autorelease];
    printf("title: %s\n", title == nil ? "none" : [title UTF8String]);

    CGPDFDocumentRelease(document);
    [pool drain];
    return 0;
}
