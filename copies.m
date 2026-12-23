// CTFontDescriptorIsVisible for copies with changed attributes, hidden fonts asked for by name, matched and registered
// fonts, and descriptors taken from fonts. Prints names and answers only.
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
static bool (*visible)(CTFontDescriptorRef);
static NSString *attr(CTFontDescriptorRef d, CFStringRef k) { return [[(id)CTFontDescriptorCopyAttribute(d, k) autorelease] description]; }
static void show(NSString *what, CTFontDescriptorRef d) {
    if (!d) { printf("%-58s no descriptor\n", what.UTF8String); return; }
    printf("%-58s visible=%d name=%s family=%s\n", what.UTF8String, visible(d), attr(d, kCTFontNameAttribute).UTF8String, attr(d, kCTFontFamilyNameAttribute).UTF8String);
}
static CTFontDescriptorRef with(NSDictionary *a) { return CTFontDescriptorCreateWithAttributes((CFDictionaryRef)a); }
static CTFontDescriptorRef copy(CTFontDescriptorRef d, NSDictionary *a) { return CTFontDescriptorCreateCopyWithAttributes(d, (CFDictionaryRef)a); }
static void all(NSString *what, CTFontDescriptorRef d) {
    id fam = (id)kCTFontFamilyNameAttribute, name = (id)kCTFontNameAttribute;
    show(what, d);
    show([what stringByAppendingString:@", copy with family .X"], copy(d, @{fam: @".X"}));
    show([what stringByAppendingString:@", copy with family Helvetica"], copy(d, @{fam: @"Helvetica"}));
    show([what stringByAppendingString:@", copy with name Helvetica"], copy(d, @{name: @"Helvetica"}));
    show([what stringByAppendingString:@", copy with size"], copy(d, @{(id)kCTFontSizeAttribute: @20}));
    CTFontRef f = CTFontCreateWithFontDescriptor(d, 12, NULL);
    show([what stringByAppendingString:@", descriptor of its font"], CTFontCopyFontDescriptor(f));
    show([what stringByAppendingString:@", matching descriptor"], CTFontDescriptorCreateMatchingFontDescriptor(d, NULL));
}
static CTFontDescriptorRef fromFile(NSString *path, NSString *name) {
    for (id d in (NSArray *)CTFontManagerCreateFontDescriptorsFromURL((CFURLRef)[NSURL fileURLWithPath:path]))
        if (!name || [attr((CTFontDescriptorRef)d, kCTFontNameAttribute) isEqual:name]) return (CTFontDescriptorRef)d;
    return NULL;
}
int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0); visible = dlsym(RTLD_DEFAULT, "CTFontDescriptorIsVisible");
        NSString *aqua = nil;
        for (NSString *p in [[NSFileManager defaultManager] enumeratorAtPath:@"/System/Library/Fonts"])
            if ([@[@"ttf", @"ttc", @"otf"] containsObject:p.pathExtension.lowercaseString] && fromFile([@"/System/Library/Fonts" stringByAppendingPathComponent:p], @"AquaKana")) aqua = [@"/System/Library/Fonts" stringByAppendingPathComponent:p];
        NSString *andale = @"/System/Library/Fonts/Supplemental/Andale Mono.ttf";
        for (NSString *n in @[@"AquaKana", @"LastResort", @".AppleSDGothicNeoI-Regular"]) {
            CTFontDescriptorRef d = with(@{(id)kCTFontNameAttribute: n}); show([@"asked by name: " stringByAppendingString:n], d);
            CTFontRef f = CTFontCreateWithName((CFStringRef)n, 12, NULL); show([@"  descriptor of the font it gives: " stringByAppendingString:n], CTFontCopyFontDescriptor(f));
        }
        for (NSString *n in @[@".Aqua Kana", @".LastResort", @".AppleSystemUIFont"]) show([@"asked by family: " stringByAppendingString:n], with(@{(id)kCTFontFamilyNameAttribute: n}));
        if (aqua) all(@"AquaKana from file", fromFile(aqua, @"AquaKana"));
        all(@"Andale from file", fromFile(andale, nil));
        NSMutableData *data = [NSMutableData dataWithContentsOfFile:andale];
        all(@"Andale from data", CTFontManagerCreateFontDescriptorFromData((CFDataRef)data));
        // the same font with a family that starts with a period (each copy of "Andale" loses its first letter; the PostScript name keeps its own)
        NSStringEncoding enc[] = {NSASCIIStringEncoding, NSUTF16BigEndianStringEncoding};
        for (int i = 0; i < 2; i++) { NSData *n = [@"Andale Mono" dataUsingEncoding:enc[i]]; NSRange l = NSMakeRange(0, data.length), r;
            while ((r = [data rangeOfData:n options:0 range:l]).location != NSNotFound) { ((char *)data.mutableBytes)[r.location + i] = '.'; l = NSMakeRange(NSMaxRange(r), data.length - NSMaxRange(r)); } }
        all(@"hidden Andale from data", CTFontManagerCreateFontDescriptorFromData((CFDataRef)data));
        NSString *file = [NSTemporaryDirectory() stringByAppendingPathComponent:@"hidden.ttf"]; [data writeToFile:file atomically:YES]; NSURL *u = [NSURL fileURLWithPath:file];
        printf("registered: %d\n", CTFontManagerRegisterFontsForURL((CFURLRef)u, kCTFontManagerScopeProcess, NULL));
        show(@"hidden Andale from file, registered", fromFile(file, nil));
        show(@"registered, asked by name AndaleMono", with(@{(id)kCTFontNameAttribute: @"AndaleMono"}));
        CTFontCollectionRef c = CTFontCollectionCreateFromAvailableFonts(NULL); int dots = 0;
        for (id d in (NSArray *)CTFontCollectionCreateMatchingFontDescriptors(c)) if ([attr((CTFontDescriptorRef)d, kCTFontFamilyNameAttribute) hasPrefix:@"."]) { dots++; show(@"  in the collection", (CTFontDescriptorRef)d); }
        printf("dot families in the available fonts: %d\nPROBE DONE\n", dots);
    }
    return 0;
}
