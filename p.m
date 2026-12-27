#import <Cocoa/Cocoa.h>
#import <ImageIO/ImageIO.h>
#import <AVKit/AVKit.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <unistd.h>
#include <sys/wait.h>
#include <spawn.h>
extern char **environ;

static void *sym(const char *n) { return dlsym(RTLD_DEFAULT, n); }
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
static void child(const char *which, int n) {
    CGImageRef src = make((CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    if (!strcmp(which, "swap")) {
        CGImageRef r = ((CGImageRef (*)(uintptr_t, CGImageRef))sym("CGImageCreateCopyWithAlphaInfo"))(n, src);
        show("swap", r, src);
    } else if (!strcmp(which, "img")) {
        CGImageRef r = ((CGImageRef (*)(CGImageRef, uintptr_t))sym("CGImageCreateCopyWithAlphaInfo"))(src, 0);
        show("img0", r, src);
    } else {
        void *f = sym("CGImageDestinationCopyImageFormats");
        CFTypeRef arg = NULL;
        CFMutableDataRef d = CFDataCreateMutable(NULL, 0);
        if (n == 1) arg = CGImageDestinationCreateWithData(d, CFSTR("public.png"), 1, NULL);
        if (n == 2) { CGImageDestinationRef w = CGImageDestinationCreateWithData(d, CFSTR("public.png"), 1, NULL); CGImageDestinationAddImage(w, src, NULL); CGImageDestinationFinalize(w); arg = CGImageSourceCreateWithData(d, NULL); }
        if (n == 3) arg = src;
        CFTypeRef r = ((CFTypeRef (*)(CFTypeRef))f)(arg);
        if (!r) { printf("formats null\n"); return; }
        bool arr = CFGetTypeID(r) == CFArrayGetTypeID();
        printf("array %d dict %d number %d string %d set %d", arr, CFGetTypeID(r) == CFDictionaryGetTypeID(), CFGetTypeID(r) == CFNumberGetTypeID(), CFGetTypeID(r) == CFStringGetTypeID(), CFGetTypeID(r) == CFSetGetTypeID());
        if (arr) {
            CFArrayRef t = CGImageDestinationCopyTypeIdentifiers(), u = CGImageSourceCopyTypeIdentifiers();
            CFIndex c = CFArrayGetCount(r);
            CFTypeRef e = c ? CFArrayGetValueAtIndex(r, 0) : NULL;
            printf(" count %ld dest %ld src %ld eqdest %d eqsrc %d str %d dictel %d num %d", c, CFArrayGetCount(t), CFArrayGetCount(u),
                   CFEqual(r, t), CFEqual(r, u), e && CFGetTypeID(e) == CFStringGetTypeID(), e && CFGetTypeID(e) == CFDictionaryGetTypeID(), e && CFGetTypeID(e) == CFNumberGetTypeID());
            int in = 0; for (CFIndex i = 0; i < c; i++) in += CFArrayContainsValue(t, CFRangeMake(0, CFArrayGetCount(t)), CFArrayGetValueAtIndex(r, i));
            printf(" indest %d png %d jpeg %d", in, CFArrayContainsValue(r, CFRangeMake(0, c), CFSTR("public.png")), CFArrayContainsValue(r, CFRangeMake(0, c), CFSTR("public.jpeg")));
        }
        printf("\n");
    }
}
int main(int argc, char **argv) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        if (argc > 2) { child(argv[1], atoi(argv[2])); return 0; }
        const char *cases[][2] = {{"swap","0"},{"swap","1"},{"swap","2"},{"swap","3"},{"swap","4"},{"swap","5"},{"swap","6"},{"swap","7"},{"img","0"},{"formats","0"},{"formats","1"},{"formats","2"},{"formats","3"}};
        for (int i = 0; i < 13; i++) {
            printf("case %s %s: ", cases[i][0], cases[i][1]);
            char *av[] = {argv[0], (char *)cases[i][0], (char *)cases[i][1], NULL};
            pid_t p; int st = 0; posix_spawn(&p, argv[0], NULL, NULL, av, environ); waitpid(p, &st, 0);
            if (!WIFEXITED(st)) printf("died %d\n", WTERMSIG(st));
        }
    }
    return 0;
}
