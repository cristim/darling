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

static NSTextAttachment *image(CGFloat h) {
    NSTextAttachment *a = [[NSTextAttachment alloc] initWithData:nil ofType:nil];
    a.image = [NSImage imageWithSize:NSMakeSize(10, h) flipped:NO drawingHandler:^BOOL(NSRect r) { NSRectFill(r); return YES; }];
    return a;
}
static NSTextAttachment *bounded(CGFloat y, CGFloat h) { NSTextAttachment *a = image(h); a.bounds = CGRectMake(0, y, 10, h); return a; }
@interface Cell : NSTextAttachmentCell { @public CGFloat y, h; } @end
@implementation Cell
- (NSSize)cellSize { return NSMakeSize(10, h); }
- (NSPoint)cellBaselineOffset { return NSMakePoint(0, y); }
@end
static NSTextAttachment *cell(CGFloat y, CGFloat h) {
    NSTextAttachment *a = [[NSTextAttachment alloc] initWithData:nil ofType:nil]; Cell *c = [[Cell alloc] initTextCell:@""]; c->y = y; c->h = h; a.attachmentCell = c; return a;
}
static void with(NSString *name, NSTextAttachment *a, void (^set)(NSMutableAttributedString *, NSMutableParagraphStyle *)) {
    lay(name, @"ab\ufffccd\nnext", ^(NSMutableAttributedString *t, NSMutableParagraphStyle *p) { [t addAttribute:NSAttachmentAttributeName value:a range:NSMakeRange(2, 1)]; if (set) set(t, p); });
}
int main(void) {
    NSString *two = @"First line\nSecond line";
    for (NSNumber *h in @[@10, @19, @22, @40]) with([NSString stringWithFormat:@"image %@", h], image(h.doubleValue), nil);
    for (NSNumber *y in @[@-10, @-5, @-3, @0, @4, @10.5]) for (NSNumber *h in @[@10, @40]) {
        with([NSString stringWithFormat:@"bounds y %@ h %@", y, h], bounded(y.doubleValue, h.doubleValue), nil);
        with([NSString stringWithFormat:@"cell y %@ h %@", y, h], cell(y.doubleValue, h.doubleValue), nil);
    }
    with(@"cell 0 40.4", cell(0, 40.4), nil); with(@"bounds 0 40.4", bounded(0, 40.4), nil);
    with(@"cell 0 40 multiple 1.5", cell(0, 40), S(p.lineHeightMultiple = 1.5));
    with(@"cell 0 40 max 30", cell(0, 40), S(p.maximumLineHeight = 30));
    with(@"cell 0 40 spacing 5", cell(0, 40), S(p.lineSpacing = 5));
    with(@"cell 0 40 offset 6", cell(0, 40), S([t addAttribute:NSBaselineOffsetAttributeName value:@6 range:NSMakeRange(2, 1)]));
    with(@"cell 0 40 offset -6", cell(0, 40), S([t addAttribute:NSBaselineOffsetAttributeName value:@-6 range:NSMakeRange(2, 1)]));
    lay(@"only a cell 40", @"\ufffc\nnext", S([t addAttribute:NSAttachmentAttributeName value:cell(0, 40) range:NSMakeRange(0, 1)]));
    lay(@"only a cell 10", @"\ufffc\nnext", S([t addAttribute:NSAttachmentAttributeName value:cell(0, 10) range:NSMakeRange(0, 1)]));
    lay(@"only a cell 10 last", @"\ufffc", S([t addAttribute:NSAttachmentAttributeName value:cell(0, 10) range:NSMakeRange(0, 1)]));
    for (NSNumber *k in @[@0.3, @0.5, @0.7, @1.5, @-0.3, @-0.5, @-0.7, @-1.5]) lay([NSString stringWithFormat:@"offset %@", k], two, S([t addAttribute:NSBaselineOffsetAttributeName value:k range:NSMakeRange(2, 3)]));
    lay(@"multiple 1.15 (size 13)", two, S(p.lineHeightMultiple = 1.15; [t addAttribute:NSFontAttributeName value:[NSFont systemFontOfSize:13] range:NSMakeRange(0, t.length)]));
    lay(@"min 20.3", two, S(p.minimumLineHeight = 30.3));
    for (NSString *f in @[@"Helvetica", @"Menlo", @"Times New Roman"]) for (NSNumber *z in @[@12, @20, @36]) for (NSNumber *k in @[@1, @2, @-1, @-2])
        lay([NSString stringWithFormat:@"superscript %@ %@ %@", k, f, z], @"First line", S([t addAttribute:NSFontAttributeName value:[NSFont fontWithName:f size:z.doubleValue] range:NSMakeRange(0, t.length)]; [t addAttribute:NSSuperscriptAttributeName value:k range:NSMakeRange(2, 3)]));
    lay(@"superscript 1 offset 3", two, S([t addAttribute:NSSuperscriptAttributeName value:@1 range:NSMakeRange(2, 3)]; [t addAttribute:NSBaselineOffsetAttributeName value:@3 range:NSMakeRange(2, 3)]));
    return 0;
}
