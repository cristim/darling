// CGFontGetParserFont and FPFontGetProtectionInfo, both imported by Font Book by name.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
static char label[200];
static void fault(int s, siginfo_t *i, void *c) { char b[300]; int n = snprintf(b, sizeof b, "%s -> signal %d address %p\n", label, s, i->si_addr); write(1, b, n); _exit(0); }
int main(int argc, char **argv) {
    @autoreleasepool {
        // <pattern> <font name or file>
        snprintf(label, sizeof label, "%s %s", argv[1], strrchr(argv[2], '/') ? strrchr(argv[2], '/') + 1 : argv[2]);
        struct sigaction a = {0}; a.sa_sigaction = fault; a.sa_flags = SA_SIGINFO;
        int sg[] = {SIGSEGV, SIGBUS, SIGILL, SIGTRAP, SIGABRT}; for (int i = 0; i < 5; i++) sigaction(sg[i], &a, 0);
        setvbuf(stdout, NULL, _IOLBF, 0);
        CGFontRef g = argv[2][0] == '/' ? CGFontCreateWithDataProvider(CGDataProviderCreateWithFilename(argv[2])) : CGFontCreateWithFontName((__bridge CFStringRef)@(argv[2]));
        void *(*get)(CGFontRef) = dlsym(RTLD_DEFAULT, "CGFontGetParserFont");
        long (*info)(void *, void *, void *, void *) = dlsym(dlopen("/System/Library/PrivateFrameworks/FontServices.framework/libFontParser.dylib", RTLD_NOW), "FPFontGetProtectionInfo");
        printf("%s symbols %d %d font %d\n", label, get != 0, info != 0, g != 0);
        void *p = get(g), *p2 = get(g);
        printf("%s parser font %s, same twice %d, CF type %s\n", label, p ? "set" : "NULL", p == p2, p ? [CFBridgingRelease(CFCopyTypeIDDescription(CFGetTypeID(p))) UTF8String] : "-");
        if (argv[1][0] == 'n') { printf("%s NULL font -> %p\n", label, get(NULL)); return 0; }
        // buffers show how much is written, and that nothing is written when the argument is not a pointer to one
        unsigned char b[3][64]; memset(b, 0xAA, sizeof b);
        void *v[3] = {0}; for (int i = 0; argv[1][i + 1] && i < 3; i++) v[i] = argv[1][i + 1] == 'o' ? (void *)b[i] : (void *)(long)(argv[1][i + 1] - '0');
        long r = info(p, v[0], v[1], v[2]);
        printf("%s => %#lx (low 32 bits %d, low byte %d)", label, r, (int)r, (int)(r & 255));
        for (int i = 0; i < 3; i++) if (v[i] == b[i]) { printf(" out%d", i); for (int k = 0; k < 24; k++) printf("%s%02x", k % 4 ? "" : " ", b[i][k]); }
        printf("\n");
    }
    return 0;
}
