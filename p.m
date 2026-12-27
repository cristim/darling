// Black-box: what a masked image looks like after CGImageCreateByScaling. Numbers only.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <string.h>
extern CGImageRef CGImageCreateByScaling(CGImageRef, size_t, size_t);
static void show(const char *n, CGImageRef i, CGColorSpaceRef rgb) {
    if (!i) { printf("%s NULL\n", n); return; }
    static unsigned char d[8 * 6 * 4]; memset(d, 0, sizeof d);
    CGContextRef c = CGBitmapContextCreate(d, 8, 6, 8, 32, rgb, kCGImageAlphaPremultipliedLast);
    CGContextDrawImage(c, CGRectMake(0, 0, 8, 6), i);
    printf("%s %zux%zu alpha %d bpp %zu mask %d row:", n, CGImageGetWidth(i), CGImageGetHeight(i), CGImageGetAlphaInfo(i), CGImageGetBitsPerPixel(i), CGImageGetMask(i) != NULL);
    for (int x = 0; x < 8; x++) printf(" %d/%d", d[x * 4], d[x * 4 + 3]);
    printf("\n"); CGContextRelease(c);
}
int main(void) {
    static unsigned char w[48], m[12]; memset(w, 255, sizeof w);
    for (int i = 0; i < 12; i++) m[i] = i % 4 < 2 ? 0 : 255;
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(), gray = CGColorSpaceCreateDeviceGray();
    CGDataProviderRef p = CGDataProviderCreateWithData(NULL, w, 48, NULL), q = CGDataProviderCreateWithData(NULL, m, 12, NULL);
    CGImageRef i = CGImageCreate(4, 3, 8, 32, 16, rgb, kCGImageAlphaNoneSkipLast, p, NULL, false, 0);
    CGImageRef g = CGImageCreate(4, 3, 8, 8, 4, gray, kCGImageAlphaNone, q, NULL, false, 0);
    CGImageRef k = CGImageMaskCreate(4, 3, 8, 8, 4, q, NULL, false);
    CGImageRef a = CGImageCreateWithMask(i, g), b = CGImageCreateWithMask(i, k);
    show("plain", i, rgb); show("gray-mask", a, rgb); show("gray-mask scaled", CGImageCreateByScaling(a, 8, 6), rgb);
    show("gray-mask same size", CGImageCreateByScaling(a, 4, 3), rgb);
    show("image-mask", b, rgb); show("image-mask scaled", CGImageCreateByScaling(b, 8, 6), rgb);
    return 0;
}
