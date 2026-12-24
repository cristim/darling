// Black-box questions still open about CTFontDescriptorIsVisible, CTFontCopyStringForGlyph and CTFontGetDefaultAscent.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
extern CFArrayRef CTFontManagerCopyAvailablePostScriptNames(void);
extern bool CTFontDescriptorIsVisible(CTFontDescriptorRef);
extern CFStringRef CTFontCopyStringForGlyph(CTFontRef, CGGlyph);
extern CGFloat CTFontGetDefaultAscent(CTFontRef);

static void visible(const char *what, NSDictionary *a) {
    CTFontDescriptorRef d = CTFontDescriptorCreateWithAttributes((CFDictionaryRef)a);
    printf("visible %-46s %d\n", what, CTFontDescriptorIsVisible(d)); CFRelease(d);
}
static int be16(NSData *d, NSUInteger at) {
    if (at + 2 > d.length) return -99999;
    const unsigned char *b = (const unsigned char *)d.bytes + at; return (short)(b[0] << 8 | b[1]);
}
int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0);
        id name = (id)kCTFontNameAttribute, family = (id)kCTFontFamilyNameAttribute;
        CFStringRef *key = dlsym(RTLD_DEFAULT, "kCTFontPostScriptNameAttribute"); id ps = key ? (id)*key : nil;
        printf("PostScript name key: %s\n", ps ? [ps UTF8String] : "not exported");
        if (ps) visible("PostScript name AquaKana", @{ps: @"AquaKana"});
        if (ps) visible("PostScript name Helvetica", @{ps: @"Helvetica"});
        visible("name AquaKana", @{name: @"AquaKana"});
        visible("name AquaKana, family Helvetica", @{name: @"AquaKana", family: @"Helvetica"});
        visible("name NoSuchFont, family .Aqua Kana", @{name: @"NoSuchFont", family: @".Aqua Kana"});
        visible("name .NoSuchFont, family .Aqua Kana", @{name: @".NoSuchFont", family: @".Aqua Kana"});
        visible("family .AppleSystemUIFontSerif", @{family: @".AppleSystemUIFontSerif"});
        visible("family .AppleSystemUIFontMonospaced", @{family: @".AppleSystemUIFontMonospaced"});
        visible("name .AppleSystemUIFont", @{name: @".AppleSystemUIFont"});

        // glyphs that several characters share: which one is given back
        int shared = 0;
        for (NSString *n in @[@"Helvetica", @"Times-Roman", @"Menlo-Regular", @"ArialMT", @"LucidaGrande"]) {
            CTFontRef f = CTFontCreateWithName((CFStringRef)n, 12, NULL);
            NSMutableDictionary *by = [NSMutableDictionary dictionary];
            for (unsigned c = 1; c < 0xd800; c++) {
                UniChar u = (UniChar)c; CGGlyph g = 0;
                if (!CTFontGetGlyphsForCharacters(f, &u, &g, 1) || g == 0) continue;
                NSMutableArray *l = by[@(g)]; if (!l) by[@(g)] = l = [NSMutableArray array];
                [l addObject:@(c)];
            }
            int several = 0, lowest = 0, printed = 0;
            for (NSNumber *g in [by.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
                NSArray *l = by[g]; if (l.count < 2) continue;
                NSString *s = [(NSString *)CTFontCopyStringForGlyph(f, g.unsignedShortValue) autorelease];
                unsigned got = s.length == 1 ? [s characterAtIndex:0] : 0; several++;
                if (got == [l[0] unsignedIntValue]) lowest++;
                else if (printed++ < 12) { printf("%s glyph %d gives U+%04X of", n.UTF8String, g.intValue, got); for (NSNumber *c in l) printf(" U+%04X", c.unsignedIntValue); printf("\n"); }
            }
            printf("%s: %d shared glyphs, %d give the lowest character\n", n.UTF8String, several, lowest); shared += several;
            CFRelease(f);
        }
        // metrics of every font, in font units, next to what CTFontGetDefaultAscent adds
        for (NSString *n in [(NSArray *)CTFontManagerCopyAvailablePostScriptNames() autorelease]) @autoreleasepool {
            CTFontRef f = CTFontCreateWithName((CFStringRef)n, 1000, NULL);
            NSData *h = [(NSData *)CTFontCopyTable(f, kCTFontTableHhea, 0) autorelease], *o = [(NSData *)CTFontCopyTable(f, kCTFontTableOS2, 0) autorelease];
            double a = CTFontGetAscent(f);
            printf("metrics %s\t+%.3f\tct %.3f %.3f %.3f\tupem %u\thhea %d %d %d\tos2 v%d typo %d %d %d win %d %d sel %d\n", n.UTF8String, CTFontGetDefaultAscent(f) - a, a, CTFontGetDescent(f), CTFontGetLeading(f),
                   CTFontGetUnitsPerEm(f), be16(h, 4), be16(h, 6), be16(h, 8), be16(o, 0), be16(o, 68), be16(o, 70), be16(o, 72), be16(o, 74), be16(o, 76), be16(o, 62));
            CFRelease(f);
        }
        printf("EXTRA DONE\n");
    }
    return 0;
}
