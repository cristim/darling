#import <AppKit/AppKit.h>
#import <ImageIO/ImageIO.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#define T "I"
static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("%s: %s: exception = %s: %s\n", T, q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("%s: %s: exception = %s\n", T, q, Str(x_)); } \
    } while (0)

enum { kShort = 3, kLong = 4 };

static void put(NSMutableData *data, uint32_t value, int bytes)
{
    for (int i = 0; i < bytes; i++) {
        unsigned char byte = (value >> (8 * i)) & 0xff;
        [data appendBytes:&byte length:1];
    }
}

static void entry(NSMutableData *data, uint32_t tag, uint32_t type, uint32_t count, uint32_t value)
{
    put(data, tag, 2);
    put(data, type, 2);
    put(data, count, 4);
    put(data, value, 4);
}

// Little-endian TIFF of one-row RGB pages, page i is i + 1 pixels wide. A page whose bit is set in `bad` names an
// unknown compression; one whose bit is set in `nostrips` has no StripOffsets entry.
static NSData *pages(int count, unsigned bad, unsigned nostrips)
{
    enum { kBits = 8, kPixels = 14, kPixelBytes = 9 };
    NSMutableData *data = [NSMutableData data];
    uint32_t at = kPixels + kPixelBytes;

    put(data, 'I' | 'I' << 8, 2);
    put(data, 42, 2);
    put(data, at, 4);
    for (int i = 0; i < 3; i++)
        put(data, 8, 2);
    for (int i = 0; i < kPixelBytes; i++)
        put(data, 10 * (i + 1), 1);
    for (int i = 0; i < count; i++) {
        int strips = (nostrips & (1u << i)) == 0;
        uint32_t entries = strips ? 9 : 8;
        at += 2 + entries * 12 + 4;
        put(data, entries, 2);
        entry(data, 256, kLong, 1, i + 1);
        entry(data, 257, kLong, 1, 1);
        entry(data, 258, kShort, 3, kBits);
        entry(data, 259, kShort, 1, (bad & (1u << i)) ? 0x7777 : 1);
        entry(data, 262, kShort, 1, 2);
        if (strips)
            entry(data, 273, kLong, 1, kPixels);
        entry(data, 277, kShort, 1, 3);
        entry(data, 278, kLong, 1, 1);
        entry(data, 279, kLong, 1, (i + 1) * 3);
        put(data, i + 1 < count ? at : 0, 4);
    }
    return data;
}

// One 2x2 RGB page with the 12 pixel bytes at the end of the file, then `cut` bytes removed from the end.
static NSData *square(NSUInteger cut)
{
    static const unsigned char pixels[12] = {10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120};
    NSMutableData *data = [NSMutableData data];
    put(data, 'I' | 'I' << 8, 2);
    put(data, 42, 2);
    put(data, 14, 4);
    for (int i = 0; i < 3; i++)
        put(data, 8, 2);
    put(data, 9, 2);
    entry(data, 256, kLong, 1, 2);
    entry(data, 257, kLong, 1, 2);
    entry(data, 258, kShort, 3, 8);
    entry(data, 259, kShort, 1, 1);
    entry(data, 262, kShort, 1, 2);
    entry(data, 273, kLong, 1, 14 + 2 + 9 * 12 + 4);
    entry(data, 277, kShort, 1, 3);
    entry(data, 278, kLong, 1, 2);
    entry(data, 279, kLong, 1, 12);
    put(data, 0, 4);
    [data appendBytes:pixels length:12];
    [data setLength:[data length] - cut];
    return data;
}

static void reps(const char *q, NSData *data)
{
    STEP(q, {
        NSArray *a = [NSBitmapImageRep imageRepsWithData:data];
        NSMutableString *w = [NSMutableString string];
        for (NSImageRep *r in a)
            [w appendFormat:@" %ld", (long)[r pixelsWide]];
        printf("I: %s: rep count, widths = %lu,%s\n", q, (unsigned long)[a count], [w UTF8String]);
    });
}

static void source(const char *q, NSData *data, size_t extra)
{
    STEP(q, {
        CGImageSourceRef s = CGImageSourceCreateWithData((CFDataRef)data, NULL);
        if (s == NULL) {
            printf("I: %s: CGImageSource = NULL\n", q);
        } else {
            size_t count = CGImageSourceGetCount(s);
            printf("I: %s: source count, status = %zu %d\n", q, count, (int)CGImageSourceGetStatus(s));
            for (size_t i = 0; i < count + extra && i < 4; i++) {
                CGImageRef image = CGImageSourceCreateImageAtIndex(s, i, NULL);
                printf("I: %s: index %zu status, image, width = %d %d %zu\n", q, i,
                    (int)CGImageSourceGetStatusAtIndex(s, i), image != NULL,
                    image ? CGImageGetWidth(image) : (size_t)0);
                CGImageRelease(image);
            }
            CFRelease(s);
        }
    });
}

static void bytes(const char *q, NSData *data)
{
    STEP(q, {
        CGImageSourceRef s = CGImageSourceCreateWithData((CFDataRef)data, NULL);
        CGImageRef image = s ? CGImageSourceCreateImageAtIndex(s, 0, NULL) : NULL;
        printf("I: %s: image = %d\n", q, image != NULL);
        if (image != NULL) {
            size_t row = CGImageGetBytesPerRow(image);
            CFDataRef pixels = CGDataProviderCopyData(CGImageGetDataProvider(image));
            printf("I: %s: width, height, bits per pixel, bytes per row, alpha, length = %zu %zu %zu %zu %d %ld\n", q,
                CGImageGetWidth(image), CGImageGetHeight(image), CGImageGetBitsPerPixel(image), row,
                (int)CGImageGetAlphaInfo(image), pixels ? (long)CFDataGetLength(pixels) : -1L);
            if (pixels != NULL) {
                const unsigned char *p = CFDataGetBytePtr(pixels);
                size_t used = 2 * CGImageGetBitsPerPixel(image) / 8;
                for (size_t y = 0; y < 2; y++) {
                    printf("I: %s: row %zu bytes =", q, y);
                    for (size_t x = 0; x < used && y * row + x < (size_t)CFDataGetLength(pixels); x++)
                        printf(" %u", p[y * row + x]);
                    printf("\n");
                }
                CFRelease(pixels);
            }
            CGImageRelease(image);
        }
        if (s != NULL)
            CFRelease(s);
    });
}

static void both(const char *q, NSData *data, size_t extra)
{
    reps(q, data);
    source(q, data, extra);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    both("2 pages good", pages(2, 0, 0), 0);
    both("2 pages, page 0 damaged", pages(2, 1, 0), 0);
    both("2 pages, page 1 damaged", pages(2, 2, 0), 0);
    both("3 pages, page 0 damaged", pages(3, 1, 0), 0);
    both("3 pages, page 1 damaged", pages(3, 2, 0), 0);
    both("3 pages, page 2 damaged", pages(3, 4, 0), 0);
    both("page 1 without strips", pages(2, 0, 2), 1);
    printf("I: next = truncated strips\n");
    both("strip short by 6 of 12", square(6), 0);
    bytes("strip complete", square(0));
    bytes("strip short by 6 of 12", square(6));
    bytes("strip short by 6 of 12, again", square(6));
    bytes("strip short by 11 of 12", square(11));
    [pool drain];
    return 0;
}
