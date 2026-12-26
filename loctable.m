// What macOS gives for the entries of a .loctable that are dictionaries.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <objc/runtime.h>
CF_EXPORT CFDictionaryRef CFBundleCopyLocalizedStringTableForLocalization(CFBundleRef, CFStringRef, CFStringRef);
static void show(const char *what, id value) { printf("LOC %s: %s | %s\n", what, value ? class_getName([value class]) : "nil", [[[value description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String]); }
#define T(what, ...) @try { show([(what) UTF8String], (__VA_ARGS__)); } @catch (NSException *x) { printf("LOC %s: raises %s: %s\n", [(what) UTF8String], x.name.UTF8String, x.reason.UTF8String); }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:[[NSUUID UUID] UUIDString]], *path = [root stringByAppendingPathComponent:@"T.bundle"];
    NSString *res = [path stringByAppendingPathComponent:@"Contents/Resources"];
    [[NSFileManager defaultManager] createDirectoryAtPath:[res stringByAppendingPathComponent:@"en.lproj"] withIntermediateDirectories:YES attributes:nil error:NULL];
    [@{@"CFBundleIdentifier": @"org.example.t", @"CFBundleDevelopmentRegion": @"en"} writeToFile:[path stringByAppendingPathComponent:@"Contents/Info.plist"] atomically:NO];
    NSDictionary *rule = @{@"NSStringFormatSpecTypeKey": @"NSStringPluralRuleType", @"NSStringFormatValueTypeKey": @"lld", @"one": @"%lld style", @"other": @"%lld styles"};
    NSDictionary *en = @{@"PLAIN": @"Hello",
        @"count %lld": @{@"NSStringLocalizedFormatKey": @"%#@style@", @"style": rule},
        @"n-of-m": @{@"NSStringLocalizedFormatKey": @"%lld of %#@style@", @"style": rule},
        @"INCOMPLETE": @{@"NSStringLocalizedFormatKey": @"%#@n@"},
        @"NOFORMAT": @{@"style": rule}, @"WIDTH": @{@"NSStringVariableWidthRuleType": @{@"10": @"short", @"50": @"much longer"}}, @"NUMBER": @5};
    [@{@"LocProvenance": @{}, @"en": en} writeToFile:[res stringByAppendingPathComponent:@"Localizable.loctable"] atomically:NO];
    [en writeToFile:[res stringByAppendingPathComponent:@"en.lproj/Dict.stringsdict"] atomically:NO];
    [@{@"en": @{@"BOTH": @"loctable"}} writeToFile:[res stringByAppendingPathComponent:@"Mixed.loctable"] atomically:NO];
    [@{@"BOTH": @{@"NSStringLocalizedFormatKey": @"stringsdict"}, @"ONLY": @{@"NSStringLocalizedFormatKey": @"stringsdict"}} writeToFile:[res stringByAppendingPathComponent:@"en.lproj/Mixed.stringsdict"] atomically:NO];
    NSBundle *b = [NSBundle bundleWithPath:path]; CFBundleRef cf = CFBundleCreate(NULL, (__bridge CFURLRef)[NSURL fileURLWithPath:path]);
    for (NSString *table in @[@"Localizable", @"Dict"]) for (NSString *k in [en.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
        NSString *(^w)(NSString *) = ^(NSString *x) { return [NSString stringWithFormat:@"%@ %@ %@", table, k, x]; };
        T(w(@"CFBundle"), (__bridge id)CFBundleCopyLocalizedString(cf, (__bridge CFStringRef)k, NULL, (__bridge CFStringRef)table));
        T(w(@"NSBundle"), [b localizedStringForKey:k value:nil table:table]);
        T(w(@"fallback"), [b localizedStringForKey:k value:@"fallback" table:table]);
        if ([k hasPrefix:@"count"]) for (long long n = 0; n < 3; n++) T(w(@(n).description), [NSString localizedStringWithFormat:[b localizedStringForKey:k value:nil table:table], n]);
        if ([k hasPrefix:@"n-of"]) T(w(@"1 of 4"), [NSString localizedStringWithFormat:[b localizedStringForKey:k value:nil table:table], 1LL, 4LL]);
    }
    for (NSString *k in @[@"BOTH", @"ONLY"]) show([[@"Mixed " stringByAppendingString:k] UTF8String], [b localizedStringForKey:k value:nil table:@"Mixed"]);
    NSDictionary *t = CFBridgingRelease(CFBundleCopyLocalizedStringTableForLocalization(cf, CFSTR("Localizable"), CFSTR("en")));
    for (NSString *k in [t.allKeys sortedArrayUsingSelector:@selector(compare:)]) show([[@"table " stringByAppendingString:k] UTF8String], t[k]);
} return 0; }
