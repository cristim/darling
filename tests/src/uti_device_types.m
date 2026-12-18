// The private device types com.apple.visionpro and com.apple.homepod, as observed on macOS 26.1 (probe X90).
// Marker: uti-device-types-table-x90.
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#include <stdio.h>

static int failures;
#define CHECK(c) do { if (!(c)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)

static void Check(NSString *type, NSString *description, NSArray *parents) {
    NSDictionary *d = [(NSDictionary *) UTTypeCopyDeclaration((CFStringRef) type) autorelease];
    CHECK(d != nil);
    CHECK([[d objectForKey: (NSString *) kUTTypeDescriptionKey] isEqualToString: description]);
    for (NSString *parent in parents)
        CHECK(UTTypeConformsTo((CFStringRef) type, (CFStringRef) parent));
    CHECK(!UTTypeConformsTo((CFStringRef) type, CFSTR("public.data")));
}

int main(void) {
    @autoreleasepool {
        puts("uti-device-types-table-x90");
        Check(@"com.apple.visionpro", @"Apple Vision Pro", @[@"com.apple.device", @"public.device"]);
        Check(@"com.apple.homepod", @"HomePod", @[@"com.apple.ios-device", @"com.apple.device", @"public.speaker", @"public.device"]);
        NSString *t = [(NSString *) UTTypeCreatePreferredIdentifierForTag(CFSTR("com.apple.device-model-code"), CFSTR("RealityDevice14,1"), NULL) autorelease];
        CHECK([t isEqualToString: @"com.apple.visionpro"]);
    }
    return failures ? 1 : 0;
}
