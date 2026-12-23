#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#define T "B"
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

static void rep(const char *q, CGBitmapInfo info)
{
    STEP(q, {
        static const unsigned char gray16[4] = {1, 2, 3, 4};
        CFDataRef data = CFDataCreate(NULL, gray16, 4);
        CGDataProviderRef provider = CGDataProviderCreateWithCFData(data);
        CGColorSpaceRef space = CGColorSpaceCreateDeviceGray();
        CGImageRef image = CGImageCreate(1, 1, 16, 32, 4, space, info, provider, NULL, false,
            kCGRenderingIntentDefault);
        printf("B: %s: CGImage made = %d\n", q, image != NULL);
        if (image != NULL) {
            NSBitmapImageRep *r = [[[NSBitmapImageRep alloc] initWithCGImage:image] autorelease];
            printf("B: %s: rep = %d, bitmapFormat = %lu\n", q, r != nil, (unsigned long)[r bitmapFormat]);
            printf("B: %s: bytesPerRow, bitsPerSample, samplesPerPixel, bitsPerPixel = %ld %ld %ld %ld\n", q,
                (long)[r bytesPerRow], (long)[r bitsPerSample], (long)[r samplesPerPixel], (long)[r bitsPerPixel]);
            const unsigned char *p = [r bitmapData];
            if (p != NULL)
                printf("B: %s: bytes = %u %u %u %u\n", q, p[0], p[1], p[2], p[3]);
            NSUInteger pixel[5] = {0, 0, 0, 0, 0};
            [r getPixel:pixel atX:0 y:0];
            printf("B: %s: getPixel = %lu %lu\n", q, (unsigned long)pixel[0], (unsigned long)pixel[1]);
            CGImageRelease(image);
        }
        CGColorSpaceRelease(space);
        CGDataProviderRelease(provider);
        CFRelease(data);
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    rep("premultiplied, default order", (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    rep("straight, default order", (CGBitmapInfo)kCGImageAlphaLast);
    rep("premultiplied, 16 big", (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder16Big);
    rep("straight, 16 big", (CGBitmapInfo)kCGImageAlphaLast | kCGBitmapByteOrder16Big);
    rep("premultiplied, 16 little", (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder16Little);
    rep("straight, 16 little", (CGBitmapInfo)kCGImageAlphaLast | kCGBitmapByteOrder16Little);
    [pool drain];
    return 0;
}
