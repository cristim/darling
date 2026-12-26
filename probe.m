// Calls the named symbols CTFontCopySampleStringWithLanguages and CTCopySampleStringForLanguage with one argument guess per process.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
static const char *label = "";
static void fault(int s, siginfo_t *i, void *c) {
    char b[300]; int n = snprintf(b, sizeof b, "%s -> signal %d address %p\n", label, s, i->si_addr);
    write(1, b, n); _exit(0);
}
static NSString *show(void *v) {
    if (!v) return @"NULL";
    CFTypeRef r = v; CFTypeID t = CFGetTypeID(r);
    if (t == CFStringGetTypeID()) return [NSString stringWithFormat:@"string \"%@\"", (__bridge id)r];
    return [NSString stringWithFormat:@"%@", CFBridgingRelease(CFCopyTypeIDDescription(t))];
}
typedef void *(*F)(void *, void *, void *, void *, void *, void *);
static void *arg(char c, CTFontRef f, NSArray *l, void **out) {
    switch (c) {
    case 'f': return (void *)f;
    case 'd': return (void *)CTFontCopyFontDescriptor(f);
    case 'l': return (void *)CFBridgingRetain(l);
    case 's': return (void *)CFBridgingRetain(l.firstObject);
    case 'c': return (void *)CTFontCopyCharacterSet(f);
    case 'o': return out;
    default: return NULL;
    }
}
int main(int argc, char **argv) {
    @autoreleasepool {
        // <symbol letter> <argument letters> <font> <languages>
        label = [[NSString stringWithFormat:@"%s (%s) %s [%s]", argv[1], argv[2], argv[3], argv[4]] UTF8String];
        label = strdup(label);
        struct sigaction a = {0}; a.sa_sigaction = fault; a.sa_flags = SA_SIGINFO;
        sigaction(SIGSEGV, &a, 0); sigaction(SIGBUS, &a, 0); sigaction(SIGILL, &a, 0); sigaction(SIGTRAP, &a, 0); sigaction(SIGABRT, &a, 0);
        CTFontRef f = strcmp(argv[3], "system") ? CTFontCreateWithName((__bridge CFStringRef)@(argv[3]), 12, NULL)
                                                : CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 12, NULL);
        F fn = (F)dlsym(RTLD_DEFAULT, argv[1][0] == 'W' ? "CTFontCopySampleStringWithLanguages" : "CTCopySampleStringForLanguage");
        if (!fn) { printf("%s no symbol\n", label); return 0; }
        NSArray *l = [@(argv[4]) componentsSeparatedByString:@","];
        void *out = NULL, *v[6] = {0};
        for (int i = 0; argv[2][i] && i < 6; i++) v[i] = arg(argv[2][i], f, l, &out);
        void *r = fn(v[0], v[1], v[2], v[3], v[4], v[5]);
        printf("%s -> %s out=%s\n", label, show(r).UTF8String, show(out).UTF8String);
    }
    return 0;
}
