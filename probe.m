// Black-box probe: public CoreText/AppKit API, plus calls of two named CoreText symbols and one named selector.
#import <AppKit/AppKit.h>
#import <CoreText/CoreText.h>
#include <dlfcn.h>
#include <stdio.h>

static const char *str(CFTypeRef v) {
    if (!v) return "NULL";
    if (CFGetTypeID(v) == CFNumberGetTypeID())
        return [[NSString stringWithFormat:@"CFNumber(type=%ld value=%@)", (long)CFNumberGetType(v), (__bridge id)v] UTF8String];
    if (CFGetTypeID(v) == CFStringGetTypeID()) return [[NSString stringWithFormat:@"\"%@\"", (__bridge id)v] UTF8String];
    return "other type";
}
static void prio(const char *label, CTFontDescriptorRef d) {
    if (!d) { printf("prio %s: no descriptor\n", label); return; }
    CFTypeRef p = CTFontDescriptorCopyAttribute(d, kCTFontPriorityAttribute);
    CFDictionaryRef all = CTFontDescriptorCopyAttributes(d);
    printf("prio %s: %s in-attributes=%d\n", label, str(p), all && CFDictionaryContainsKey(all, kCTFontPriorityAttribute));
}
static void prioURL(const char *label, NSURL *url) {
    NSArray *ds = CFBridgingRelease(CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)url));
    prio(label, (__bridge CTFontDescriptorRef)ds.firstObject);
}
static CTFontRef fontNamed(NSString *n, CGFloat size) {
    if ([n isEqual:@"system"]) return CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, size, NULL);
    CTFontRef f = CTFontCreateWithName((__bridge CFStringRef)n, size, NULL);
    NSString *got = CFBridgingRelease(CTFontCopyPostScriptName(f));
    if (![got isEqual:n]) { printf("font %s: got %s\n", n.UTF8String, got.UTF8String); return NULL; }
    return f;
}
int main(int argc, char **argv) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        NSString *mode = @(argv[1]);
        if ([mode isEqual:@"prio"]) {
            printf("constants system=%d network=%d computer=%d user=%d dynamic=%d process=%d\n", (int)kCTFontPrioritySystem,
                   (int)kCTFontPriorityNetwork, (int)kCTFontPriorityComputer, (int)kCTFontPriorityUser,
                   (int)kCTFontPriorityDynamic, (int)kCTFontPriorityProcess);
            for (NSString *n in @[@"system", @"Helvetica", @"Menlo-Regular", @"TimesNewRomanPSMT"]) {
                CTFontRef f = fontNamed(n, 12);
                if (f) prio([@"font " stringByAppendingString:n].UTF8String, CTFontCopyFontDescriptor(f));
                if (![n isEqual:@"system"])
                    prio([@"by-name " stringByAppendingString:n].UTF8String, CTFontDescriptorCreateWithNameAndSize((__bridge CFStringRef)n, 12));
            }
            prio("family-only Helvetica", CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{(id)kCTFontFamilyNameAttribute: @"Helvetica"}));
            prio("empty", CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{}));
            prio("explicit 5", CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{(id)kCTFontNameAttribute: @"Helvetica", (id)kCTFontPriorityAttribute: @5}));
        } else if ([mode isEqual:@"reg"]) {
            NSURL *url = [NSURL fileURLWithPath:@(argv[2])];
            int scope = atoi(argv[3]);
            prioURL("file before registration", url);
            CTFontDescriptorRef data = CTFontManagerCreateFontDescriptorFromData((__bridge CFDataRef)[NSData dataWithContentsOfURL:url]);
            prio("from data", data);
            CFErrorRef err = NULL;
            bool ok = scope < 0 ? true : CTFontManagerRegisterFontsForURL((__bridge CFURLRef)url, scope, &err);
            printf("register scope=%d ok=%d code=%ld\n", scope, ok, err ? CFErrorGetCode(err) : 0L);
            prioURL("file after registration", url);
            NSArray *ds = CFBridgingRelease(CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)url));
            NSString *name = ds.count ? CFBridgingRelease(CTFontDescriptorCopyAttribute((__bridge CTFontDescriptorRef)ds[0], kCTFontNameAttribute)) : @"?";
            NSArray *m = CFBridgingRelease(CTFontCollectionCreateMatchingFontDescriptors(CTFontCollectionCreateFromAvailableFonts(NULL)));
            int seen = 0;
            for (id d in m) {
                NSString *n = CFBridgingRelease(CTFontDescriptorCopyAttribute((__bridge CTFontDescriptorRef)d, kCTFontNameAttribute));
                if ([n isEqual:name]) { seen++; prio("in available fonts", (__bridge CTFontDescriptorRef)d); }
            }
            printf("listed %d times\n", seen);
        } else if ([mode isEqual:@"height"]) {
            SEL s = NSSelectorFromString(@"lineHeight");
            NSLayoutManager *lm = [NSLayoutManager new];
            for (NSString *n in @[@"system", @"Helvetica", @"Menlo-Regular", @"TimesNewRomanPSMT", @"HiraginoSans-W3"])
                for (NSNumber *size in @[@11, @12, @13.5, @17, @36]) {
                    CTFontRef f = fontNamed(n, size.doubleValue);
                    if (!f) continue;
                    NSFont *ns = (__bridge NSFont *)f;
                    BOOL r = [ns respondsToSelector:s];
                    CGFloat h = r ? ((CGFloat(*)(id, SEL))[ns methodForSelector:s])(ns, s) : -1;
                    printf("height %s %g: responds=%d lineHeight=%.6f ascent=%.6f descent=%.6f leading=%.6f layoutManager=%.6f\n",
                           n.UTF8String, size.doubleValue, r, h, CTFontGetAscent(f), CTFontGetDescent(f), CTFontGetLeading(f), [lm defaultLineHeightForFont:ns]);
                }
            NSFont *a = [NSFont fontWithName:@"Helvetica" size:12];
            printf("NSFont fontWithName responds=%d systemFont responds=%d\n", [a respondsToSelector:s], [[NSFont systemFontOfSize:12] respondsToSelector:s]);
        } else if ([mode isEqual:@"sample"]) {
            // sample <2|3 arguments> <font> <languages, comma separated, "none" for NULL, "empty">
            void *fn = dlsym(RTLD_DEFAULT, "CTFontCopySampleStringWithLanguages");
            if (!fn) { printf("sample: no symbol\n"); return 0; }
            CTFontRef f = fontNamed(@(argv[3]), 12);
            if (!f) return 0;
            NSString *l = @(argv[4]);
            NSArray *langs = [l isEqual:@"none"] ? nil : [l isEqual:@"empty"] ? @[] : [l componentsSeparatedByString:@","];
            CFTypeRef own = CTFontCopyName(f, kCTFontSampleTextNameKey), r, out = NULL;
            if (argv[2][0] == '2') r = ((CFTypeRef(*)(CTFontRef, CFArrayRef))fn)(f, (__bridge CFArrayRef)langs);
            else r = ((CFTypeRef(*)(CTFontRef, CFArrayRef, CFTypeRef *))fn)(f, (__bridge CFArrayRef)langs, &out);
            printf("sample%s %s [%s] own-text=%s -> %s", argv[2], argv[3], argv[4], str(own), str(r));
            printf(" third=%s\n", str(out));
        } else if ([mode isEqual:@"lang"]) {
            void *fn = dlsym(RTLD_DEFAULT, "CTCopySampleStringForLanguage");
            if (!fn) { printf("lang: no symbol\n"); return 0; }
            CFTypeRef r = ((CFTypeRef(*)(CFStringRef))fn)(strcmp(argv[2], "none") ? (__bridge CFStringRef)@(argv[2]) : NULL);
            printf("lang %s -> %s\n", argv[2], str(r));
        }
    }
    return 0;
}
