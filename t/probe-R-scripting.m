#import <Foundation/Foundation.h>
#include <stdio.h>
#define T "R"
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

@interface PRShape : NSObject
{
    NSString *name;
    NSNumber *sides;
    PRShape *child;
}
@property (copy) NSString *name;
@property (retain) NSNumber *sides;
@property (retain) PRShape *child;
@end
@implementation PRShape
@synthesize name, sides, child;
@end

static NSDictionary *typed(NSString *type, NSString *code)
{
    return [NSDictionary dictionaryWithObjectsAndKeys:type, @"Type", code, @"AppleEventCode", nil];
}

static void listing(const char *when, NSString *suite)
{
    NSScriptSuiteRegistry *r = [NSScriptSuiteRegistry sharedScriptSuiteRegistry];
    STEP(when, printf("R: %s, suiteNames = %s\n", when, Str([r suiteNames])));
    STEP(when, printf("R: %s, classes in %s = %s\n", when, [suite UTF8String],
        Str([[r classDescriptionsInSuite:suite] allKeys])));
    STEP(when, printf("R: %s, commands in %s = %s\n", when, [suite UTF8String],
        Str([[r commandDescriptionsInSuite:suite] allKeys])));
}

static NSDictionary *commandDeclaration(void)
{
    NSDictionary *count = [NSDictionary dictionaryWithObjectsAndKeys:@"NSNumber", @"Type", @"cnt ", @"AppleEventCode",
        @"Yes", @"Optional", nil];
    NSDictionary *arguments = [NSDictionary dictionaryWithObjectsAndKeys:typed(@"NSString", @"name"), @"name",
        count, @"count", nil];
    return [NSDictionary dictionaryWithObjectsAndKeys:@"NSScriptCommand", @"CommandClass", @"doit", @"AppleEventCode",
        @"prcm", @"AppleEventClassCode", @"NSNumber", @"Type", @"long", @"ResultAppleEventCode",
        arguments, @"Arguments", nil];
}

