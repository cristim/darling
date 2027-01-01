// A question: what do the public permission properties say about encrypted PDFs of our own with single permission
// bits, revisions 2 to 6 and an unsigned /P; and what does a later password do to an open document? Numbers only.
#import <Foundation/Foundation.h>
#import <PDFKit/PDFKit.h>
#include <stdio.h>
#include "files.h"

static void say(const char *name, const char *step, PDFDocument *d)
{
    printf("doc %s %s: nil=%d locked=%d status=%ld access=0x%lx print=%d copy=%d changes=%d assembly=%d "
           "accessibility=%d commenting=%d forms=%d\n",
        name, step, d == nil, d.isLocked, (long)d.permissionsStatus, (unsigned long)d.accessPermissions,
        d.allowsPrinting, d.allowsCopying, d.allowsDocumentChanges, d.allowsDocumentAssembly,
        d.allowsContentAccessibility, d.allowsCommenting, d.allowsFormFieldEntry);
}

static PDFDocument *make(const char *base64)
{
    NSData *data = [[[NSData alloc] initWithBase64EncodedString: @(base64) options: 0] autorelease];
    return [[[PDFDocument alloc] initWithData: data] autorelease];
}

int main(void)
{
    @autoreleasepool {
        for (size_t i = 0; i < sizeof(files) / sizeof(*files); i++) {
            say(names[i], "opened", make(files[i]));
            PDFDocument *d = make(files[i]);
            printf("unlock %s owner = %d\n", names[i], [d unlockWithPassword: @"owner"]);
            say(names[i], "owner", d);
        }
        // one open document: a wrong password, then the owner password
        PDFDocument *d = make(r4_none);
        say("steps", "opened", d);
        printf("unlock steps wrong = %d\n", [d unlockWithPassword: @"wrong"]);
        say("steps", "after-wrong", d);
        printf("pages = %lu\n", (unsigned long)d.pageCount);
        printf("unlock steps owner = %d\n", [d unlockWithPassword: @"owner"]);
        say("steps", "after-owner", d);
        printf("unlock steps wrong-again = %d\n", [d unlockWithPassword: @"wrong"]);
        say("steps", "after-wrong-again", d);
    }
    printf("PASS\n");
    return 0;
}
