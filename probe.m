// Black-box calls of symbols that Font Book imports by name; one guess of the arguments per process.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
static char label[400];
static void fault(int s, siginfo_t *i, void *c) {
    char b[500]; int n = snprintf(b, sizeof b, "%s -> signal %d address %p\n", label, s, i->si_addr);
    write(1, b, n); _exit(0);
}
static NSString *show(void *v) {
    if ((uintptr_t)v < 0x10000) return [NSString stringWithFormat:@"%ld", (long)v];
    CFTypeRef r = v; CFTypeID t = CFGetTypeID(r);
    NSString *d = [(__bridge id)r description];
    d = [[d stringByReplacingOccurrencesOfString:NSHomeDirectory() withString:@"~"] stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    return [NSString stringWithFormat:@"%@ %@", CFBridgingRelease(CFCopyTypeIDDescription(t)), d.length > 900 ? [d substringToIndex:900] : d];
}
typedef void *(*F)(void *, void *, void *, void *, void *, void *);
static void *lib(const char *n) {
    return dlopen(!strncmp(n, "FP", 2) ? "/System/Library/PrivateFrameworks/FontServices.framework/libFontParser.dylib"
        : "/System/Library/Frameworks/ApplicationServices.framework/Versions/A/Frameworks/ATS.framework/Versions/A/Resources/libFontRegistry.dylib", RTLD_NOW);
}
int main(int argc, char **argv) {
    @autoreleasepool {
        // <symbol> <argument letters> <font: a name, or a file> <scope to register the file with, 0 for none>
        if (argc < 5) {
            for (int i = 1; i < argc; i++) { void **p = dlsym(lib(argv[i]), argv[i]); printf("CONST %s %s\n", argv[i], p ? show(*p).UTF8String : "no symbol"); }
            return 0;
        }
        snprintf(label, sizeof label, "%s(%s) %s scope %s", argv[1], argv[2], argv[3], argv[4]);
        struct sigaction a = {0}; a.sa_sigaction = fault; a.sa_flags = SA_SIGINFO;
        int sg[] = {SIGSEGV, SIGBUS, SIGILL, SIGTRAP, SIGABRT}; for (int i = 0; i < 5; i++) sigaction(sg[i], &a, 0);
        BOOL file = strchr(argv[3], '.') != NULL;
        NSURL *url = [NSURL fileURLWithPath:@(argv[3])];
        CTFontDescriptorRef d; CTFontRef f;
        if (file) {
            CFErrorRef e = NULL;
            if (atoi(argv[4]) && !CTFontManagerRegisterFontsForURL((__bridge CFURLRef)url, atoi(argv[4]), &e)) printf("%s: not registered %s\n", label, show((void *)e).UTF8String);
            d = CFArrayGetValueAtIndex(CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)url), 0);
            f = CTFontCreateWithFontDescriptor(d, 12, NULL);
        } else {
            f = CTFontCreateWithName((__bridge CFStringRef)@(argv[3]), 12, NULL); d = CTFontCopyFontDescriptor(f);
            url = CFBridgingRelease(CTFontCopyAttribute(f, kCTFontURLAttribute));
        }
        F fn = (F)dlsym(lib(argv[1]), argv[1]);
        if (!fn) { printf("%s no symbol\n", label); return 0; }
        void *en = *(void **)dlsym(lib("XT"), "kXTFontPropertyEnabled"), *fam = *(void **)dlsym(lib("XT"), "kXTFontPropertyFamilyName");
        void *out[4] = {0}, *v[6] = {0};
        for (int i = 0; argv[2][i] && i < 6; i++) switch (argv[2][i]) {
            case 'f': v[i] = (void *)f; break;
            case 'd': v[i] = (void *)d; break;
            case 'g': v[i] = CTFontCopyGraphicsFont(f, NULL); break;
            case 'u': v[i] = (void *)CFBridgingRetain(url); break;
            case 's': v[i] = (void *)CTFontCopyPostScriptName(f); break;
            case 'p': v[i] = (void *)CFBridgingRetain(url.path); break;
            case 'k': v[i] = (void *)CFBridgingRetain(@[(__bridge id)en, (__bridge id)fam]); break;
            case 'K': v[i] = fam; break;
            case 'o': v[i] = &out[i & 3]; break;
            case '1': v[i] = (void *)1; break;
            default: break;
        }
        void *r = fn(v[0], v[1], v[2], v[3], v[4], v[5]);
        printf("%s -> raw %#lx\n", label, (long)r); fflush(stdout);
        printf("%s => %s", label, strstr(argv[1], "Scope") ? "" : show(r).UTF8String);
        for (int i = 0; i < 4; i++) if (out[i]) printf(" out%d=%s", i, show(out[i]).UTF8String);
        printf("\n");
    }
    return 0;
}
