// which font CTFontCreateForString picks for texts of several characters, against the picks for each part alone (own texts; equality only)
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
static CTFontRef pick(CTFontRef b, NSString *t, CFStringRef l) { return l ? CTFontCreateForStringWithLanguage(b, (__bridge CFStringRef) t, CFRangeMake(0, t.length), l) : CTFontCreateForString(b, (__bridge CFStringRef) t, CFRangeMake(0, t.length)); }
static BOOL same(CTFontRef a, CTFontRef b) { NSString *x = CFBridgingRelease(CTFontCopyPostScriptName(a)), *y = CFBridgingRelease(CTFontCopyPostScriptName(b)); return [x isEqualToString: y]; }
int main(void)
{
    NSDictionary *parts = @{@"a": @"a", @"han": @"\u4E2D", @"kana": @"\u3042", @"hangul": @"\uD55C", @"heb": @"\u05D0", @"arab": @"\u0628", @"thai": @"\u0E01", @"emoji": @"\U0001F600", @"heart": @"\u2764\uFE0F", @"check": @"\u2714", @"none": @"\u0378", @"sp": @" ", @"nl": @"\n", @"zwj": @"\u200D", @"mark": @"\u0301", @"comma": @",", @"nbsp": @"\u00A0", @"lone": [NSString stringWithFormat: @"%C", (unichar) 0xD800], @"ctl": @"\u0001", @"fe0f": @"\uFE0F", @"digit": @"1", @"keycap": @"1\uFE0F\u20E3"};
    NSArray *rows = @[@"a han", @"han a", @"a emoji", @"emoji a", @"han kana", @"kana han", @"han hangul", @"hangul han", @"heb arab", @"arab heb", @"han heb", @"heb han", @"none a", @"a none", @"none han", @"han none", @"none emoji", @"sp han", @"han sp", @"sp emoji", @"sp sp han", @"nl han", @"nl emoji", @"comma han", @"han comma", @"digit han", @"nbsp han", @"mark han", @"han mark", @"a mark", @"arab mark", @"thai mark", @"zwj han", @"zwj emoji", @"lone han", @"lone a", @"ctl han", @"fe0f han", @"fe0f a", @"keycap a", @"a keycap", @"check a", @"check emoji", @"emoji check", @"heart han", @"han heart", @"emoji han", @"none none han", @"a a a han", @"none sp han", @"none sp emoji", @"none check"];
    const char *bases[] = {"Helvetica", "Courier", "HiraginoSans-W3"};
    for (int k = 0; k < 3; k++) { CTFontRef b = CTFontCreateWithName((__bridge CFStringRef) @(bases[k]), 20, NULL);
        for (NSString *r in rows) for (int lang = 0; lang < 2; lang++) {
            NSArray *n = [r componentsSeparatedByString: @" "]; NSMutableString *t = [NSMutableString string]; for (NSString *p in n) [t appendString: parts[p]];
            CTFontRef f = pick(b, t, lang ? CFSTR("ja") : NULL); printf("S %s %s%s: base %d", bases[k], r.UTF8String, lang ? " (ja)" : "", same(f, b));
            for (NSString *p in n) printf(" %s %d", p.UTF8String, same(f, pick(b, parts[p], lang ? CFSTR("ja") : NULL))); puts(""); }
        for (NSString *p in parts) printf("P %s %s alone: base %d\n", bases[k], p.UTF8String, same(pick(b, parts[p], NULL), b)); }
    return 0;
}
