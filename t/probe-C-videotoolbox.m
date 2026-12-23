#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreVideo/CoreVideo.h>
#import <VideoToolbox/VideoToolbox.h>
#import <VideoToolbox/VTUtilities.h>
#include <stdio.h>
#include <string.h>
#define T "C"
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

static void convert(const char *q, OSType format, BOOL surface)
{
    STEP(q, {
        CVPixelBufferRef buffer = NULL;
        NSDictionary *attributes = surface ? [NSDictionary dictionaryWithObject:[NSDictionary dictionary]
            forKey:(NSString *)kCVPixelBufferIOSurfacePropertiesKey] : nil;
        CVReturn made = CVPixelBufferCreate(NULL, 4, 4, format, (CFDictionaryRef)attributes, &buffer);
        printf("C: %s: CVPixelBufferCreate = %d\n", q, (int)made);
        if (buffer != NULL) {
            CVPixelBufferLockBaseAddress(buffer, 0);
            memset(CVPixelBufferGetBaseAddress(buffer), 0x80,
                CVPixelBufferGetBytesPerRow(buffer) * CVPixelBufferGetHeight(buffer));
            CVPixelBufferUnlockBaseAddress(buffer, 0);
            CGImageRef image = NULL;
            printf("C: %s: calling VTCreateCGImageFromCVPixelBuffer = now\n", q);
            OSStatus status = VTCreateCGImageFromCVPixelBuffer(buffer, NULL, &image);
            printf("C: %s: OSStatus, image = %d %d\n", q, (int)status, image != NULL);
            if (image != NULL) {
                printf("C: %s: bits per component, bits per pixel, bitmap info = %zu %zu 0x%x\n", q,
                    CGImageGetBitsPerComponent(image), CGImageGetBitsPerPixel(image),
                    (unsigned)CGImageGetBitmapInfo(image));
                CGImageRelease(image);
            }
            CVPixelBufferRelease(buffer);
        }
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    convert("32ARGB", kCVPixelFormatType_32ARGB, NO);
    convert("32BGRA", kCVPixelFormatType_32BGRA, NO);
    convert("24RGB", kCVPixelFormatType_24RGB, NO);
    convert("32ARGB, IOSurface", kCVPixelFormatType_32ARGB, YES);
    convert("32BGRA, IOSurface", kCVPixelFormatType_32BGRA, YES);
    convert("24RGB, IOSurface", kCVPixelFormatType_24RGB, YES);
    [pool drain];
    return 0;
}
