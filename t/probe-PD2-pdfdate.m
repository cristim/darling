// CFLAGS: -framework Foundation -framework CoreFoundation -framework CoreGraphics
// What CGPDFStringCopyDate does where the earlier run did not separate the rules: fields far out of range, a zone
// after an hour alone, other ends of a zone, the Julian switch and, with the system zone set away from UTC, whether
// a date without a zone is UT or local time. Public API only; the PDF file is made in memory.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>

static void onAlarm(int sig) {
    (void)sig;
    static const char message[] = "TIMEOUT: the case above hung\n";
    write(1, message, sizeof(message) - 1);
    _exit(2);
}

static const char *const strings[] = {
    // without a zone, with Z, with a zone
    "(D:20240315132435)", "(D:20240715132435)", "(D:20240315132435Z)", "(D:20240315132435+02'00')",
    "(D:20240315132435-05'30')", "(D:20240315132435+0200)", "(D:20240315132435z)", "(D:20240315)",
    "(D:20240315Z)", "(D:20240315+01'00')", "(D:20241301)", "(D:15000101)",
    // the Julian switch
    "(D:15821004000000Z)", "(D:15821010000000Z)", "(D:15821015000000Z)",
    "(D:20249901)", "(D:20240199)", "(D:2024019999)", "(D:202401019999)", "(D:20240101999999)", "(D:99999999)",
    "(D:2024031513+01'00')", "(D:2024031513+01')", "(D:202403151324+01')",
    "(D:20240315132435+02'x)", "(D:20240315132435+02'0)", "(D:20240315132435+02'00x)",
    "(D:20240315132435+02x)", "(D:20240315132435+02'60')", "(D:20240315132435 +02'00')",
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

// Before any other date or time zone call: move the system zone away from UT and show what CoreFoundation sees.
static void useNewYork(void) {
    setenv("TZ", "America/New_York", 1);
    tzset();
    CFTimeZoneResetSystem();
    CFTimeZoneRef zone = CFTimeZoneCopySystem();
    char name[128] = "?";
    CFStringGetCString(CFTimeZoneGetName(zone), name, sizeof(name), kCFStringEncodingUTF8);
    printf("system zone: %s, offset on 2024-03-15: %.0f\n", name, CFTimeZoneGetSecondsFromGMT(zone, 732201875));
    CFRelease(zone);
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, onAlarm);
    alarm(20);
    useNewYork();
    @autoreleasepool {
        CGPDFDocumentRef plain = createDocument(NO);
        CGPDFDictionaryRef info = plain ? CGPDFDocumentGetInfo(plain) : NULL;
        if (info == NULL) {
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
    }
    return 0;
}
