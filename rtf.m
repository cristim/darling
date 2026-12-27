#import <AppKit/AppKit.h>
#include <stdio.h>
#include <string.h>
#define D(k) (d[k] ? [d[k] isKindOfClass: [NSNumber class]] ? [d[k] description].UTF8String : "object" : "-")
static void attrs(const char *what, NSAttributedString *s) { if (!s) printf("S   %s nil\n", what); for (NSUInteger i = 0; i < s.length;) { NSRange r; NSDictionary *d = [s attributesAtIndex: i effectiveRange: &r];
    printf("S   %s {%lu,%lu} super %s offset %s strike %s strikecolor %s under %s\n", what, r.location, r.length, D(NSSuperscriptAttributeName), D(NSBaselineOffsetAttributeName), D(NSStrikethroughStyleAttributeName), D(NSStrikethroughColorAttributeName), D(NSUnderlineStyleAttributeName)); i = NSMaxRange(r); } }
int main(void)
{
    NSFont *f = [NSFont fontWithName: @"Helvetica" size: 20];
    const char *words[] = {"\\super", "\\sub", "\\nosupersub", "\\super0", "\\strike", "\\strike0", "\\strike1", "\\striked", "\\striked1", "\\striked0", "\\strikec0", "\\strikec1", "\\strikec2", "\\strikec3", "\\ul", "\\ulnone"};
    NSString *so = NSSuperscriptAttributeName, *bo = NSBaselineOffsetAttributeName, *st = NSStrikethroughStyleAttributeName, *sc = NSStrikethroughColorAttributeName;
    for (NSDictionary *a in @[@{so: @0}, @{bo: @0}, @{bo: @-2.3}, @{bo: @2.7}, @{bo: @-2.7}, @{bo: @0.3}, @{bo: @1e10}, @{bo: @-1e10}, @{bo: @40000}, @{so: @100000}, @{so: @1.7}, @{st: @1}, @{st: @2}, @{st: @9}, @{st: @0x8001}, @{st: @0}, @{st: @1, sc: NSColor.redColor}, @{st: @1, NSUnderlineStyleAttributeName: @1}]) {
        NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"abc" attributes: @{NSFontAttributeName: f}]; [s addAttributes: a range: NSMakeRange(1, 1)];
        NSData *data = [s RTFFromRange: NSMakeRange(0, 3) documentAttributes: @{}]; NSString *t = [[NSString alloc] initWithData: data encoding: NSASCIIStringEncoding]; NSDictionary *d = a;
        printf("S write super %s offset %s strike %s color %s:", D(so), D(bo), D(st), D(sc));
        for (int i = 0; i < 16; i++) { NSString *re = [NSString stringWithFormat: @"%@(?![a-z0-9])", [NSRegularExpression escapedPatternForString: @(words[i])]]; if ([t rangeOfString: re options: NSRegularExpressionSearch].length) printf(" %s", words[i]); }
        puts(""); attrs("back", [[NSAttributedString alloc] initWithRTF: data documentAttributes: NULL]); fflush(stdout);
    }
    const char *in[] = {"a{\\up- b}c", "a\\up6 b\\up- c", "a{\\super- b}c", "a{\\sub2147483648 b}c", "a{\\sub99999999999 b}c", "a{\\up2147483648 b}c", "a{\\super100000 b}c", "a{\\sub100000 b}c", "a{\\up100000 b}c", "a{\\dn100000 b}c",
        "a{\\strike b}c", "a\\strike b\\strike0 c", "a{\\striked b}c", "a{\\striked1 b}c", "a\\striked1 b\\striked0 c", "a\\strike b\\plain c", "a\\strike b\\striked0 c", "a{\\strike2 b}c", "a{\\strike\\strikec1 b}c", "a\\strike\\strikec1 b\\strikec0 c", "a{\\strikec1 b}c", "a\\strike b\\ulnone c"};
    for (int i = 0; i < (int) (sizeof in / sizeof *in); i++) { char b[400]; snprintf(b, sizeof b, "{\\rtf1\\ansi{\\fonttbl{\\f0 Helvetica;}}{\\colortbl;\\red255\\green0\\blue0;}\\f0\\fs40 %s}", in[i]); printf("S read %s\n", in[i]); attrs("got", [[NSAttributedString alloc] initWithRTF: [NSData dataWithBytes: b length: strlen(b)] documentAttributes: NULL]); fflush(stdout); }
    return 0;
}
