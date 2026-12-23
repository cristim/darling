// CFLAGS: -framework Foundation -framework CoreGraphics
// What CGPDFStringCopyDate, CGPDFDocumentUnlockWithPassword, CGPDFDocumentGetCatalog and CGPDFDocumentGetID do
// where neither the PDF standard nor Apple's documentation says. Public API only; the PDF files are made in memory.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

static void onAlarm(int sig) {
    (void)sig;
    static const char message[] = "TIMEOUT: the case above hung\n";
    write(1, message, sizeof(message) - 1);
    _exit(2);
}

static const char *const strings[] = {
    "(D:20240315132435Z)", "(D:20240315132435)", "(D:20240315132435+02'00')", "(D:20240315132435-05'30')",
    "(D:20240315132435+02'00)", "(D:20240315132435+02')", "(D:20240315132435+02)", "(D:20240315132435+0200)",
    "(D:20240315132435+)", "(D:20240315132435-)", "(D:20240315132435Z00'00')", "(D:20240315132435Z01'00')",
    "(D:20240315132435+24'00')", "(D:20240315132435+01'60')", "(D:20240315132435z)",
    "(D:202403151324)", "(D:2024031513)", "(D:20240315)", "(D:202403)", "(D:2024)", "(20240315132435Z)", "(2024)",
    "(d:20240315)", "(D:)", "()", "(D:202)", "(D:20241)", "(D:2024031)", "(D:0000)", "(D:0001)", "(D:15000101)",
    "(D:20241301)", "(D:20240001)", "(D:20240100)", "(D:20240431)", "(D:20230229)", "(D:2024031524)",
    "(D:202403151360)", "(D:20240315132460)", "(D:20240315Z)", "(D:202403151324+01'00')", "(D:199812231952-08'00)", "(D:20240315+01'00')",
    "(D:20240315132435x)", "(D:20240315132435Zjunk)", "(D:20240315132435+01'00'x)", "(D:2024 )", "( D:2024)",
    "(D:20240315132435.5)", "(2024-03-15)", "(March 15, 2024)", "<443A3230323400>", "<443A323032340078>",
    "<FEFF0044003A0032003000320034>",
    "(D:20240315132435+01'00'0000000000000000000000000000000000000000000000000000000000000000)",
};
enum { stringCount = sizeof(strings) / sizeof(strings[0]) };

// The encrypted document: standard security handler, revision 2, user password "secret", owner password "owner".
static CGPDFDocumentRef createDocument(BOOL encrypted) {
    NSMutableData *data = [NSMutableData data];
    size_t offsets[5];
    int count = encrypted ? 5 : 4;
    void (^append)(NSString *) = ^(NSString *text) {
        [data appendData:[text dataUsingEncoding:NSASCIIStringEncoding]];
    };
    append(@"%PDF-1.4\n");
    offsets[0] = [data length];
    append(@"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");
    offsets[1] = [data length];
    append(@"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n");
    offsets[2] = [data length];
    append(@"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 100 100] >>\nendobj\n");
    offsets[3] = [data length];
    append(@"4 0 obj\n<<\n");
    for (int i = 0; !encrypted && i < stringCount; i++)
        append([NSString stringWithFormat:@"/D%d %s\n", i, strings[i]]);
    append(@">>\nendobj\n");
    if (encrypted) {
        offsets[4] = [data length];
        append(@"5 0 obj\n<< /Filter /Standard /V 1 /R 2 /P -4\n"
                "/O <92FE0F4454AD4C9644693F33C07CB54F587DCE1E2682FE9ECEA6107A1EF630DD>\n"
                "/U <A2D98DD93474875EC95C60445C51FE1DF35FFAAC7DA1BACA629058B1C08A8E39> >>\nendobj\n");
    }
    size_t xref = [data length];
    append([NSString stringWithFormat:@"xref\n0 %d\n0000000000 65535 f \n", count + 1]);
    for (int i = 0; i < count; i++)
        append([NSString stringWithFormat:@"%010zu 00000 n \n", offsets[i]]);
    append([NSString stringWithFormat:@"trailer\n<< /Size %d /Root 1 0 R /Info 4 0 R", count + 1]);
    if (encrypted)
        append(@" /Encrypt 5 0 R /ID [<000102030405060708090A0B0C0D0E0F> <000102030405060708090A0B0C0D0E0F>]");
    append([NSString stringWithFormat:@" >>\nstartxref\n%zu\n%%%%EOF\n", xref]);

    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef)data);
    CGPDFDocumentRef document = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    return document;
}

static void unlock(const char *what, CGPDFDocumentRef document, const char *password) {
    alarm(20);
    printf("%s: ", what);
    bool result = CGPDFDocumentUnlockWithPassword(document, password);
    printf("%d", result);
    if (document != NULL)
        printf(", encrypted=%d unlocked=%d", CGPDFDocumentIsEncrypted(document), CGPDFDocumentIsUnlocked(document));
    printf("\n");
}

