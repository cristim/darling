// Where are underline and strikethrough drawn, and how much is a line cut that does not fit in its container?
#import <AppKit/AppKit.h>
static void draw(const char *name, NSDictionary *more, double multiple, double height) {
    NSFont *font = [NSFont fontWithName:@"Helvetica" size:20];
    NSMutableAttributedString *t = [[NSMutableAttributedString alloc] initWithString:@"    " attributes:@{NSFontAttributeName: font}];
    NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineHeightMultiple = multiple; [t addAttribute:NSParagraphStyleAttributeName value:p range:NSMakeRange(0, 4)];
    if (more) [t addAttributes:more range:NSMakeRange(0, 4)];
    [t replaceCharactersInRange:NSMakeRange(1, 2) withString:@"\u00a0\u00a0"];
    NSTextStorage *s = [[NSTextStorage alloc] initWithAttributedString:t]; NSLayoutManager *m = [NSLayoutManager new];
    NSTextContainer *c = [[NSTextContainer alloc] initWithContainerSize:NSMakeSize(200, height)]; c.lineFragmentPadding = 0; [m addTextContainer:c]; [s addLayoutManager:m];
    NSRange g = [m glyphRangeForTextContainer:c];
    NSBitmapImageRep *b = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:60 pixelsHigh:100 bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:240 bitsPerPixel:32];
    CGContextRef x = [NSGraphicsContext graphicsContextWithBitmapImageRep:b].CGContext; CGContextTranslateCTM(x, 0, 100); CGContextScaleCTM(x, 1, -1);
    [NSGraphicsContext saveGraphicsState]; NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithCGContext:x flipped:YES];
    [m drawGlyphsForGlyphRange:g atPoint:NSMakePoint(0, 20)]; [NSGraphicsContext restoreGraphicsState];
    printf("D %s: glyphs %lu", name, (unsigned long)g.length);
    if (g.length) { NSRect f = [m lineFragmentRectForGlyphAtIndex:0 effectiveRange:NULL]; printf(" line h %g loc %g", f.size.height, [m locationForGlyphAtIndex:0].y); }
    printf(" rows");
    for (int r = 0; r < 100; r++) if (b.bitmapData[r * 240 + 12 * 4 + 3]) printf(" %d:%d", r - 20, b.bitmapData[r * 240 + 12 * 4 + 3]);
    printf("\n");
}
int main(void) { @autoreleasepool {
    NSDictionary *u = @{NSUnderlineStyleAttributeName: @1}, *k = @{NSStrikethroughStyleAttributeName: @1};
    for (NSNumber *m in @[@0, @2, @0.5]) { draw([[NSString stringWithFormat:@"underline x%@", m] UTF8String], u, m.doubleValue, 1e6); draw([[NSString stringWithFormat:@"strike x%@", m] UTF8String], k, m.doubleValue, 1e6); }
    for (NSNumber *o in @[@10, @-10]) for (NSDictionary *d in @[u, k]) { NSMutableDictionary *e = [d mutableCopy]; e[NSBaselineOffsetAttributeName] = o; draw([[NSString stringWithFormat:@"%s offset %@", d == u ? "underline" : "strike", o] UTF8String], e, 0, 1e6); }
    for (NSNumber *h in @[@3, @20, @23, @24, @47]) { draw([[NSString stringWithFormat:@"container %@", h] UTF8String], u, 0, h.doubleValue); draw([[NSString stringWithFormat:@"container %@ x2", h] UTF8String], u, 2, h.doubleValue); }
    } return 0; }
