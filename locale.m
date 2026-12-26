#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
@interface NSLocale (P)
+ (NSArray *)_globalPreferredLanguages;
@end
@interface Sub : NSLocale
@end
@implementation Sub
+ (NSArray *)preferredLanguages { return @[@"over-RIDE"]; }
@end
static NSString *one(id a) { return [[a description] stringByReplacingOccurrencesOfString:@"\n" withString:@""]; }
int main(int argc, char **argv) {
    @autoreleasepool {
        SEL sel = @selector(_globalPreferredLanguages);
        // PROVIDERS: libraries to load in turn, one path a line, until one brings the method
        const char *list = getenv("PROVIDERS");
        for (NSString *path in [list ? @(list) : @"" componentsSeparatedByString:@"\n"]) {
            if (class_getClassMethod([NSLocale class], sel)) break;
            if (path.length) dlopen(path.UTF8String, RTLD_LAZY);
            if (class_getClassMethod([NSLocale class], sel)) printf("  appears after loading %s\n", path.UTF8String);
        }
        Dl_info info = {0};
        Method found = class_getClassMethod([NSLocale class], sel);
        if (found && dladdr((void *)method_getImplementation(found), &info)) printf("  implemented in %s\n", info.dli_fname);
        Method m = class_getClassMethod([NSLocale class], @selector(_globalPreferredLanguages));
        printf("[%s] type %s\n", argc > 1 ? argv[1] : "", m ? method_getTypeEncoding(m) : "missing");
        if (!m) return 1;
        id saved = CFBridgingRelease(CFPreferencesCopyValue(CFSTR("AppleLanguages"), kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
        id cases[] = { saved, nil, @[], @"fr-FR", @[@"fr-FR"], @[@"zh_Hans_CN", @"pt"], @[@5, @"pt"], @[@"en-US", @"en-US"], @[@""] };
        for (size_t i = 0; i < sizeof cases / sizeof *cases; i++) {
            CFPreferencesSetValue(CFSTR("AppleLanguages"), (__bridge CFTypeRef)cases[i], kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
            CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
            id now = CFBridgingRelease(CFPreferencesCopyValue(CFSTR("AppleLanguages"), kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
            printf("  set %s, reads %s:", one(cases[i]).UTF8String, one(now).UTF8String);
            @try { id g = [NSLocale _globalPreferredLanguages]; printf(" global=%s (%s)\n", one(g).UTF8String, object_getClassName(g)); } @catch (NSException *e) { printf(" %s\n", e.reason.UTF8String); }
        }
        CFPreferencesSetValue(CFSTR("AppleLanguages"), (__bridge CFTypeRef)saved, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
        CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    }
}
