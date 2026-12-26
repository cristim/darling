// CFLAGS: -framework CoreText -framework Foundation
// The PostScript names of the faces of common macOS families give a font of that family with that style, also where another
// font stands in for the family. Passes on macOS 26.7.3 too.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

static const struct { const char *name, *family; CTFontSymbolicTraits traits; } faces[] = {
    { "Helvetica-Bold", "Helvetica", kCTFontTraitBold },
    { "Helvetica-Oblique", "Helvetica", kCTFontTraitItalic },
    { "Helvetica-BoldOblique", "Helvetica", kCTFontTraitBold | kCTFontTraitItalic },
    { "Times-Roman", "Times", 0 },
    { "Times-BoldItalic", "Times", kCTFontTraitBold | kCTFontTraitItalic },
    { "TimesNewRomanPSMT", "Times New Roman", 0 },
    { "TimesNewRomanPS-BoldMT", "Times New Roman", kCTFontTraitBold },
    { "ArialMT", "Arial", 0 },
    { "Arial-ItalicMT", "Arial", kCTFontTraitItalic },
    { "Courier-Bold", "Courier", kCTFontTraitBold },
    { "CourierNewPS-BoldItalicMT", "Courier New", kCTFontTraitBold | kCTFontTraitItalic },
    { "Menlo-Regular", "Menlo", 0 },
    { "Menlo-Bold", "Menlo", kCTFontTraitBold },
};

int main(void)
{
    int failures = 0;
    @autoreleasepool {
        for (size_t i = 0; i < sizeof(faces) / sizeof(faces[0]); i++) {
            CTFontRef font = CTFontCreateWithName((CFStringRef) [NSString stringWithUTF8String: faces[i].name], 12, NULL);
            CTFontRef regular = CTFontCreateWithName((CFStringRef) [NSString stringWithUTF8String: faces[i].family], 12, NULL);
            NSString *family = [(NSString *) CTFontCopyFamilyName(font) autorelease];
            NSString *expected = [(NSString *) CTFontCopyFamilyName(regular) autorelease];
            CTFontSymbolicTraits traits = CTFontGetSymbolicTraits(font) & (kCTFontTraitBold | kCTFontTraitItalic);
            if (![family isEqualToString: expected] || traits != faces[i].traits) {
                printf("FAIL: %s: family %s, traits %u, expected %s, %u\n", faces[i].name, [family UTF8String], (unsigned) traits,
                       [expected UTF8String], (unsigned) faces[i].traits);
                failures++;
            }
            CFRelease(font);
            CFRelease(regular);
        }
    }
    printf(failures ? "FAILED\n" : "PASS: PostScript names of standard faces\n");
    return failures != 0;
}
