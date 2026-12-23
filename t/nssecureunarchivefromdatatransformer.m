// CFLAGS: -framework Foundation -DDARLING=1
// Copyright (C) 2026 Darling Team
//
// Guest test: NSSecureUnarchiveFromDataTransformer converts allowed classes both ways and refuses the rest.
#import <Foundation/Foundation.h>

static int failures;

static void report(const char *name, BOOL ok)
{
    printf("%s: %s\n", ok ? "PASS" : "FAIL", name);
    if (!ok)
        failures++;
}

// The exception -transformedValue: raises for the value, or nil.
static NSException *refusal(NSValueTransformer *transformer, id value)
{
    @try {
        [transformer transformedValue:value];
    } @catch (NSException *e) {
        return e;
    }
    return nil;
}

static BOOL refuses(NSValueTransformer *transformer, id value)
{
    return [[refusal(transformer, value) name] isEqual:NSInvalidUnarchiveOperationException];
}

@interface Payload : NSObject <NSSecureCoding>
@end

@implementation Payload
+ (BOOL)supportsSecureCoding { return YES; }
- (id)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
@end

@interface PayloadTransformer : NSSecureUnarchiveFromDataTransformer
@end

@implementation PayloadTransformer
+ (NSArray *)allowedTopLevelClasses { return [NSArray arrayWithObject:[Payload class]]; }
@end

@interface ArrayOnlyTransformer : NSSecureUnarchiveFromDataTransformer
@end

@implementation ArrayOnlyTransformer
+ (Class)transformedValueClass { return [NSArray class]; }
@end

int main(void)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSValueTransformer *plain = [NSValueTransformer valueTransformerForName:@"NSSecureUnarchiveFromDataTransformer"];
    report("found by its class name", [plain isKindOfClass:[NSSecureUnarchiveFromDataTransformer class]]);
    report("reversible", [NSSecureUnarchiveFromDataTransformer allowsReverseTransformation]);
    report("ten default classes", [[NSSecureUnarchiveFromDataTransformer allowedTopLevelClasses] count] == 10);

    NSArray *array = [NSArray arrayWithObjects:@"a", [NSNumber numberWithInt:1], nil];
    NSData *data = [plain reverseTransformedValue:array];
    report("array round trip", [data isKindOfClass:[NSData class]] && [[plain transformedValue:data] isEqual:array]);
    report("nil stays nil", [plain transformedValue:nil] == nil && [plain reverseTransformedValue:nil] == nil);

    Payload *payload = [[[Payload alloc] init] autorelease];
    NSData *foreign = [NSKeyedArchiver archivedDataWithRootObject:payload requiringSecureCoding:YES error:NULL];
    report("other class is archived by the public archiver", foreign != nil);
    // QUIRK: observed on macOS 26.7.3
    report("other class is not decoded", refuses(plain, foreign)
        && [[refusal(plain, foreign) reason] isEqual:@"The data couldn\u2019t be read because it isn\u2019t in the correct format."]);
#ifdef DARLING
    report("other class is not encoded", [plain reverseTransformedValue:payload] == nil);
    report("data that is no archive", [plain transformedValue:[NSData dataWithBytes:"junk" length:4]] == nil);
    report("value that is not data", [plain transformedValue:@"text"] == nil);
#endif

    NSValueTransformer *custom = [[[PayloadTransformer alloc] init] autorelease];
    report("subclass list allows its class", [[custom transformedValue:foreign] isKindOfClass:[Payload class]]);
#ifdef DARLING
    report("subclass list replaces the default", refuses(custom, data));
#endif

    NSValueTransformer *arrays = [[[ArrayOnlyTransformer alloc] init] autorelease];
    NSData *string = [NSKeyedArchiver archivedDataWithRootObject:@"root" requiringSecureCoding:YES error:NULL];
    report("transformedValueClass is the only class", [[ArrayOnlyTransformer allowedTopLevelClasses] isEqual:[NSArray arrayWithObject:[NSArray class]]]);
#ifdef DARLING
    report("plain string root refused", string != nil && refuses(arrays, string));

    // GUESS: the list applies to nested objects too.
    NSArray *dates = [NSArray arrayWithObject:[NSDate dateWithTimeIntervalSince1970:0]];
    NSData *nested = [NSKeyedArchiver archivedDataWithRootObject:dates requiringSecureCoding:YES error:NULL];
    report("nested object of another class is not decoded", nested != nil && refuses(arrays, nested));
    report("data that cannot be read back is not written", [arrays reverseTransformedValue:dates] == nil);
#endif

    [pool drain];
    printf("%s\n", failures ? "FAIL" : "PASS");
    return failures != 0;
}
