// CTFontCopySampleStringWithLanguages(font, kind, languages, out language) and CTCopySampleStringForLanguage(language, kind).
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
static const char *show(CFTypeRef r) {
    if (!r) return "NULL";
    return [[(__bridge NSString *)r stringByReplacingOccurrencesOfString:@"\n" withString:@"\\n"] UTF8String];
}
typedef CFTypeRef (*W)(CTFontRef, long, CFArrayRef, CFStringRef *);
typedef CFTypeRef (*L)(CFStringRef, long);
int main(int argc, char **argv) {
    @autoreleasepool {
        W w = (W)dlsym(RTLD_DEFAULT, "CTFontCopySampleStringWithLanguages"); L l = (L)dlsym(RTLD_DEFAULT, "CTCopySampleStringForLanguage");
        if (argv[1][0] == 'l') {
            NSMutableOrderedSet *all = [NSMutableOrderedSet orderedSetWithArray:[[NSLocale ISOLanguageCodes] sortedArrayUsingSelector:@selector(compare:)]];
            [all addObjectsFromArray:@[@"zh-Hans", @"zh-Hant", @"zh-Hans-CN", @"zh-Hant-TW", @"zh-Hant-HK", @"zh-TW", @"zh_TW", @"zh-HK", @"en-US", @"en_US", @"EN", @"ja-JP", @"pt-BR", @"sr-Latn", @"sr-Cyrl", @"ru-RU", @"uz-Arab", @"az-Cyrl", @"pa-Arab", @"yue-Hant", @"Zsye", @"und", @"mul"]];
            for (NSString *x in all) {
                CFStringRef s = (__bridge CFStringRef)x; NSString *a = CFBridgingRelease(l(s, 0));
                if (a.length == 0) continue;
                printf("L %s | 0=%s | 1=%s | 2=%s\n", x.UTF8String, show((__bridge CFTypeRef)a), show(l(s, 1)), show(l(s, 2)));
            }
        } else if (argv[1][0] == 'k') {
            for (NSString *n in @[@"Helvetica", @"HiraginoSans-W3", @"Symbol", @"AppleColorEmoji"]) {
                CTFontRef f = CTFontCreateWithName((__bridge CFStringRef)n, 12, NULL);
                for (long k = -1; k < 6; k++) { CFStringRef o = NULL; CFTypeRef r = w(f, k, NULL, &o); printf("K %s kind %ld -> %s out=%s\n", n.UTF8String, k, show(r), show(o)); }
                printf("K %s no out -> %s\n", n.UTF8String, show(w(f, 1, NULL, NULL)));
            }
        } else if (argv[1][0] == 'p') {
            for (NSString *n in @[@"Helvetica", @"Times-Roman", @"Menlo-Regular", @"ArialUnicodeMS", @"HiraginoSans-W3", @"PingFangSC-Regular", @"PingFangTC-Regular", @"AppleSDGothicNeo-Regular", @"GeezaPro", @"Thonburi", @"KohinoorDevanagari-Regular", @"ArialHebrew", @"STIXGeneral-Regular", @"LucidaGrande"]) {
                CTFontRef f = CTFontCreateWithName((__bridge CFStringRef)n, 12, NULL);
                NSArray *own = CFBridgingRelease(CTFontCopySupportedLanguages(f));
                CFStringRef full = CTFontCopyName(f, kCTFontPostScriptNameKey);
                printf("P %s (%s): %lu languages: %s\n", n.UTF8String, show(full), own.count, [own componentsJoinedByString:@","].UTF8String);
                for (id s in @[@"-", @[], @[@"en"], @[@"en-US"], @[@"en-GB"], @[@"ja"], @[@"ja-JP"], @[@"ar"], @[@"ru"], @[@"ru-RU", @"en"], @[@"el"], @[@"de"], @[@"de-CH"], @[@"fr"], @[@"ko"], @[@"zh-Hans"], @[@"zh-Hans-CN"], @[@"zh-Hant-TW"], @[@"zh"], @[@"hi"], @[@"th"], @[@"ja", @"ru"], @[@"ru", @"ja"], @[@"en", @"ja"], @[@"ja", @"en"], @[@"xx", @"ru"], @[@"xx"], @[@"ro"], @[@"ro", @"de"], @[@"af"]]) {
                    NSArray *ls = [s isKindOfClass:[NSArray class]] ? s : nil;
                    CFStringRef o = NULL; CFTypeRef r = w(f, 1, (__bridge CFArrayRef)ls, &o);
                    printf("P %s [%s] -> %s out=%s\n", n.UTF8String, ls ? [ls componentsJoinedByString:@","].UTF8String : "NULL", show(r), show(o));
                }
            }
        }
    }
    return 0;
}
