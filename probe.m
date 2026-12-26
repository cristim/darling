// Black-box calls of CoreText functions Font Book imports by name; one guess of the arguments per process.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <malloc/malloc.h>
#include <objc/runtime.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
static char label[300];
static void fault(int s, siginfo_t *i, void *c) { char b[400]; int n = snprintf(b, sizeof b, "%s -> signal %d address %p\n", label, s, i->si_addr); write(1, b, n); _exit(0); }
static NSString *show(void *v) {
    uintptr_t a = (uintptr_t)v;
    if (a < 0x10000 || (a >> 32) == 0) return [NSString stringWithFormat:@"%#lx (%d)", a, (int)a];
    if (!(a & 1) && (a & 7)) return [NSString stringWithFormat:@"%#lx", a];
    uintptr_t w; vm_size_t got = 0;
    if (!(a & 1) && vm_read_overwrite(mach_task_self(), a, 8, (vm_address_t)&w, &got)) return [NSString stringWithFormat:@"%#lx unreadable", a];
    NSString *d = [[(__bridge id)v description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    NSMutableString *q = [NSMutableString string];  // non-ASCII readable
    for (NSUInteger i = 0; i < d.length && q.length < 700; i++) { unichar c = [d characterAtIndex:i]; [q appendFormat:c < 128 ? @"%c" : @"<%04x>", c]; }
    return [NSString stringWithFormat:@"%@ %@", CFBridgingRelease(CFCopyTypeIDDescription(CFGetTypeID(v))), q];
}
static long callback(void *a, void *b, void *c, void *d, void *e, void *f) {
    static int n; if (++n > 12) return 1;
    void *v[] = {a, b, c, d, e, f};
    printf("%s   callback %d:", label, n);
    for (int i = 0; i < 6; i++) printf(" [%d] %#lx", i, (long)v[i]);
    printf("\n");
    // one at a time, so that a bad one ends the process after the good ones were printed
    for (int i = 0; i < 4; i++) { printf("%s   callback %d arg%d %s\n", label, n, i, show(v[i]).UTF8String); }
    return 1;
}
int main(int argc, char **argv) {
    @autoreleasepool {
        // <symbol> <argument letters> <font name or file>
        snprintf(label, sizeof label, "%s(%s) %s", argv[1], argv[2], strrchr(argv[3], '/') ? strrchr(argv[3], '/') + 1 : argv[3]);
        struct sigaction sa = {0}; sa.sa_sigaction = fault; sa.sa_flags = SA_SIGINFO;
        int sg[] = {SIGSEGV, SIGBUS, SIGILL, SIGTRAP, SIGABRT}; for (int i = 0; i < 5; i++) sigaction(sg[i], &sa, 0);
        setvbuf(stdout, NULL, _IOLBF, 0);
        id font, desc; NSURL *url;
        if (argv[3][0] == '/') { url = [NSURL fileURLWithPath:@(argv[3])]; NSArray *all = CFBridgingRelease(CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)url)); desc = all.count ? all[0] : nil; font = desc ? CFBridgingRelease(CTFontCreateWithFontDescriptor((__bridge CTFontDescriptorRef)desc, 12, NULL)) : nil; }
        else { font = CFBridgingRelease(CTFontCreateWithName((__bridge CFStringRef)@(argv[3]), 12, NULL)); desc = CFBridgingRelease(CTFontCopyFontDescriptor((__bridge CTFontRef)font)); url = CFBridgingRelease(CTFontCopyAttribute((__bridge CTFontRef)font, kCTFontURLAttribute)); }
        id other = CFBridgingRelease(CTFontDescriptorCreateWithNameAndSize((__bridge CFStringRef)@(argc > 4 ? argv[4] : "Menlo-Bold"), 12));
        void *fn = dlsym(RTLD_DEFAULT, argv[1]);
        if (!fn) { printf("%s no symbol\n", label); return 0; }
        void *out[6] = {0}, *v[6] = {0};
        NSDictionary *langs = @{@"E": @[@"en"], @"J": @[@"ja"], @"F": @[@"fr", @"en"], @"R": @[@"ru"], @"Z": @[@"zz"], @"H": @[@"he"], @"z": @[]};
        for (int i = 0; argv[2][i] && i < 6; i++) { char c = argv[2][i]; id o = nil;
            if (c >= '0' && c <= '9') { v[i] = (void *)(long)(c - '0'); continue; }
            if (c == 'o') { v[i] = &out[i]; continue; }
            if (c == 'C') { v[i] = (void *)callback; continue; }
            if (c == 'x') { v[i] = (void *)0x1234; continue; }
            if (c == 'B') o = [^(void *x, void *y, void *z) { printf("%s   block: %s | %#lx\n", label, show(x).UTF8String, (long)y); return (long)1; } copy];
            if (c == 'f') o = font; if (c == 'd') o = desc; if (c == 'e') o = other; if (c == 'u') o = url;
            if (c == 'a') o = @[url]; if (c == 'A') o = @[desc]; if (c == 'D') o = @{};
            if (c == 'q') o = @[@{(id)kCTFontNameAttribute: @(argv[3])}]; if (c == 'n') o = @"en";
            if (c == 's') o = [NSSet setWithObject:(id)kCTFontNameAttribute];
            if (langs[@(((char[]){c, 0}))]) o = langs[@(((char[]){c, 0}))];
            v[i] = (void *)CFBridgingRetain(o); }
        void *r = ((void *(*)(void *, void *, void *, void *, void *, void *))fn)(v[0], v[1], v[2], v[3], v[4], v[5]);
        printf("%s -> raw %#lx\n", label, (long)r);
        if (strstr(argv[1], "Compare")) { printf("%s vs %s => int %d\n", label, argc > 4 ? argv[4] : "Menlo-Bold", (int)(long)r); return 0; }
        printf("%s => %s", label, show(r).UTF8String);
        for (int i = 0; i < 6; i++) if (out[i]) printf(" out%d=%s", i, show(out[i]).UTF8String);
        printf("\n");
        usleep(200000);
    }
    return 0;
}
