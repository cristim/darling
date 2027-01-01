// A question: what numbers do the documented permission constants have, and what do the public PDFDocument and
// CGPDFDocument properties say about our own small PDFs? It prints names and numbers only.
#import <Foundation/Foundation.h>
#import <PDFKit/PDFKit.h>
#include <stdio.h>
#include "files.h"

#define CONSTANT(name) printf("const " #name " = %lu\n", (unsigned long)(name))

static void say(const char *what, PDFDocument *d)
{
    printf("doc %s: nil=%d encrypted=%d locked=%d status=%ld access=0x%lx print=%d copy=%d changes=%d assembly=%d "
           "accessibility=%d commenting=%d forms=%d cg=0x%x cgPrint=%d cgCopy=%d\n",
        what, d == nil, d.isEncrypted, d.isLocked, (long)d.permissionsStatus, (unsigned long)d.accessPermissions,
        d.allowsPrinting, d.allowsCopying, d.allowsDocumentChanges, d.allowsDocumentAssembly,
        d.allowsContentAccessibility, d.allowsCommenting, d.allowsFormFieldEntry,
        d ? (unsigned)CGPDFDocumentGetAccessPermissions(d.documentRef) : 0,
        d ? CGPDFDocumentAllowsPrinting(d.documentRef) : 0, d ? CGPDFDocumentAllowsCopying(d.documentRef) : 0);
}

static PDFDocument *make(const char *base64)
{
    NSData *data = [[[NSData alloc] initWithBase64EncodedString: @(base64) options: 0] autorelease];
    return [[[PDFDocument alloc] initWithData: data] autorelease];
}

int main(void)
{
    @autoreleasepool {
        CONSTANT(PDFAllowsLowQualityPrinting); CONSTANT(PDFAllowsHighQualityPrinting);
        CONSTANT(PDFAllowsDocumentChanges); CONSTANT(PDFAllowsDocumentAssembly);
        CONSTANT(PDFAllowsContentCopying); CONSTANT(PDFAllowsContentAccessibility);
        CONSTANT(PDFAllowsCommenting); CONSTANT(PDFAllowsFormFieldEntry);
        CONSTANT(kCGPDFAllowsLowQualityPrinting); CONSTANT(kCGPDFAllowsHighQualityPrinting);
        CONSTANT(kCGPDFAllowsDocumentChanges); CONSTANT(kCGPDFAllowsDocumentAssembly);
        CONSTANT(kCGPDFAllowsContentCopying); CONSTANT(kCGPDFAllowsContentAccessibility);
        CONSTANT(kCGPDFAllowsCommenting); CONSTANT(kCGPDFAllowsFormFieldEntry);
        CONSTANT(kPDFDocumentPermissionsNone); CONSTANT(kPDFDocumentPermissionsUser);
        CONSTANT(kPDFDocumentPermissionsOwner);

        say("new", [[[PDFDocument alloc] init] autorelease]);
        const char *names[] = { "plain", "all", "fixed", "assembly", "locked" };
        const char *files[] = { plainFile, allFile, fixedFile, assemblyFile, lockedFile };
        for (int i = 0; i < 5; i++) {
            printf("== %s\n", names[i]);
            say("opened", make(files[i]));
            const char *passwords[] = { "user", "owner" };
            for (int p = 0; p < 2; p++) {
                PDFDocument *d = make(files[i]);
                printf("unlock %s = %d\n", passwords[p], [d unlockWithPassword: @(passwords[p])]);
                say(passwords[p], d);
            }
        }
    }
    printf("PASS\n");
    return 0;
}