static void command(const char *q, NSScriptCommandDescription *c)
{
    if (c == nil) {
        printf("R: %s = nil\n", q);
        return;
    }
    STEP(q, printf("R: %s, suite/name/class = %s / %s / %s\n", q, Str([c suiteName]), Str([c commandName]),
        Str([c commandClassName])));
    STEP(q, printf("R: %s, class code/event code = 0x%x / 0x%x\n", q, (unsigned)[c appleEventClassCode],
        (unsigned)[c appleEventCode]));
    STEP(q, printf("R: %s, returnType/code = %s / 0x%x\n", q, Str([c returnType]),
        (unsigned)[c appleEventCodeForReturnType]));
    STEP(q, printf("R: %s, argumentNames = %s\n", q, Str([c argumentNames])));
    STEP(q, printf("R: %s, type of name/count/other = %s / %s / %s\n", q, Str([c typeForArgumentWithName:@"name"]),
        Str([c typeForArgumentWithName:@"count"]), Str([c typeForArgumentWithName:@"other"])));
    STEP(q, printf("R: %s, code of count, optional count/name = 0x%x %d %d\n", q,
        (unsigned)[c appleEventCodeForArgumentWithName:@"count"], [c isOptionalArgumentWithName:@"count"],
        [c isOptionalArgumentWithName:@"name"]));
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSScriptSuiteRegistry *registry = [NSScriptSuiteRegistry sharedScriptSuiteRegistry];
    __block NSScriptClassDescription *shape = nil;
    __block NSScriptCommandDescription *cmd = nil;
    PRShape *object = [[[PRShape alloc] init] autorelease];

    listing("before class init", @"PRSuite");
    STEP("class init", {
        NSDictionary *d = [NSDictionary dictionaryWithObjectsAndKeys:@"prsh", @"AppleEventCode",
            [NSDictionary dictionaryWithObjectsAndKeys:typed(@"NSString", @"pnam"), @"name",
                typed(@"NSNumber", @"sdes"), @"sides", nil], @"Attributes",
            [NSDictionary dictionaryWithObject:typed(@"PRShape", @"prch") forKey:@"child"], @"ToOneRelationships", nil];
        shape = [[NSScriptClassDescription alloc] initWithSuiteName:@"PRSuite" className:@"PRShape" dictionary:d];
        printf("R: class init, result is nil = %d\n", shape == nil);
    });
    listing("after class init", @"PRSuite");
    STEP("unregistered lookup", printf("R: after class init, classDescriptionForClass is nil/classCode = %d / 0x%x\n",
        [NSScriptClassDescription classDescriptionForClass:[PRShape class]] == nil, (unsigned)[object classCode]));
    STEP("register class", [registry registerClassDescription:shape]);
    listing("after class register", @"PRSuite");
    STEP("classDescriptionForClass", printf("R: registered, classDescriptionForClass is the one made = %d\n",
        [NSScriptClassDescription classDescriptionForClass:[PRShape class]] == shape));
    STEP("by code", printf("R: registered, classDescriptionWithAppleEventCode is the one made = %d\n",
        [registry classDescriptionWithAppleEventCode:'prsh'] == shape));
    STEP("classCode", printf("R: registered, classCode = 0x%x\n", (unsigned)[object classCode]));
    STEP("coerce number", {
        id v = [object coerceValue:[NSNumber numberWithInt:5] forKey:@"name"];
        printf("R: coerceValue 5 forKey name = %s (%s)\n", Str(v), Str([v class]));
    });
    STEP("coerce string", {
        id v = [object coerceValue:@"7" forKey:@"sides"];
        printf("R: coerceValue \"7\" forKey sides = %s (%s)\n", Str(v), Str([v class]));
    });
    STEP("coerce data", printf("R: coerceValue NSData forKey name = %s\n",
        Str([object coerceValue:[NSData data] forKey:@"name"])));
    STEP("keyClassDescription", {
        NSPropertySpecifier *s = [[[NSPropertySpecifier alloc] initWithContainerClassDescription:shape
            containerSpecifier:nil key:@"child"] autorelease];
        printf("R: keyClassDescription of child = %s\n", Str([[s keyClassDescription] className]));
    });

    listing("before command init", @"PRCmd");
    STEP("command init", {
        cmd = [[NSScriptCommandDescription alloc] initWithSuiteName:@"PRCmd" commandName:@"DoIt"
            dictionary:commandDeclaration()];
        printf("R: command init, result is nil = %d\n", cmd == nil);
    });
    listing("after command init", @"PRCmd");
    STEP("by codes before", printf("R: after command init, found by codes = %d\n",
        [registry commandDescriptionWithAppleEventClass:'prcm' andAppleEventCode:'doit'] != nil));
    STEP("register command", [registry registerCommandDescription:cmd]);
    listing("after command register", @"PRCmd");
    STEP("by codes after", printf("R: registered, found by codes is the one made = %d\n",
        [registry commandDescriptionWithAppleEventClass:'prcm' andAppleEventCode:'doit'] == cmd));
    command("command", cmd);

    STEP("no result", {
        NSDictionary *d = [NSDictionary dictionaryWithObjectsAndKeys:@"NSScriptCommand", @"CommandClass",
            @"bare", @"AppleEventCode", @"", @"Type", nil];
        command("bare command", [[[NSScriptCommandDescription alloc] initWithSuiteName:@"PRCmd" commandName:@"Bare"
            dictionary:d] autorelease]);
    });

    const char *names[] = { "no CommandClass", "3-char event code", "array Type", "2-char result code",
        "array Arguments" };
    for (int i = 0; i < 5; i++) {
        STEP(names[i], {
            NSMutableDictionary *d = [NSMutableDictionary dictionaryWithDictionary:commandDeclaration()];
            if (i == 0) [d removeObjectForKey:@"CommandClass"];
            if (i == 1) [d setObject:@"abc" forKey:@"AppleEventCode"];
            if (i == 2) [d setObject:[NSArray array] forKey:@"Type"];
            if (i == 3) [d setObject:@"ab" forKey:@"ResultAppleEventCode"];
            if (i == 4) [d setObject:[NSArray array] forKey:@"Arguments"];
            id made = [[[NSScriptCommandDescription alloc] initWithSuiteName:@"PRBad" commandName:@"Bad"
                dictionary:d] autorelease];
            printf("R: bad declaration (%s), result is nil = %d\n", names[i], made == nil);
        });
    }

    STEP("supported commands", {
        NSDictionary *supported = [NSDictionary dictionaryWithObjectsAndKeys:@"spin:", @"PRCmd.DoIt", nil];
        NSScriptClassDescription *base = [[[NSScriptClassDescription alloc] initWithSuiteName:@"PRSuite"
            className:@"PRBase" dictionary:[NSDictionary dictionaryWithObjectsAndKeys:@"prba", @"AppleEventCode",
                supported, @"SupportedCommands", nil]] autorelease];
        [registry registerClassDescription:base];
        NSScriptClassDescription *sub = [[[NSScriptClassDescription alloc] initWithSuiteName:@"PRSuite"
            className:@"PRSub" dictionary:[NSDictionary dictionaryWithObjectsAndKeys:@"prsu", @"AppleEventCode",
                @"PRBase", @"Superclass", nil]] autorelease];
        [registry registerClassDescription:sub];
        SEL own = [base selectorForCommand:cmd];
        SEL inherited = [sub selectorForCommand:cmd];
        printf("R: base supportsCommand/selector = %d %s\n", [base supportsCommand:cmd],
            own ? [NSStringFromSelector(own) UTF8String] : "NULL");
        printf("R: subclass supportsCommand/selector = %d %s\n", [sub supportsCommand:cmd],
            inherited ? [NSStringFromSelector(inherited) UTF8String] : "NULL");
    });
    STEP("mistyped supported", {
        NSScriptClassDescription *odd = [[[NSScriptClassDescription alloc] initWithSuiteName:@"PRSuite"
            className:@"PROdd" dictionary:[NSDictionary dictionaryWithObjectsAndKeys:@"prod", @"AppleEventCode",
                [NSDictionary dictionaryWithObject:[NSNumber numberWithInt:1] forKey:@"PRCmd.DoIt"],
                @"SupportedCommands", nil]] autorelease];
        [registry registerClassDescription:odd];
        printf("R: mistyped SupportedCommands entry, supportsCommand = %d\n", [odd supportsCommand:cmd]);
    });

    STEP("plain NSObject indices", {
        NSIndexSpecifier *s = [[[NSIndexSpecifier alloc] initWithContainerClassDescription:shape
            containerSpecifier:nil key:@"child" index:0] autorelease];
        NSObject *plain = [[[NSObject alloc] init] autorelease];
        printf("R: NSObject indicesOfObjectsByEvaluatingObjectSpecifier = %s\n",
            Str([plain indicesOfObjectsByEvaluatingObjectSpecifier:s]));
    });
    STEP("nil command description", {
        NSScriptCommandDescription *none = nil;
        NSScriptCommand *c = [[[NSScriptCommand alloc] initWithCommandDescription:none] autorelease];
        printf("R: initWithCommandDescription nil, result is nil = %d\n", c == nil);
    });
    [pool drain];
    return 0;
}
