#import <Cocoa/Cocoa.h>
// Which character's style gives the spacing after a line; and when a cut text gets an ellipsis.
static NSParagraphStyle *ps(CGFloat ls, CGFloat after) { NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineSpacing = ls; p.paragraphSpacing = after; return p; }
static NSMutableAttributedString *str(NSString *s) { return [[NSMutableAttributedString alloc] initWithString:s attributes:@{NSFontAttributeName:[NSFont fontWithName:@"Helvetica" size:20]}]; }
static void ink(NSAttributedString *t, NSSize size, NSStringDrawingOptions o) {
    enum { W = 400, H = 400 };
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:W * 4 bitsPerPixel:32];
    [NSGraphicsContext saveGraphicsState]; CGContextRef c = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep].CGContext; CGContextTranslateCTM(c, 0, H); CGContextScaleCTM(c, 1, -1);
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithCGContext:c flipped:YES];
    [t drawWithRect:(NSRect){{20, 100}, size} options:o]; [NSGraphicsContext restoreGraphicsState];
    int from = -1, right = -1;
    for (int y = 0; y <= H; y++) { int r = -1; for (int x = 0; y < H && x < W; x++) if (rep.bitmapData[y * rep.bytesPerRow + x * 4 + 3] > 60) r = x;
        if (r >= 0) { if (from < 0) from = y; if (r > right) right = r; } else if (from >= 0) { printf(" [%d %d right %d]", from - 100, y - 100, right - 20); from = right = -1; } }
    printf("\n");
}
static void show(const char *n, NSAttributedString *t, CGFloat w) {
    printf("T %s\n", n);
    for (int tr = 0; tr < 2; tr++) for (int i = 0; i < 6; i++) { CGFloat h = (CGFloat[]){30, 40, 50, 60, 75, 200}[i];
        NSStringDrawingOptions o = NSStringDrawingUsesLineFragmentOrigin | (tr ? NSStringDrawingTruncatesLastVisibleLine : 0);
        printf("  trunc %d h%g: height %g", tr, h, [t boundingRectWithSize:NSMakeSize(w, h) options:o].size.height); ink(t, NSMakeSize(w, h), o); }
}
int main(void) { @autoreleasepool {
    NSMutableAttributedString *t = str(@"HH\nHH"); [t addAttribute:NSParagraphStyleAttributeName value:ps(5, 0) range:NSMakeRange(0, 2)]; show("spacing on HH only", t, 200);
    t = str(@"HH\nHH"); [t addAttribute:NSParagraphStyleAttributeName value:ps(5, 0) range:NSMakeRange(2, 1)]; show("spacing on the newline only", t, 200);
    t = str(@"HHHH HHHH HHHH"); [t addAttribute:NSParagraphStyleAttributeName value:ps(5, 9) range:NSMakeRange(0, 14)]; show("wrapped", t, 80);
    [t addAttribute:NSForegroundColorAttributeName value:NSColor.redColor range:NSMakeRange(1, 2)]; show("wrapped, several runs", t, 80);
    t = str(@"HHHH HHHH\nHHHH"); [t addAttribute:NSParagraphStyleAttributeName value:ps(0, 9) range:NSMakeRange(0, 14)]; show("wrapped then a paragraph", t, 80);
    t = str(@"HH\nHH\nHH"); show("plain, three paragraphs", t, 200);
} return 0; }
