#import <Foundation/Foundation.h>
#include <stdio.h>
#define T "N"
static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("%s: %s: exception = %s: %s\n", T, q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("%s: %s: exception = %s\n", T, q, Str(x_)); } \
    } while (0)

static int customCalls, specifierCalls;

@interface PRFixed : NSScriptWhoseTest
{
@public
    BOOL value;
}
@end
@implementation PRFixed
- (BOOL)isTrue
{
    customCalls++;
    return value;
}
@end

@interface PRCounted : NSSpecifierTest
@end
@implementation PRCounted
- (BOOL)isTrue
{
    BOOL result = [super isTrue];
    specifierCalls++;
    return result;
}
@end

@interface PRItem : NSObject
@end
@implementation PRItem
- (id)value { return [NSNumber numberWithInt:1]; }
@end

static PRFixed *fixed(BOOL value)
{
    PRFixed *f = [[[PRFixed alloc] init] autorelease];
    f->value = value;
    return f;
}

static void logical(const char *q, NSLogicalTest *test)
{
    STEP(q, {
        customCalls = specifierCalls = 0;
        BOOL result = [test isTrue];
        printf("N: %s: isTrue, custom subtest calls, specifier subtest calls = %d %d %d\n", q, result, customCalls,
            specifierCalls);
    });
}

static void tables(const char *kind, NSScriptWhoseTest *yes, NSScriptWhoseTest *no)
{
    char q[96];
    NSArray *lists[4] = { [NSArray arrayWithObjects:yes, yes, nil], [NSArray arrayWithObjects:yes, no, nil],
        [NSArray arrayWithObjects:no, yes, nil], [NSArray arrayWithObjects:no, no, nil] };
    const char *names[4] = { "TT", "TF", "FT", "FF" };
    for (int i = 0; i < 4; i++) {
        snprintf(q, sizeof q, "%s AND %s", kind, names[i]);
        logical(q, [[[NSLogicalTest alloc] initAndTestWithTests:lists[i]] autorelease]);
        snprintf(q, sizeof q, "%s OR %s", kind, names[i]);
        logical(q, [[[NSLogicalTest alloc] initOrTestWithTests:lists[i]] autorelease]);
    }
    snprintf(q, sizeof q, "%s NOT T", kind);
    logical(q, [[[NSLogicalTest alloc] initNotTestWithTest:yes] autorelease]);
    snprintf(q, sizeof q, "%s NOT F", kind);
    logical(q, [[[NSLogicalTest alloc] initNotTestWithTest:no] autorelease]);
    snprintf(q, sizeof q, "%s NOT NOT F", kind);
    logical(q, [[[NSLogicalTest alloc] initNotTestWithTest:
        [[[NSLogicalTest alloc] initNotTestWithTest:no] autorelease]] autorelease]);
}

static NSScriptWhoseTest *compare(NSScriptClassDescription *d, NSTestComparisonOperation op, id other)
{
    NSPropertySpecifier *s = [[[NSPropertySpecifier alloc] initWithContainerClassDescription:d containerSpecifier:nil
        key:@"value"] autorelease];
    [s setContainerIsObjectBeingTested:YES];
    return [[[PRCounted alloc] initWithObjectSpecifier:s comparisonOperator:op testObject:other] autorelease];
}

static void specifiers(const char *kind, NSScriptClassDescription *d)
{
    PRItem *item = [[[PRItem alloc] init] autorelease];
    STEP(kind, [[NSScriptExecutionContext sharedScriptExecutionContext] setObjectBeingTested:item]);
    NSScriptWhoseTest *yes = nil, *no = nil;
    @try {
        yes = compare(d, NSEqualToComparison, [NSNumber numberWithInt:1]);
        no = compare(d, NSEqualToComparison, [NSNumber numberWithInt:2]);
    } @catch (NSException *e) {
        printf("N: %s: making specifier tests: exception = %s: %s\n", kind, Str([e name]), Str([e reason]));
    }
    STEP(kind, {
        NSPropertySpecifier *s = [[[NSPropertySpecifier alloc] initWithContainerClassDescription:d
            containerSpecifier:nil key:@"value"] autorelease];
        [s setContainerIsObjectBeingTested:YES];
        printf("N: %s: specifier objectsByEvaluatingSpecifier = %s\n", kind, Str([s objectsByEvaluatingSpecifier]));
    });
    STEP(kind, printf("N: %s: isTrue of value == 1, value == 2 = %d %d\n", kind, [yes isTrue], [no isTrue]));
    if (yes != nil && no != nil)
        tables(kind, yes, no);
    [[NSScriptExecutionContext sharedScriptExecutionContext] setObjectBeingTested:nil];
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    tables("custom", fixed(YES), fixed(NO));
    STEP("empty", {
        logical("AND of empty array", [[[NSLogicalTest alloc] initAndTestWithTests:[NSArray array]] autorelease]);
        logical("OR of empty array", [[[NSLogicalTest alloc] initOrTestWithTests:[NSArray array]] autorelease]);
    });
    STEP("nil NOT", {
        NSScriptWhoseTest *none = nil;
        NSLogicalTest *t = [[[NSLogicalTest alloc] initNotTestWithTest:none] autorelease];
        printf("N: NOT of nil: initializer result is nil = %d\n", t == nil);
        logical("NOT of nil", t);
    });

    NSScriptClassDescription *d = nil;
    @try {
        d = [[[NSScriptClassDescription alloc] initWithSuiteName:@"PRSuite" className:@"PRItem" dictionary:
            [NSDictionary dictionaryWithObjectsAndKeys:@"prit", @"AppleEventCode",
                [NSDictionary dictionaryWithObject:[NSDictionary dictionaryWithObjectsAndKeys:@"NSNumber", @"Type",
                    @"prvl", @"AppleEventCode", nil] forKey:@"value"], @"Attributes", nil]] autorelease];
    } @catch (NSException *e) {
        printf("N: class description: exception = %s: %s\n", Str([e name]), Str([e reason]));
    }
    specifiers("unregistered", d);
    STEP("register", [[NSScriptSuiteRegistry sharedScriptSuiteRegistry] registerClassDescription:d]);
    specifiers("registered", d);
    [pool drain];
    return 0;
}
