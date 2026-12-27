#import <Cocoa/Cocoa.h>
#include <stdio.h>
static void dump(const char *how, NSAttributedString *a) {
    printf("F %s len %lu:", how, (unsigned long) [a length]);
    for (NSUInteger i = 0; i < [a length];) { NSRange r; NSFont *f = [a attribute: NSFontAttributeName atIndex: i effectiveRange: &r]; NSFont *o = [a attribute: @"NSOriginalFont" atIndex: i effectiveRange: NULL]; printf(" [%lu-%lu %s %g%s]", (unsigned long) r.location, (unsigned long) NSMaxRange(r), f ? [[f fontName] UTF8String] : "none", f ? [f pointSize] : 0, o ? " orig" : ""); i = NSMaxRange(r); }
    printf("\n");
}
int main(void) { @autoreleasepool {
    NSString *t[] = { @"a\u2764b", @"a\u2764\uFE0Fb", @"a\u2764\uFE0Eb", @"\U0001F1E9\U0001F1EA", @"x\U0001F468\u200D\U0001F469\u200D\U0001F467y", @"1\uFE0F\u20E3", @"1\uFE0F", @"\U0001F44D\U0001F3FD", @"\U0001F600 \U0001F680", @"\u2764\uFE0F\u200D\U0001F525", @"e\u0301", @"\u263A\uFE0F", @"\u231A", @"\u05D0\u05B8", @"a\u200Db", @"\u0E01\u0E33", @"\u4E2D\uFE0E", @"\u25CC\u0301", @"a\u20E3" };
    NSFont *f = [NSFont fontWithName: @"Helvetica" size: 20];
    for (unsigned i = 0; i < sizeof t / sizeof *t; i++) {
        NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString: t[i] attributes: @{ NSFontAttributeName: f }];
        printf("T %u", i); for (NSUInteger k = 0; k < [t[i] length]; k++) printf(" %04X", [t[i] characterAtIndex: k]); printf("\n");
        [a fixFontAttributeInRange: NSMakeRange(0, [a length])]; dump("fix", a);
        NSTextStorage *s = [[NSTextStorage alloc] initWithString: t[i] attributes: @{ NSFontAttributeName: f }]; [s ensureAttributesAreFixedInRange: NSMakeRange(0, [s length])]; dump("storage", s);
    }
    // part of a sequence only
    NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString: @"\U0001F468\u200D\U0001F469" attributes: @{ NSFontAttributeName: f }];
    [a fixFontAttributeInRange: NSMakeRange(0, 2)]; dump("part", a);
    NSMutableAttributedString *b = [[NSMutableAttributedString alloc] initWithString: @"\U0001F468\u200D\U0001F469" attributes: @{ NSFontAttributeName: f }];
    [b addAttribute: NSFontAttributeName value: [NSFont fontWithName: @"Menlo" size: 12] range: NSMakeRange(2, 3)]; [b fixFontAttributeInRange: NSMakeRange(0, 5)]; dump("two fonts", b);
} return 0; }
