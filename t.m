#import <AppKit/AppKit.h>
#include <stdio.h>
static NSTextStorage *storage; static NSLayoutManager *lm; static NSTextContainer *tc;
static void show(const char *what, NSString *text, CGFloat first, CGFloat head, CGFloat tail, NSTextAlignment align, NSWritingDirection dir, NSLineBreakMode mode) {
    NSMutableParagraphStyle *p = [[[NSMutableParagraphStyle alloc] init] autorelease];
    [p setFirstLineHeadIndent: first]; [p setHeadIndent: head]; [p setTailIndent: tail]; [p setAlignment: align]; [p setBaseWritingDirection: dir]; [p setLineBreakMode: mode];
    [p setTabStops: @[]]; [p setDefaultTabInterval: 50];
    [storage setAttributedString: [[[NSAttributedString alloc] initWithString: text attributes: @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 20], NSParagraphStyleAttributeName: p}] autorelease]];
    [lm ensureLayoutForTextContainer: tc];
    printf("== %s first %g head %g tail %g\n", what, first, head, tail);
    NSRange r = {0, 0};
    for (NSUInteger g = 0; g < [lm numberOfGlyphs]; g = NSMaxRange(r)) {
        NSRect f = [lm lineFragmentRectForGlyphAtIndex: g effectiveRange: &r], u = [lm lineFragmentUsedRectForGlyphAtIndex: g effectiveRange: NULL];
        NSPoint l = [lm locationForGlyphAtIndex: g], e = [lm locationForGlyphAtIndex: NSMaxRange(r) - 1];
        printf("  {%lu,%lu} rect %.2f w %.2f used %.2f w %.2f loc %.2f last %.2f\n", r.location, r.length, f.origin.x, f.size.width, u.origin.x, u.size.width, l.x, e.x);
        if (r.length == 0) break;
    }
    NSRect x = [lm extraLineFragmentRect], xu = [lm extraLineFragmentUsedRect];
    if (x.size.height > 0) printf("  extra rect %.2f w %.2f used %.2f w %.2f\n", x.origin.x, x.size.width, xu.origin.x, xu.size.width);
    NSRect all = [lm usedRectForTextContainer: tc]; printf("  all %.2f w %.2f\n", all.origin.x, all.size.width);
}
int main(void) { @autoreleasepool {
    storage = [[NSTextStorage alloc] init]; lm = [[NSLayoutManager alloc] init]; [storage addLayoutManager: lm];
    tc = [[NSTextContainer alloc] initWithContainerSize: NSMakeSize(200, 10000)]; [lm addTextContainer: tc];
    NSString *t = @"WWW WWW WWW WWW\nWW WWW\n", *h = @"\u05D0\u05D0\u05D0 \u05D0\u05D0\u05D0 \u05D0\u05D0\u05D0 \u05D0\u05D0\u05D0 \u05D0\u05D0\u05D0 \u05D0\u05D0\u05D0\n";
    NSTextAlignment L = NSLeftTextAlignment, R = NSRightTextAlignment, C = NSCenterTextAlignment, J = NSJustifiedTextAlignment, N = NSNaturalTextAlignment;
    NSWritingDirection a = NSWritingDirectionNatural, rtl = NSWritingDirectionRightToLeft; NSLineBreakMode w = NSLineBreakByWordWrapping;
    for (int pad = 5; pad >= 0; pad -= 5) {
        [tc setLineFragmentPadding: pad]; printf("PADDING %d\n", pad);
        show("none", t, 0, 0, 0, L, a, w); show("first", t, 30, 0, 0, L, a, w); show("hanging", t, 0, 30, 0, L, a, w); show("both", t, 20, 40, 0, L, a, w);
        show("tail 150", t, 0, 0, 150, L, a, w); show("tail -40", t, 0, 0, -40, L, a, w); show("all -", t, 20, 40, -30, L, a, w); show("all +", t, 20, 40, 160, L, a, w);
        show("tail beyond", t, 0, 0, 300, L, a, w);
        show("right", t, 20, 40, -30, R, a, w); show("center", t, 20, 40, -30, C, a, w); show("justified", t, 20, 40, -30, J, a, w);
        show("rtl", h, 20, 40, -30, N, rtl, w); show("rtl plus", h, 20, 40, 160, N, rtl, w); show("latin rtl", t, 20, 40, -30, N, rtl, w);
    }
    [tc setLineFragmentPadding: 5];
    show("too far", t, 190, 195, 0, L, a, w); show("beyond", t, 250, 250, 0, L, a, w); show("crossed", t, 100, 100, 60, L, a, w); show("negative first", t, -20, 10, 0, L, a, w); show("tail minus all", t, 0, 0, -300, L, a, w);
    show("char wrap", t, 20, 40, -30, L, a, NSLineBreakByCharWrapping); show("clip", t, 20, 40, -30, L, a, NSLineBreakByClipping); show("truncate", @"WWW WWW WWW WWW WWW", 20, 40, -30, L, a, NSLineBreakByTruncatingTail);
    show("tab", @"i\ti\ti\ti\ti\ti\ti", 20, 40, -30, L, a, w); show("tab hang", @"i\ti\ti\ti", 0, 60, 0, L, a, w); show("line separator", @"WW\u2028WW\u2028WW", 20, 40, 0, L, a, w); show("empty lines", @"\n\nW", 20, 40, 0, L, a, w);
    [tc setContainerSize: NSMakeSize(0, 10000)]; show("no width", t, 20, 40, 0, L, a, w); show("no width tail", t, 20, 40, 100, L, a, w);
    [tc setContainerSize: NSMakeSize(1e7, 1e7)]; show("unlimited", t, 20, 40, 0, L, a, w); show("unlimited +", t, 20, 40, 120, L, a, w); show("unlimited -", t, 20, 40, -30, L, a, w);
    NSMutableParagraphStyle *p = [[[NSMutableParagraphStyle alloc] init] autorelease]; [p setFirstLineHeadIndent: 20]; [p setHeadIndent: 40]; [p setTailIndent: -30];
    NSDictionary *d = @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 20], NSParagraphStyleAttributeName: p};
    NSRect b = [@"WWW WWW WWW WWW" boundingRectWithSize: NSMakeSize(200, 1000) options: NSStringDrawingUsesLineFragmentOrigin attributes: d]; NSSize z = [@"WWW" sizeWithAttributes: d];
    printf("string rect %.2f %.2f w %.2f h %.2f size %.2f\n", b.origin.x, b.origin.y, b.size.width, b.size.height, z.width);
} return 0; }
