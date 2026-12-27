#import <Cocoa/Cocoa.h>
@interface Cell : NSTextAttachmentCell { @public NSSize s; NSPoint o; } @end
@implementation Cell
- (NSSize)cellSize { return s; }
- (NSPoint)cellBaselineOffset { return o; }
- (void)drawWithFrame:(NSRect)f inView:(NSView *)v { [NSColor.redColor set]; NSRectFill(f); }
- (void)drawWithFrame:(NSRect)f inView:(NSView *)v characterIndex:(NSUInteger)i { [self drawWithFrame:f inView:v]; }
- (void)drawWithFrame:(NSRect)f inView:(NSView *)v characterIndex:(NSUInteger)i layoutManager:(NSLayoutManager *)m { [self drawWithFrame:f inView:v]; }
@end
static NSMutableAttributedString *t;
static void start(NSString *s) { t = [[NSMutableAttributedString alloc] initWithString:s attributes:@{NSFontAttributeName:[NSFont fontWithName:@"Helvetica" size:20]}]; }
static void set(NSString *k, id v, NSUInteger a, NSUInteger n) { [t addAttribute:k value:v range:NSMakeRange(a, n)]; }
static void cell(NSUInteger at, CGFloat y, CGFloat h) { Cell *c = [Cell new]; c->s = NSMakeSize(12, h); c->o = NSMakePoint(0, y); NSTextAttachment *a = [NSTextAttachment new]; a.attachmentCell = c; set(NSAttachmentAttributeName, a, at, 1); }
static void style(void (^b)(NSMutableParagraphStyle *)) { NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; b(p); set(NSParagraphStyleAttributeName, p, 0, t.length); }
static void show(const char *name) {
    printf("T %s\n", name);
    NSTextStorage *st = [[NSTextStorage alloc] initWithAttributedString:t]; NSLayoutManager *m = [NSLayoutManager new]; NSTextContainer *c = [[NSTextContainer alloc] initWithSize:NSMakeSize(400, 1e6)]; c.lineFragmentPadding = 0;
    [st addLayoutManager:m]; [m addTextContainer:c]; [m ensureLayoutForTextContainer:c];
    for (NSUInteger g = 0; g < m.numberOfGlyphs; g++) {
        NSRect f = [m lineFragmentRectForGlyphAtIndex:g effectiveRange:NULL], u = [m lineFragmentUsedRectForGlyphAtIndex:g effectiveRange:NULL];
        printf("  g%lu frag y %.2f h %.2f used y %.2f h %.2f loc %.2f baselineOffset %.2f\n", (unsigned long)g, f.origin.y, f.size.height, u.origin.y, u.size.height, [m locationForGlyphAtIndex:g].y, [m.typesetter baselineOffsetInLayoutManager:m glyphIndex:g]);
    }
    for (int w = 0; w < 2; w++) {
        NSStringDrawingContext *x = [NSStringDrawingContext new]; @try { [x setValue:@YES forKey:@"wantsBaselineOffset"]; } @catch (id e) {}
        NSRect b = [t boundingRectWithSize:NSZeroSize options:w ? NSStringDrawingUsesLineFragmentOrigin : 0 context:x];
        double fb = -1, lb = -1; @try { fb = [[x valueForKey:@"firstBaselineOffset"] doubleValue]; lb = [[x valueForKey:@"baselineOffset"] doubleValue]; } @catch (id e) {}
        printf("  %s: %g %g %g %g; context first %g last %g\n", w ? "origin" : "one line", b.origin.x, b.origin.y, b.size.width, b.size.height, fb, lb);
    }
    enum { W = 300, H = 300 };
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:W * 4 bitsPerPixel:32];
    NSGraphicsContext *g = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    [NSGraphicsContext saveGraphicsState]; NSGraphicsContext.currentContext = g; [t drawWithRect:NSMakeRect(20, 150, 200, 100) options:0]; [g flushGraphics]; [NSGraphicsContext restoreGraphicsState];
    int top = -1, bottom = -1, left = W, right = -1;
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (rep.bitmapData[y * rep.bytesPerRow + x * 4 + 3] > 60) { if (top < 0) top = y; bottom = y; if (x < left) left = x; if (x > right) right = x; }
    printf("  ink %d %d, x %d %d\n", 150 - top, 150 - bottom - 1, left - 20, right - 20);
}
int main(void) { @autoreleasepool {
    start(@"HH"); show("plain");
    start(@"HH"); set(NSBaselineOffsetAttributeName, @-6, 0, 2); show("lowered all");
    start(@"HH"); set(NSBaselineOffsetAttributeName, @-6, 0, 1); show("lowered first");
    start(@"HH"); set(NSBaselineOffsetAttributeName, @6, 0, 2); show("raised all");
    start(@"\uFFFCH"); cell(0, 0, 40); show("cell 40 first");
    start(@"\uFFFCH"); cell(0, -4, 12); show("cell y -4 h 12 first");
    start(@"\uFFFCH"); cell(0, -10, 40); show("cell y -10 h 40 first");
    start(@"\uFFFCH"); cell(0, 4, 12); show("cell y 4 first");
    start(@"\uFFFC"); cell(0, 0, 40); show("only a cell");
    start(@"HH\nHH"); set(NSBaselineOffsetAttributeName, @-6, 3, 2); show("second lowered");
    start(@"HH\nHH"); style(^(NSMutableParagraphStyle *p) { p.lineSpacing = 5; p.paragraphSpacing = 9; p.paragraphSpacingBefore = 7; }); show("spacing");
    start(@"HH\nHH"); style(^(NSMutableParagraphStyle *p) { p.lineHeightMultiple = 2; }); show("multiple 2");
    start(@"\u05E9\u05DC\u05D5\u05DD abc"); style(^(NSMutableParagraphStyle *p) { p.baseWritingDirection = NSWritingDirectionRightToLeft; }); show("right to left");
    start(@"\u05E9\u05DC\u05D5\u05DD abc"); show("natural direction");
    unichar breaks[] = { 0x0B, 0x0C, 0x0D, 0x85, 0x2028, 0x2029 };
    for (int i = 0; i < 6; i++) { start([NSString stringWithFormat:@"H%CHHH", breaks[i]]); printf("(break %x)\n", breaks[i]); show("break"); }
    start(@"H\r\nHHH"); show("crlf");
} return 0; }
