// NSParagraphStyle must hash equal when it compares equal, so that styles work as dictionary keys and set members.
// Before the fix NSParagraphStyle defined -isEqual: but not -hash, so equal styles hashed by identity and a set kept
// every copy. Equality semantics follow the NSObject contract; no system value is asserted.
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;
static void expect(BOOL ok, const char *what)
{
    if (!ok) { fprintf(stderr, "FAIL: %s\n", what); failures++; }
}

int main(void)
{
    @autoreleasepool {
        NSMutableParagraphStyle *a = [[[NSMutableParagraphStyle alloc] init] autorelease];
        [a setAlignment:NSTextAlignmentCenter];
        [a setLineSpacing:3];
        [a setHeadIndent:4];
        [a setTabStops:@[ [[[NSTextTab alloc] initWithTextAlignment:NSTextAlignmentLeft location:40 options:@{}] autorelease] ]];
        NSParagraphStyle *b = [[a copy] autorelease];
        NSMutableParagraphStyle *c = [[a mutableCopy] autorelease];
        expect([a isEqual:b], "a style equals its copy");
        expect([a hash] == [b hash], "a style hashes like its copy");
        expect([a hash] == [c hash], "a style hashes like its mutable copy");

        NSMutableParagraphStyle *zero = [[[NSMutableParagraphStyle alloc] init] autorelease];
        NSMutableParagraphStyle *negZero = [[[NSMutableParagraphStyle alloc] init] autorelease];
        [zero setLineSpacing:0.0];
        [negZero setLineSpacing:-0.0];
        expect([zero isEqual:negZero], "0.0 and -0.0 line spacing compare equal");
        expect([zero hash] == [negZero hash], "0.0 and -0.0 line spacing hash equal");

        NSMutableParagraphStyle *other = [[a mutableCopy] autorelease];
        [other setAlignment:NSTextAlignmentRight];
        expect(![a isEqual:other], "styles with different alignment differ");

        NSMutableSet *set = [NSMutableSet set];
        [set addObject:a];
        [set addObject:b];
        [set addObject:c];
        expect([set count] == 1, "equal styles collapse to one set member");
        [set addObject:other];
        expect([set count] == 2, "a different style is a second member");
        NSDictionary *byStyle = @{ b : @"found" };
        expect([[byStyle objectForKey:a] isEqual:@"found"], "an equal style finds the dictionary entry");
    }
    return failures ? 1 : 0;
}
