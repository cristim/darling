// Values of CTFontCopySampleStringWithLanguages(font, languages, object or NULL, out language) and CTCopySampleStringForLanguage(language, integer).
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
static char label[500];
static void fault(int s, siginfo_t *i, void *c) { char b[600]; int n = snprintf(b, sizeof b, "%s -> signal %d address %p\n", label, s, i->si_addr); write(1, b, n); _exit(0); }
static const char *show(CFTypeRef r) {
    if (!r) return "NULL";
    if (CFGetTypeID(r) != CFStringGetTypeID()) return "not a string";
    return [[[(__bridge NSString *)r stringByReplacingOccurrencesOfString:@"\n" withString:@"\\n"] stringByReplacingOccurrencesOfString:@"\r" withString:@"\\r"] UTF8String];
}
typedef CFTypeRef (*W)(CTFontRef, CFArrayRef, const void *, CFStringRef *);
typedef CFTypeRef (*L)(CFStringRef, long);
static CTFontRef font(NSString *n) {
    if ([n isEqual:@"system"]) return CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 12, NULL);
    CTFontRef f = CTFontCreateWithName((__bridge CFStringRef)n, 12, NULL);
    NSString *got = CFBridgingRelease(CTFontCopyPostScriptName(f));
    if (![got isEqual:n]) { printf("(%s is %s)\n", n.UTF8String, got.UTF8String); }
    return f;
}
int main(int argc, char **argv) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0);
        struct sigaction a = {0}; a.sa_sigaction = fault; a.sa_flags = SA_SIGINFO;
        int sigs[] = {SIGSEGV, SIGBUS, SIGILL, SIGTRAP, SIGABRT}; for (int i = 0; i < 5; i++) sigaction(sigs[i], &a, 0);
        W w = (W)dlsym(RTLD_DEFAULT, "CTFontCopySampleStringWithLanguages"); L l = (L)dlsym(RTLD_DEFAULT, "CTCopySampleStringForLanguage");
        NSString *mode = @(argv[1]);
        NSArray *langs = argc > 3 ? ([@(argv[3]) isEqual:@"none"] ? nil : [@(argv[3]) isEqual:@"empty"] ? @[] : [@(argv[3]) componentsSeparatedByString:@","]) : nil;
        if ([mode isEqual:@"third"]) {        // third <font> <langs> <kind>
            NSString *k = @(argv[4]);
            id t = [k isEqual:@"string"] ? @"Hello" : [k isEqual:@"empty-string"] ? @"" : [k isEqual:@"array-en"] ? @[@"en"] : [k isEqual:@"array-ja"] ? @[@"ja"] : [k isEqual:@"array-hello"] ? @[@"Hello", @"World"]
                : [k isEqual:@"empty-array"] ? @[] : [k isEqual:@"set"] ? [NSSet setWithObject:@"en"] : [k isEqual:@"dict"] ? @{@"en": @"Hello"} : [k isEqual:@"number"] ? @1 : [k isEqual:@"locale"] ? [NSLocale localeWithLocaleIdentifier:@"en"]
                : [k isEqual:@"mutable-array"] ? [NSMutableArray array] : nil;
            snprintf(label, sizeof label, "third %s [%s] %s", argv[2], argv[3], argv[4]);
            CFStringRef out = NULL; CFTypeRef r = w(font(@(argv[2])), (__bridge CFArrayRef)langs, (__bridge const void *)t, &out);
            printf("%s -> %s | out=%s | third after=%s\n", label, show(r), show(out), [[[t description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String]);
        } else if ([mode isEqual:@"kind"]) {  // kind <lang> x <integer>
            snprintf(label, sizeof label, "kind %s %s", argv[2], argv[4]);
            printf("%s -> %s\n", label, show(l((__bridge CFStringRef)@(argv[2]), atol(argv[4]))));
        } else if ([mode isEqual:@"langs"]) { // every language, function L with 0
            for (NSString *x in [@(argv[2]) componentsSeparatedByString:@","]) {
                snprintf(label, sizeof label, "lang %s", x.UTF8String);
                printf("%s -> %s\n", label, show(l((__bridge CFStringRef)x, 0)));
            }
            strcpy(label, "lang NULL"); printf("lang NULL -> %s\n", show(l(NULL, 0)));
        } else if ([mode isEqual:@"fonts"]) { // fonts <fonts> : all language lists with NULL third
            for (NSString *n in [@(argv[2]) componentsSeparatedByString:@","]) {
                CTFontRef f = font(n);
                NSArray *own = CFBridgingRelease(CTFontCopySupportedLanguages(f));
                printf("font %s: own sample name=%s, first languages=%s\n", n.UTF8String, show((CFTypeRef)CTFontCopyName(f, kCTFontSampleTextNameKey)),
                       [[[own subarrayWithRange:NSMakeRange(0, MIN(own.count, 5u))] componentsJoinedByString:@","] UTF8String]);
                for (id s in @[@"none", @[], @[@"en"], @[@"ja"], @[@"ar"], @[@"ru"], @[@"en", @"ja"], @[@"ja", @"en"], @[@"xx"], @[@"xx", @"ru"]]) {
                    NSArray *ls = [s isKindOfClass:[NSArray class]] ? s : nil;
                    NSString *t = ls ? [ls componentsJoinedByString:@","] : @"NULL";
                    snprintf(label, sizeof label, "with %s [%s]", n.UTF8String, t.UTF8String);
                    CFStringRef out = NULL; CFTypeRef r = w(f, (__bridge CFArrayRef)ls, NULL, &out);
                    printf("%s -> %s | out=%s\n", label, show(r), show(out));
                }
            }
        } else if ([mode isEqual:@"avail"]) { // fonts of the system that carry their own sample text
            NSArray *ds = CFBridgingRelease(CTFontCollectionCreateMatchingFontDescriptors(CTFontCollectionCreateFromAvailableFonts(NULL)));
            int n = 0;
            for (id d in ds) {
                CTFontRef f = CTFontCreateWithFontDescriptor((__bridge CTFontDescriptorRef)d, 12, NULL);
                CFStringRef own = CTFontCopyName(f, kCTFontSampleTextNameKey);
                if (own && n++ < 6) {
                    CFStringRef out = NULL; NSString *name = CFBridgingRelease(CTFontCopyPostScriptName(f));
                    snprintf(label, sizeof label, "own %s", name.UTF8String);
                    printf("%s own=%s", label, show(own)); printf(" NULL->%s", show(w(f, NULL, NULL, &out))); printf(" [en]->%s\n", show(w(f, (__bridge CFArrayRef)@[@"en"], NULL, &out)));
                }
                CFRelease(f);
            }
            printf("own sample text: %d of %lu fonts\n", n, ds.count);
        } else if ([mode isEqual:@"nullfont"]) {
            strcpy(label, "null font"); CFStringRef out = NULL; printf("null font -> %s\n", show(w(NULL, (__bridge CFArrayRef)@[@"en"], NULL, &out)));
        }
    }
    return 0;
}
