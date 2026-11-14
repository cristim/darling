#include <ImageIO/ImageIO.h>
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>

// kCGImageDestinationImageMaxPixelSize. Every expectation pins a GUESS (not in the public documentation available here, not
// observed on a Mac): the key is read from the per-image properties of CGImageDestinationAddImage and AddImageFromSource,
// it caps the longer side in pixels with the aspect ratio kept, an image within the limit is added unchanged, and a value
// that is not a number of at least 1 is ignored. Each message says GUESS.
#define EXPECT(cond, msg) do { if (!(cond)) { printf("FAIL: GUESS: %s\n", msg); failures++; } } while (0)
static int failures;

// A 40x20 RGBA PNG made for this test: the left half is red, the right half is blue.
static const unsigned char png[] = {
    0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x28, 0x00, 0x00, 0x00, 0x14, 0x08, 0x06, 0x00, 0x00, 0x00, 0xff, 0x46, 0x7f,
    0xbb, 0x00, 0x00, 0x00, 0x2c, 0x49, 0x44, 0x41, 0x54, 0x78, 0xda, 0xed, 0xce, 0xb1, 0x0d, 0x00,
    0x00, 0x0c, 0xc2, 0x30, 0xfe, 0x7f, 0x9a, 0x3e, 0xc1, 0x54, 0x79, 0xc8, 0x1a, 0x39, 0x4d, 0xba,
    0x6c, 0xbc, 0x6b, 0x00, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x3f, 0x03,
    0x0f, 0x6c, 0x6e, 0x3a, 0x1b, 0x4a, 0xb4, 0x79, 0x4a, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4e,
    0x44, 0xae, 0x42, 0x60, 0x82};

// The red and blue channels of the pixel at (x, y) of an image, drawn into an RGBA bitmap of its own size.
static int channels(CGImageRef image, size_t x, size_t y, unsigned char *red, unsigned char *blue) {
    size_t width = CGImageGetWidth(image), height = CGImageGetHeight(image);
    unsigned char pixels[64 * 64 * 4] = {0};
    if (width > 64 || height > 64) return 0;
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(pixels, width, height, 8, width * 4, space, kCGImageAlphaPremultipliedLast);
    CGContextDrawImage(context, CGRectMake(0, 0, width, height), image);
    *red = pixels[(y * width + x) * 4];
    *blue = pixels[(y * width + x) * 4 + 2];
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    return 1;
}


static CFDictionaryRef limitDictionary(CFTypeRef value) {
    CFMutableDictionaryRef dictionary = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    if (value) CFDictionarySetValue(dictionary, kCGImageDestinationImageMaxPixelSize, value);
    return dictionary;
}

static CFDictionaryRef intLimit(int limit) {
    CFNumberRef number = CFNumberCreate(NULL, kCFNumberIntType, &limit);
    CFDictionaryRef dictionary = limitDictionary(number);
    CFRelease(number);
    return dictionary;
}

// Encodes either `image` (AddImage) or image 0 of `source` (AddImageFromSource) into a PNG with `properties` as the per-image
// properties and `destinationOptions` as the destination's, and reads the PNG back.
static CGImageRef roundTrip(CGImageRef image, CGImageSourceRef source, CFDictionaryRef properties, CFDictionaryRef destinationOptions) {
    CFMutableDataRef encoded = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef destination = CGImageDestinationCreateWithData(encoded, CFSTR("public.png"), 1, destinationOptions);
    if (image) CGImageDestinationAddImage(destination, image, properties);
    else CGImageDestinationAddImageFromSource(destination, source, 0, properties);
    CGImageRef back = NULL;
    if (CGImageDestinationFinalize(destination)) {
        CGImageSourceRef again = CGImageSourceCreateWithData(encoded, NULL);
        back = again ? CGImageSourceCreateImageAtIndex(again, 0, NULL) : NULL;
    }
    CFRelease(destination);
    return back;
}

#define SIZE_IS(image, w, h) ((image) != NULL && CGImageGetWidth(image) == (w) && CGImageGetHeight(image) == (h))

