// CFLAGS: -framework Foundation -framework CoreLocation -framework UniformTypeIdentifiers
#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>
@interface Sized : NSObject
@property int number;
@end
@implementation Sized
@end
int main(void)
{
    @autoreleasepool {
        int bad = 0;
        NSString *name = nil, *reason = nil;
        @try { [[Sized new] setValue:nil forKey:@"number"]; } @catch (NSException *e) { name = [e name]; reason = [e reason]; }
        BOOL ok = [name isEqual:NSInvalidArgumentException] && [reason containsString:@"number"] && [reason containsString:@"takes no nil"];
        bad += !ok; printf("%s setNilValueForKey: %s\n", ok ? "PASS" : "FAIL", [reason UTF8String]);
        CLLocation *place = [[CLLocation alloc] initWithLatitude:1.5 longitude:-2.25];
        ok = [[place description] hasPrefix:@"<CLLocation 1.50000000, -2.25000000 within "];
        bad += !ok; printf("%s location: %s\n", ok ? "PASS" : "FAIL", [[place description] UTF8String]);
        name = nil;
        @try { [NSClassFromString(@"UTType") performSelector:NSSelectorFromString(@"_typeWithDeviceModelCode:") withObject:nil]; } @catch (NSException *e) { name = [e name]; reason = [e reason]; }
        ok = [name isEqual:NSInternalInconsistencyException] && [reason hasPrefix:@"A device model code"];
        bad += !ok; printf("%s model code: %s\n", ok ? "PASS" : "FAIL", [reason UTF8String]);
        printf(bad ? "FAIL\n" : "PASS\n");
        return bad != 0;
    }
}
