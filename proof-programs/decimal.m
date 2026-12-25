// What a keyed archive of an NSDecimalNumber holds. Public API only.
#import <Foundation/Foundation.h>
#import <stdio.h>
#define P(...) printf("%s\n", [[NSString stringWithFormat: __VA_ARGS__] UTF8String])
static void one(NSString *name, id root) {
    P(@"== %@ class=%@ coder=%@ keyed=%@ string=%@", name, NSStringFromClass([root class]), [root classForCoder], [root classForKeyedArchiver], [root description]);
    NSKeyedArchiver *a = [[[NSKeyedArchiver alloc] initRequiringSecureCoding: YES] autorelease];
    [a setOutputFormat: NSPropertyListXMLFormat_v1_0];
    [a encodeObject: root forKey: @"root"]; [a finishEncoding];
    NSDictionary *plist = [NSPropertyListSerialization propertyListWithData: [a encodedData] options: 0 format: NULL error: NULL];
    P(@"objects=%@ top=%@", plist[@"$objects"], plist[@"$top"]);
    for (Class c in @[[NSNumber class], [NSDecimalNumber class], [NSArray class]]) {
        NSError *e = nil; NSSet *set = [NSSet setWithObjects: c, [root isKindOfClass: [NSArray class]] ? [NSNumber class] : c, nil];
        id r = [NSKeyedUnarchiver unarchivedObjectOfClasses: set fromData: [a encodedData] error: &e];
        id x = [r isKindOfClass: [NSArray class]] ? [r firstObject] : r;
        P(@"decode as %@: %@ %@ equal=%d error=%@/%ld", c, NSStringFromClass([x class]), x, [r isEqual: root], [e domain], (long)[e code]);
    }
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    for (NSString *s in @[@"0.1", @"9", @"0", @"-0.0000001", @"12345678901234567890.123456789", @"12345678901234567890123456789012345678"])
        one(s, [NSDecimalNumber decimalNumberWithString: s locale: nil]);
    one(@"NaN", [NSDecimalNumber notANumber]);
    one(@"array", @[[NSDecimalNumber decimalNumberWithString: @"0.1" locale: nil]]);
    one(@"double", @0.1); one(@"int", @9); one(@"bool", @YES);
    NSDecimalNumber *n = [NSDecimalNumber decimalNumberWithString: @"0.1" locale: nil];
    P(@"plist valid=%d", [NSPropertyListSerialization propertyList: n isValidForFormat: NSPropertyListXMLFormat_v1_0]);
    P(@"plist=%@", [[[NSString alloc] initWithData: [NSPropertyListSerialization dataWithPropertyList: @[n, [NSDecimalNumber decimalNumberWithString: @"12345678901234567890.123456789" locale: nil]] format: NSPropertyListXMLFormat_v1_0 options: 0 error: NULL] encoding: NSUTF8StringEncoding] autorelease]);
} return 0; }
