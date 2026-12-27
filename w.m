// what CTFontCreateForString gives for longer mixed texts: compared with my own guesses of names, and which parts it covers (own texts)
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
static NSString *ps(CTFontRef f) { return CFBridgingRelease(CTFontCopyPostScriptName(f)); }
static CTFontRef pick(CTFontRef b, NSString *t) { return CTFontCreateForString(b, (__bridge CFStringRef) t, CFRangeMake(0, t.length)); }
static int covers(CTFontRef f, NSString *t) { unichar c[64]; CGGlyph g[64]; [t getCharacters: c]; return CTFontGetGlyphsForCharacters(f, c, g, t.length); }
int main(void)
{
    CTFontRef b = CTFontCreateWithName(CFSTR("Helvetica"), 20, NULL);
    NSArray *guess = @[@"LastResort", @".LastResort", @"Helvetica", @"PingFangSC-Regular", @".PingFangSC-Regular", @"HiraginoSans-W3", @"HiraginoSans-W4", @"AppleColorEmoji", @"ArialUnicodeMS", @"Menlo-Regular", @"LucidaGrande", @"STHeitiSC-Light", @"AppleSymbols", @"ZapfDingbatsITC", @"Times-Roman", @".SFNS-Regular", @"AppleSDGothicNeo-Regular"];
    NSString *h = @"\u4E2D", *e = @"\U0001F600", *n = @"\u0378", *k = @"1\uFE0F\u20E3", *hb = @"\u05D0";
    NSDictionary *t = @{@"01 h": h, @"02 ah": [@"a" stringByAppendingString: h], @"03 aah": [@"aa" stringByAppendingString: h], @"04 aaah": [@"aaa" stringByAppendingString: h], @"05 aaaah": [@"aaaa" stringByAppendingString: h], @"06 ahh": [NSString stringWithFormat: @"a%@%@", h, h], @"07 aahh": [NSString stringWithFormat: @"aa%@%@", h, h], @"08 aha": [NSString stringWithFormat: @"a%@a", h], @"09 haa": [NSString stringWithFormat: @"%@aa", h], @"10 haaa": [NSString stringWithFormat: @"%@aaa", h], @"11 bah": [NSString stringWithFormat: @"ba%@", h],
        @"12 e": e, @"13 ae": [@"a" stringByAppendingString: e], @"14 aae": [@"aa" stringByAppendingString: e], @"15 aaae": [@"aaa" stringByAppendingString: e], @"16 eaa": [e stringByAppendingString: @"aa"], @"17 eaaa": [e stringByAppendingString: @"aaa"], @"18 n": n, @"19 na": [n stringByAppendingString: @"a"], @"20 nh": [n stringByAppendingString: h], @"21 an": [@"a" stringByAppendingString: n], @"22 aan": [@"aa" stringByAppendingString: n], @"23 ak": [@"a" stringByAppendingString: k], @"24 ka": [k stringByAppendingString: @"a"], @"25 aahb": [@"aa" stringByAppendingString: hb], @"26 ahb": [@"a" stringByAppendingString: hb], @"27 hhb": [h stringByAppendingString: hb], @"28 hhhb": [NSString stringWithFormat: @"%@%@%@", h, h, hb], @"29 hbhbh": [NSString stringWithFormat: @"%@%@%@", hb, hb, h], @"30 aaaaaaaaaa h": [@"aaaaaaaaaa" stringByAppendingString: h], @"31 aaa": @"aaa", @"32 aa hb h": [NSString stringWithFormat: @"aa%@%@", hb, h]};
    for (NSString *x in [t.allKeys sortedArrayUsingSelector: @selector(compare:)]) { CTFontRef f = pick(b, t[x]); NSString *p = ps(f), *w = @"other"; for (NSString *g in guess) if ([p isEqualToString: g]) w = g;
        printf("S %-18s guess %s, has a %d han %d hebrew %d emoji %d none %d, all %d, namelen %lu, size %g\n", x.UTF8String, w.UTF8String, covers(f, @"a"), covers(f, h), covers(f, hb), covers(f, e), covers(f, n), covers(f, t[x]), p.length, CTFontGetSize(f)); }
    return 0;
}
