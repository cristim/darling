#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>

// CGPDFStringCopyDate on the date format of ISO 32000-1 section 7.9.4, and CGPDFDocumentUnlockWithPassword.
// Rows under DARLING state what neither that standard nor Apple's documentation says, or what Darling cannot do.
// Darling builds need -DDARLING=1. The expected dates are seconds since 2001-01-01 00:00:00 UT. The encrypted document is that of
// coregraphics-pdf-encryption.c (user password "secret"). Exits non-zero on failure.

static int failures;
#define CHECK(c, what) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, what); failures++; } } while (0)

struct dateCase {
    const char *string; // as written in the file
    int valid;
    double expected;
};

static const struct dateCase dates[] = {
    {"(D:20240315132435Z)", 1, 732201875},
    {"(D:20240315132435)", 1, 732201875},
    {"(D:20240315132435+00'00')", 1, 732201875},
    {"(D:20240315152435+02'00')", 1, 732201875},
    {"(D:20240315075435-05'30')", 1, 732201875},
    {"(D:20240315152435+02'00)", 1, 732201875},
    {"(D:20240315152435+02')", 1, 732201875},
    {"(D:20240315152435+02)", 1, 732201875},
    {"(D:20240315132435Z00'00')", 1, 732201875},
    {"(D:199812231952-08'00)", 1, -63835680}, // the example of the standard
    {"(D:202403151324)", 1, 732201840},
    {"(D:2024031513)", 1, 732200400},
    {"(D:20240315)", 1, 732153600},
    {"(D:202403)", 1, 730944000},
    {"(D:2024)", 1, 725760000},
    {"(D:20240229)", 1, 730857600},
    {"(D:19991231235959Z)", 1, -31622401},
#ifdef DARLING
    {"(20240315132435Z)", 1, 732201875},
    {"<FEFF0044003A0032003000320034>", 1, 725760000},
    {"()", 0, 0},
    {"(D:)", 0, 0},
    {"(D:202)", 0, 0},
    {"(D:20241)", 0, 0},
    {"(d:2024)", 0, 0},
    {"(March 2024)", 0, 0},
    {"(D:2024 )", 0, 0},
    {"(D:20241301)", 0, 0},
    {"(D:20240001)", 0, 0},
    {"(D:20240100)", 0, 0},
    {"(D:20240431)", 0, 0},
    {"(D:20230229)", 0, 0},
    {"(D:2024031524)", 0, 0},
    {"(D:202403151360)", 0, 0},
    {"(D:20240315132460)", 0, 0},
    {"(D:20240315+01'00')", 0, 0},
    {"(2024-03)", 0, 0},
    {"(D:20240315132435+24'00')", 0, 0},
    {"(D:20240315132435+01'60')", 0, 0},
    {"(D:20240315132435+0100)", 0, 0},
    {"(D:20240315132435Z01'00')", 0, 0},
    {"(D:20240315132435x)", 0, 0},
    {"(D:0000)", 0, 0},
    {"(D:20240315132435+)", 1, 732201875},
    {"(D:20240315132435+01'00'x)", 0, 0},
    {"<443A3230323400>", 0, 0},
    {"(D:20240315132435+01'00'0000000000000000000000000000000000000000000000000000000000000000)", 0, 0},
#endif
};

enum { dateCount = sizeof(dates) / sizeof(dates[0]) };

static void append(CFMutableDataRef data, const char *format, ...) {
    char buffer[1024];
    va_list arguments;
    va_start(arguments, format);
    int length = vsnprintf(buffer, sizeof(buffer), format, arguments);
    va_end(arguments);
    CFDataAppendBytes(data, (const UInt8 *)buffer, length);
}

