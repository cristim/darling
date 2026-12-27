// Which line rectangles and glyph locations does the text system give for line height and baseline attributes?
#import <AppKit/AppKit.h>
static void lay(NSString *name, NSString *string, void (^set)(NSMutableAttributedString *, NSMutableParagraphStyle *)) {
    @autoreleasepool {
        NSFont *font = [NSFont fontWithName:@"Helvetica" size:20];
        NSMutableAttributedString *t = [[NSMutableAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName: font}];
        NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
        set(t, style);
        if (![style isEqual:[NSParagraphStyle defaultParagraphStyle]])
            [t addAttribute:NSParagraphStyleAttributeName value:style range:NSMakeRange(0, t.length)];
        NSTextStorage *s = [[NSTextStorage alloc] initWithAttributedString:t];
        NSLayoutManager *m = [NSLayoutManager new];
        NSTextContainer *c = [[NSTextContainer alloc] initWithContainerSize:NSMakeSize(200, 1e6)];
        c.lineFragmentPadding = 0; [m addTextContainer:c]; [s addLayoutManager:m]; [m ensureLayoutForTextContainer:c];
        printf("T %s\n", name.UTF8String);
        for (NSUInteger g = 0; g < m.numberOfGlyphs;) {
            NSRange r; NSRect f = [m lineFragmentRectForGlyphAtIndex:g effectiveRange:&r], u = [m lineFragmentUsedRectForGlyphAtIndex:g effectiveRange:NULL];
            printf("  L %lu+%lu frag y %.3f h %.3f used y %.3f h %.3f loc", (unsigned long)r.location, (unsigned long)r.length, f.origin.y, f.size.height, u.origin.y, u.size.height);
            double last = -1e9;
            for (NSUInteger i = r.location; i < NSMaxRange(r); i++) { NSPoint p = [m locationForGlyphAtIndex:i]; if (p.y != last) printf(" %lu:%.3f", (unsigned long)i, p.y); last = p.y; }
            printf("\n"); g = NSMaxRange(r);
        }
        NSRect e = m.extraLineFragmentRect, a = [m usedRectForTextContainer:c];
        printf("  extra y %.3f h %.3f; used h %.3f", e.origin.y, e.size.height, a.size.height);
        NSRect b = [t boundingRectWithSize:NSMakeSize(200, 1e6) options:NSStringDrawingUsesLineFragmentOrigin];
        NSRect one = [t boundingRectWithSize:NSMakeSize(200, 1e6) options:0];
        printf("; bounding y %.3f h %.3f; one line y %.3f h %.3f; size h %.3f\n", b.origin.y, b.size.height, one.origin.y, one.size.height, t.size.height);
    }
}
#define S(body) ^(NSMutableAttributedString *t, NSMutableParagraphStyle *p) { body; }
int main(void) {
    NSString *two = @"First line\nSecond line", *end = @"First line\n";
    for (NSString *f in @[@"Helvetica", @"Menlo"]) { NSFont *x = [NSFont fontWithName:f size:20]; printf("font %s %.3f %.3f %.3f\n", f.UTF8String, x.ascender, x.descender, x.leading); }
    lay(@"plain", two, S());
    for (NSNumber *k in @[@0.5, @0.8, @1, @1.2, @1.5, @2, @3]) lay([NSString stringWithFormat:@"multiple %@", k], two, S(p.lineHeightMultiple = k.doubleValue));
    lay(@"multiple -1", two, S(p.lineHeightMultiple = -1));
    lay(@"multiple 1.5, newline at the end", end, S(p.lineHeightMultiple = 1.5));
    for (NSNumber *k in @[@10, @40]) lay([NSString stringWithFormat:@"min %@", k], two, S(p.minimumLineHeight = k.doubleValue));
    for (NSNumber *k in @[@10, @40]) lay([NSString stringWithFormat:@"max %@", k], two, S(p.maximumLineHeight = k.doubleValue));
    lay(@"min 30 max 25", two, S(p.minimumLineHeight = 30; p.maximumLineHeight = 25));
    lay(@"multiple 2 max 30", two, S(p.lineHeightMultiple = 2; p.maximumLineHeight = 30));
    lay(@"multiple 0.5 min 20", two, S(p.lineHeightMultiple = 0.5; p.minimumLineHeight = 20));
    lay(@"multiple 1.5 min 30", two, S(p.lineHeightMultiple = 1.5; p.minimumLineHeight = 30));
    lay(@"multiple 1.5 spacing 5 before 3 after 7", two, S(p.lineHeightMultiple = 1.5; p.lineSpacing = 5; p.paragraphSpacingBefore = 3; p.paragraphSpacing = 7));
    lay(@"multiple 1.5 mixed sizes", two, S(p.lineHeightMultiple = 1.5; [t addAttribute:NSFontAttributeName value:[NSFont fontWithName:@"Menlo" size:36] range:NSMakeRange(2, 3)]));
    lay(@"mixed sizes", two, S([t addAttribute:NSFontAttributeName value:[NSFont fontWithName:@"Menlo" size:36] range:NSMakeRange(2, 3)]));
    for (NSNumber *k in @[@-30, @-6, @-2, @2, @6, @30]) {
        lay([NSString stringWithFormat:@"offset %@ part", k], two, S([t addAttribute:NSBaselineOffsetAttributeName value:k range:NSMakeRange(2, 3)]));
        lay([NSString stringWithFormat:@"offset %@ all", k], two, S([t addAttribute:NSBaselineOffsetAttributeName value:k range:NSMakeRange(0, t.length)]));
    }
    lay(@"offset 6 multiple 1.5", two, S(p.lineHeightMultiple = 1.5; [t addAttribute:NSBaselineOffsetAttributeName value:@6 range:NSMakeRange(2, 3)]));
    lay(@"offset 6 max 20", two, S(p.maximumLineHeight = 20; [t addAttribute:NSBaselineOffsetAttributeName value:@6 range:NSMakeRange(2, 3)]));
    lay(@"offset 6 min 40", two, S(p.minimumLineHeight = 40; [t addAttribute:NSBaselineOffsetAttributeName value:@6 range:NSMakeRange(2, 3)]));
    lay(@"small raised", two, S([t addAttribute:NSFontAttributeName value:[NSFont fontWithName:@"Helvetica" size:10] range:NSMakeRange(2, 3)]; [t addAttribute:NSBaselineOffsetAttributeName value:@6 range:NSMakeRange(2, 3)]));
    lay(@"superscript 1", two, S([t addAttribute:NSSuperscriptAttributeName value:@1 range:NSMakeRange(2, 3)]));
    lay(@"superscript -1", two, S([t addAttribute:NSSuperscriptAttributeName value:@-1 range:NSMakeRange(2, 3)]));
    return 0;
}
