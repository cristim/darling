// Black-box calls of symbols Font Book imports by name; one guess of the arguments per process, with the visible effect.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
static char label[300];
static void fault(int s, siginfo_t *i, void *c) { char b[400]; int n = snprintf(b, sizeof b, "%s -> signal %d address %p\n", label, s, i->si_addr); write(1, b, n); _exit(0); }
static NSString *show(void *v) {
    if ((uintptr_t)v < 0x10000) return [NSString stringWithFormat:@"%ld", (long)v];
    if ((uintptr_t)v & 7 && !((uintptr_t)v & 1)) return [NSString stringWithFormat:@"%#lx", (long)v];
    NSString *d = [[(__bridge id)v description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    return [NSString stringWithFormat:@"%@ %@", CFBridgingRelease(CFCopyTypeIDDescription(CFGetTypeID(v))), d.length > 500 ? [d substringToIndex:500] : d];
}
static void *reg(void) { return dlopen("/System/Library/Frameworks/ApplicationServices.framework/Versions/A/Frameworks/ATS.framework/Versions/A/Resources/libFontRegistry.dylib", RTLD_NOW); }
static int scope(id u) { return ((int (*)(void *))dlsym(reg(), "XTGetScopeForFont"))((__bridge void *)u); }
static void state(const char *when, NSURL *plain, NSURL *frag, NSString *name) {
    CTFontDescriptorRef d = CTFontDescriptorCreateWithNameAndSize((__bridge CFStringRef)name, 12);
    NSArray *m = CFBridgingRelease(CTFontDescriptorCreateMatchingFontDescriptors(d, (__bridge CFSetRef)[NSSet setWithObject:(id)kCTFontNameAttribute]));
    id en = m.count ? CFBridgingRelease(CTFontDescriptorCopyAttribute((__bridge CTFontDescriptorRef)m[0], kCTFontEnabledAttribute)) : nil;
    printf("%s   %s: xt %d/%d public %d found %lu enabled %s\n", label, when, scope(plain), scope(frag), CTFontManagerGetScopeForURL((__bridge CFURLRef)plain), (unsigned long)m.count, en ? [en description].UTF8String : "nil");
}
int main(int argc, char **argv) {
    @autoreleasepool {
        // <symbol> <argument letters> <file, or name of an installed font> <scope to register with first> <1: disable it first>
        snprintf(label, sizeof label, "%s(%s) %s reg %s%s", argv[1], argv[2], strrchr(argv[3], '/') ? strrchr(argv[3], '/') + 1 : argv[3], argv[4], argv[5][0] == '1' ? " disabled" : "");
        struct sigaction a = {0}; a.sa_sigaction = fault; a.sa_flags = SA_SIGINFO;
        int sg[] = {SIGSEGV, SIGBUS, SIGILL, SIGTRAP, SIGABRT}; for (int i = 0; i < 5; i++) sigaction(sg[i], &a, 0);
        setvbuf(stdout, NULL, _IOLBF, 0);
        NSURL *url; NSString *name; int before = atoi(argv[4]);
        if (argv[3][0] == '/') {
            url = [NSURL fileURLWithPath:@(argv[3])];
            CFErrorRef e = NULL;
            if (before && !CTFontManagerRegisterFontsForURL((__bridge CFURLRef)url, before, &e)) printf("%s: not registered, code %ld\n", label, CFErrorGetCode(e));
            name = CFBridgingRelease(CTFontDescriptorCopyAttribute(CFArrayGetValueAtIndex(CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)url), 0), kCTFontNameAttribute));
        } else { name = @(argv[3]); url = CFBridgingRelease(CTFontCopyAttribute(CTFontCreateWithName((__bridge CFStringRef)name, 12, NULL), kCTFontURLAttribute)); }
        NSURL *frag = [NSURL URLWithString:[NSString stringWithFormat:@"%@#postscript-name=%@", [url.absoluteString componentsSeparatedByString:@"#"][0], name]];
        NSURL *wrong = [NSURL URLWithString:[[url.absoluteString componentsSeparatedByString:@"#"][0] stringByAppendingString:@"#postscript-name=NoSuchFont"]];
        NSString *en = (__bridge NSString *)*(void **)dlsym(reg(), "kXTFontPropertyEnabled"), *fam = (__bridge NSString *)*(void **)dlsym(reg(), "kXTFontPropertyFamilyName");
        if (argv[5][0] == '1') { CTFontDescriptorRef d = CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{(id)kCTFontURLAttribute: url}); CTFontManagerEnableFontDescriptors((__bridge CFArrayRef)@[(__bridge id)d], false); }
        if (argc > 6) usleep(atoi(argv[6]) * 1000);  // time for the font daemon to notice
        void *fn = dlsym(reg(), argv[1]);
        if (!fn) { printf("%s no symbol\n", label); return 0; }
        void *out[6] = {0}, *v[6] = {0};
        for (int i = 0; argv[2][i] && i < 6; i++) { char c = argv[2][i]; id o = nil;
            if (c >= '0' && c <= '9') { v[i] = (void *)(long)(c - '0'); continue; }
            const char *big = "GHIJK"; if (strchr(big, c)) { v[i] = (void *)(16L << (strchr(big, c) - big)); continue; }  // 16, 32, 64, 128, 256
            if (c == 'o') { v[i] = &out[i]; continue; }
            if (c == 'B') o = [^(void *x, void *y, void *z) { printf("%s   block called: %#lx %#lx\n", label, (long)x, (long)y); return (long)1; } copy];
            if (c == 'd') o = @{}; if (c == 'u') o = url; if (c == 'U') o = frag; if (c == 'W') o = wrong;
            if (c == 'a') o = @[url]; if (c == 'A') o = @[frag];
            if (c == 'k') o = @[en, fam]; if (c == 'e') o = @[en]; if (c == 'f') o = @[fam]; if (c == 'x') o = @[@"NoSuchKey", fam]; if (c == 'z') o = @[]; if (c == 'm') o = @[(id)kCTFontPriorityAttribute, (id)kCTFontNameAttribute, (id)kCTFontURLAttribute, (id)kCTFontDisplayNameAttribute];
            v[i] = (void *)CFBridgingRetain(o); }
        BOOL reading = strstr(argv[1], "Copy") || strstr(argv[1], "Get");
        if (!reading) state("before", url, frag, name);
        if (strstr(argv[1], "Scope")) { printf("%s => %d\n", label, ((int (*)(void *))fn)(v[0])); for (int k = 1; k <= 3 && argv[3][0] == '/'; k++) CTFontManagerUnregisterFontsForURL((__bridge CFURLRef)url, k, NULL); return 0; }
        void *r = ((void *(*)(void *, void *, void *, void *, void *, void *))fn)(v[0], v[1], v[2], v[3], v[4], v[5]);
        printf("%s -> raw %#lx\n", label, (long)r);
        printf("%s => %s", label, show(r).UTF8String);
        for (int i = 0; i < 6; i++) if (out[i]) printf(" out%d=%s", i, show(out[i]).UTF8String);
        printf("\n");
        if (!reading) { usleep(300000); state("after", url, frag, name); }
        if (argv[3][0] == '/') for (int s = 1; s <= 3; s++) CTFontManagerUnregisterFontsForURL((__bridge CFURLRef)url, s, NULL);
    }
    return 0;
}
