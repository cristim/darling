#include <CoreFoundation/CoreFoundation.h>
#include <OpenGL/OpenGL.h>
#include <dlfcn.h>
#include <stdio.h>

static void print_sym(void *h, const char *name) {
    CFStringRef *p = (CFStringRef *)dlsym(h, name);
    if (!p) { printf("%s  UNAVAILABLE (dlsym)\n", name); return; }
    if (!*p) { printf("%s  NULL\n", name); return; }
    if (CFGetTypeID(*p) != CFStringGetTypeID()) {
        printf("%s  NOT_CFSTRING (typeID=%lu)\n", name, (unsigned long)CFGetTypeID(*p));
        return;
    }
    char buf[256];
    if (CFStringGetCString(*p, buf, sizeof(buf), kCFStringEncodingUTF8))
        printf("%s  \"%s\"\n", name, buf);
    else
        printf("%s  UNCONVERTIBLE\n", name);
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    CGLPixelFormatAttribute attrs[] = { kCGLPFAColorSize, (CGLPixelFormatAttribute)24, 0 };
    CGLPixelFormatObj pf = NULL;
    GLint n = 0;
    CGLContextObj ctx = NULL;
    CGLError e = CGLChoosePixelFormat(attrs, &pf, &n);
    printf("choose=%d n=%d\n", (int)e, (int)n);
    if (e != kCGLNoError || !pf) return 1;
    e = CGLCreateContext(pf, NULL, &ctx);
    printf("create=%d\n", (int)e);
    if (e != kCGLNoError || !ctx) return 1;

    GLint en = -7;
    e = CGLIsEnabled(ctx, kCGLCESurfaceBackingSize, &en);
    printf("default isEnabled(305)=%d val=%d\n", (int)e, (int)en);

    GLint dim[2] = { -7, -7 };
    e = CGLGetParameter(ctx, kCGLCPSurfaceBackingSize, dim);
    printf("default get(304)=%d dim={%d,%d}\n", (int)e, (int)dim[0], (int)dim[1]);

    GLint cases[4][2] = { {720, 480}, {0, 0}, {-1, 100}, {100, -1} };
    for (int i = 0; i < 4; i++) {
        e = CGLSetParameter(ctx, kCGLCPSurfaceBackingSize, cases[i]);
        dim[0] = -7; dim[1] = -7;
        CGLError ge = CGLGetParameter(ctx, kCGLCPSurfaceBackingSize, dim);
        printf("set({%d,%d})=%d get=%d dim={%d,%d}\n",
               (int)cases[i][0], (int)cases[i][1], (int)e, (int)ge, (int)dim[0], (int)dim[1]);
    }
    printf("enable(305)=%d\n", (int)CGLEnable(ctx, kCGLCESurfaceBackingSize));
    en = -7; e = CGLIsEnabled(ctx, kCGLCESurfaceBackingSize, &en);
    printf("after enable isEnabled(305)=%d val=%d\n", (int)e, (int)en);
    printf("disable(305)=%d\n", (int)CGLDisable(ctx, kCGLCESurfaceBackingSize));
    en = -7; e = CGLIsEnabled(ctx, kCGLCESurfaceBackingSize, &en);
    printf("after disable isEnabled(305)=%d val=%d\n", (int)e, (int)en);


    void *h = dlopen("/System/Library/Frameworks/Metal.framework/Versions/A/Metal", RTLD_LAZY);
    if (!h) { printf("dlopen Metal failed: %s\n", dlerror()); return 0; }
    const char *syms[] = {
        "MTLLogStateErrorDomain",
        "MTLIOErrorDomain",
        "MTLTensorDomain",
        "NSProcessPerformanceProfileSustained",
        "NSProcessPerformanceProfileDefault",
        "NSDeviceCertificationiPhonePerformanceGaming",
        "NSProcessInfoPerformanceProfileDidChangeNotification",
    };
    for (size_t i = 0; i < sizeof(syms) / sizeof(syms[0]); i++)
        print_sym(h, syms[i]);
    if (argc > 1 && argv[1][0] == 's') { printf("set(NULL)=%d\n", (int)CGLSetParameter(ctx, kCGLCPSurfaceBackingSize, NULL)); }
    if (argc > 1 && argv[1][0] == 'g') { printf("get(NULL)=%d\n", (int)CGLGetParameter(ctx, kCGLCPSurfaceBackingSize, NULL)); }
    CGLDestroyContext(ctx);
    CGLDestroyPixelFormat(pf);
    return 0;
}
