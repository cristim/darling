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
    if (failures++ < 40)
        printf("FAIL: %s: got %d and %d, expected %d\n", [what UTF8String], (int) got, (int) reverse, (int) expected);
}

static double trait(CTFontDescriptorRef face, CFStringRef key)
{
    NSDictionary *traits = [(NSDictionary *) CTFontDescriptorCopyAttribute(face, kCTFontTraitsAttribute) autorelease];
    return [[traits objectForKey: (NSString *) key] doubleValue];
}

static int sign(double value)
{
    return value < 0 ? -1 : value > 0;
}

// family, then normal before condensed, light before bold, upright before slanted
static CFComparisonResult expectedOrder(CTFontDescriptorRef a, CTFontDescriptorRef b)
{
    NSString *familyA = [(NSString *) CTFontDescriptorCopyAttribute(a, kCTFontFamilyNameAttribute) autorelease];
    NSString *familyB = [(NSString *) CTFontDescriptorCopyAttribute(b, kCTFontFamilyNameAttribute) autorelease];
    int order = CTFontManagerCompareFontFamilyNames(familyA, familyB, NULL);
    if (order == 0)
        order = sign(trait(b, kCTFontWidthTrait) - trait(a, kCTFontWidthTrait));
    if (order == 0)
        order = sign(trait(a, kCTFontWeightTrait) - trait(b, kCTFontWeightTrait));
    if (order == 0)
        order = sign(trait(a, kCTFontSlantTrait) - trait(b, kCTFontSlantTrait));
    return order;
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

        // neighbours in the list of all installed faces, which has the faces of a family together, and some far apart
        CTFontCollectionRef collection = CTFontCollectionCreateFromAvailableFonts(NULL);
        NSArray *faces = [(NSArray *) CTFontCollectionCreateMatchingFontDescriptors(collection) autorelease];
        CFRelease(collection);
        NSUInteger count = [faces count], sameFamily = 0;
        for (NSUInteger i = 0; i < count; i++) {
            for (NSUInteger step = 1; step <= 40 && i + step < count; step += step < 12 ? 1 : 7) {
                CTFontDescriptorRef a = (CTFontDescriptorRef) [faces objectAtIndex: i], b = (CTFontDescriptorRef) [faces objectAtIndex: i + step];
                NSString *nameA = [(NSString *) CTFontDescriptorCopyAttribute(a, kCTFontNameAttribute) autorelease];
                NSString *nameB = [(NSString *) CTFontDescriptorCopyAttribute(b, kCTFontNameAttribute) autorelease];
                NSString *familyA = [(NSString *) CTFontDescriptorCopyAttribute(a, kCTFontFamilyNameAttribute) autorelease];
                sameFamily += [familyA isEqual: [(NSString *) CTFontDescriptorCopyAttribute(b, kCTFontFamilyNameAttribute) autorelease]];
                expectOrder([NSString stringWithFormat: @"%@, %@", nameA, nameB], CTFontManagerCompareFontDescriptors2(a, b, NULL),
                            CTFontManagerCompareFontDescriptors2(b, a, NULL), expectedOrder(a, b));
            }
        }
        printf("%d faces, %d pairs of one family\n", (int) count, (int) sameFamily);
        if (sameFamily == 0) {
            printf("FAIL: no family with two faces\n");
            failures++;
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
