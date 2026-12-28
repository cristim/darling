// Black-box probe: does CTFontGetWeight tell an upright face from the slanted one of the same weight, and in which order does a
// collection list the faces of a family?
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
extern CGFloat CTFontGetWeight(CTFontRef);
int main(void) {
    @autoreleasepool {
        NSArray *wanted = @[ @"Helvetica", @"Helvetica Neue", @"Times New Roman", @"Menlo", @"Georgia", @"Avenir", @"Avenir Next", @"Courier New" ];
        NSMutableDictionary *faces = [NSMutableDictionary dictionary];
        CTFontCollectionRef all = CTFontCollectionCreateFromAvailableFonts(NULL);
        int uprightZero = 0, slantedZero = 0, slantedOther = 0;
        for (id d in (NSArray *) CTFontCollectionCreateMatchingFontDescriptors(all)) {
            CTFontRef font = CTFontCreateWithFontDescriptor((CTFontDescriptorRef) d, 13, NULL);
            CGFloat weight = CTFontGetWeight(font);
            CTFontSymbolicTraits traits = CTFontGetSymbolicTraits(font);
            double trait = [[(NSDictionary *) CTFontCopyTraits(font) objectForKey: (NSString *) kCTFontWeightTrait] doubleValue];
            if (trait == 0) { if (!(traits & kCTFontTraitItalic)) uprightZero++; else if (weight == 0) slantedZero++; else slantedOther++; }
            NSString *family = (NSString *) CTFontCopyFamilyName(font);
            if (![wanted containsObject: family]) continue;
            if (!faces[family]) faces[family] = [NSMutableArray array];
            [faces[family] addObject: [NSString stringWithFormat: @"%@ %g (trait %g)%s", (NSString *) CTFontCopyPostScriptName(font), weight, trait, traits & kCTFontTraitItalic ? " slanted" : ""]];
        }
        for (NSString *family in wanted) printf("%s\n", [[faces[family] componentsJoinedByString: @"\n"] UTF8String]);
        printf("weight trait 0: upright %d; slanted with CTFontGetWeight 0: %d, another: %d\n", uprightZero, slantedZero, slantedOther);
    }
    return 0;
}
