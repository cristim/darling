// Where text of a paragraph with NSTextLists is laid out and where ink appears, TextKit 1 and 2. Own texts only.
#import <AppKit/AppKit.h>
#include <stdio.h>
static NSBitmapImageRep *bitmap(void) {
    return [[[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 300 pixelsHigh: 120 bitsPerSample: 8 samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSDeviceRGBColorSpace bytesPerRow: 0 bitsPerPixel: 0] autorelease];
}
static void ink(NSBitmapImageRep *rep) { // runs of columns with ink, per 24 rows
    for (int band = 0; band < 5; band++) {
        printf("    rows %d:", band * 24);
        int start = -1;
        for (int x = 0; x <= 300; x++) {
            BOOL on = NO;
            for (int y = band * 24; x < 300 && y < band * 24 + 24; y++) on |= [rep bitmapData][y * [rep bytesPerRow] + x * 4 + 3] > 64;
            if (on && start < 0) start = x;
            if (!on && start >= 0) { printf(" %d-%d", start, x - 1); start = -1; }
        }
        printf("\n");
    }
}
static void run(const char *name, NSString *text, NSArray *lists, CGFloat first, CGFloat head, BOOL markers) {
    NSMutableParagraphStyle *p = [[[NSMutableParagraphStyle alloc] init] autorelease];
    [p setTextLists: lists]; [p setFirstLineHeadIndent: first]; [p setHeadIndent: head];
    NSAttributedString *s = [[[NSAttributedString alloc] initWithString: text attributes: @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 16], NSParagraphStyleAttributeName: p}] autorelease];
    printf("== %s first %g head %g lists %lu markers %d\n", name, first, head, [lists count], markers);
    { NSTextStorage *storage = [[NSTextStorage alloc] initWithAttributedString: s]; NSLayoutManager *lm = [[NSLayoutManager alloc] init]; [storage addLayoutManager: lm];
      NSTextContainer *tc = [[NSTextContainer alloc] initWithContainerSize: NSMakeSize(300, 1000)]; [tc setLineFragmentPadding: 0]; [lm addTextContainer: tc]; [lm ensureLayoutForTextContainer: tc];
      printf("  TK1 length %lu glyphs %lu\n", [storage length], [lm numberOfGlyphs]); NSRange r = {0, 0};
      for (NSUInteger g = 0; g < [lm numberOfGlyphs]; g = NSMaxRange(r)) { NSRect u = [lm lineFragmentUsedRectForGlyphAtIndex: g effectiveRange: &r]; printf("   {%lu,%lu} used %.2f w %.2f y %.2f h %.2f loc %.2f\n", r.location, r.length, u.origin.x, u.size.width, u.origin.y, u.size.height, [lm locationForGlyphAtIndex: g].x); }
      NSBitmapImageRep *rep = bitmap(); [NSGraphicsContext saveGraphicsState]; [NSGraphicsContext setCurrentContext: [NSGraphicsContext graphicsContextWithBitmapImageRep: rep]];
      [lm drawGlyphsForGlyphRange: NSMakeRange(0, [lm numberOfGlyphs]) atPoint: NSZeroPoint]; [NSGraphicsContext restoreGraphicsState]; ink(rep); }
    { NSTextContentStorage *cs = [[NSTextContentStorage alloc] init]; if (@available(macOS 14, *)) [cs setIncludesTextListMarkers: markers];
      NSTextLayoutManager *lm = [[NSTextLayoutManager alloc] init]; NSTextContainer *tc = [[NSTextContainer alloc] initWithSize: NSMakeSize(300, 1000)]; [tc setLineFragmentPadding: 0]; [lm setTextContainer: tc]; [cs addTextLayoutManager: lm];
      [[cs textStorage] setAttributedString: s]; [lm ensureLayoutForRange: [lm documentRange]]; printf("  TK2\n");
      NSBitmapImageRep *rep = bitmap(); [NSGraphicsContext saveGraphicsState]; NSGraphicsContext *gc = [NSGraphicsContext graphicsContextWithBitmapImageRep: rep]; [NSGraphicsContext setCurrentContext: gc]; CGContextRef cg = [gc CGContext]; CGContextTranslateCTM(cg, 0, 120); CGContextScaleCTM(cg, 1, -1);
      [lm enumerateTextLayoutFragmentsFromLocation: [[lm documentRange] location] options: NSTextLayoutFragmentEnumerationOptionsEnsuresLayout usingBlock: ^BOOL(NSTextLayoutFragment *f) {
          NSRect r = [f layoutFragmentFrame]; printf("   fragment %.2f %.2f w %.2f h %.2f list element %d\n", r.origin.x, r.origin.y, r.size.width, r.size.height, [[f textElement] isKindOfClass: NSClassFromString(@"NSTextListElement")]);
          for (NSTextLineFragment *l in [f textLineFragments]) { NSRect b = [l typographicBounds]; NSRange c = [l characterRange]; printf("    line %.2f %.2f w %.2f h %.2f chars {%lu,%lu} of %lu origin %.2f\n", b.origin.x, b.origin.y, b.size.width, b.size.height, c.location, c.length, [[l attributedString] length], [l glyphOrigin].x); }
          [f drawAtPoint: r.origin inContext: cg]; return YES; }];
      [NSGraphicsContext restoreGraphicsState]; ink(rep); }
}
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    if (@available(macOS 14, *)) printf("NSTextList includes markers %d\n", [NSTextList includesTextListMarkers]);
    NSTextList *disc = [[[NSTextList alloc] initWithMarkerFormat: @"{disc}" options: 0] autorelease], *dec = [[[NSTextList alloc] initWithMarkerFormat: @"{decimal}." options: 0] autorelease];
    NSString *t = @"WW\nWWW\n", *tabs = @"\t\u2022\tWW\n\t\u2022\tWWW\n";
    for (int m = 0; m < 2; m++) {
        run("plain", t, @[], 0, 0, m);
        run("disc", t, @[disc], 0, 0, m); run("decimal", t, @[dec], 0, 0, m); run("nested", t, @[disc, dec], 0, 0, m);
        run("disc head", t, @[disc], 0, 36, m); run("disc both", t, @[disc], 36, 36, m); run("text markers", tabs, @[disc], 0, 36, m); run("text markers no indent", tabs, @[disc], 0, 0, m);
        run("wrapped", @"WWW WWW WWW WWW WWW WWW WWW\n", @[disc], 0, 0, m);
    }
} return 0; }
