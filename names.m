// CTFontGetDefaultAscent for more fonts and sizes, CTFontCopyStringForGlyph and CTFontDescriptorCopyName edge cases.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int argc, char **argv) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0);
        double (*ascent)(CTFontRef) = dlsym(RTLD_DEFAULT, "CTFontGetDefaultAscent");
        id (*string)(CTFontRef, CGGlyph) = dlsym(RTLD_DEFAULT, "CTFontCopyStringForGlyph");
        id (*name)(CTFontDescriptorRef, CFStringRef) = dlsym(RTLD_DEFAULT, "CTFontDescriptorCopyName");
        int part = argc > 1 ? atoi(argv[1]) : 0;
        if (part == 0) {
            NSArray *all = [(id)CTFontManagerCopyAvailablePostScriptNames() autorelease]; int same = 0;
            for (NSString *n in all) {
                CTFontRef f = CTFontCreateWithName((CFStringRef)n, 100, NULL);
                double a = CTFontGetAscent(f), d = CTFontGetDescent(f), l = CTFontGetLeading(f), x = ascent(f) - a;
                if (x > -1e-6 && x < 1e-6) same++;
                else printf("differs %s: +%.6f ascent %.6f descent %.6f leading %.6f ratio %.6f\n", n.UTF8String, x, a, d, l, x / (a + d));
                CFRelease(f);
            }
            printf("same as the ascent: %d of %lu fonts\n", same, (unsigned long)all.count);
            CTFontRef h = CTFontCreateWithName(CFSTR("Helvetica"), 12, NULL);
            const struct { UniChar c[2]; int n; } chars[] = {{{0xa0}, 1}, {{0x2d}, 1}, {{0xad}, 1}, {{0x2010}, 1}, {{0xfb01}, 1}, {{0x3a9}, 1}, {{0x2126}, 1}, {{0xb5}, 1}, {{0x3bc}, 1}};
            for (unsigned i = 0; i < sizeof chars / sizeof *chars; i++) {
                CGGlyph g[2] = {0}; CTFontGetGlyphsForCharacters(h, chars[i].c, g, chars[i].n); id s = [string(h, g[0]) autorelease];
                printf("glyph of U+%04X = %u:", chars[i].c[0], g[0]); for (NSUInteger k = 0; k < [s length]; k++) printf(" U+%04X", [s characterAtIndex:k]); printf("\n");
            }
            CTFontRef e = CTFontCreateWithName(CFSTR("AppleColorEmoji"), 12, NULL); UniChar grin[2] = {0xd83d, 0xde00}; CGGlyph g[2] = {0};
            CTFontGetGlyphsForCharacters(e, grin, g, 2); id s = string(e, g[0]); printf("emoji %u:", g[0]); for (NSUInteger k = 0; k < [s length]; k++) printf(" U+%04X", [s characterAtIndex:k]); printf("\n");
            CTFontDescriptorRef no = CTFontDescriptorCreateWithNameAndSize(CFSTR("NoSuchFont"), 12);
            printf("name of a missing font: %s\n", [[name(no, kCTFontFamilyNameKey) description] UTF8String]);
            CTFontDescriptorRef fam = CTFontDescriptorCreateWithAttributes((CFDictionaryRef)@{(id)kCTFontFamilyNameAttribute: @"Menlo", (id)kCTFontNameAttribute: @"Helvetica-Bold"});
            printf("name asked with a family of its own: %s\n", [[name(fam, kCTFontFamilyNameKey) description] UTF8String]);
        }
        if (part == 1) printf("name(NULL, key): %s\n", [[name(NULL, kCTFontFamilyNameKey) description] UTF8String]);
        if (part == 2) printf("name(d, NULL): %s\n", [[name(CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica"), 12), NULL) description] UTF8String]);
        if (part == 3) printf("string(NULL, 1): %s\n", [[string(NULL, 1) description] UTF8String]);
        if (part == 4) printf("ascent(NULL): %f\n", ascent(NULL));
    }
    return 0;
}
