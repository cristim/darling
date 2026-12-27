#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <mach/mach.h>
#include <unistd.h>
#include <sys/wait.h>

static void child(const char *what, void (^body)(void)) {
    fflush(stdout);
    pid_t p = fork();
    if (p == 0) { alarm(10); @try { body(); } @catch (NSException *e) { printf("%s: exception\n", what); } fflush(stdout); _exit(0); }
    int st = 0; waitpid(p, &st, 0);
    if (WIFSIGNALED(st)) printf("%s: signal %d\n", what, WTERMSIG(st));
}

static BOOL readable(const void *p) {
    char b[8]; vm_size_t n = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)p, 8, (vm_address_t)b, &n) == KERN_SUCCESS;
}

static void webkit(void) {
    void *h = dlopen("/System/Library/Frameworks/WebKit.framework/WebKit", RTLD_NOW);
    void (*set)(const void *, bool) = dlsym(h, "WKPreferencesSetRestrictedHTTPResponseAccess");
    bool (*get)(const void *) = dlsym(h, "WKPreferencesGetRestrictedHTTPResponseAccess");
    const void *(*create)(void) = dlsym(h, "WKPreferencesCreate");
    printf("wk set %d get %d create %d\n", set != 0, get != 0, create != 0);
    child("wk null", ^{ set(NULL, false); set(NULL, true); printf("wk null: returned\n"); });
    child("wk real", ^{
        const void *p = create();
        printf("wk initial %d\n", get(p));
        set(p, false); printf("wk after false %d\n", get(p));
        set(p, true); printf("wk after true %d\n", get(p));
    });
}

static const char *sizes[][2] = {
    {"ExtraSmall", "XS"}, {"Small", "S"}, {"Medium", "M"}, {"Large", "L"}, {"ExtraLarge", "XL"},
    {"ExtraExtraLarge", "XXL"}, {"ExtraExtraExtraLarge", "XXXL"}, {"AccessibilityMedium", "AccessibilityM"},
    {"AccessibilityLarge", "AccessibilityL"}, {"AccessibilityExtraLarge", "AccessibilityXL"},
    {"AccessibilityExtraExtraLarge", "AccessibilityXXL"}, {"AccessibilityExtraExtraExtraLarge", "AccessibilityXXXL"},
};

static void jetui(const char *path) {
    void *h = dlopen(path, RTLD_NOW);
    printf("jetui %s: %s\n", path, h ? "loaded" : "not loaded");
    if (!h) return;
    bool (*isacc)(id) = dlsym(h, "JUContentSizeCategoryIsAccessibilityCategory");
    for (int i = 0; i < 12; i++) child(sizes[i][0], ^{
        NSString *name = [NSString stringWithFormat:@"JUContentSizeCategory%s", sizes[i][0]];
        void **slot = dlsym(h, name.UTF8String);
        if (!slot) { printf("%s: absent\n", sizes[i][0]); return; }
        void *v = *slot;
        if (!readable(v)) { printf("%s: not a pointer, value %llu\n", sizes[i][0], (unsigned long long)v); return; }
        id o = (__bridge id)v;
        if (![o isKindOfClass:[NSString class]]) { printf("%s: not a string\n", sizes[i][0]); return; }
        NSString *ui = [NSString stringWithFormat:@"UICTContentSizeCategory%s", sizes[i][1]];
        printf("%s: string eqUICT %d eqName %d eqUIName %d eqSuffix %d len %lu\n", sizes[i][0], [o isEqual:ui],
               [o isEqual:name], [o isEqual:[NSString stringWithFormat:@"UIContentSizeCategory%s", sizes[i][0]]],
               [o isEqual:@(sizes[i][0])], (unsigned long)[o length]);
        if (isacc) child("isacc", ^{ printf("%s: isacc %d\n", sizes[i][0], isacc(o)); });
    });
    if (isacc) {
        child("isacc nil", ^{ printf("isacc nil %d\n", isacc(nil)); });
        child("isacc other", ^{ printf("isacc other %d\n", isacc(@"zzz")); });
        child("isacc empty", ^{ printf("isacc empty %d\n", isacc(@"")); });
        child("isacc prefix", ^{ printf("isacc own %d\n", isacc(@"UICTContentSizeCategoryAccessibilityM")); });
        child("isacc prefix2", ^{ printf("isacc madeup %d\n", isacc(@"zzzAccessibilityzzz")); });
    }
}

