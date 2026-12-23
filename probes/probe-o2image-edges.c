// Black-box probe of public CoreGraphics API: what CGImageCreate does with a
// short row or a zero size, and what drawing shows for data that ends early.
// Build: clang probe-o2image-edges.c -framework CoreGraphics -o probe
// Not compiled or run yet.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <stdlib.h>

static CGImageRef make(size_t w, size_t h, size_t bpr, size_t length, int mask) {
    static uint8_t pixels[4096]; // filled with one known value
    for (size_t i = 0; i < sizeof(pixels); i++)
        pixels[i] = 0x80;
    CGDataProviderRef provider = CGDataProviderCreateWithData(NULL, pixels, length, NULL);
    CGImageRef image;
    if (mask) {
        image = CGImageMaskCreate(w, h, 8, 8, bpr, provider, NULL, false);
    } else {
        CGColorSpaceRef gray = CGColorSpaceCreateDeviceGray();
        image = CGImageCreate(w, h, 8, 8, bpr, gray, kCGImageAlphaNone, provider, NULL, false,
                              kCGRenderingIntentDefault);
        CGColorSpaceRelease(gray);
    }
    CGDataProviderRelease(provider);
    return image;
}

// Fill red, draw a 4x4 image whose data holds only its first two rows, print
// the four pixels of the first column from the top.
static void draw(const char *name, int mask) {
    uint8_t out[4 * 4 * 4] = {0};
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(out, 4, 4, 8, 16, rgb, kCGImageAlphaPremultipliedLast);
    CGContextSetRGBFillColor(context, 1, 0, 0, 1);
    CGImageRef image = make(4, 4, 4, 8, mask);
    printf("%s: image %s\n", name, image ? "made" : "NULL");
    if (image) {
        CGContextSetInterpolationQuality(context, kCGInterpolationNone);
        CGContextDrawImage(context, CGRectMake(0, 0, 4, 4), image);
        for (int y = 0; y < 4; y++)
            printf("%s row %d: %d %d %d %d\n", name, y, out[y * 16], out[y * 16 + 1], out[y * 16 + 2], out[y * 16 + 3]);
    }
    CGImageRelease(image);
    CGContextRelease(context);
    CGColorSpaceRelease(rgb);
}

int main(void) {
    static const struct {
        const char *name;
        size_t w, h, bpr;
    } cases[] = {{"exact row", 16, 4, 16}, {"short row", 16, 4, 4},  {"row one short", 16, 4, 15},
                 {"zero width", 0, 4, 4},  {"zero height", 16, 0, 16}, {"zero both", 0, 0, 0}};
    for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++)
        for (int mask = 0; mask < 2; mask++) {
            CGImageRef image = make(cases[i].w, cases[i].h, cases[i].bpr, 64, mask);
            printf("%s %s: %s\n", mask ? "mask" : "image", cases[i].name, image ? "made" : "NULL");
            CGImageRelease(image);
        }
    draw("truncated image", 0);
    draw("truncated mask", 1);
    return 0;
}
