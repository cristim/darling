// Black-box calls of four CoreText functions that have no public documentation. It prints only font names and answers.
// Each group runs in its own process (the program starts itself again), since a wrong guess of the arguments may crash.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <spawn.h>
#include <sys/wait.h>
extern char **environ;

static NSString *attr(CTFontDescriptorRef d, CFStringRef key) {
    return [(id)CTFontDescriptorCopyAttribute(d, key) autorelease];
}
static unsigned long (*visible)(CTFontDescriptorRef);
static NSSet *families;

static void show(const char *what, CTFontDescriptorRef d) {
    unsigned long r = visible(d);
    printf("%-46s raw=%#lx low8=%u name=%s family=%s listed=%d\n", what, r, (unsigned)(r & 0xff),
           [[attr(d, kCTFontNameAttribute) description] UTF8String], [[attr(d, kCTFontFamilyNameAttribute) description] UTF8String],
           (int)[families containsObject:attr(d, kCTFontFamilyNameAttribute) ?: @""]);
}
static CTFontDescriptorRef with(NSDictionary *a) { return CTFontDescriptorCreateWithAttributes((CFDictionaryRef)a); }

static void table(const char *title, NSArray *ds) {
    NSCountedSet *count = [NSCountedSet set]; NSMutableDictionary *examples = [NSMutableDictionary dictionary];
    for (id o in ds) {
        CTFontDescriptorRef d = (CTFontDescriptorRef)o;
        NSString *n = attr(d, kCTFontNameAttribute), *f = attr(d, kCTFontFamilyNameAttribute);
        NSString *k = [NSString stringWithFormat:@"visible=%d dotName=%d dotFamily=%d familyListed=%d enabled=%@", (int)(visible(d) & 0xff),
                       [n hasPrefix:@"."], [f hasPrefix:@"."], [families containsObject:f ?: @""], attr(d, kCTFontEnabledAttribute)];
        [count addObject:k];
        NSMutableArray *e = examples[k]; if (!e) e = examples[k] = [NSMutableArray array];
        if (e.count < 6) [e addObject:[NSString stringWithFormat:@"%@ (%@)", n, f]];
    }
    printf("-- %s: %lu descriptors\n", title, (unsigned long)ds.count);
    for (NSString *k in [[count allObjects] sortedArrayUsingSelector:@selector(compare:)])
        printf("%5lu  %s  e.g. %s\n", (unsigned long)[count countForObject:k], k.UTF8String, [[examples[k] componentsJoinedByString:@", "] UTF8String]);
}

