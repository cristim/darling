// Which images does CGImageCreate make from data that is empty or ends early? Public API only.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>

static const uint8_t zeros[64];

static void run(const char *name, size_t width, size_t height, size_t bits, size_t bitsPerPixel, size_t rowBytes,
                CGColorSpaceRef space, uint32_t info, size_t length) {
    CFDataRef data = CFDataCreate(NULL, zeros, length);
    CGDataProviderRef provider = CGDataProviderCreateWithCFData(data);
    CGImageRef image = CGImageCreate(width, height, bits, bitsPerPixel, rowBytes, space, info, provider, NULL, false,
                                     kCGRenderingIntentDefault);
    CGImageRef mask = NULL;
    if (bitsPerPixel <= 8)
        mask = CGImageMaskCreate(width, height, bits, bitsPerPixel, rowBytes, provider, NULL, false);
    printf("%s length %zu: image %s", name, length, image ? "made" : "NULL");
    if (bitsPerPixel <= 8)
        printf(" mask %s", mask ? "made" : "NULL");
    printf("\n");
    CGImageRelease(image);
    CGImageRelease(mask);
    CGDataProviderRelease(provider);
    CFRelease(data);
}

int main(void) {
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(), gray = CGColorSpaceCreateDeviceGray();
    size_t lengths[] = {0, 1, 15, 16, 48, 63, 64};
    for (int i = 0; i < 7; i++)
        run("rgba 4x4", 4, 4, 8, 32, 16, rgb, kCGImageAlphaPremultipliedLast, lengths[i]);
    // 8x4 pixels; all rows, the last one missing, none
    for (size_t bits = 1; bits <= 8; bits *= 2) {
        size_t row = bits;
        printf("bits %zu\n", bits);
        run("gray 8x4", 8, 4, bits, bits, row, gray, kCGImageAlphaNone, row * 4);
        run("gray 8x4", 8, 4, bits, bits, row, gray, kCGImageAlphaNone, row * 3);
        run("gray 8x4", 8, 4, bits, bits, row, gray, kCGImageAlphaNone, 0);
    }
    return 0;
}
