// Where text of each direction lands in a 200 point container, by the direction of its paragraph style: ink, locations, rects.
#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    NSString *texts[] = {@"\u05D0\u05D1\u05D2", @"WWW", @"WW \u05D0\u05D1", @"\u05D0\u05D1 WW", @"123", @"WW\n\u05D0\u05D1"};
    const char *names[] = {"hebrew", "latin", "latin-hebrew", "hebrew-latin", "digits", "latin,hebrew paragraphs"};
    NSWritingDirection dirs[] = {NSWritingDirectionNatural, NSWritingDirectionLeftToRight, NSWritingDirectionRightToLeft};
    for (int t = 0; t < 6; t++) for (int d = 0; d < 3; d++) for (int a = 0; a < 2; a++) {
        NSMutableParagraphStyle *p = [[[NSMutableParagraphStyle alloc] init] autorelease];
        [p setBaseWritingDirection: dirs[d]]; [p setAlignment: a ? NSTextAlignmentLeft : NSTextAlignmentNatural];
        NSTextStorage *s = [[NSTextStorage alloc] initWithString: texts[t] attributes: @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 20], NSParagraphStyleAttributeName: p}];
        NSLayoutManager *m = [[NSLayoutManager alloc] init]; [s addLayoutManager: m];
        NSTextContainer *c = [[NSTextContainer alloc] initWithContainerSize: NSMakeSize(200, 1000)]; [c setLineFragmentPadding: 0]; [m addTextContainer: c]; [m ensureLayoutForTextContainer: c];
        printf("%s dir %ld %s:", names[t], (long) dirs[d], a ? "left" : "natural");
        for (NSUInteger g = 0; g < [m numberOfGlyphs]; g++) printf(" %.1f", [m locationForGlyphAtIndex: g].x);
        NSRect u = [m lineFragmentUsedRectForGlyphAtIndex: 0 effectiveRange: NULL], b = [m boundingRectForGlyphRange: NSMakeRange(0, 2) inTextContainer: c];
        printf(" | used %.1f..%.1f rect %.1f..%.1f | ink", NSMinX(u), NSMaxX(u), NSMinX(b), NSMaxX(b));
        NSBitmapImageRep *r = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 200 pixelsHigh: 60 bitsPerSample: 8 samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSDeviceRGBColorSpace bytesPerRow: 0 bitsPerPixel: 0];
        NSGraphicsContext *gc = [NSGraphicsContext graphicsContextWithBitmapImageRep: r]; [NSGraphicsContext saveGraphicsState]; [NSGraphicsContext setCurrentContext: [NSGraphicsContext graphicsContextWithCGContext: [gc CGContext] flipped: YES]];
        CGContextTranslateCTM([gc CGContext], 0, 60); CGContextScaleCTM([gc CGContext], 1, -1);
        [m drawGlyphsForGlyphRange: NSMakeRange(0, [m numberOfGlyphs]) atPoint: NSZeroPoint]; [NSGraphicsContext restoreGraphicsState];
        for (int half = 0; half < 2; half++) { int lo = 999, hi = -1; for (int y = half * 24; y < half * 24 + 24; y++) for (int x = 0; x < 200; x++) if ([r bitmapData][y * [r bytesPerRow] + x * 4 + 3] > 64) { lo = MIN(lo, x); hi = MAX(hi, x); } printf(" %d..%d", lo, hi); }
        printf("\n");
    }
} return 0; }
