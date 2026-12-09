// CFLAGS: -framework Foundation -framework CoreImage
// Copyright (C) 2026 Darling developers
//
// Verify +[CIFilter filterWithName:setDefaults:] and +[CIFilter filterWithName:] handle
// nil, empty, unknown, base CIFilter, non-NSObject root (Object), non-CIFilter, stub,
// and custom CIFilter subclass names, applying -setDefaults only when flag is YES.
// Prints OK, or the failures with a non-zero exit status.
#import <CoreImage/CoreImage.h>
#import <Foundation/Foundation.h>
#include <stdio.h>

@interface CIFilter (FilterWithNameSetDefaults)
+ (CIFilter *) filterWithName: (NSString *) name setDefaults: (BOOL) flag;
@end

@interface TestCustomDefaultsFilter : CIFilter {
    NSNumber *inputCustom;
}
@end

@implementation TestCustomDefaultsFilter
- (void) setDefaults {
    [self setValue: @42 forKey: @"inputCustom"];
}
@end

static int failures;

#define CHECK(cond, msg) do { if (!(cond)) { printf("FAIL line %d: %s\n", __LINE__, msg); failures++; } } while (0)

int main(void) {
    @autoreleasepool {
        // Ensure TestCustomDefaultsFilter class is linked/registered
        [TestCustomDefaultsFilter class];

        CHECK([CIFilter filterWithName: nil] == nil, "1-arg nil returns nil");
        CHECK([CIFilter filterWithName: @""] == nil, "1-arg empty string returns nil");
        CHECK([CIFilter filterWithName: @"CINonExistentFilterForTest"] == nil, "1-arg unknown returns nil");
        CHECK([CIFilter filterWithName: @"CIFilter"] == nil, "1-arg base CIFilter returns nil");
        CHECK([CIFilter filterWithName: @"NSString"] == nil, "1-arg NSString returns nil");
        CHECK([CIFilter filterWithName: @"Object"] == nil, "1-arg root Object returns nil without crash");

        CHECK([CIFilter filterWithName: nil setDefaults: YES] == nil, "nil name with YES returns nil");
        CHECK([CIFilter filterWithName: nil setDefaults: NO] == nil, "nil name with NO returns nil");
        CHECK([CIFilter filterWithName: @"" setDefaults: YES] == nil, "empty string with YES returns nil");
        CHECK([CIFilter filterWithName: @"" setDefaults: NO] == nil, "empty string with NO returns nil");
        CHECK([CIFilter filterWithName: @"CINonExistentFilterForTest" setDefaults: YES] == nil, "unknown name with YES returns nil");
        CHECK([CIFilter filterWithName: @"CINonExistentFilterForTest" setDefaults: NO] == nil, "unknown name with NO returns nil");
        CHECK([CIFilter filterWithName: @"CIFilter" setDefaults: YES] == nil, "base CIFilter with YES returns nil");
        CHECK([CIFilter filterWithName: @"CIFilter" setDefaults: NO] == nil, "base CIFilter with NO returns nil");
        CHECK([CIFilter filterWithName: @"NSString" setDefaults: YES] == nil, "NSString with YES returns nil");
        CHECK([CIFilter filterWithName: @"NSString" setDefaults: NO] == nil, "NSString with NO returns nil");
        CHECK([CIFilter filterWithName: @"Object" setDefaults: YES] == nil, "root Object with YES returns nil without crash");
        CHECK([CIFilter filterWithName: @"Object" setDefaults: NO] == nil, "root Object with NO returns nil without crash");

        CIFilter *oneArg = [CIFilter filterWithName: @"CIExposureAdjust"];
        CHECK(oneArg != nil, "1-arg CIExposureAdjust is non-nil");
        CHECK([[oneArg valueForKey: kCIInputEVKey] isEqual: @0], "1-arg CIExposureAdjust sets inputEV default 0");

        CIFilter *withDefaults = [CIFilter filterWithName: @"CIExposureAdjust" setDefaults: YES];
        CHECK(withDefaults != nil, "CIExposureAdjust with setDefaults:YES is non-nil");
        CHECK([[withDefaults valueForKey: kCIInputEVKey] isEqual: @0], "setDefaults:YES populates inputEV default 0");
        CHECK([withDefaults valueForKey: kCIInputImageKey] == nil, "setDefaults:YES leaves inputImage nil");

        CIFilter *withoutDefaults = [CIFilter filterWithName: @"CIExposureAdjust" setDefaults: NO];
        CHECK(withoutDefaults != nil, "CIExposureAdjust with setDefaults:NO is non-nil");
        CHECK([withoutDefaults valueForKey: kCIInputEVKey] == nil, "setDefaults:NO leaves inputEV unset");
        [withoutDefaults setDefaults];
        CHECK([[withoutDefaults valueForKey: kCIInputEVKey] isEqual: @0], "explicit -setDefaults populates inputEV default 0");

        CIFilter *lanczosNo = [CIFilter filterWithName: @"CILanczosScaleTransform" setDefaults: NO];
        CHECK(lanczosNo != nil, "CILanczosScaleTransform with setDefaults:NO is non-nil");
        CHECK([lanczosNo valueForKey: kCIInputScaleKey] == nil, "CILanczosScaleTransform setDefaults:NO leaves inputScale unset");
        CHECK([lanczosNo valueForKey: kCIInputAspectRatioKey] == nil, "CILanczosScaleTransform setDefaults:NO leaves inputAspectRatio unset");

        CIFilter *lanczosYes = [CIFilter filterWithName: @"CILanczosScaleTransform" setDefaults: YES];
        CHECK(lanczosYes != nil, "CILanczosScaleTransform with setDefaults:YES is non-nil");
        CHECK([[lanczosYes valueForKey: kCIInputScaleKey] isEqual: @1.0], "CILanczosScaleTransform setDefaults:YES sets inputScale 1.0");
        CHECK([[lanczosYes valueForKey: kCIInputAspectRatioKey] isEqual: @1.0], "CILanczosScaleTransform setDefaults:YES sets inputAspectRatio 1.0");

        CIFilter *crop = [CIFilter filterWithName: @"CICrop" setDefaults: NO];
        CHECK(crop != nil, "CICrop with setDefaults:NO is non-nil");

        Class blurClass = NSClassFromString(@"CIGaussianBlur");
        if (blurClass != Nil && ![blurClass isSubclassOfClass: [CIFilter class]]) {
            CHECK([CIFilter filterWithName: @"CIGaussianBlur" setDefaults: NO] == nil, "stub CIGaussianBlur (non-CIFilter subclass) returns nil");
        }

        CIFilter *customNo = [CIFilter filterWithName: @"TestCustomDefaultsFilter" setDefaults: NO];
        if (customNo != nil) {
            CHECK([customNo valueForKey: @"inputCustom"] == nil, "custom subclass setDefaults:NO leaves inputCustom unset");

            CIFilter *customYes = [CIFilter filterWithName: @"TestCustomDefaultsFilter" setDefaults: YES];
            CHECK(customYes != nil, "custom subclass with setDefaults:YES is non-nil");
            CHECK([[customYes valueForKey: @"inputCustom"] isEqual: @42], "custom subclass setDefaults:YES sets inputCustom 42");

            CIFilter *customOneArg = [CIFilter filterWithName: @"TestCustomDefaultsFilter"];
            CHECK(customOneArg != nil, "1-arg custom subclass is non-nil");
            CHECK([[customOneArg valueForKey: @"inputCustom"] isEqual: @42], "1-arg custom subclass sets inputCustom 42");
        }
    }
    printf(failures ? "FAILED\n" : "OK\n");
    return failures ? 1 : 0;
}
