// What macOS gives for the entries of a .loctable that are dictionaries.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <objc/runtime.h>
CF_EXPORT CFDictionaryRef CFBundleCopyLocalizedStringTableForLocalization(CFBundleRef, CFStringRef, CFStringRef);
static void show(const char *what, id value) { printf("LOC %s: %s | %s\n", what, value ? class_getName([value class]) : "nil", [[[value description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String]); }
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
        NSString *s = [b localizedStringForKey:k value:nil table:table]; show([[NSString stringWithFormat:@"%@ %@ NSBundle", table, k] UTF8String], s);
        show([[NSString stringWithFormat:@"%@ %@ CFBundle", table, k] UTF8String], (__bridge id)CFBundleCopyLocalizedString(cf, (__bridge CFStringRef)k, NULL, (__bridge CFStringRef)table));
        show([[NSString stringWithFormat:@"%@ %@ fallback", table, k] UTF8String], [b localizedStringForKey:k value:@"fallback" table:table]);
        if ([k hasPrefix:@"count"]) for (long long n = 0; n < 3; n++) show([[NSString stringWithFormat:@"%@ %@ %lld", table, k, n] UTF8String], [NSString localizedStringWithFormat:s, n]);
        if ([k hasPrefix:@"n-of"]) show([[NSString stringWithFormat:@"%@ %@ 1 of 4", table, k] UTF8String], [NSString localizedStringWithFormat:s, 1LL, 4LL]);
    }
    for (NSString *k in @[@"BOTH", @"ONLY"]) show([[@"Mixed " stringByAppendingString:k] UTF8String], [b localizedStringForKey:k value:nil table:@"Mixed"]);
    NSDictionary *t = CFBridgingRelease(CFBundleCopyLocalizedStringTableForLocalization(cf, CFSTR("Localizable"), CFSTR("en")));
    for (NSString *k in [t.allKeys sortedArrayUsingSelector:@selector(compare:)]) show([[@"table " stringByAppendingString:k] UTF8String], t[k]);
} return 0; }
