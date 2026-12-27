#import <AppKit/AppKit.h>
#include <stdio.h>
@interface SizedCell : NSTextAttachmentCell { @public CGFloat y, height; } @end
@implementation SizedCell
- (NSSize) cellSize { return NSMakeSize(10, height); }
- (NSPoint) cellBaselineOffset { return NSMakePoint(0, y); }
@end
static void row(const char *what, NSAttributedString *s, NSUInteger at)
{
    NSTextStorage *st = [[NSTextStorage alloc] initWithAttributedString: s]; NSLayoutManager *m = [NSLayoutManager new]; NSTextContainer *c = [[NSTextContainer alloc] initWithSize: NSMakeSize(1000, 1000)];
    [m addTextContainer: c]; [st addLayoutManager: m]; [m ensureLayoutForTextContainer: c];
    printf("S %s: base %.3f at %.3f line %.3f typesetter %.3f %.3f size %.3f\n", what, [m locationForGlyphAtIndex: 0].y, [m locationForGlyphAtIndex: at].y, [m lineFragmentRectForGlyphAtIndex: 0 effectiveRange: NULL].size.height,
        [m.typesetter baselineOffsetInLayoutManager: m glyphIndex: 0], [m.typesetter baselineOffsetInLayoutManager: m glyphIndex: at], s.size.height); fflush(stdout);
}
int main(void)
{
    NSFont *f = [NSFont fontWithName: @"Helvetica" size: 20], *big = [NSFont fontWithName: @"Helvetica" size: 40];
    for (NSNumber *v in @[@0, @1, @-1]) for (NSNumber *h in @[@10, @40]) for (NSNumber *y in @[@0, @4, @-10]) for (int k = 0; k < 3; k++) {
        NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"ab\uFFFCcd" attributes: @{NSFontAttributeName: f}];
        NSTextAttachment *a = [NSTextAttachment new]; SizedCell *c = [[SizedCell alloc] initTextCell: @""]; c->y = y.doubleValue; c->height = h.doubleValue; a.attachmentCell = c;
        [s addAttribute: NSAttachmentAttributeName value: a range: NSMakeRange(2, 1)];
        if (v.intValue) [s addAttribute: NSSuperscriptAttributeName value: v range: NSMakeRange(2, 1)];
        if (k == 1) [s addAttribute: NSFontAttributeName value: big range: NSMakeRange(2, 1)];
        if (k == 2) [s addAttribute: NSBaselineOffsetAttributeName value: @3 range: NSMakeRange(2, 1)];
        char t[100]; snprintf(t, sizeof t, "attachment super %d h %g y %g kind %d", v.intValue, h.doubleValue, y.doubleValue, k); row(t, s, 2);
    }
    for (NSNumber *v in @[@0, @1, @-1]) {
        NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"HHH"]; if (v.intValue) [s addAttribute: NSSuperscriptAttributeName value: v range: NSMakeRange(1, 1)];
        char t[100]; snprintf(t, sizeof t, "no font super %d", v.intValue); row(t, s, 1);
        s = [[NSMutableAttributedString alloc] initWithString: @"HHH\nHHH" attributes: @{NSFontAttributeName: f}]; NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineHeightMultiple = 1.5; [s addAttribute: NSParagraphStyleAttributeName value: p range: NSMakeRange(0, 7)];
        if (v.intValue) [s addAttribute: NSSuperscriptAttributeName value: v range: NSMakeRange(1, 1)];
        snprintf(t, sizeof t, "multiple 1.5 super %d", v.intValue); row(t, s, 1);
    }
    return 0;
}