// Object 4 is the information dictionary with the date strings, object 5 the encryption dictionary.
static CGPDFDocumentRef createDocument(int encrypted) {
    CFMutableDataRef data = CFDataCreateMutable(NULL, 0);
    CFIndex offsets[5];
    int count = encrypted ? 5 : 4;
    append(data, "%%PDF-1.4\n");
    offsets[0] = CFDataGetLength(data);
    append(data, "1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");
    offsets[1] = CFDataGetLength(data);
    append(data, "2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n");
    offsets[2] = CFDataGetLength(data);
    append(data, "3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 100 100] >>\nendobj\n");
    offsets[3] = CFDataGetLength(data);
    append(data, "4 0 obj\n<<\n");
    // an encrypted file would need its strings encrypted
    for (int i = 0; !encrypted && i < dateCount; i++)
        append(data, "/D%d %s\n", i, dates[i].string);
    append(data, ">>\nendobj\n");
    if (encrypted) {
        offsets[4] = CFDataGetLength(data);
        append(data, "5 0 obj\n<< /Filter /Standard /V 1 /R 2 /P -4\n"
                     "/O <92FE0F4454AD4C9644693F33C07CB54F587DCE1E2682FE9ECEA6107A1EF630DD>\n"
                     "/U <A2D98DD93474875EC95C60445C51FE1DF35FFAAC7DA1BACA629058B1C08A8E39> >>\nendobj\n");
    }
    CFIndex xref = CFDataGetLength(data);
    append(data, "xref\n0 %d\n0000000000 65535 f \n", count + 1);
    for (int i = 0; i < count; i++)
        append(data, "%010ld 00000 n \n", (long)offsets[i]);
    append(data, "trailer\n<< /Size %d /Root 1 0 R /Info 4 0 R", count + 1);
    if (encrypted)
        append(data, " /Encrypt 5 0 R /ID [<000102030405060708090A0B0C0D0E0F> <000102030405060708090A0B0C0D0E0F>]");
    append(data, " >>\nstartxref\n%ld\n%%%%EOF\n", (long)xref);

    CGDataProviderRef provider = CGDataProviderCreateWithCFData(data);
    CGPDFDocumentRef document = CGPDFDocumentCreateWithProvider(provider);
    CGDataProviderRelease(provider);
    CFRelease(data);
    return document;
}

int main(void) {
    CGPDFDocumentRef plain = createDocument(0);
    CGPDFDocumentRef locked = createDocument(1);
    if (plain == NULL || locked == NULL) {
        printf("FAIL: a document did not open\n");
        return 1;
    }

    CGPDFDictionaryRef info = CGPDFDocumentGetInfo(plain);
    for (int i = 0; i < dateCount; i++) {
        char key[8];
        snprintf(key, sizeof(key), "D%d", i);
        CGPDFStringRef string = NULL;
        if (info == NULL || !CGPDFDictionaryGetString(info, key, &string)) {
            CHECK(0, dates[i].string);
            continue;
        }
        CFDateRef date = CGPDFStringCopyDate(string);
        CHECK((date != NULL) == dates[i].valid, dates[i].string);
        if (date != NULL) {
            CHECK(!dates[i].valid || CFDateGetAbsoluteTime(date) == dates[i].expected, dates[i].string);
            CFRelease(date);
        }
    }

    CHECK(!CGPDFDocumentUnlockWithPassword(locked, ""), "the empty password unlocked");
    CHECK(!CGPDFDocumentUnlockWithPassword(locked, "wrong"), "a wrong password unlocked");
    CHECK(!CGPDFDocumentIsUnlocked(locked), "unlocked after wrong passwords");
#ifdef DARLING
    // no decryption: the right password does not unlock either
    CHECK(!CGPDFDocumentUnlockWithPassword(locked, "secret"), "reported as unlocked without decryption");
    CHECK(!CGPDFDocumentIsUnlocked(locked), "unlocked without decryption");
    CHECK(!CGPDFDocumentUnlockWithPassword(NULL, ""), "NULL document");
    CHECK(CGPDFDocumentUnlockWithPassword(plain, NULL), "an unencrypted document is locked for NULL");
    CHECK(CGPDFStringCopyDate(NULL) == NULL, "NULL string");
#else
    CHECK(CGPDFDocumentUnlockWithPassword(locked, "secret"), "the user password did not unlock");
    CHECK(CGPDFDocumentIsUnlocked(locked), "locked after the user password");
#endif
    CHECK(CGPDFDocumentUnlockWithPassword(plain, ""), "an unencrypted document is locked");

    CGPDFDocumentRelease(locked);
    CGPDFDocumentRelease(plain);
    if (failures)
        return 1;
    puts("PDF dates and unlocking passed");
    return 0;
}
