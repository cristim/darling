// CFLAGS: -DDARLING=1 -framework ImageIO -framework CoreFoundation -framework CoreGraphics
// CGImageSourceGetTypeID and CGImageSourceRemoveCacheAtIndex, on an ASTC source (whose decoded
// image Darling caches), a PNG source and an incremental source. A Mac build leaves out DARLING;
// the checks under it are about what Darling chooses to do.
//   clang -DDARLING=1 -framework ImageIO -framework CoreFoundation -framework CoreGraphics tests/imageio-source-cache.c
// Exits non-zero on failure.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/ImageIO.h>
#include <stdint.h>
#include <stdio.h>

static int failures;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); failures++; } } while (0)

// An .astc file of one 4x4 block: the header, then a void-extent block of opaque red.
static const uint8_t astc[32] = {
    0x13, 0xAB, 0xA1, 0x5C, 4, 4, 1, 4, 0, 0, 4, 0, 0, 1, 0, 0,
    0xFC, 0xFD, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0, 0, 0, 0, 0xFF, 0xFF,
};

static CFDataRef createPNG(void) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 4, 4, 8, 16, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    CGImageRef image = CGBitmapContextCreateImage(context);
    CGContextRelease(context);
    CFMutableDataRef data = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef destination = CGImageDestinationCreateWithData(data, CFSTR("public.png"), 1, NULL);
    CGImageDestinationAddImage(destination, image, NULL);
    CHECK(CGImageDestinationFinalize(destination));
    CFRelease(destination);
    CGImageRelease(image);
    return data;
}

// After the cache is removed the source still gives the same image and its properties.
static void checkRemoveCache(CGImageSourceRef source) {
    CGImageRef before = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CHECK(before != NULL);
    CGImageSourceRemoveCacheAtIndex(source, 0);
    CGImageRef after = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CHECK(after != NULL);
    if (before != NULL && after != NULL) {
        CHECK(CGImageGetWidth(after) == 4 && CGImageGetHeight(after) == 4);
        CFDataRef a = CGDataProviderCopyData(CGImageGetDataProvider(before));
        CFDataRef b = CGDataProviderCopyData(CGImageGetDataProvider(after));
        CHECK(a != NULL && b != NULL && CFEqual(a, b));
        if (a != NULL)
            CFRelease(a);
        if (b != NULL)
            CFRelease(b);
    }
    CFDictionaryRef properties = CGImageSourceCopyPropertiesAtIndex(source, 0, NULL);
    CHECK(properties != NULL);
    if (properties != NULL)
        CFRelease(properties);
    CGImageRelease(before);
    CGImageRelease(after);
}

static void checkSource(CGImageSourceRef source) {
    CHECK(source != NULL);
    if (source == NULL)
        return;
    CHECK(CFGetTypeID(source) == CGImageSourceGetTypeID());
    checkRemoveCache(source);
#ifdef DARLING
    CGImageSourceRemoveCacheAtIndex(source, 100);
    CHECK(CGImageSourceGetCount(source) == 1);
#endif
}

#ifdef DARLING
// For an ASTC source: the decoded image is kept until the cache is removed. The first image is
// still held when the second is made, so a second decode cannot reuse its address.
static void checkDecodedAgain(CGImageSourceRef source) {
    if (source == NULL)
        return;
    CGImageRef first = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CGImageRef again = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CHECK(first != NULL && first == again);
    CGImageSourceRemoveCacheAtIndex(source, 0);
    CGImageRef decodedAgain = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CHECK(decodedAgain != NULL && decodedAgain != first);
    CGImageRelease(first);
    CGImageRelease(again);
    CGImageRelease(decodedAgain);
}
#endif

int main(void) {
    CHECK(CGImageSourceGetTypeID() != CFDataGetTypeID());
    CHECK(CGImageSourceGetTypeID() != CGImageGetTypeID());

    CFDataRef astcData = CFDataCreate(NULL, astc, sizeof astc);
    CFDataRef pngData = createPNG();

    CGImageSourceRef source = CGImageSourceCreateWithData(astcData, NULL);
    checkSource(source);
#ifdef DARLING
    checkDecodedAgain(source);
    CGImageSourceRemoveCacheAtIndex(NULL, 0);
#endif
    if (source != NULL)
        CFRelease(source);

    source = CGImageSourceCreateWithData(pngData, NULL);
    checkSource(source);
    if (source != NULL)
        CFRelease(source);

    source = CGImageSourceCreateIncremental(NULL);
    CHECK(source != NULL);
    if (source != NULL) {
        CGImageSourceUpdateData(source, astcData, true);
        checkSource(source);
#ifdef DARLING
        checkDecodedAgain(source);
#endif
        CFRelease(source);
    }

    CFRelease(astcData);
    CFRelease(pngData);
    if (failures == 0)
        printf("PASS\n");
    return failures != 0;
}
