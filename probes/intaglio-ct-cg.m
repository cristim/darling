#import <Cocoa/Cocoa.h>
#import <CoreText/CoreText.h>
static void s(const char *n, CFStringRef v) { printf("%s = %s\n", n, v ? [(NSString *)v UTF8String] : "NULL"); }
static double up(CFStringRef key, id value, double *width) {
    NSDictionary *a = @{(id)kCTFontAttributeName: [NSFont fontWithName:@"Helvetica" size:20], (id)key: value};
    CTLineRef l = CTLineCreateWithAttributedString((CFAttributedStringRef)[[NSAttributedString alloc] initWithString:@"Hx" attributes:a]);
    CGFloat asc = 0, desc = 0; *width = CTLineGetTypographicBounds(l, &asc, &desc, NULL);
    CGRect r = CTLineGetBoundsWithOptions(l, kCTLineBoundsUseGlyphPathBounds);
    printf("  ascent %.3f descent %.3f width %.3f glyphs y %.3f h %.3f\n", asc, desc, *width, r.origin.y, r.size.height);
    return asc;
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    s("kCTFrameProgressionAttributeName", kCTFrameProgressionAttributeName);
    s("kCTFramePathFillRuleAttributeName", kCTFramePathFillRuleAttributeName);
    s("kCTFramePathWidthAttributeName", kCTFramePathWidthAttributeName);
    s("kCTFrameClippingPathsAttributeName", kCTFrameClippingPathsAttributeName);
    s("kCTFramePathClippingPathAttributeName", kCTFramePathClippingPathAttributeName);
    s("kCTSuperscriptAttributeName", kCTSuperscriptAttributeName);
    s("NSSuperscriptAttributeName", (CFStringRef)NSSuperscriptAttributeName);
    double w; for (int i = -2; i <= 2; i++) { printf("superscript %d\n", i); up(kCTSuperscriptAttributeName, @(i), &w); }
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef c = CGBitmapContextCreate(NULL, 8, 8, 8, 0, cs, kCGImageAlphaPremultipliedLast);
    CGLayerRef l = CGLayerCreateWithContext(c, CGSizeMake(4, 5), NULL);
    printf("layer type: same %d, not image %d, name %s\n", CFGetTypeID(l) == CGLayerGetTypeID(), CGLayerGetTypeID() != CGImageGetTypeID(), [(id)CFCopyTypeIDDescription(CGLayerGetTypeID()) UTF8String]);
    printf("in progress, no reservation: %d\n", CGDisplayFadeOperationInProgress());
    CGDisplayFadeReservationToken t = 0;
    printf("acquire %d\n", CGAcquireDisplayFadeReservation(10, &t));
    printf("in progress, reserved: %d\n", CGDisplayFadeOperationInProgress());
    printf("fade %d\n", CGDisplayFade(t, 1.0, kCGDisplayBlendNormal, kCGDisplayBlendSolidColor, 0, 0, 0, false));
    for (int i = 0; i < 8; i++) { printf("in progress, %d ms: %d\n", i * 200, CGDisplayFadeOperationInProgress()); usleep(200000); }
    printf("fade back %d\n", CGDisplayFade(t, 0.2, kCGDisplayBlendSolidColor, kCGDisplayBlendNormal, 0, 0, 0, true));
    printf("in progress, after a synchronous fade: %d\n", CGDisplayFadeOperationInProgress());
    printf("release %d\n", CGReleaseDisplayFadeReservation(t));
    printf("in progress, released: %d\n", CGDisplayFadeOperationInProgress());
    puts("END");
} return 0; }