static void groupVisible(void) {
    CTFontCollectionRef c = CTFontCollectionCreateFromAvailableFonts(NULL);
    table("available fonts", [(id)CTFontCollectionCreateMatchingFontDescriptors(c) autorelease]);
    NSMutableArray *files = [NSMutableArray array];
    for (NSString *dir in @[@"/System/Library/Fonts", @"/Library/Fonts"])
        for (NSString *p in [[NSFileManager defaultManager] enumeratorAtPath:dir]) {
            NSString *x = p.pathExtension.lowercaseString;
            if ([@[@"ttf", @"ttc", @"otf", @"otc"] containsObject:x])
                [files addObjectsFromArray:[(id)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)[NSURL fileURLWithPath:[dir stringByAppendingPathComponent:p]]) autorelease] ?: @[]];
        }
    table("descriptors read from font files", files);
}
static void groupMade(void) {
    show("name Helvetica", CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica"), 12));
    show("name .SFNS-Regular", CTFontDescriptorCreateWithNameAndSize(CFSTR(".SFNS-Regular"), 12));
    show("name NoSuchFont", CTFontDescriptorCreateWithNameAndSize(CFSTR("NoSuchFont"), 12));
    show("name .NoSuchFont", CTFontDescriptorCreateWithNameAndSize(CFSTR(".NoSuchFont"), 12));
    show("no attributes", with(@{}));
    show("size only", with(@{(id)kCTFontSizeAttribute: @12}));
    show("family Helvetica", with(@{(id)kCTFontFamilyNameAttribute: @"Helvetica"}));
    show("family .NoSuch", with(@{(id)kCTFontFamilyNameAttribute: @".NoSuch"}));
    show("name Helvetica, family .X", with(@{(id)kCTFontNameAttribute: @"Helvetica", (id)kCTFontFamilyNameAttribute: @".X"}));
    show("name .X, family Helvetica", with(@{(id)kCTFontNameAttribute: @".X", (id)kCTFontFamilyNameAttribute: @"Helvetica"}));
    show("name Helvetica, display name .X", with(@{(id)kCTFontNameAttribute: @"Helvetica", (id)kCTFontDisplayNameAttribute: @".X"}));
    show("name Helvetica, enabled 0", with(@{(id)kCTFontNameAttribute: @"Helvetica", (id)kCTFontEnabledAttribute: @0}));
    CTFontRef ui = CTFontCreateUIFontForLanguage(kCTFontUIFontSystem, 12, NULL);
    show("descriptor of the system UI font", CTFontCopyFontDescriptor(ui));
    CTFontRef h = CTFontCreateWithName(CFSTR("Helvetica"), 12, NULL);
    show("descriptor of a Helvetica font", CTFontCopyFontDescriptor(h));
}
static void groupNull(void) { printf("NULL raw=%#lx\n", visible(NULL)); }
static void groupAscent(void) {
    double (*f)(CTFontRef) = dlsym(RTLD_DEFAULT, "CTFontGetDefaultAscent");
    for (NSString *n in @[@"Helvetica", @"Menlo-Regular", @"Times-Roman", @"HiraginoSans-W3", @"AppleColorEmoji", @"Zapfino"])
        for (NSNumber *s in @[@12, @24]) {
            CTFontRef t = CTFontCreateWithName((CFStringRef)n, s.doubleValue, NULL);
            printf("DefaultAscent %s %g: %.6f (ascent %.6f descent %.6f leading %.6f)\n", n.UTF8String, s.doubleValue, f(t), CTFontGetAscent(t), CTFontGetDescent(t), CTFontGetLeading(t));
        }
}
static void groupGlyph(void) {
    id (*f)(CTFontRef, CGGlyph) = dlsym(RTLD_DEFAULT, "CTFontCopyStringForGlyph");
    CTFontRef t = CTFontCreateWithName(CFSTR("Helvetica"), 12, NULL);
    UniChar ch[] = {'A', 'b', ' ', 0xe9}; CGGlyph g[4]; CTFontGetGlyphsForCharacters(t, ch, g, 4);
    for (int i = 0; i < 6; i++) {
        CGGlyph q = i < 4 ? g[i] : i == 4 ? 0 : 65000; id r = f(t, q);
        printf("StringForGlyph %u (char %#x): %s %s\n", q, i < 4 ? ch[i] : 0, r ? [NSStringFromClass([r class]) UTF8String] : "nil", [[r description] UTF8String]);
    }
}
static void groupName(void) {
    id (*f)(CTFontDescriptorRef, CFStringRef) = dlsym(RTLD_DEFAULT, "CTFontDescriptorCopyName");
    CTFontDescriptorRef d = CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica-Bold"), 12);
    CFStringRef keys[] = {kCTFontFamilyNameKey, kCTFontFullNameKey, kCTFontPostScriptNameKey, kCTFontSubFamilyNameKey, kCTFontCopyrightNameKey, kCTFontNameAttribute};
    for (int i = 0; i < 6; i++) { id r = f(d, keys[i]); printf("DescriptorCopyName %s: %s %s\n", [(id)keys[i] UTF8String], r ? [NSStringFromClass([r class]) UTF8String] : "nil", [[r description] UTF8String]); fflush(stdout); }
}

int main(int argc, char **argv) {
    @autoreleasepool {
        void (*groups[])(void) = {groupVisible, groupMade, groupNull, groupAscent, groupGlyph, groupName};
        const char *names[] = {"visible", "made", "null", "ascent", "glyph", "name"};
        if (argc > 1) {
            visible = dlsym(RTLD_DEFAULT, "CTFontDescriptorIsVisible");
            families = [NSSet setWithArray:[(id)CTFontManagerCopyAvailableFontFamilyNames() autorelease]];
            setvbuf(stdout, NULL, _IOLBF, 0);
            groups[atoi(argv[1])]();
            return 0;
        }
        printf("macOS %s\n", [[[NSProcessInfo processInfo] operatingSystemVersionString] UTF8String]);
        for (int i = 0; i < 6; i++) {
            char n[4]; snprintf(n, sizeof n, "%d", i); char *a[] = {argv[0], n, NULL}; pid_t p; int st = 0;
            printf("== %s\n", names[i]); fflush(stdout);
            if (posix_spawn(&p, argv[0], NULL, NULL, a, environ)) return 1;
            waitpid(p, &st, 0); printf("== %s status %#x\n", names[i], st);
        }
    }
    return 0;
}
