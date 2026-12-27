#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#include <stdio.h>
static NSString *str(const uint32_t *c, int n) { return [[[NSString alloc] initWithBytes: c length: n * 4 encoding: NSUTF32LittleEndianStringEncoding] autorelease]; }
static NSString *family(CTFontRef f) { return f ? [(NSString *) CTFontCopyFamilyName(f) autorelease] : @"NULL"; }
static void one(CTFontRef base, const char *what, const uint32_t *c, int n) {
    NSString *s = str(c, n);
    CTFontRef f = CTFontCreateForString(base, (CFStringRef) s, CFRangeMake(0, [s length]));
    printf("%-26s string-font %-22s runs", what, [family(f) UTF8String]);
    NSAttributedString *a = [[[NSAttributedString alloc] initWithString: s attributes: @{ (id) kCTFontAttributeName: (id) base }] autorelease];
    CTLineRef line = CTLineCreateWithAttributedString((CFAttributedStringRef) a);
    for (id r in (NSArray *) CTLineGetGlyphRuns(line)) {
        CTRunRef run = (CTRunRef) r;
        CTFontRef rf = (CTFontRef) CFDictionaryGetValue(CTRunGetAttributes(run), kCTFontAttributeName);
        printf(" [%s glyphs %ld chars %ld width %.2f size %g]", [family(rf) UTF8String], (long) CTRunGetGlyphCount(run), (long) CTRunGetStringRange(run).length,
               CTRunGetTypographicBounds(run, CFRangeMake(0, 0), NULL, NULL, NULL), CTFontGetSize(rf));
    }
    printf("\n");
    CFRelease(line); if (f) CFRelease(f);
}
#define T(what, ...) do { uint32_t c[] = { __VA_ARGS__ }; one(base, what, c, sizeof c / 4); } while (0)
static void table(CTFontRef base, const char *name, uint32_t suffix) {
    printf("table %s suffix %x:", name, suffix);
    uint32_t start = 0, last = 0;
    for (uint32_t cp = 0x23; cp <= 0x1FB00; cp++) {
        BOOL e = NO;
        if (cp < 0xD800 || cp > 0xF8FF) @autoreleasepool {
            uint32_t c[2] = { cp, suffix }; NSString *s = str(c, suffix ? 2 : 1);
            CTFontRef f = CTFontCreateForString(base, (CFStringRef) s, CFRangeMake(0, [s length]));
            e = [family(f) isEqual: @"Apple Color Emoji"]; if (f) CFRelease(f);
        }
        if (e && !start) start = cp;
        if (!e && start) { printf(" %x-%x", start, last); start = 0; }
        last = cp;
    }
    printf("\n");
}
int main(void) { @autoreleasepool {
    const char *names[] = { "Helvetica", "Menlo-Regular", "Zapf Dingbats" };
    for (int i = 0; i < 3; i++) {
        CTFontRef base = CTFontCreateWithName((CFStringRef) [NSString stringWithUTF8String: names[i]], 20, NULL);
        printf("base %s\n", names[i]);
        T("grin", 0x1F600); T("a grin b", 'a', 0x1F600, 'b'); T("grin FE0E", 0x1F600, 0xFE0E); T("smile 263A", 0x263A); T("smile FE0F", 0x263A, 0xFE0F); T("smile FE0E", 0x263A, 0xFE0E);
        T("gear 2699", 0x2699); T("gear FE0F", 0x2699, 0xFE0F); T("heart 2764", 0x2764); T("heart FE0F", 0x2764, 0xFE0F); T("heart FE0E", 0x2764, 0xFE0E); T("copyright", 0xA9); T("copyright FE0F", 0xA9, 0xFE0F);
        T("watch 231A", 0x231A); T("star 2605", 0x2605); T("star 2B50", 0x2B50); T("check 2714", 0x2714); T("check 2705", 0x2705); T("sun 2600", 0x2600);
        T("one", '1'); T("one FE0F", '1', 0xFE0F); T("keycap", '1', 0xFE0F, 0x20E3); T("flag de", 0x1F1E9, 0x1F1EA); T("family", 0x1F468, 0x200D, 0x1F469, 0x200D, 0x1F467); T("thumb tone", 0x1F44D, 0x1F3FD); T("two", 0x1F600, 0x1F680); T("grin space rocket", 0x1F600, ' ', 0x1F680);
        CFRelease(base);
    }
    CTFontRef base = CTFontCreateWithName(CFSTR("Helvetica"), 20, NULL);
    table(base, "Helvetica", 0); table(base, "Helvetica", 0xFE0F);
} return 0; }
