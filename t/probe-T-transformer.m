// What NSSecureUnarchiveFromDataTransformer does, public API only. Build without ARC, with Foundation.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("T: %s = exception %s: %s\n", q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("T: %s = exception %s\n", q, Str(x_)); } \
    } while (0)

static void show(const char *q, id value)
{
    if (value == nil)
        printf("T: %s = nil\n", q);
    else if ([value isKindOfClass:[NSData class]])
        printf("T: %s = data, %lu bytes\n", q, (unsigned long)[value length]);
    else
        printf("T: %s = %s %s\n", q, Str(NSStringFromClass([value class])), Str(value));
}

@interface Secure : NSObject <NSSecureCoding>
@end
@implementation Secure
+ (BOOL)supportsSecureCoding { return YES; }
- (id)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
@end

@interface Plain : NSObject <NSCoding>
@end
@implementation Plain
- (id)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
@end

@interface ArrayOnly : NSSecureUnarchiveFromDataTransformer
@end
@implementation ArrayOnly
+ (NSArray *)allowedTopLevelClasses { return [NSArray arrayWithObject:[NSArray class]]; }
@end

@interface ArrayValue : NSSecureUnarchiveFromDataTransformer
@end
@implementation ArrayValue
+ (Class)transformedValueClass { return [NSArray class]; }
@end

static NSData *archive(const char *what, id object, BOOL secure)
{
    NSData *data = nil;
    STEP(what, {
        NSError *error = nil;
        data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:secure error:&error];
        if (data == nil)
            printf("T: %s = no archive, %s\n", what, Str(error));
    });
    return data;
}

static void forward(const char *q, NSValueTransformer *t, id value)
{
    STEP(q, show(q, [t transformedValue:value]));
}

// Reverse, and whether the same transformer reads the result back.
static void reverse(const char *q, const char *back, NSValueTransformer *t, id value)
{
    __block id data = nil;
    STEP(q, {
        data = [t reverseTransformedValue:value];
        show(q, data);
    });
    if (data != nil)
        forward(back, t, data);
}

static void classes(const char *q, Class transformer)
{
    STEP(q, {
        NSArray *allowed = [transformer allowedTopLevelClasses];
        printf("T: %s = %lu:", q, (unsigned long)[allowed count]);
        for (Class c in allowed)
            printf(" %s", Str(NSStringFromClass(c)));
        printf("\n");
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(40);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];

    Class base = [NSSecureUnarchiveFromDataTransformer class];
    NSValueTransformer *plain = nil, *arrays = nil;
    STEP("create", {
        plain = [[[NSSecureUnarchiveFromDataTransformer alloc] init] autorelease];
        arrays = [[[ArrayOnly alloc] init] autorelease];
    });

    STEP("name constant", printf("T: name constant = %s\n", Str(NSSecureUnarchiveFromDataTransformerName)));
    STEP("class of the transformer registered under the name", show("class of the transformer registered under the name",
        [NSValueTransformer valueTransformerForName:NSSecureUnarchiveFromDataTransformerName]));
    STEP("transformedValueClass", printf("T: transformedValueClass = %s\n",
        Str(NSStringFromClass([base transformedValueClass]))));
    STEP("allowsReverseTransformation", printf("T: allowsReverseTransformation = %d\n",
        [base allowsReverseTransformation]));
    classes("allowedTopLevelClasses", base);
    classes("allowedTopLevelClasses with transformedValueClass NSArray", [ArrayValue class]);

    forward("transform nil", plain, nil);
    STEP("reverse nil", show("reverse nil", [plain reverseTransformedValue:nil]));

    NSDateComponents *other = [[[NSDateComponents alloc] init] autorelease];
    [other setDay:1];
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:0];
    Secure *custom = [[[Secure alloc] init] autorelease];
    Plain *insecure = [[[Plain alloc] init] autorelease];

    NSData *allowed = archive("archive allowed array", [NSArray arrayWithObject:@"a"], YES);
    forward("transform allowed array", plain, allowed);
    forward("transform allowed string root", plain, archive("archive string", @"root", YES));
    forward("transform NSDateComponents", plain, archive("archive NSDateComponents", other, YES));
    forward("transform custom secure class", plain, archive("archive custom", custom, YES));
    forward("transform object without secure coding", plain, archive("archive insecure", insecure, NO));
    forward("transform array holding NSDateComponents", plain,
        archive("archive array of components", [NSArray arrayWithObject:other], YES));
    forward("transform dictionary holding NSDateComponents", plain,
        archive("archive dictionary of components", [NSDictionary dictionaryWithObject:other forKey:@"k"], YES));
    forward("transform array holding custom secure class", plain,
        archive("archive array of custom", [NSArray arrayWithObject:custom], YES));
    forward("array only: transform array holding a date", arrays,
        archive("archive array of date", [NSArray arrayWithObject:date], YES));
    forward("array only: transform array holding a string", arrays, allowed);
    forward("array only: transform string root", arrays, archive("archive string again", @"root", YES));
    forward("array only: transform number root", arrays,
        archive("archive number", [NSNumber numberWithInt:1], YES));
    forward("array only: transform dictionary root", arrays,
        archive("archive dictionary", [NSDictionary dictionary], YES));

    forward("transform empty data", plain, [NSData data]);
    forward("transform junk data", plain, [NSData dataWithBytes:"junk" length:4]);
    forward("transform long junk data", plain,
        [NSData dataWithBytes:"this is not a keyed archive at all" length:34]);
    STEP("property list data", {
        NSData *list = [NSPropertyListSerialization dataWithPropertyList:[NSArray arrayWithObject:@"a"]
            format:NSPropertyListBinaryFormat_v1_0 options:0 error:NULL];
        forward("transform property list that is no archive", plain, list);
    });

    forward("transform a string", plain, @"text");
    forward("transform a number", plain, [NSNumber numberWithInt:1]);
    forward("transform an array", plain, [NSArray array]);

    reverse("reverse allowed array", "read back allowed array", plain, [NSArray arrayWithObject:@"a"]);
    reverse("reverse allowed string", "read back allowed string", plain, @"root");
    reverse("reverse NSDateComponents", "read back NSDateComponents", plain, other);
    reverse("reverse custom secure class", "read back custom secure class", plain, custom);
    reverse("reverse object without secure coding", "read back object without secure coding", plain, insecure);
    reverse("reverse array holding object without secure coding", "read back that array", plain,
        [NSArray arrayWithObject:insecure]);
    reverse("reverse array holding NSDateComponents", "read back array of components", plain,
        [NSArray arrayWithObject:other]);
    reverse("array only: reverse array holding a date", "array only: read back array of date", arrays,
        [NSArray arrayWithObject:date]);
    reverse("array only: reverse string", "array only: read back string", arrays, @"root");

    // Last: damage inside an archive is the most likely to end the process.
    if ([allowed length] > 20)
    {
        forward("transform truncated archive", plain,
            [allowed subdataWithRange:NSMakeRange(0, [allowed length] / 2)]);
        NSMutableData *damaged = [NSMutableData dataWithData:allowed];
        memset((char *)[damaged mutableBytes] + 8, 0xff, 16);
        forward("transform overwritten archive", plain, damaged);
    }
    printf("T: end = reached\n");
    [pool drain];
    return 0;
}
