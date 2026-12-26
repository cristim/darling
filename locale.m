#import <Foundation/Foundation.h>
#import <objc/runtime.h>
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
        Method m = class_getClassMethod([NSLocale class], @selector(_globalPreferredLanguages));
        printf("[%s] type %s\n", argc > 1 ? argv[1] : "", m ? method_getTypeEncoding(m) : "missing");
        if (!m) return 1;
        id g = [NSLocale _globalPreferredLanguages];
        printf("  global=%s preferred=%s sub=%s class=%s mutable=%d\n", one(g).UTF8String, one([NSLocale preferredLanguages]).UTF8String,
               one([Sub _globalPreferredLanguages]).UTF8String, object_getClassName(g), [g isKindOfClass:[NSMutableArray class]]);
        id v = CFBridgingRelease(CFPreferencesCopyValue(CFSTR("AppleLanguages"), kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
        printf("  any-application pref=%s\n", one(v).UTF8String);
    }
}
