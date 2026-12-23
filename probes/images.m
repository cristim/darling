#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <ImageIO/ImageIO.h>
// 6x4 gray, 8 bits, 8 bytes a row: which data lengths give an image, and what a wide mask paints where rows are missing
int main(void) { @autoreleasepool {
    CGColorSpaceRef gray = CGColorSpaceCreateDeviceGray(), rgb = CGColorSpaceCreateDeviceRGB();
    for (int length = 32; length >= 16; length--) {
        NSMutableData *d = [NSMutableData dataWithLength: length];
        CGDataProviderRef p = CGDataProviderCreateWithCFData((CFDataRef) d);
        CGImageRef i = CGImageCreate(6, 4, 8, 8, 8, gray, 0, p, NULL, false, kCGRenderingIntentDefault);
        CGImageRef m = CGImageMaskCreate(6, 4, 8, 8, 8, p, NULL, false);
        printf("length %d: image %s mask %s\n", length, i ? "made" : "NULL", m ? "made" : "NULL");
    }
    int bits[] = {1, 2, 4, 8, 16, 32};
    for (int b = 0; b < 6; b++) {
        size_t row = 8 * bits[b] / 8;
        NSMutableData *d = [NSMutableData dataWithLength: row * 2]; // zeros: painted
        CGDataProviderRef p = CGDataProviderCreateWithCFData((CFDataRef) d);
        CGImageRef m = CGImageMaskCreate(8, 4, bits[b], bits[b], row, p, NULL, false);
        uint8_t out[4 * 8 * 4] = {0};
        CGContextRef c = CGBitmapContextCreate(out, 8, 4, 8, 32, rgb, kCGImageAlphaPremultipliedLast);
        CGContextSetRGBFillColor(c, 1, 0, 0, 1);
        if (m) CGContextDrawImage(c, CGRectMake(0, 0, 8, 4), m);
        printf("mask %d bits: %s alpha of rows %d %d %d %d\n", bits[b], m ? "made" : "NULL", out[3], out[35], out[67], out[99]);
    }
    for (NSString *type in @[@"public.png", @"public.tiff", @"com.microsoft.bmp", @"com.compuserve.gif", @"public.jpeg", @"public.jpeg-2000", @"public.heic", @"x.unknown"]) {
        for (int nullImage = 0; nullImage < 2; nullImage++) {
            NSMutableData *d = [NSMutableData data];
            CGImageDestinationRef dest = CGImageDestinationCreateWithData((CFMutableDataRef) d, (CFStringRef) type, 1, NULL);
            printf("%s: destination %s", type.UTF8String, dest ? "made" : "NULL"); fflush(stdout);
            if (dest) {
                if (nullImage) CGImageDestinationAddImage(dest, NULL, NULL);
                printf(", %s: Finalize %d, %lu bytes", nullImage ? "NULL image" : "no image", CGImageDestinationFinalize(dest), (unsigned long) d.length);
            }
            printf("\n");
        }
    }
} return 0; }
