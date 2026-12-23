#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphics.h>
static void box(const char *what, CGContextRef c) {
    CGRect b = CGContextGetClipBoundingBox(c), p = CGContextGetPathBoundingBox(c);
    printf("%s: %g %g %g %g null=%d infinite=%d\n", what, b.origin.x, b.origin.y, b.size.width, b.size.height, CGRectIsNull(b), CGRectIsInfinite(b));
}
static int count(NSData *d, const char *s) {
    int n = 0; NSData *k = [NSData dataWithBytes:s length:strlen(s)]; NSRange r = NSMakeRange(0, d.length), f;
    while ((f = [d rangeOfData:k options:0 range:r]).location != NSNotFound) { n++; r = NSMakeRange(NSMaxRange(f), d.length - NSMaxRange(f)); }
    return n;
}
static CGContextRef pdf(NSMutableData *d, const CGRect *m) {
    return CGPDFContextCreate(CGDataConsumerCreateWithCFData((__bridge CFMutableDataRef)d), m, NULL);
}
int main(void) { @autoreleasepool {
    CGRect m = CGRectMake(-10, -20, 200, 100);
    CGContextRef c = pdf([NSMutableData data], &m);
    box("before a page", c);
    CGPDFContextBeginPage(c, NULL); box("page", c);
    CGContextSaveGState(c); CGContextScaleCTM(c, 2, 4); box("scaled 2 4", c);
    CGContextRotateCTM(c, M_PI / 2); box("and rotated", c); CGContextRestoreGState(c);
    CGContextSaveGState(c); CGContextClipToRect(c, CGRectMake(100, 0, 1000, 1000)); box("clipped past the edge", c); CGContextRestoreGState(c);
    CGContextSaveGState(c); CGContextClipToRect(c, CGRectMake(1000, 1000, 5, 5)); box("clipped outside", c); CGContextRestoreGState(c);
    CGPDFContextEndPage(c); box("after a page", c);
    CGRect p = CGRectMake(1, 2, 30, 40);
    NSDictionary *info = @{(id)kCGPDFContextMediaBox: [NSData dataWithBytes:&p length:sizeof p]};
    CGPDFContextBeginPage(c, (__bridge CFDictionaryRef)info); box("page with its own media box", c); CGPDFContextEndPage(c);
    NSDictionary *crop = @{(id)kCGPDFContextCropBox: [NSData dataWithBytes:&p length:sizeof p]};
    CGPDFContextBeginPage(c, (__bridge CFDictionaryRef)crop); box("page with a crop box", c); CGPDFContextEndPage(c);
    CGRect neg = CGRectMake(50, 60, -50, -60);
    CGContextBeginPage(c, &neg); box("negative size", c); CGContextEndPage(c); CGPDFContextClose(c);
    c = pdf([NSMutableData data], NULL); CGPDFContextBeginPage(c, NULL); box("no media box", c); CGPDFContextEndPage(c); CGPDFContextClose(c);

    UInt8 px[4 * 4 * 4]; memset(px, 200, sizeof px);
    CGContextRef b = CGBitmapContextCreate(px, 4, 4, 8, 16, CGColorSpaceCreateDeviceRGB(), kCGImageAlphaNoneSkipLast);
    CGImageRef image = CGBitmapContextCreateImage(b);
    for (int k = 0; k < 3; k++) {
        NSMutableData *d = [NSMutableData data]; CGRect page = CGRectMake(0, 0, 100, 100); c = pdf(d, &page);
        CGPDFContextBeginPage(c, NULL);
        if (k == 1) CGContextDrawTiledImage(c, CGRectMake(0, 0, 10, 10), image);
        if (k == 2) CGContextDrawImage(c, CGRectMake(0, 0, 10, 10), image);
        CGPDFContextEndPage(c); CGPDFContextClose(c);
        printf("%s: bytes=%lu images=%d patterns=%d\n", (const char *[]){"empty", "tiled", "one image"}[k], (unsigned long)d.length, count(d, "/Subtype /Image"), count(d, "/PatternType"));
        CGPDFDocumentRef doc = CGPDFDocumentCreateWithProvider(CGDataProviderCreateWithCFData((__bridge CFDataRef)d));
        CGPDFContentStreamRef cs = CGPDFContentStreamCreateWithPage(CGPDFDocumentGetPage(doc, 1));
        CFArrayRef st = CGPDFContentStreamGetStreams(cs);
        CGPDFDataFormat f; NSData *t = (__bridge NSData *)CGPDFStreamCopyData((CGPDFStreamRef)CFArrayGetValueAtIndex(st, 0), &f);
        printf("  content bytes=%lu Do=%d\n", (unsigned long)t.length, count(t, " Do"));
    }
} return 0; }
