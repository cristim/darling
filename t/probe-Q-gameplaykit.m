#import <Foundation/Foundation.h>
#import <GameplayKit/GameplayKit.h>
#include <stdio.h>
#define T "Q"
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

static GKLinearCongruentialRandomSource *source(uint64_t seed)
{
    return [[[GKLinearCongruentialRandomSource alloc] initWithSeed:seed] autorelease];
}

#define EIGHT(label, format, expression) \
    STEP(label, { \
        GKLinearCongruentialRandomSource *s = source(seed); \
        printf("Q: seed %llu, %s =", (unsigned long long)seed, label); \
        for (int i = 0; i < 8; i++) \
            printf(format, expression); \
        printf("\n"); \
        printf("Q: seed %llu, %s, seed property after 8 = %llu\n", (unsigned long long)seed, label, \
            (unsigned long long)[s seed]); \
    })

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    uint64_t seeds[2] = { 0, 42 };
    for (int k = 0; k < 2; k++) {
        uint64_t seed = seeds[k];
        EIGHT("nextInt", " %ld", (long)[s nextInt]);
        EIGHT("bound 10", " %lu", (unsigned long)[s nextIntWithUpperBound:10]);
        EIGHT("bound 16", " %lu", (unsigned long)[s nextIntWithUpperBound:16]);
        EIGHT("bound 2^30+1", " %lu", (unsigned long)[s nextIntWithUpperBound:(1u << 30) + 1]);
        EIGHT("nextUniform", " %.7f", [s nextUniform]);
        EIGHT("nextBool", " %d", [s nextBool]);
    }
    STEP("mixed", {
        GKLinearCongruentialRandomSource *s = source(42);
        unsigned long bound = (unsigned long)[s nextIntWithUpperBound:16];
        float uniform = [s nextUniform];
        BOOL flag = [s nextBool];
        printf("Q: seed 42, bound 16 then nextUniform then nextBool = %lu %.7f %d\n", bound, uniform, flag);
    });
    STEP("shuffle", {
        NSArray *a = [NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", nil];
        for (int k = 0; k < 2; k++) {
            GKLinearCongruentialRandomSource *s = source(seeds[k]);
            NSArray *first = [s arrayByShufflingObjectsInArray:a];
            printf("Q: seed %llu, shuffle of a..h = %s\n", (unsigned long long)seeds[k],
                [[first componentsJoinedByString:@""] UTF8String]);
            printf("Q: seed %llu, second shuffle = %s\n", (unsigned long long)seeds[k],
                [[[s arrayByShufflingObjectsInArray:a] componentsJoinedByString:@""] UTF8String]);
            printf("Q: seed %llu, nextInt after two shuffles = %ld\n", (unsigned long long)seeds[k],
                (long)[s nextInt]);
        }
    });
    [pool drain];
    return 0;
}