// One page; trailer is what the trailer dictionary holds besides Size.
static CGPDFDocumentRef createWithTrailer(NSString *trailer) {
    NSMutableData *data = [NSMutableData data];
    size_t offsets[3];
    void (^append)(NSString *) = ^(NSString *text) {
        [data appendData:[text dataUsingEncoding:NSASCIIStringEncoding]];
    };
    append(@"%PDF-1.4\n");
    offsets[0] = [data length];
    append(@"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");
    offsets[1] = [data length];
    append(@"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n");
    offsets[2] = [data length];
    append(@"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 100 100] >>\nendobj\n");
    size_t xref = [data length];
    append(@"xref\n0 4\n0000000000 65535 f \n");
    for (int i = 0; i < 3; i++)
        append([NSString stringWithFormat:@"%010zu 00000 n \n", offsets[i]]);
    append([NSString stringWithFormat:@"trailer\n<< /Size 4 %@ >>\nstartxref\n%zu\n%%%%EOF\n", trailer, xref]);

    CGDataProviderRef provider = CGDataProviderCreateWithCFData((CFDataRef)data);
    CGPDFDocumentRef document = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    return document;
}

static void catalogAndID(const char *what, CGPDFDocumentRef document) {
    alarm(20);
    printf("%s: ", what);
    if (document == NULL) {
        printf("did not open\n");
        return;
    }
    CGPDFDictionaryRef catalog = CGPDFDocumentGetCatalog(document);
    printf("catalog=%s", catalog ? "non-NULL" : "NULL");
    CGPDFArrayRef identifier = CGPDFDocumentGetID(document);
    if (identifier == NULL) {
        printf(", ID=NULL\n");
        return;
    }
    printf(", ID count=%zu lengths", CGPDFArrayGetCount(identifier));
    for (size_t i = 0; i < CGPDFArrayGetCount(identifier); i++) {
        CGPDFStringRef string = NULL;
        printf(" %ld", CGPDFArrayGetString(identifier, i, &string) ? (long)CGPDFStringGetLength(string) : -1L);
    }
    printf("\n");
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, onAlarm);
    alarm(20);
    @autoreleasepool {
        CGPDFDocumentRef plain = createDocument(NO);
        CGPDFDocumentRef locked = createDocument(YES);
        CGPDFDictionaryRef info = plain ? CGPDFDocumentGetInfo(plain) : NULL;
        if (info == NULL || locked == NULL) {
            printf("setup failed\n");
            return 1;
        }
        for (int i = 0; i < stringCount; i++) {
            char key[8];
            snprintf(key, sizeof(key), "D%d", i);
            CGPDFStringRef string = NULL;
            printf("%s: ", strings[i]);
            if (!CGPDFDictionaryGetString(info, key, &string)) {
                printf("no such string\n");
                continue;
            }
            CFDateRef date = CGPDFStringCopyDate(string);
            if (date == NULL) {
                printf("NULL\n");
                continue;
            }
            printf("%.3f\n", CFDateGetAbsoluteTime(date));
            CFRelease(date);
        }

        unlock("unencrypted, empty password", plain, "");
        unlock("unencrypted, any password", plain, "secret");
        unlock("locked, empty password", locked, "");
        unlock("locked, wrong password", locked, "wrong");
        unlock("locked, user password", locked, "secret");
        unlock("then a wrong password", locked, "wrong");
        CGPDFDocumentRef second = createDocument(YES);
        unlock("another copy, owner password", second, "owner");

        catalogAndID("no ID", createWithTrailer(@"/Root 1 0 R"));
        catalogAndID("two ID strings", createWithTrailer(@"/Root 1 0 R /ID [<00> <0102>]"));
        catalogAndID("one ID string", createWithTrailer(@"/Root 1 0 R /ID [<00>]"));
        catalogAndID("empty ID", createWithTrailer(@"/Root 1 0 R /ID []"));
        catalogAndID("ID a string", createWithTrailer(@"/Root 1 0 R /ID (x)"));
        catalogAndID("no Root", createWithTrailer(@""));
        catalogAndID("Root an array", createWithTrailer(@"/Root [1 0 R]"));
        catalogAndID("Root missing object", createWithTrailer(@"/Root 9 0 R"));
        catalogAndID("encrypted and locked", createDocument(YES));

        // crash-prone calls last
        unlock("NULL password, unencrypted", plain, NULL);
        unlock("NULL password, locked", second, NULL);
        unlock("NULL document", NULL, "");
        alarm(20);
        printf("NULL string: ");
        CFDateRef date = CGPDFStringCopyDate(NULL);
        printf("%s\n", date ? "a date" : "NULL");
        alarm(20);
        printf("NULL document catalog: ");
        printf("%s\n", CGPDFDocumentGetCatalog(NULL) ? "non-NULL" : "NULL");
        printf("NULL document ID: ");
        printf("%s\n", CGPDFDocumentGetID(NULL) ? "non-NULL" : "NULL");
    }
    return 0;
}
