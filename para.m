#import <Cocoa/Cocoa.h>
static NSMutableAttributedString *t;
static const NSStringDrawingOptions LFO = NSStringDrawingUsesLineFragmentOrigin, TR = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingTruncatesLastVisibleLine;
// rows of ink counted up from the bottom of the rectangle (150 high at y 100); flipped: counted down from its top
static void ink(const char *name, BOOL flipped, NSSize size, int how) {
    enum { W = 300, H = 400 };
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:W * 4 bitsPerPixel:32];
    NSGraphicsContext *g = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
    if (flipped) { CGContextTranslateCTM(g.CGContext, 0, H); CGContextScaleCTM(g.CGContext, 1, -1); g = [NSGraphicsContext graphicsContextWithCGContext:g.CGContext flipped:YES]; }
    [NSGraphicsContext saveGraphicsState]; NSGraphicsContext.currentContext = g;
    NSRect r = {{20, 100}, size};
    if (how == 0) [t drawWithRect:r options:LFO]; else if (how == 1) [t drawWithRect:r options:TR]; else if (how == 2) [t drawInRect:r]; else [t drawAtPoint:r.origin];
    [g flushGraphics]; [NSGraphicsContext restoreGraphicsState];
    printf("  %s %s h%g:", name, flipped ? "flipped" : "unflipped", size.height);
    int start = -1;
    for (int k = 0; k <= H; k++) {
        int y = flipped ? k : H - 1 - k; BOOL on = NO;
        for (int x = 0; k < H && x < W; x++) if (rep.bitmapData[y * rep.bytesPerRow + x * 4 + 3] > 60) on = YES;
        if (on && start < 0) start = k;
        if (!on && start >= 0) { printf(" [%d %d]", start - 100, k - 100); start = -1; }
    }
    printf("\n");
}
static void show(const char *name) {
    printf("T %s\n", name);
    CGFloat hs[] = {0, 30, 40, 50, 150};
    for (int i = 0; i < 5; i++) {
        NSRect a = [t boundingRectWithSize:NSMakeSize(200, hs[i]) options:LFO], b = [t boundingRectWithSize:NSMakeSize(200, hs[i]) options:TR];
        printf("  bounding h%g: y %g h %g; truncating y %g h %g\n", hs[i], a.origin.y, a.size.height, b.origin.y, b.size.height);
    }
    printf("  size %g\n", t.size.height);
    for (int f = 0; f < 2; f++) {
        for (int i = 1; i < 5; i++) { ink("lfo", f, NSMakeSize(200, hs[i]), 0); ink("truncating", f, NSMakeSize(200, hs[i]), 1); ink("inrect", f, NSMakeSize(200, hs[i]), 2); }
        ink("point", f, NSZeroSize, 3);
    }
}
static void start(NSString *s, CGFloat ls, CGFloat before, CGFloat after) {
    NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineSpacing = ls; p.paragraphSpacingBefore = before; p.paragraphSpacing = after;
    t = [[NSMutableAttributedString alloc] initWithString:s attributes:@{NSFontAttributeName:[NSFont fontWithName:@"Helvetica" size:20], NSParagraphStyleAttributeName:p}];
}
int main(void) { @autoreleasepool {
    start(@"HH\nHH", 0, 0, 0); show("plain");
    start(@"HH\nHH", 0, 0, 9); show("after 9");
    start(@"HH\nHH", 0, 7, 0); show("before 7");
    start(@"HH\nHH", 5, 0, 0); show("line 5");
    start(@"HH\n", 0, 0, 0); show("newline at the end");
    start(@"HH\n", 0, 0, 9); show("newline at the end, after 9");
    start(@"HH\n", 5, 7, 9); show("newline at the end, all");
} return 0; }
