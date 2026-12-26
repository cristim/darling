#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>
#include <dlfcn.h>
#include <stdio.h>
// How colour glyphs draw: fill colour, alpha, text drawing mode, blend mode, transforms; and what CoreText reports. Public API, only sums of pixels.
typedef void (^Setup)(CGContextRef);
static void measure(const char *name, CTFontRef font, CGGlyph g, Setup setup) {
    int n = 100; CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef c = CGBitmapContextCreate(NULL, n, n, 8, n * 4, cs, kCGImageAlphaPremultipliedLast);
    CGContextSetRGBFillColor(c, 0, 0, 0, 1);
    if (setup) setup(c);
    CGPoint p = {20, 30}; CTFontDrawGlyphs(font, &g, &p, 1, c);
    unsigned char *b = CGBitmapContextGetData(c); size_t row = CGBitmapContextGetBytesPerRow(c);
    double r = 0, gr = 0, bl = 0, a = 0; int x0 = n, x1 = -1, y0 = n, y1 = -1, maxa = 0;
    for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
        unsigned char *q = b + y * row + x * 4; r += q[0]; gr += q[1]; bl += q[2]; a += q[3]; if (q[3] > maxa) maxa = q[3];
        if (q[3] > 20) { if (x < x0) x0 = x; if (x > x1) x1 = x; int u = n - 1 - y; if (u < y0) y0 = u; if (u > y1) y1 = u; } }
    printf("draw %s mean %.0f %.0f %.0f alpha-sum %.0f max %d ink x %d..%d y %d..%d\n", name, a ? 255 * r / a : 0, a ? 255 * gr / a : 0, a ? 255 * bl / a : 0, a / 255, maxa, x0, x1, y0, y1);
    CGContextRelease(c); CGColorSpaceRelease(cs);
}
static void font(const char *tag, CTFontRef f, UniChar *u, int len) {
    CGGlyph g[2] = {0, 0}; bool ok = CTFontGetGlyphsForCharacters(f, u, g, len);
    CGRect r = CTFontGetBoundingRectsForGlyphs(f, kCTFontOrientationDefault, g, NULL, 1); CGSize adv; CTFontGetAdvancesForGlyphs(f, kCTFontOrientationDefault, g, &adv, 1);
    CGPathRef path = CTFontCreatePathForGlyph(f, g[0], NULL); CFBitVectorRef (*cover)(CTFontRef) = dlsym(RTLD_DEFAULT, "CTFontCopyColorGlyphCoverage"); CFBitVectorRef v = cover ? cover(f) : NULL;
    printf("font %s size %.0f ok %d second %d bounds %.2f %.2f %.2f %.2f adv %.2f ascent %.2f descent %.2f path %d color-trait %d coverage(%d) %s\n", tag, CTFontGetSize(f), ok, g[1], r.origin.x, r.origin.y, r.size.width, r.size.height, adv.width, CTFontGetAscent(f), CTFontGetDescent(f),
           path != NULL, (CTFontGetSymbolicTraits(f) & kCTFontTraitColorGlyphs) != 0, cover != NULL, v == NULL ? "NULL" : CFBitVectorGetBitAtIndex(v, g[0]) ? "yes" : "no");
    measure([[NSString stringWithFormat: @"%s black", tag] UTF8String], f, g[0], nil);
    measure([[NSString stringWithFormat: @"%s red", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetRGBFillColor(c, 1, 0, 0, 1); });
    measure([[NSString stringWithFormat: @"%s fill-alpha-half", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetRGBFillColor(c, 1, 0, 0, 0.5); });
    measure([[NSString stringWithFormat: @"%s fill-alpha-zero", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetRGBFillColor(c, 1, 0, 0, 0); });
    measure([[NSString stringWithFormat: @"%s context-alpha-half", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetAlpha(c, 0.5); });
    measure([[NSString stringWithFormat: @"%s both-half", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetAlpha(c, 0.5); CGContextSetRGBFillColor(c, 1, 0, 0, 0.5); });
    CGTextDrawingMode modes[] = {kCGTextStroke, kCGTextFillStroke, kCGTextInvisible, kCGTextClip, kCGTextFillClip}; const char *names[] = {"stroke", "fillstroke", "invisible", "clip", "fillclip"};
    for (int i = 0; i < 5; i++) { CGTextDrawingMode m = modes[i]; measure([[NSString stringWithFormat: @"%s mode-%s", tag, names[i]] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetTextDrawingMode(c, m); }); }
    measure([[NSString stringWithFormat: @"%s sourcein-empty", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetBlendMode(c, kCGBlendModeSourceIn); });
    measure([[NSString stringWithFormat: @"%s scale2", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextScaleCTM(c, 1.5, 1.5); });
    measure([[NSString stringWithFormat: @"%s flipped-textmatrix", tag] UTF8String], f, g[0], ^(CGContextRef c) { CGContextSetTextMatrix(c, CGAffineTransformMakeScale(1, -1)); });
}
int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        UniChar smile[2] = {0xD83D, 0xDE00}, A[2] = {'A', 0};
        CTFontRef e = CTFontCreateWithName(CFSTR("AppleColorEmoji"), 40, NULL), h = CTFontCreateWithName(CFSTR("Helvetica"), 40, NULL);
        font("emoji", e, smile, 2); font("outline", h, A, 1);
        for (int s = 10; s <= 80; s *= 2) { CTFontRef k = CTFontCreateCopyWithAttributes(e, s, NULL, NULL); CGGlyph g[2]; CTFontGetGlyphsForCharacters(k, smile, g, 2); CGSize a; CTFontGetAdvancesForGlyphs(k, 0, g, &a, 1); CGRect r = CTFontGetBoundingRectsForGlyphs(k, 0, g, NULL, 1); printf("size %d adv %.3f bounds %.2f %.2f %.2f %.2f\n", s, a.width, r.origin.x, r.origin.y, r.size.width, r.size.height); }
        CTFontRef fb = CTFontCreateForString(h, CFSTR("\U0001F600"), CFRangeMake(0, 2)); NSString *n = CFBridgingRelease(CTFontCopyPostScriptName(fb)); printf("fallback %s\n", n.UTF8String);
        printf("done-emoji\n");
    }
    return 0;
}
