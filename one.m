#import <Cocoa/Cocoa.h>
// Which rows does text drawn without NSStringDrawingUsesLineFragmentOrigin colour, relative to the rect's origin?
static NSMutableAttributedString *t;
static void rows(const char *name, NSStringDrawingOptions o, BOOL flipped, NSSize size, int how) {
    enum { W = 300, H = 400 };
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:W * 4 bitsPerPixel:32];
    NSGraphicsContext *g = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    if (flipped) {
        CGContextTranslateCTM(g.CGContext, 0, H); CGContextScaleCTM(g.CGContext, 1, -1);
        g = [NSGraphicsContext graphicsContextWithCGContext:g.CGContext flipped:YES];
    }
    [NSGraphicsContext saveGraphicsState]; NSGraphicsContext.currentContext = g;
    NSRect r = {{20, 200}, size};
    if (how == 0) [t drawWithRect:r options:o]; else if (how == 1) [t drawAtPoint:r.origin]; else [t drawInRect:r];
    [g flushGraphics]; [NSGraphicsContext restoreGraphicsState];
    printf("  %s %s how %d size %gx%g:", name, flipped ? "flipped" : "unflipped", how, size.width, size.height);
    int start = -1;   // rows count up from the origin, positive is above the origin on screen
    for (int y = 0; y <= H; y++) {
        BOOL ink = NO;
        for (int x = 0; y < H && x < W; x++) if (rep.bitmapData[y * rep.bytesPerRow + x * 4 + 3] > 60) ink = YES;
        if (ink && start < 0) start = y;
        if (!ink && start >= 0) { printf(" [%d %d]", 200 - start, 200 - y); start = -1; }
    }
    printf("\n");
}
static void all(const char *name) {
    printf("T %s\n", name);
    NSRect a = [t boundingRectWithSize:NSZeroSize options:0], b = [t boundingRectWithSize:NSMakeSize(30, 0) options:0], c = [t boundingRectWithSize:NSMakeSize(200, 5) options:0];
    NSSize s = [t.string sizeWithAttributes:[t attributesAtIndex:0 effectiveRange:NULL]];
    printf("  bounding zero %g %g %g %g; w30 %g %g %g %g; h5 %g %g %g %g; sizeWithAttributes %g %g; size %g %g\n", a.origin.x, a.origin.y, a.size.width, a.size.height, b.origin.x, b.origin.y, b.size.width, b.size.height, c.origin.x, c.origin.y, c.size.width, c.size.height, s.width, s.height, t.size.width, t.size.height);
    for (int f = 0; f < 2; f++) {
        rows("options 0", 0, f, NSMakeSize(200, 100), 0);
        rows("options 0", 0, f, NSZeroSize, 0);
        rows("options 0", 0, f, NSMakeSize(200, 5), 0);
        rows("point", 0, f, NSZeroSize, 1);
    }
}
static void start(NSString *s) { t = [[NSMutableAttributedString alloc] initWithString:s attributes:@{NSFontAttributeName:[NSFont fontWithName:@"Helvetica" size:20]}]; }
static void style(void (^b)(NSMutableParagraphStyle *)) { NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; b(p); [t addAttribute:NSParagraphStyleAttributeName value:p range:NSMakeRange(0, t.length)]; }
int main(void) { @autoreleasepool {
    start(@"HH"); all("one line");
    start(@"HH\nHHHH"); all("two lines");
    start(@"HH\u2028HHHH"); all("line separator");
    start(@"HH HHHH HHHH HHHH HHHH HHHH"); all("wide");
    start(@"\nHH"); all("starts with a newline");
    start(@"HH\n"); all("ends with a newline");
    start(@"HH"); [t addAttribute:NSBaselineOffsetAttributeName value:@-6 range:NSMakeRange(0, 2)]; all("lowered all");
    start(@"HH"); [t addAttribute:NSBaselineOffsetAttributeName value:@-6 range:NSMakeRange(1, 1)]; all("lowered part");
    start(@"HH"); [t addAttribute:NSBaselineOffsetAttributeName value:@6 range:NSMakeRange(1, 1)]; all("raised part");
    start(@"HH"); [t addAttribute:NSFontAttributeName value:[NSFont fontWithName:@"Helvetica" size:36] range:NSMakeRange(1, 1)]; all("larger second");
    start(@"HH\nHH"); [t addAttribute:NSFontAttributeName value:[NSFont fontWithName:@"Helvetica" size:36] range:NSMakeRange(3, 2)]; all("larger second line");
    start(@"HH\nHH"); style(^(NSMutableParagraphStyle *p) { p.lineHeightMultiple = 2; }); all("multiple 2");
    start(@"HH\nHH"); style(^(NSMutableParagraphStyle *p) { p.lineSpacing = 5; p.paragraphSpacingBefore = 7; p.paragraphSpacing = 9; }); all("spacing");
    start(@""); [t.mutableString setString:@""]; NSRect e = [t boundingRectWithSize:NSZeroSize options:0]; printf("T empty\n  %g %g %g %g\n", e.origin.x, e.origin.y, e.size.width, e.size.height);
} return 0; }
