// CFLAGS: -framework CoreText -framework Foundation
// CTFontManagerCompareFontFamilyNames and CTFontManagerCompareFontDescriptors2 (exported by CoreText, the second one not
// declared in the SDK headers). The orders are those of macOS 26.7.3, where this program passes too.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

extern CFComparisonResult CTFontManagerCompareFontDescriptors2(CTFontDescriptorRef descriptor1, CTFontDescriptorRef descriptor2, void *context);

static int failures;

static void expectOrder(NSString *what, CFComparisonResult got, CFComparisonResult reverse, CFComparisonResult expected)
{
    if (got == expected && reverse == -expected)
        return;
    printf("FAIL: %s: got %d and %d, expected %d\n", [what UTF8String], (int) got, (int) reverse, (int) expected);
    failures++;
}

static CTFontDescriptorRef descriptor(NSString *family, double width, double weight, double slant)
{
    NSDictionary *traits = [NSDictionary dictionaryWithObjectsAndKeys: [NSNumber numberWithDouble: width], (id) kCTFontWidthTrait,
                            [NSNumber numberWithDouble: weight], (id) kCTFontWeightTrait, [NSNumber numberWithDouble: slant], (id) kCTFontSlantTrait, nil];
    return CTFontDescriptorCreateWithAttributes((CFDictionaryRef) [NSDictionary dictionaryWithObjectsAndKeys:
            family, (id) kCTFontFamilyNameAttribute, traits, (id) kCTFontTraitsAttribute, nil]);
}

int main(void)
{
    @autoreleasepool {
        NSArray *names = [NSArray arrayWithObjects: @"", @" Lead", @".Apple", @".SF NS", @"#Gothic", @"1984", @"Arial", @"Ärial", @"arial black", @"Eclair",
                          @"éclair", @"Hiragino Sans", @"menlo", @"Menlo 2", @"Menlo 10", @"Noto Sans", @"NotoSans", @"PingFang SC", @"Zapfino",
                          @"Яблоко", @"العربية", @"ヒラギノ角ゴシック", @"苹方", nil];
        for (NSUInteger i = 0; i < [names count]; i++) {
            for (NSUInteger k = i; k < [names count]; k++) {
                NSString *a = [names objectAtIndex: i], *b = [names objectAtIndex: k];
                expectOrder([NSString stringWithFormat: @"%@, %@", a, b], CTFontManagerCompareFontFamilyNames(a, b, NULL),
                            CTFontManagerCompareFontFamilyNames(b, a, NULL), i == k ? kCFCompareEqualTo : kCFCompareLessThan);
            }
        }
        expectOrder(@"case", CTFontManagerCompareFontFamilyNames(@"menlo", @"MENLO", NULL),
                    CTFontManagerCompareFontFamilyNames(@"MENLO", @"menlo", NULL), kCFCompareEqualTo);

        CTFontDescriptorRef faces[] = {
            descriptor(@"Test A", 0, -0.4, 0), descriptor(@"Test A", 0, -0.4, 0.07), descriptor(@"Test A", 0, 0.4, 0),
            descriptor(@"Test A", -0.2, -0.8, 0), descriptor(@"Test A", -0.2, 0.4, 0), descriptor(@"Test B", 0, -0.8, 0),
        };
        int count = sizeof(faces) / sizeof(*faces);
        for (int i = 0; i < count; i++) {
            for (int k = i; k < count; k++)
                expectOrder([NSString stringWithFormat: @"faces %d and %d", i, k], CTFontManagerCompareFontDescriptors2(faces[i], faces[k], NULL),
                            CTFontManagerCompareFontDescriptors2(faces[k], faces[i], NULL), i == k ? kCFCompareEqualTo : kCFCompareLessThan);
        }
        // only the names of the fonts
        CTFontDescriptorRef regular = CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica"), 12);
        CTFontDescriptorRef bold = CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica-Bold"), 12);
        expectOrder(@"named faces", CTFontManagerCompareFontDescriptors2(regular, bold, NULL),
                    CTFontManagerCompareFontDescriptors2(bold, regular, NULL), kCFCompareLessThan);
        expectOrder(@"a named face and itself", CTFontManagerCompareFontDescriptors2(bold, bold, NULL),
                    CTFontManagerCompareFontDescriptors2(bold, bold, NULL), kCFCompareEqualTo);
        printf(failures ? "FAILED\n" : "PASS: the order of fonts\n");
    }
    return failures != 0;
}
