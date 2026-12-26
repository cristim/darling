// What NSStringDrawingContext reports as baselines after measuring and drawing (black box: named properties only).
#import <AppKit/AppKit.h>
@interface NSStringDrawingContext (Named)
@property BOOL wantsBaselineOffset, wantsScaledBaselineOffset, wantsScaledLineHeight, wantsNumberOfLineFragments, wrapsForTruncationMode, cachesLayout;
@property CGFloat baselineOffset, firstBaselineOffset, scaledBaselineOffset, scaledLineHeight;
@property NSInteger maximumNumberOfLines, numberOfLineFragments;
@end
static NSDictionary *at(NSString *f, CGFloat s, NSParagraphStyle *p, CGFloat off) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary]; NSFont *font = f ? [NSFont fontWithName: f size: s] : [NSFont systemFontOfSize: s];
    d[NSFontAttributeName] = font; if (p) d[NSParagraphStyleAttributeName] = p; if (off) d[NSBaselineOffsetAttributeName] = @(off); return d;
}
static NSMutableParagraphStyle *ps(void) { return [NSMutableParagraphStyle new]; }
static NSStringDrawingContext *ctx(int wants) {
    NSStringDrawingContext *c = [NSStringDrawingContext new]; c.wantsNumberOfLineFragments = YES;
    if (wants & 1) c.wantsBaselineOffset = YES; if (wants & 2) { c.wantsScaledBaselineOffset = YES; c.wantsScaledLineHeight = YES; } if (wants & 4) c.wrapsForTruncationMode = YES;
    c.firstBaselineOffset = -7; c.baselineOffset = -7; return c;
}
static void show(NSString *n, NSRect r, NSStringDrawingContext *c) {
    printf("%-34s rect %.4f %.4f %.4f %.4f | first %.4f last %.4f scaledB %.4f scaledH %.4f scale %.4f lines %ld\n", n.UTF8String, r.origin.x, r.origin.y, r.size.width, r.size.height,
        c.firstBaselineOffset, c.baselineOffset, c.scaledBaselineOffset, c.scaledLineHeight, c.actualScaleFactor, (long) c.numberOfLineFragments);
}
static void m(NSString *n, NSAttributedString *s, NSSize z, NSStringDrawingOptions o, int wants, NSInteger max, CGFloat minScale) {
    NSStringDrawingContext *c = ctx(wants); c.maximumNumberOfLines = max; c.minimumScaleFactor = minScale;
    show(n, [s boundingRectWithSize: z options: o context: c], c);
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication];
    NSStringDrawingOptions L = NSStringDrawingUsesLineFragmentOrigin, F = L | (1 << 20); NSSize big = {10000, 10000}, w = {100, 10000};
    NSString *two = @"one\ntwo", *longs = @"The quick brown fox jumps over the lazy dog and runs";
    for (NSString *f in @[@"Helvetica", @"Times-Roman", @"Menlo-Regular", @"Zapfino", @""]) for (NSNumber *sz in @[@12, @13, @55.5]) {
        CGFloat s = sz.doubleValue; NSString *name = f.length ? f : nil; NSDictionary *a = at(name, s, nil, 0); NSFont *font = a[NSFontAttributeName];
        printf("font %s %.1f asc %.4f desc %.4f lead %.4f\n", f.UTF8String, s, font.ascender, font.descender, font.leading);
#define A(str, d) [[NSAttributedString alloc] initWithString: str attributes: d]
        m(@"one line", A(@"Aa", a), big, F, 1, 0, 0); m(@"one line, zero size", A(@"Aa", a), NSZeroSize, F, 1, 0, 0); m(@"two paragraphs", A(two, a), big, F, 1, 0, 0);
        if (s != 13) continue;
        m(@"no wants flag", A(two, a), big, F, 0, 0, 0); m(@"option 1 only", A(two, a), big, L, 1, 0, 0); m(@"font leading option", A(two, a), big, F | NSStringDrawingUsesFontLeading, 1, 0, 0);
        m(@"no line fragment origin", A(@"Aa", a), big, 0, 1, 0, 0); m(@"no lfo, no flag", A(@"Aa", a), big, 0, 0, 0, 0); m(@"device metrics", A(@"Aa", a), big, F | NSStringDrawingUsesDeviceMetrics, 1, 0, 0);
        m(@"wrapped", A(longs, a), w, F, 1, 0, 0); m(@"wrapped, 2 lines at most", A(longs, a), w, F, 1, 2, 0); m(@"wrapped, height 30", A(longs, a), NSMakeSize(100, 30), F, 1, 0, 0);
        NSMutableParagraphStyle *t = ps(); t.lineBreakMode = NSLineBreakByTruncatingTail; m(@"truncated", A(longs, at(name, s, t, 0)), w, F, 1, 0, 0); m(@"truncated, wraps, 2 lines", A(longs, at(name, s, t, 0)), w, F, 5, 2, 0);
        m(@"scale 0.5, 1 line", A(@"The quick brown fox", at(name, s, t, 0)), w, F, 3, 1, 0.5); m(@"scale 0.5, fits", A(@"Aa", at(name, s, t, 0)), w, F, 3, 1, 0.5); m(@"scaled flags, no scale", A(two, a), big, F, 3, 0, 0);
        m(@"empty", A(@"", a), big, F, 1, 0, 0); m(@"trailing newline", A(@"Aa\n", a), big, F, 1, 0, 0); m(@"baseline offset 4", A(@"Aa", at(name, s, nil, 4)), big, F, 1, 0, 0); m(@"baseline offset -4", A(@"Aa", at(name, s, nil, -4)), big, F, 1, 0, 0);
        NSMutableParagraphStyle *q = ps(); q.lineSpacing = 5; m(@"line spacing 5", A(two, at(name, s, q, 0)), big, F, 1, 0, 0);
        q = ps(); q.paragraphSpacingBefore = 6; m(@"spacing before 6", A(two, at(name, s, q, 0)), big, F, 1, 0, 0); q = ps(); q.minimumLineHeight = 40; m(@"minimum line height 40", A(two, at(name, s, q, 0)), big, F, 1, 0, 0);
        q = ps(); q.maximumLineHeight = 8; m(@"maximum line height 8", A(two, at(name, s, q, 0)), big, F, 1, 0, 0); q = ps(); q.lineHeightMultiple = 2; m(@"line height multiple 2", A(two, at(name, s, q, 0)), big, F, 1, 0, 0);
        NSMutableAttributedString *x = [A(@"small ", a) mutableCopy]; [x appendAttributedString: A(@"BIG", at(name, 30, nil, 0))]; m(@"13 and 30 in a line", x, big, F, 1, 0, 0);
        [x appendAttributedString: A(@"\nlast", a)]; m(@"13 and 30, then 13", x, big, F, 1, 0, 0);
        NSStringDrawingContext *c = ctx(1); show(@"plain string", [two boundingRectWithSize: big options: F attributes: a context: c], c);
        NSImage *img = [[NSImage alloc] initWithSize: NSMakeSize(200, 200)]; [img lockFocus]; c = ctx(1); [A(two, a) drawWithRect: NSMakeRect(10, 10, 150, 150) options: F context: c]; show(@"drawn", c.totalBounds, c); [img unlockFocus];
    }
    puts("done"); } return 0; }
