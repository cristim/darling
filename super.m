#import <AppKit/AppKit.h>
#include <stdio.h>
static void row(const char *what, NSAttributedString *s, NSUInteger at)
{
    NSTextStorage *st = [[NSTextStorage alloc] initWithAttributedString: s]; NSLayoutManager *m = [NSLayoutManager new]; NSTextContainer *c = [[NSTextContainer alloc] initWithSize: NSMakeSize(1000, 1000)];
    [m addTextContainer: c]; [st addLayoutManager: m]; [m ensureLayoutForTextContainer: c];
    NSRect f = [m lineFragmentRectForGlyphAtIndex: 0 effectiveRange: NULL], u = [m usedRectForTextContainer: c];
    printf("S %s: base y %.4f, at y %.4f, x after %.4f, line %.4f, used %.4f", what, [m locationForGlyphAtIndex: 0].y, [m locationForGlyphAtIndex: at].y, [m locationForGlyphAtIndex: at + 1].x - [m locationForGlyphAtIndex: at].x, f.size.height, u.size.height);
    NSStringDrawingContext *x = [NSStringDrawingContext new]; NSRect b = [s boundingRectWithSize: NSMakeSize(1000, 1000) options: NSStringDrawingUsesLineFragmentOrigin context: x]; NSSize z = [s size];
    printf(", bounds %.4f, size %.4f\n", b.size.height, z.height); fflush(stdout);
}
int main(void)
{
    for (NSString *n in @[@"Helvetica", @"Times-Roman", @"Menlo-Regular", @"Courier"]) for (NSNumber *z in @[@12, @13, @20, @37.5, @100]) for (NSNumber *v in @[@0, @1, @-1, @2, @-2, @3]) {
        NSFont *f = [NSFont fontWithName: n size: z.doubleValue]; if (!f) continue;
        NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"HHH" attributes: @{NSFontAttributeName: f}];
        if (v.intValue) [s addAttribute: NSSuperscriptAttributeName value: v range: NSMakeRange(1, 1)];
        char t[200]; snprintf(t, sizeof t, "%s %g super %d (asc %.4f desc %.4f lead %.4f cap %.4f x %.4f)", n.UTF8String, z.doubleValue, v.intValue, f.ascender, f.descender, f.leading, f.capHeight, f.xHeight); row(t, s, 1); }
    NSFont *f = [NSFont fontWithName: @"Helvetica" size: 20], *small = [NSFont fontWithName: @"Helvetica" size: 10];
    NSMutableAttributedString *s;
#define NEW s = [[NSMutableAttributedString alloc] initWithString: @"HHHH" attributes: @{NSFontAttributeName: f}]
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @1, NSFontAttributeName: small} range: NSMakeRange(1, 1)]; row("small font super 1", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @-1, NSFontAttributeName: small} range: NSMakeRange(1, 1)]; row("small font super -1", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @1, NSBaselineOffsetAttributeName: @5} range: NSMakeRange(1, 1)]; row("super 1 and offset 5", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @1, NSBaselineOffsetAttributeName: @0} range: NSMakeRange(1, 1)]; row("super 1 and offset 0", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @-1, NSBaselineOffsetAttributeName: @5} range: NSMakeRange(1, 1)]; row("super -1 and offset 5", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @1} range: NSMakeRange(0, 4)]; row("whole line super 1", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @1.7} range: NSMakeRange(1, 1)]; row("super 1.7", s, 1);
    NEW; [s addAttributes: @{NSSuperscriptAttributeName: @1} range: NSMakeRange(1, 1)]; [s addAttributes: @{NSSuperscriptAttributeName: @2} range: NSMakeRange(2, 1)]; row("super 1 then 2, at 1", s, 1); row("super 1 then 2, at 2", s, 2);
    NEW; [s addAttribute: NSBaselineOffsetAttributeName value: @5 range: NSMakeRange(1, 1)]; row("offset 5", s, 1);
    NEW; NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.maximumLineHeight = 20; [s addAttribute: NSParagraphStyleAttributeName value: p range: NSMakeRange(0, 4)]; [s addAttribute: NSSuperscriptAttributeName value: @1 range: NSMakeRange(1, 1)]; row("super 1, maximum line 20", s, 1);
    return 0;
}
