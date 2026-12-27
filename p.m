#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/ImageIO.h>
#include <stdio.h>
extern CGImageRef CGImageCreateByScaling(CGImageRef, size_t, size_t);
static void show(int n, CGColorSpaceRef cs, size_t bytes, CGImageAlphaInfo a) {
    static unsigned char px[48];
    for (int i = 0; i < 48; i++) px[i] = 255;
    CGDataProviderRef p = CGDataProviderCreateWithData(NULL, px, 12 * bytes, NULL);
    CGImageRef s = CGImageCreate(4, 3, 8, 8 * bytes, 4 * bytes, cs, (CGBitmapInfo)a, p, NULL, false, kCGRenderingIntentDefault);
    CGImageRef r = CGImageCreateByScaling(s, 8, 6);
    if (!r) { printf("%d null\n", n); return; }
    printf("%d model %d bpc %zu bpp %zu alpha %u\n", n, (int)CGColorSpaceGetModel(CGImageGetColorSpace(r)),
           CGImageGetBitsPerComponent(r), CGImageGetBitsPerPixel(r), (unsigned)CGImageGetAlphaInfo(r));
}
int main(void) {
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(), gray = CGColorSpaceCreateDeviceGray();
    show(0, rgb, 4, kCGImageAlphaNoneSkipLast);
    show(1, gray, 1, kCGImageAlphaNone);
    show(2, rgb, 3, kCGImageAlphaNone);
    CGImageRef z = CGImageCreateByScaling(NULL, 1, 1);
    printf("null-null %d\n", z == NULL);
    return 0;
}
