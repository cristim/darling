// Black-box probe for a real Mac, public API only: blend mode values and CGImageDestination results.
// Build and run (one line):
//   clang -fobjc-arc -framework Foundation -framework CoreGraphics -framework ImageIO probe-blend-destination.m -o probe && ./probe
// Pixels are 8 bit premultiplied RGBA in a device RGB bitmap, so no colour conversion happens.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <ImageIO/ImageIO.h>
#include <stdio.h>

static void blend(const char *label, CGBlendMode mode, const CGFloat *backdrop, const CGFloat *source) {
    unsigned char pixel[4] = {0};
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(pixel, 1, 1, 8, 4, space, (uint32_t) kCGImageAlphaPremultipliedLast);
    CGContextSetRGBFillColor(context, backdrop[0], backdrop[1], backdrop[2], 1);
    CGContextFillRect(context, CGRectMake(0, 0, 1, 1));
    CGContextSetBlendMode(context, mode);
    CGContextSetRGBFillColor(context, source[0], source[1], source[2], 1);
    CGContextFillRect(context, CGRectMake(0, 0, 1, 1));
    printf("%s: %d %d %d %d\n", label, pixel[0], pixel[1], pixel[2], pixel[3]);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
}

static CGImageRef createImage(void) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 4, 4, 8, 0, space, (uint32_t) kCGImageAlphaPremultipliedLast);
    CGContextSetRGBFillColor(context, 1, 0, 0, 1);
    CGContextFillRect(context, CGRectMake(0, 0, 4, 4));
    CGImageRef image = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    return image;
}

// Creates a destination of `type` for `declared` images, adds `added`, and finalizes twice.
static void destination(const char *label, CFStringRef type, size_t declared, size_t added) {
    CFMutableDataRef data = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef dest = CGImageDestinationCreateWithData(data, type, declared, NULL);
    printf("%s create: %s\n", label, dest ? "destination" : "NULL");
    if (dest) {
        CGImageRef image = createImage();
        for (size_t i = 0; i < added; i++)
            CGImageDestinationAddImage(dest, image, NULL);
        printf("%s finalize: %d\n", label, (int) CGImageDestinationFinalize(dest));
        printf("%s bytes: %ld\n", label, (long) CFDataGetLength(data));
        fflush(stdout);
        printf("%s second finalize: %d\n", label, (int) CGImageDestinationFinalize(dest));
        printf("%s bytes after second finalize: %ld\n", label, (long) CFDataGetLength(data));
        CGImageRelease(image);
        CFRelease(dest);
    }
    CFRelease(data);
}

int main(void) {
    setvbuf(stdout, NULL, _IOLBF, 0);
    const CGFloat black[] = {0, 0, 0}, white[] = {1, 1, 1};
    const CGFloat backdrop[] = {0.6, 0.4, 0.2}, source[] = {0.2, 0.5, 0.8};

    // The two corners where W3C Compositing and the PDF Reference 1.7 differ.
    blend("ColorDodge backdrop 0 source 1 (W3C 0, PDF 1.7 255)", kCGBlendModeColorDodge, black, white);
    blend("ColorBurn backdrop 1 source 0 (W3C 255, PDF 1.7 0)", kCGBlendModeColorBurn, white, black);

    blend("backdrop alone", kCGBlendModeNormal, backdrop, backdrop);
    blend("source alone", kCGBlendModeNormal, source, source);
    blend("Overlay", kCGBlendModeOverlay, backdrop, source);
    blend("ColorDodge", kCGBlendModeColorDodge, backdrop, source);
    blend("ColorBurn", kCGBlendModeColorBurn, backdrop, source);
    blend("Hue", kCGBlendModeHue, backdrop, source);
    blend("Saturation", kCGBlendModeSaturation, backdrop, source);
    blend("Color", kCGBlendModeColor, backdrop, source);
    blend("Luminosity", kCGBlendModeLuminosity, backdrop, source);

    destination("unknown type", CFSTR("org.example.unknown"), 1, 1);
    destination("public.jpeg-2000", CFSTR("public.jpeg-2000"), 1, 1);
    destination("public.png", CFSTR("public.png"), 1, 1);
    // Fewer images than declared.
    destination("public.tiff declared 2 added 1", CFSTR("public.tiff"), 2, 1);
    destination("public.png declared 1 added 0", CFSTR("public.png"), 1, 0);
    return 0;
}
