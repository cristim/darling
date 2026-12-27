// CGDisplayList is not documented; the expectations were observed on macOS 26. The functions
// are loaded by name.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

typedef const void *Ref;
// macOS takes more arguments than the rectangle; zeros do for them.
static Ref (*Create)(CGRect, void *, void *, void *, void *);
static CGContextRef (*ContextCreate)(Ref, void *, void *);
static void (*DrawInContext)(Ref, CGContextRef, void *, void *);
static void (*Release)(Ref);
static void (*SetBoundingBox)(Ref, CGRect);

static int failures;
#define CHECK(condition) \
    do { \
        if (!(condition)) { \
            fprintf(stderr, "line %d: %s\n", __LINE__, #condition); \
            failures++; \
        } \
    } while (0)

static unsigned char pixels[100 * 100 * 4];

static CGContextRef bitmap(void) {
    memset(pixels, 0, sizeof(pixels));
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(pixels, 100, 100, 8, 400, space,
        (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    return context;
}

static BOOL painted(int x, int y) {
    return pixels[(99 - y) * 400 + x * 4 + 3] != 0;
}

static int paintedCount(void) {
    int count = 0;
    for (int i = 3; i < (int)sizeof(pixels); i += 4)
        count += pixels[i] != 0;
    return count;
}

static void play(Ref list) {
    CGContextRef target = bitmap();
    DrawInContext(list, target, NULL, NULL);
    CGContextRelease(target);
}

static void draw(Ref list, const char *tag) {
    CGContextRef target = bitmap();
    DrawInContext(list, target, NULL, NULL);
    CGContextRelease(target);
    printf("%s n=%d a=%d b=%d c=%d\n", tag, paintedCount(), painted(5, 5), painted(45, 45), painted(85, 85));
}
static Ref three(void) {
    Ref list = Create(CGRectMake(0, 0, 100, 100), NULL, NULL, NULL, NULL);
    CGContextRef c = ContextCreate(list, NULL, NULL);
    CGContextFillRect(c, CGRectMake(0, 0, 10, 10));
    CGContextFillRect(c, CGRectMake(40, 40, 10, 10));
    CGContextFillRect(c, CGRectMake(80, 80, 10, 10));
    CGContextRelease(c);
    return list;
}
int main(void) {
    Create = dlsym(RTLD_DEFAULT, "CGDisplayListCreateWithRect");
    ContextCreate = dlsym(RTLD_DEFAULT, "CGDisplayListContextCreate");
    DrawInContext = dlsym(RTLD_DEFAULT, "CGDisplayListDrawInContext");
    SetBoundingBox = dlsym(RTLD_DEFAULT, "CGDisplayListSetBoundingBox");
    CGRect boxes[] = {CGRectMake(0, 0, 100, 100), CGRectMake(40, 40, 1, 1), CGRectMake(45, 45, 50, 50), CGRectMake(20, 20, 5, 5), CGRectZero, CGRectMake(200, 200, 5, 5)};
    for (int i = 0; i < 6; i++) {
        Ref list = three();
        SetBoundingBox(list, boxes[i]);
        char tag[32]; snprintf(tag, sizeof tag, "before first play, box %d", i); draw(list, tag);
    }
    Ref list = three();
    draw(list, "played");
    SetBoundingBox(list, CGRectMake(40, 40, 1, 1));
    draw(list, "then box");
    return 0;
}