int main(void) {
    CFDataRef data = CFDataCreate(NULL, png, sizeof png);
    CGImageSourceRef source = CGImageSourceCreateWithData(data, NULL);
    CGImageRef image = source ? CGImageSourceCreateImageAtIndex(source, 0, NULL) : NULL;
    if (image == NULL) { printf("FAIL: the PNG opens\n"); return 1; }

    CGImageRef back = roundTrip(image, NULL, intLimit(10), NULL);
    EXPECT(SIZE_IS(back, 10, 5), "AddImage with a limit of 10 writes the 40x20 image as 10x5 (aspect kept)");
    unsigned char red, blue;
    EXPECT(back && channels(back, 1, 2, &red, &blue) && red > 200 && blue < 50, "the left of the limited image is red");
    EXPECT(back && channels(back, 8, 2, &red, &blue) && red < 50 && blue > 200, "the right of the limited image is blue");

    back = roundTrip(NULL, source, intLimit(20), NULL);
    EXPECT(SIZE_IS(back, 20, 10), "AddImageFromSource with a limit of 20 writes 20x10");

    back = roundTrip(image, NULL, NULL, NULL);
    EXPECT(SIZE_IS(back, 40, 20), "without the key the image keeps its size");
    back = roundTrip(image, NULL, intLimit(100), NULL);
    EXPECT(SIZE_IS(back, 40, 20), "a limit above the image's size adds it unchanged");
    back = roundTrip(image, NULL, intLimit(40), NULL);
    EXPECT(SIZE_IS(back, 40, 20), "a limit equal to the longer side adds it unchanged");
    back = roundTrip(image, NULL, intLimit(1), NULL);
    EXPECT(SIZE_IS(back, 1, 1), "the smaller side never drops below one pixel");

    // A tall image: the height alone exceeds the limit. Rounding keeps the larger side at the limit: 40x20 at 7 is 7x4 (3.5 rounds up).
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 20, 40, 8, 0, space, kCGImageAlphaPremultipliedLast);
    CGContextDrawImage(context, CGRectMake(0, 0, 20, 40), image);
    CGImageRef tall = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    EXPECT(SIZE_IS(roundTrip(tall, NULL, intLimit(30), NULL), 15, 30), "a 20x40 image with a limit of 30 is written as 15x30 (the height is the longer side)");
    EXPECT(SIZE_IS(roundTrip(tall, NULL, intLimit(40), NULL), 20, 40), "a 20x40 image with a limit of 40 is unchanged");
    EXPECT(SIZE_IS(roundTrip(image, NULL, intLimit(7), NULL), 7, 4), "40x20 at a limit of 7 is 7x4: the shorter side rounds to nearest");

    EXPECT(SIZE_IS(roundTrip(tall, NULL, intLimit(7), NULL), 4, 7), "20x40 at a limit of 7 is 4x7: the shorter side rounds to nearest");
    CGColorSpaceRef rowSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef rowContext = CGBitmapContextCreate(NULL, 40, 1, 8, 0, rowSpace, kCGImageAlphaPremultipliedLast);
    CGImageRef row = CGBitmapContextCreateImage(rowContext);
    CGContextRelease(rowContext);
    CGColorSpaceRelease(rowSpace);
    EXPECT(SIZE_IS(roundTrip(row, NULL, intLimit(10), NULL), 10, 1), "a 40x1 image at a limit of 10 is 10x1: the shorter side never drops below one pixel");

    // One image is added once: a TIFF destination holds exactly one image afterwards.
    CFMutableDataRef tiff = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef tiffDestination = CGImageDestinationCreateWithData(tiff, CFSTR("public.tiff"), 1, NULL);
    CGImageDestinationAddImage(tiffDestination, image, intLimit(10));
    EXPECT(CGImageDestinationFinalize(tiffDestination), "a TIFF destination finalizes");
    CGImageSourceRef tiffSource = CGImageSourceCreateWithData(tiff, NULL);
    EXPECT(tiffSource != NULL && CGImageSourceGetCount(tiffSource) == 1, "a limited image is added once, not twice");

    double real = 10.0;
    CFNumberRef number = CFNumberCreate(NULL, kCFNumberDoubleType, &real);
    back = roundTrip(image, NULL, limitDictionary(number), NULL);
    EXPECT(SIZE_IS(back, 10, 5), "a floating point limit counts");
    EXPECT(SIZE_IS(roundTrip(image, NULL, intLimit(0), NULL), 40, 20), "a limit of 0 is ignored");
    EXPECT(SIZE_IS(roundTrip(image, NULL, intLimit(-5), NULL), 40, 20), "a negative limit is ignored");
    EXPECT(SIZE_IS(roundTrip(image, NULL, limitDictionary(CFSTR("10")), NULL), 40, 20), "a limit that is not a number is ignored");

    // Read from the per-image properties, not from the options of the destination.
    EXPECT(SIZE_IS(roundTrip(image, NULL, NULL, intLimit(10)), 40, 20), "the key in the destination's options (not the per-image properties) has no effect");

    if (failures == 0) printf("PASS: GUESS: kCGImageDestinationImageMaxPixelSize limits the added image\n");
    return failures ? 1 : 0;
}
