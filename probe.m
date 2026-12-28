// Small C names that Phone imports: behaviour by name. Prints numbers and equal/not equal only.
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    void *t = dlopen("/System/Library/PrivateFrameworks/TelephonyUtilities.framework/TelephonyUtilities", RTLD_NOW), *i = dlopen("/System/Library/PrivateFrameworks/IDS.framework/IDS", RTLD_NOW);
    printf("load %d %d\n", !!t, !!i);
    NSString *const __unsafe_unretained *n = (NSString *const __unsafe_unretained *)dlsym(i, "IDSServiceAvailabilityDidChangeNotification");
    if (n) printf("IDS name: equal to its own name %d, length %lu\n", [*n isEqualToString:@"IDSServiceAvailabilityDidChangeNotification"], (unsigned long)(*n).length);
    BOOL (*crash)(void) = dlsym(t, "_TUAssertShouldCrashApplication"); if (crash) printf("assert should crash: %d\n", crash());
    NSBundle *(*b)(void) = dlsym(t, "TUBundle"); if (b) { NSBundle *x = b(); printf("TUBundle is the framework's bundle %d\n", x == [NSBundle bundleForClass:objc_getClass("TUCallCenter")]); }
    NSString *(*f)(NSString *, NSString *) = dlsym(t, "TUFormattedPhoneNumber");
    if (f) for (NSArray *a in @[@[@"+14155550100", @"us"], @[@"4155550100", @"us"], @[@"+14155550100", @"de"], @[@"abc", @"us"], @[@"", @"us"]]) {
        NSString *r = f(a[0], a[1]); NSString *d = [[r componentsSeparatedByCharactersInSet:[NSCharacterSet.decimalDigitCharacterSet invertedSet]] componentsJoinedByString:@""];
        printf("format %s for %s: nil %d, same text %d, length %lu, same digits %d, national form %d\n", [a[0] UTF8String], [a[1] UTF8String], r == nil, [r isEqualToString:a[0]], (unsigned long)r.length,
            [d isEqualToString:[a[0] stringByReplacingOccurrencesOfString:@"+" withString:@""]], [r isEqualToString:@"(415) 555-0100"]);
    }
    printf("done\n"); return 0;
} }
