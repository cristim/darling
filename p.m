#import <Cocoa/Cocoa.h>
#import <ImageIO/ImageIO.h>
#import <AVKit/AVKit.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <unistd.h>
#include <sys/wait.h>

static void *sym(const char *n) { return dlsym(RTLD_DEFAULT, n); }
static void run(const char *tag, void (^body)(void)) {
    fflush(stdout);
    pid_t p = fork();
    if (p == 0) { body(); fflush(stdout); _exit(0); }
    int st = 0; waitpid(p, &st, 0);
    if (!WIFEXITED(st)) printf("%s died signal %d\n", tag, WTERMSIG(st));
}
static uint8_t px[48];
static CGImageRef make(CGBitmapInfo info) {
    for (int i = 0; i < 48; i++) px[i] = 40 + i;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGDataProviderRef dp = CGDataProviderCreateWithData(NULL, px, 48, NULL);
    return CGImageCreate(4, 3, 8, 32, 16, cs, info, dp, NULL, false, kCGRenderingIntentDefault);
}
static void show(const char *tag, CGImageRef r, CGImageRef s) {
    if (!r) { printf("%s null\n", tag); return; }
    CFDataRef a = CGDataProviderCopyData(CGImageGetDataProvider(r)), b = CGDataProviderCopyData(CGImageGetDataProvider(s));
    printf("%s w %zu h %zu bpc %zu bpp %zu alpha %u info %u samebytes %d same %d\n", tag, CGImageGetWidth(r), CGImageGetHeight(r),
           CGImageGetBitsPerComponent(r), CGImageGetBitsPerPixel(r), (unsigned)CGImageGetAlphaInfo(r), (unsigned)CGImageGetBitmapInfo(r), a && b && CFEqual(a, b), r == s);
}
int main(void) {
    @autoreleasepool {
        void *scale = sym("CGImageCreateByScaling"), *copyAlpha = sym("CGImageCreateCopyWithAlphaInfo");
        void *formats = sym("CGImageDestinationCopyImageFormats"), *ofd = sym("OFDCreatePDFDataFromURL");
        printf("have %d %d %d %d %d\n", !!scale, !!copyAlpha, !!formats, !!ofd, !!sym("AudioSetSpatializationMode"));
        CGImageRef src = make((CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        run("scale-int", ^{ show("scale-int", ((CGImageRef (*)(CGImageRef, size_t, size_t, double, double))scale)(src, 8, 6, 10, 12), src); });
        run("scale-null", ^{ show("scale-null", ((CGImageRef (*)(CGImageRef, size_t, size_t, double, double))scale)(NULL, 8, 6, 10, 12), src); });
        for (int a = 0; a <= 7; a++) run("alpha", ^{ printf("to %d: ", a); show("alpha", ((CGImageRef (*)(CGImageRef, uint32_t))copyAlpha)(src, a), src); });
        run("alpha-null", ^{ printf("null-> %d\n", !((CGImageRef (*)(CGImageRef, uint32_t))copyAlpha)(NULL, 1)); });
        run("formats", ^{
            CFTypeRef r = ((CFTypeRef (*)(CFStringRef))formats)(CFSTR("public.png"));
            if (!r) { printf("formats null\n"); return; }
            bool arr = CFGetTypeID(r) == CFArrayGetTypeID();
            printf("formats array %d dict %d", arr, CFGetTypeID(r) == CFDictionaryGetTypeID());
            if (arr) {
                CFArrayRef t = CGImageDestinationCopyTypeIdentifiers(), u = CGImageSourceCopyTypeIdentifiers();
                CFIndex n = CFArrayGetCount(r);
                CFTypeRef e = n ? CFArrayGetValueAtIndex(r, 0) : NULL;
                printf(" count %ld dest %ld src %ld eqdest %d eqsrc %d str %d dictel %d num %d", n, CFArrayGetCount(t), CFArrayGetCount(u),
                       CFEqual(r, t), CFEqual(r, u), e && CFGetTypeID(e) == CFStringGetTypeID(), e && CFGetTypeID(e) == CFDictionaryGetTypeID(), e && CFGetTypeID(e) == CFNumberGetTypeID());
                int inDest = 0; for (CFIndex i = 0; i < n; i++) inDest += CFArrayContainsValue(t, CFRangeMake(0, CFArrayGetCount(t)), CFArrayGetValueAtIndex(r, i));
                printf(" indest %d hasjpeg %d", inDest, CFArrayContainsValue(r, CFRangeMake(0, n), CFSTR("public.jpeg")));
            }
            printf("\n");
        });
        const char *paths[] = {"/nonexistent/a.ofd", "/etc/hosts"};
        for (int i = 0; i < 2; i++) { const char *path = paths[i]; run("ofd", ^{
            NSURL *u = [NSURL fileURLWithPath:@(path)];
            CFTypeRef r = ((CFTypeRef (*)(CFURLRef))ofd)((__bridge CFURLRef)u);
            printf("ofd %d null %d\n", i, !r); }); }
        int i = 0;
        for (NSString *n in @[@"AVMediaTimelineControl", @"AVTimeRangeMark", @"AVTimeRangeMarkUIProxy"]) {
            Class c = NSClassFromString(n);
            Class s = class_getSuperclass(c);
            printf("class %d exists %d NSObject %d NSView %d NSControl %d AVTimeRangeMark %d NSSlider %d\n", i++, !!c,
                   s == [NSObject class], s == [NSView class], s == [NSControl class], s == NSClassFromString(@"AVTimeRangeMark"), s == [NSSlider class]);
        }
    }
    return 0;
}
