// What XTCopyPropertiesForFont answers for a Set of keys.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#define REGISTRY "/System/Library/Frameworks/ApplicationServices.framework/Versions/A/Frameworks/ATS.framework/Versions/A/Resources/libFontRegistry.dylib"
static CFDictionaryRef (*copyProperties)(CFURLRef, CFSetRef, uint32_t);
static uint32_t (*getScope)(CFURLRef);
static NSString *E, *F;
static void show(const char *what, NSURL *face, NSSet *keys, unsigned mask) {
    NSDictionary *d = (NSDictionary *)copyProperties((CFURLRef)face, (CFSetRef)keys, mask);
    NSMutableString *s = [NSMutableString string];
    for (id k in [[d allKeys] sortedArrayUsingSelector:@selector(compare:)]) [s appendFormat:@" %@=%@(%s)", k, d[k], [NSStringFromClass([d[k] class]) UTF8String]];
    printf("%s mask %u scope %u: %s%s\n", what, mask, getScope((CFURLRef)face), d ? "dictionary" : "NULL", s.UTF8String);
}
static NSURL *faceOf(NSURL *file) {
    NSArray *a = (NSArray *)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)file);
    NSString *n = (NSString *)CTFontDescriptorCopyAttribute((CTFontDescriptorRef)a[0], kCTFontNameAttribute);
    return [NSURL URLWithString:[NSString stringWithFormat:@"%@#postscript-name=%@", file.absoluteString, n]];
}
static void masks(const char *what, NSURL *face, NSSet *keys) { for (unsigned m = 0; m <= 7; m++) show(what, face, keys, m); }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    void *l = dlopen(REGISTRY, RTLD_NOW); getScope = dlsym(l, "XTGetScopeForFont"); copyProperties = dlsym(l, "XTCopyPropertiesForFont");
    E = *(NSString **)dlsym(l, "kXTFontPropertyEnabled"); F = *(NSString **)dlsym(l, "kXTFontPropertyFamilyName");
    NSSet *both = [NSSet setWithObjects:E, F, nil];
    NSURL *sys = faceOf([NSURL fileURLWithPath:@"/System/Library/Fonts/Supplemental/Arial.ttf"]);
    masks("system both", sys, both);
    show("system unknown+family", sys, [NSSet setWithObjects:@"NoSuchKeyXq", F, nil], 6);
    show("system unknown only", sys, [NSSet setWithObject:@"NoSuchKeyXq"], 6);
    show("system empty", sys, [NSSet set], 6);
    show("system many", sys, [NSSet setWithObjects:E, F, (id)kCTFontNameAttribute, (id)kCTFontURLAttribute, (id)kCTFontCopyrightNameKey, (id)kCTFontFormatAttribute, (id)kCTFontRegistrationScopeAttribute, (id)kCTFontPriorityAttribute, (id)kCTFontStyleNameAttribute, (id)kCTFontDisplayNameAttribute, (id)kCTFontEnabledAttribute, (id)kCTFontDownloadedAttribute, nil], 6);
    CTFontManagerScope scopes[] = { kCTFontManagerScopeProcess, kCTFontManagerScopeUser, kCTFontManagerScopeSession }; const char *names[] = { "process", "user", "session" };
    for (int i = 0; i < 3; i++) {
        NSURL *file = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingFormat:@"copy%d.ttf", i]];
        [[NSData dataWithContentsOfFile:@"Test.ttf"] writeToURL:file atomically:YES];
        NSURL *face = faceOf(file); CFErrorRef e = NULL;
        printf("register %s: %d\n", names[i], CTFontManagerRegisterFontsForURL((CFURLRef)file, scopes[i], &e)); if (e) { CFShow(e); e = NULL; }
        masks(names[i], face, both);
        show([[NSString stringWithFormat:@"%s unknown+family", names[i]] UTF8String], face, [NSSet setWithObjects:@"NoSuchKeyXq", F, nil], 7);
        NSArray *d = (NSArray *)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)file);
        CTFontManagerEnableFontDescriptors((CFArrayRef)d, false); [NSThread sleepForTimeInterval:0.5];
        masks([[NSString stringWithFormat:@"%s disabled", names[i]] UTF8String], face, both);
        CTFontManagerEnableFontDescriptors((CFArrayRef)d, true);
        printf("unregister %d\n", CTFontManagerUnregisterFontsForURL((CFURLRef)file, scopes[i], NULL));
        show("after", face, both, 7);
    }
    return 0;
} }
