// A .stringsdict (or .strings) in English only beside a .loctable (or .strings) with German, for a user who prefers German.
#import <Foundation/Foundation.h>
#include <stdio.h>
int main(int argc, char **argv) { @autoreleasepool {
    NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:[[NSUUID UUID] UUIDString]], *path = [root stringByAppendingPathComponent:@"T.bundle"];
    NSString *res = [path stringByAppendingPathComponent:@"Contents/Resources"]; BOOL deLproj = getenv("DELPROJ") != NULL;
    for (NSString *d in deLproj ? @[@"en.lproj", @"de.lproj"] : @[@"en.lproj"])
        [[NSFileManager defaultManager] createDirectoryAtPath:[res stringByAppendingPathComponent:d] withIntermediateDirectories:YES attributes:nil error:NULL];
    [@{@"CFBundleIdentifier": @"org.example.mixed", @"CFBundleDevelopmentRegion": @"en"} writeToFile:[path stringByAppendingPathComponent:@"Contents/Info.plist"] atomically:NO];
    [@{@"en": @{@"K": @"loctable en"}, @"de": @{@"K": @"loctable de"}} writeToFile:[res stringByAppendingPathComponent:@"L.loctable"] atomically:NO];
    NSDictionary *dict = @{@"K": @{@"NSStringLocalizedFormatKey": @"stringsdict en"}, @"D": @{@"NSStringLocalizedFormatKey": @"stringsdict en"}};
    [dict writeToFile:[res stringByAppendingPathComponent:@"en.lproj/L.stringsdict"] atomically:NO];
    if (deLproj) { [dict writeToFile:[res stringByAppendingPathComponent:@"en.lproj/S.stringsdict"] atomically:NO];
        [@{@"K": @"strings de"} writeToFile:[res stringByAppendingPathComponent:@"de.lproj/S.strings"] atomically:NO];
        [@{@"K": @"strings en"} writeToFile:[res stringByAppendingPathComponent:@"en.lproj/S.strings"] atomically:NO]; }
    NSBundle *b = [NSBundle bundleWithPath:path]; printf("MIX preferred %s\n", [[b.preferredLocalizations componentsJoinedByString:@","] UTF8String]);
    for (NSString *t in deLproj ? @[@"L", @"S"] : @[@"L"]) for (NSString *k in @[@"K", @"D"]) printf("MIX delproj=%d %s %s: %s\n", deLproj, t.UTF8String, k.UTF8String, [[b localizedStringForKey:k value:nil table:t] UTF8String]);
} return 0; }
