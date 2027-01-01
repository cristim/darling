// A question: does macOS read an object that a newer cross-reference section lists as free? It reads our own files and
// prints counts only: pages, annotations of the first page as CoreGraphics and PDFKit count them, and the length of the
// page's text. -1 means that there is no such thing.
#import <Foundation/Foundation.h>
#import <PDFKit/PDFKit.h>
#include <stdio.h>

int main(int argc, char **argv) {
    for (int i = 1; i < argc; i++) {
        @autoreleasepool {
            NSURL *url = [NSURL fileURLWithPath: [NSString stringWithUTF8String: argv[i]]];
            long pages = -1, annots = -1, kit = -1, text = -1;
            CGPDFDocumentRef document = CGPDFDocumentCreateWithURL((CFURLRef) url);
            if (document != NULL) {
                pages = CGPDFDocumentGetNumberOfPages(document);
                CGPDFPageRef page = CGPDFDocumentGetPage(document, 1);
                CGPDFArrayRef array = NULL;
                if (page != NULL && CGPDFDictionaryGetArray(CGPDFPageGetDictionary(page), "Annots", &array))
                    annots = CGPDFArrayGetCount(array);
                CGPDFDocumentRelease(document);
            }
            PDFDocument *reader = [[[PDFDocument alloc] initWithURL: url] autorelease];
            if ([reader pageCount] > 0) {
                PDFPage *page = [reader pageAtIndex: 0];
                kit = [[page annotations] count];
                text = [[page string] length];
            }
            printf("free: %s pages %ld, annots %ld, PDFKit annotations %ld, text %ld\n",
                   [[url lastPathComponent] UTF8String], pages, annots, kit, text);
        }
    }
    printf("PASS\n");
    return 0;
}
