#import <AppKit/AppKit.h>
#include <stdio.h>
#include <string.h>
static void attrs(const char *what, NSAttributedString *s) { for (NSUInteger i = 0; i < s.length;) { NSRange r; NSDictionary *d = [s attributesAtIndex: i effectiveRange: &r]; NSFont *f = d[NSFontAttributeName];
    printf("S   %s {%lu,%lu} super %s offset %s font %g\n", what, r.location, r.length, d[NSSuperscriptAttributeName] ? [d[NSSuperscriptAttributeName] description].UTF8String : "-", d[NSBaselineOffsetAttributeName] ? [d[NSBaselineOffsetAttributeName] description].UTF8String : "-", f.pointSize); i = NSMaxRange(r); } }
int main(void)
{
    for (double z = 9; z <= 30; z++) for (int w = 0; w < 2; w++) for (int v = -1; v < 2; v++) {
        NSFont *f = w ? [NSFont boldSystemFontOfSize: z] : [NSFont systemFontOfSize: z]; NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"HHH" attributes: @{NSFontAttributeName: f}];
        if (v) [s addAttribute: NSSuperscriptAttributeName value: @(v) range: NSMakeRange(1, 1)];
        NSTextStorage *st = [[NSTextStorage alloc] initWithAttributedString: s]; NSLayoutManager *m = [NSLayoutManager new]; NSTextContainer *c = [[NSTextContainer alloc] initWithSize: NSMakeSize(1000, 1000)]; [m addTextContainer: c]; [st addLayoutManager: m]; [m ensureLayoutForTextContainer: c];
        printf("F %g bold %d super %d: default %.4f line %.4f rise %.4f size %.4f\n", z, w, v, [m defaultLineHeightForFont: f], [m lineFragmentRectForGlyphAtIndex: 0 effectiveRange: NULL].size.height, [m locationForGlyphAtIndex: 0].y - [m locationForGlyphAtIndex: 1].y, s.size.height); }
    NSFont *f = [NSFont fontWithName: @"Helvetica" size: 20];
    const char *words[] = {"\\super", "\\sub", "\\nosupersub", "\\up", "\\dn", "\\up0", "\\up10", "\\dn10", "\\up20", "\\super1", "\\super2", "\\sub2", "\\sub1"};
    for (NSDictionary *d in @[@{NSSuperscriptAttributeName: @1}, @{NSSuperscriptAttributeName: @-1}, @{NSSuperscriptAttributeName: @2}, @{NSSuperscriptAttributeName: @-2}, @{NSBaselineOffsetAttributeName: @5}, @{NSBaselineOffsetAttributeName: @-5}, @{NSBaselineOffsetAttributeName: @2.3}, @{NSSuperscriptAttributeName: @1, NSBaselineOffsetAttributeName: @5}]) {
        NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"abc" attributes: @{NSFontAttributeName: f}]; [s addAttributes: d range: NSMakeRange(1, 1)];
        NSData *data = [s RTFFromRange: NSMakeRange(0, 3) documentAttributes: @{}]; NSString *t = [[NSString alloc] initWithData: data encoding: NSASCIIStringEncoding];
        printf("S write super %s offset %s:", ([d[NSSuperscriptAttributeName] description] ?: @"-").UTF8String, ([d[NSBaselineOffsetAttributeName] description] ?: @"-").UTF8String);
        for (int i = 0; i < 13; i++) { NSString *re = [NSString stringWithFormat: @"%@(?![a-z0-9])", [NSRegularExpression escapedPatternForString: @(words[i])]]; if ([t rangeOfString: re options: NSRegularExpressionSearch].length) printf(" %s", words[i]); }
        puts(""); attrs("back", [[NSAttributedString alloc] initWithRTF: data documentAttributes: NULL]);
    }
    const char *in[] = {"a{\\super b}c", "a\\super b\\nosupersub c", "a{\\sub b}c", "a\\super b\\super c", "a\\super b\\super0 c", "a\\super2 b\\nosupersub c", "a\\super b\\sub c", "a\\super b\\plain c", "a\\super b\\par c", "a\\super b\\par\\pard c",
        "a{\\up6 b}c", "a{\\up b}c", "a{\\dn6 b}c", "a{\\dn b}c", "a{\\up10\\super b}c", "a\\up10 b\\up0 c", "a\\up10 b\\dn0 c", "a\\up10 b\\nosupersub c", "a\\up10 b\\plain c", "a{\\up5 b}c", "a{\\up10 b\\dn4 c}", "a{\\super b\\sub0 c}", "a{\\super-1 b}c"};
    for (int i = 0; i < (int) (sizeof in / sizeof *in); i++) { char b[400]; snprintf(b, sizeof b, "{\\rtf1\\ansi{\\fonttbl{\\f0 Helvetica;}}\\f0\\fs40 %s}", in[i]); printf("S read %s\n", in[i]); attrs("got", [[NSAttributedString alloc] initWithRTF: [NSData dataWithBytes: b length: strlen(b)] documentAttributes: NULL]); }
    return 0;
}
