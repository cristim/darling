typedef const void *R; typedef unsigned long U; typedef struct { double w, h; } Size;
extern R CGColorSpaceCreateDeviceRGB(void); extern R CGBitmapContextCreate(void *, U, U, U, U, R, unsigned); extern R CGLayerCreateWithContext(R, Size, R);
extern R CGBitmapContextCreateImage(R); extern U CFGetTypeID(R), CGLayerGetTypeID(void), CGFontGetTypeID(void), CGColorSpaceGetTypeID(void), CGImageGetTypeID(void);
extern void CGImageRelease(R), CGLayerRelease(R), CGContextRelease(R), CGColorSpaceRelease(R);
#define NULL 0
#define CGColorSpaceRef R
#define CGContextRef R
#define CGLayerRef R
#define CGImageRef R
#define kCGImageAlphaPremultipliedLast 1
#define CGSizeMake(w, h) ((Size){w, h})
extern int printf(const char *, ...);
// CGLayerGetTypeID: a layer has a type of its own, as on macOS 26.7.3.

static int failures;

static void check(int ok, const char *name) {
    printf("%s %s\n", ok ? "PASS" : "FAIL", name);
    failures += !ok;
}

int main(void) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 8, 8, 8, 0, space, kCGImageAlphaPremultipliedLast);
    CGLayerRef layer = CGLayerCreateWithContext(context, CGSizeMake(4, 5), NULL);
    CGImageRef image = CGBitmapContextCreateImage(context);

    check(layer != NULL && CFGetTypeID(layer) == CGLayerGetTypeID(), "a layer has the type");
    check(image != NULL && CFGetTypeID(image) != CGLayerGetTypeID(), "an image does not");
    check(CGLayerGetTypeID() != CGFontGetTypeID() && CGLayerGetTypeID() != CGColorSpaceGetTypeID(), "it is a separate type");

    CGImageRelease(image);
    CGLayerRelease(layer);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    return failures != 0;
}
