// Sorts with the two comparators, and counts pairs where they disagree with a simple rule.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); char part = argv[1][0];
    long (*cmp)(void *, void *, void *) = dlsym(RTLD_DEFAULT, "CTFontManagerCompareFontDescriptors2");
    NSArray *names = @[@"menlo", @"Menlo", @"Menlo 2", @"Menlo 10", @"MENLO", @"Arial", @"arial black", @"Ärial", @"Zapfino", @".SF NS", @".Apple", @"#Gothic", @"1984", @"ヒラギノ角ゴシック", @"Hiragino Sans", @"苹方", @"PingFang SC", @"Яблоко", @"العربية", @"Noto Sans", @"NotoSans", @"Noto-Sans", @"", @" Lead", @"éclair", @"Eclair", @"Font A", @"Font_A"];
    if (part == 'f') {
    NSArray *s = [names sortedArrayUsingComparator:^(id a, id b) { return (NSComparisonResult)CTFontManagerCompareFontFamilyNames((__bridge void *)a, (__bridge void *)b, NULL); }];
    printf("FAMILIES"); for (NSString *n in s) printf(" [%s]", n.UTF8String); printf("\n");
    int bad[4] = {0};
    for (NSString *a in names) for (NSString *b in names) {
        long r = CTFontManagerCompareFontFamilyNames((__bridge void *)a, (__bridge void *)b, NULL);
        long t[4] = {[a localizedStandardCompare:b], [a localizedCaseInsensitiveCompare:b], [a localizedCompare:b], [a compare:b options:NSCaseInsensitiveSearch | NSNumericSearch]};
        for (int i = 0; i < 4; i++) if (r != t[i]) { bad[i]++; if (i == 0) printf("DIFF [%s] [%s] %ld, standard %ld\n", a.UTF8String, b.UTF8String, r, t[0]); }
    }
    printf("RULES standard %d caseInsensitive %d localized %d numeric %d\n", bad[0], bad[1], bad[2], bad[3]);
    }
    if (part == 'c')
    for (NSString *family in @[@"Helvetica Neue", @"Avenir Next", @"Avenir Next Condensed", @"Hiragino Sans", @"Futura", @"Gill Sans", @"Menlo", @"Times New Roman", @"American Typewriter", @"Optima", @"Didot", @"DIN Condensed", @"PingFang SC"]) {
        CTFontDescriptorRef d = CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{(id)kCTFontFamilyNameAttribute: family});
        NSArray *m = CFBridgingRelease(CTFontDescriptorCreateMatchingFontDescriptors(d, (__bridge CFSetRef)[NSSet setWithObject:(id)kCTFontFamilyNameAttribute]));
        m = [m sortedArrayUsingComparator:^(id a, id b) { return (NSComparisonResult)(int)cmp((__bridge void *)a, (__bridge void *)b, NULL); }];
        for (id f in m) {
            NSDictionary *t = CFBridgingRelease(CTFontDescriptorCopyAttribute((__bridge CTFontDescriptorRef)f, kCTFontTraitsAttribute));
            printf("FACE %-40s weight %+.3f width %+.3f slant %+.3f symbolic %#x\n", [CFBridgingRelease(CTFontDescriptorCopyAttribute((__bridge CTFontDescriptorRef)f, kCTFontNameAttribute)) UTF8String], [t[(id)kCTFontWeightTrait] doubleValue], [t[(id)kCTFontWidthTrait] doubleValue], [t[(id)kCTFontSlantTrait] doubleValue], [t[(id)kCTFontSymbolicTrait] unsignedIntValue]);
        }
    }
    if (part != 'l') return 0;
    // sample letters against the sample string: the same text, cut into lines and characters?
    CFArrayRef (*letters)(CTFontRef, long, CFArrayRef) = dlsym(RTLD_DEFAULT, "CTFontCopySampleLettersWithLanguages");
    CFStringRef (*string)(CTFontRef, long, CFArrayRef, CFStringRef *) = dlsym(RTLD_DEFAULT, "CTFontCopySampleStringWithLanguages");
    int same = 0, different = 0;
    for (NSString *family in CFBridgingRelease(CTFontManagerCopyAvailableFontFamilyNames())) for (NSArray *l in @[@[@"en"], @[@"ru"], @[@"ar"], @[@"th"], @[@"hi"], @[@"ko"]]) for (long k = 0; k < 3; k++) {
        CTFontRef f = CTFontCreateWithName((__bridge CFStringRef)family, 12, NULL);
        NSString *text = CFBridgingRelease(string(f, k, (__bridge CFArrayRef)l, NULL));
        NSArray *got = CFBridgingRelease(letters(f, k, (__bridge CFArrayRef)l));
        NSMutableArray *want = [NSMutableArray array];
        for (NSString *line in [text componentsSeparatedByString:@"\n"]) { NSMutableArray *w = [NSMutableArray array];
            [line enumerateSubstringsInRange:NSMakeRange(0, line.length) options:NSStringEnumerationByComposedCharacterSequences usingBlock:^(NSString *c, NSRange r, NSRange e, BOOL *stop) { [w addObject:c]; }]; [want addObject:w]; }
        if ([want isEqual:got]) same++;
        else if (different++ < 14) printf("LETTERS %s %s %ld: string %s | letters %s\n", family.UTF8String, [l[0] UTF8String], k, [[text description] stringByReplacingOccurrencesOfString:@"\n" withString:@"/"].UTF8String, got ? [[[got valueForKeyPath:@"@unionOfArrays.self"] componentsJoinedByString:@"_"] UTF8String] : "NULL");
        CFRelease(f);
    }
    printf("LETTERS same %d different %d\n", same, different);
} return 0; }
