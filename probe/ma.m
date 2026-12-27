#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <sys/resource.h>
#include <unistd.h>

typedef bool (*Set)(CGMutableImageMetadataRef, CFStringRef, CFErrorRef *);
static Set F;
static CFStringRef (*TagPath)(void);

static void err(CFErrorRef e) {
    if (!e) { puts(" error=none"); return; }
    printf(" error code=%ld domain equal=%d\n", CFErrorGetCode(e),
           (int)CFEqual(CFErrorGetDomain(e), CFSTR("MAImageCaptioningErrorDomain")));
}
static void look(CGImageMetadataRef m, CFStringRef want) {
    NSArray *tags = (NSArray *)CGImageMetadataCopyTags(m);
    printf(" tags=%lu\n", (unsigned long)tags.count);
    CGImageMetadataTagRef t = CGImageMetadataCopyTagWithPath(m, NULL, TagPath());
    printf(" at tag path=%d", t != NULL);
    if (t) {
        CFTypeRef v = CGImageMetadataTagCopyValue(t);
        printf(" len=%ld", CFGetTypeID(v) == CFStringGetTypeID() ? (long)CFStringGetLength(v) : -1L);
        printf(" nsEqual=%d prefixEqual=%d nameEqual=%d", (int)CFEqual(CGImageMetadataTagCopyNamespace(t), CFSTR("http://iptc.org/std/Iptc4xmpExt/2008-02-29/")),
               (int)CFEqual(CGImageMetadataTagCopyPrefix(t), CFSTR("Iptc4xmpExt")), (int)CFEqual(CGImageMetadataTagCopyName(t), CFSTR("ArtworkContentDescription")));
        printf(" type=%d valueIsString=%d valueEqual=%d", (int)CGImageMetadataTagGetType(t),
               CFGetTypeID(v) == CFStringGetTypeID(), want && CFEqual(v, want));
        if (CFGetTypeID(v) == CFArrayGetTypeID()) {
            NSArray *a = (NSArray *)v;
            printf(" count=%lu", (unsigned long)a.count);
            if (a.count) {
                CFTypeRef i = CGImageMetadataTagCopyValue((CGImageMetadataTagRef)a[0]);
                printf(" item0Equal=%d", want && CFEqual(i, want));
                NSDictionary *q = (NSDictionary *)CGImageMetadataTagCopyQualifiers((CGImageMetadataTagRef)a[0]);
                printf(" qualifiers=%lu", (unsigned long)q.count);
            }
        }
    }
    puts("");
}
static void t_set(void) {
    CGMutableImageMetadataRef m = CGImageMetadataCreateMutable();
    CFErrorRef e = NULL;
    printf("set=%d", F(m, CFSTR("my own caption"), &e)); err(e); look(m, CFSTR("my own caption"));
    e = NULL; printf("replace=%d", F(m, CFSTR("another one"), &e)); err(e); look(m, CFSTR("another one"));
}
static void t_empty(void) {
    CGMutableImageMetadataRef m = CGImageMetadataCreateMutable();
    CFErrorRef e = NULL;
    printf("empty=%d", F(m, CFSTR(""), &e)); err(e); look(m, CFSTR(""));
}
static void t_nullcap(void) {
    CGMutableImageMetadataRef m = CGImageMetadataCreateMutable();
    F(m, CFSTR("x"), NULL);
    CFErrorRef e = NULL;
    printf("nullcaption=%d", F(m, NULL, &e)); err(e); look(m, CFSTR("x"));
}
static void t_nullmeta(void) {
    CFErrorRef e = NULL; printf("nullmeta=%d", F(NULL, CFSTR("x"), &e)); err(e);
    if (e) for (NSString *d in @[NSOSStatusErrorDomain, NSPOSIXErrorDomain, NSCocoaErrorDomain, @"MAErrorDomain", @"com.apple.mediaaccessibility", @"com.apple.MediaAccessibility", @"MediaAccessibility", @"MAImageCaptioning"])
        if (CFEqual(CFErrorGetDomain(e), (CFStringRef)d)) printf("domain is guess %s\n", d.UTF8String);
    if (e) printf("domain len=%ld userinfo=%ld\n", (long)CFStringGetLength(CFErrorGetDomain(e)), (long)CFDictionaryGetCount(CFErrorCopyUserInfo(e)));
}
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    struct rlimit r = {0, 0}; setrlimit(RLIMIT_CORE, &r);
    F = (Set)dlsym(RTLD_DEFAULT, "MAImageCaptioningSetCaptionIntoMetadata");
    TagPath = dlsym(RTLD_DEFAULT, "MAImageCaptioningCopyMetadataTagPath");
    printf("found=%d %d\n", F != NULL, TagPath != NULL);
    @autoreleasepool {
        void (*t[])(void) = {t_set, t_empty, t_nullcap, t_nullmeta};
        for (int i = 0; i < 4; i++) {
            if (fork() == 0) { alarm(20); @try { t[i](); } @catch (id x) { puts("exception"); } _exit(0); }
            int s; wait(&s);
            if (!WIFEXITED(s)) printf("test %d signal %d\n", i, WTERMSIG(s));
        }
    }
    return 0;
}