static void depth(void) {
    void *h = dlopen("/System/Library/Frameworks/QuartzCore.framework/QuartzCore", RTLD_NOW);
    NSString *__unsafe_unretained *p = (NSString *__unsafe_unretained *)dlsym(h, "kCADepthNormalizationNone");
    if (!p) { printf("depth absent\n"); return; }
    printf("depth eq none %d None %d name %d len %lu\n", [*p isEqual:@"none"], [*p isEqual:@"None"],
           [*p isEqual:@"kCADepthNormalizationNone"], (unsigned long)[*p length]);
}

static void captions(void) {
    void *h = dlopen("/System/Library/Frameworks/MediaAccessibility.framework/MediaAccessibility", RTLD_NOW);
    bool (*set)(CGMutableImageMetadataRef, CFStringRef, CFErrorRef *) = dlsym(h, "MAImageCaptioningSetCaptionIntoMetadata");
    CFStringRef (*tagPath)(void) = dlsym(h, "MAImageCaptioningCopyMetadataTagPath");
    printf("ma set %d path %d\n", set != 0, tagPath != 0);
    if (!set || !tagPath) return;
    CFStringRef path = tagPath();
    void (^report)(const char *, CGImageMetadataRef, bool, CFErrorRef, CFStringRef) =
    ^(const char *what, CGImageMetadataRef m, bool r, CFErrorRef e, CFStringRef want) {
        CFStringRef got = CGImageMetadataCopyStringValueWithPath(m, NULL, path);
        CFArrayRef tags = CGImageMetadataCopyTags(m);
        printf("ma %s: ret %d err %d errcode %ld tag %d eq %d tags %ld\n", what, r, e != NULL, e ? (long)CFErrorGetCode(e) : 0L,
               got != NULL, got && want && CFEqual(got, want), tags ? (long)CFArrayGetCount(tags) : 0L);
    };
    child("ma basic", ^{
        CGMutableImageMetadataRef m = CGImageMetadataCreateMutable(); CFErrorRef e = NULL;
        bool r = set(m, CFSTR("first"), &e); report("basic", m, r, e, CFSTR("first"));
        CGImageMetadataTagRef t = CGImageMetadataCopyTagWithPath(m, NULL, path);
        if (t) printf("ma tag type %d\n", (int)CGImageMetadataTagGetType(t));
        e = NULL; r = set(m, CFSTR("second"), &e); report("replace", m, r, e, CFSTR("second"));
        e = NULL; r = set(m, CFSTR(""), &e); report("empty", m, r, e, CFSTR(""));
        e = NULL; r = set(m, CFSTR("third"), NULL); report("noerrptr", m, r, e, CFSTR("third"));
        e = NULL; r = set(m, NULL, &e); report("nilcaption", m, r, e, CFSTR("third"));
    });
    child("ma nil on empty", ^{
        CGMutableImageMetadataRef m = CGImageMetadataCreateMutable(); CFErrorRef e = NULL;
        bool r = set(m, NULL, &e); report("nil-fresh", m, r, e, NULL);
    });
    child("ma nil metadata", ^{
        CFErrorRef e = NULL; bool r = set(NULL, CFSTR("x"), &e);
        printf("ma nilmeta: ret %d err %d errcode %ld\n", r, e != NULL, e ? (long)CFErrorGetCode(e) : 0L);
    });
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        webkit();
        jetui("/System/Library/PrivateFrameworks/JetUI.framework/JetUI");
        jetui("/System/iOSSupport/System/Library/PrivateFrameworks/JetUI.framework/JetUI");
        depth();
        captions();
    }
    return 0;
}
