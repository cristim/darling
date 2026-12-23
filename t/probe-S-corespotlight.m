#import <CoreSpotlight/CoreSpotlight.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#define T "S"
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
static const char *Err(NSError *e)
{
    if (e == nil)
        return "nil";
    return [[NSString stringWithFormat:@"%@ %ld", [e domain], (long)[e code]] UTF8String];
}

static void context(const char *q, CSUserQueryContext *c)
{
    if (c == nil) {
        printf("S: %s = nil\n", q);
        return;
    }
    STEP(q, printf("S: %s enableRankedResults, disableSemanticSearch = %d %d\n", q, [c enableRankedResults],
        [c disableSemanticSearch]));
    STEP(q, printf("S: %s maxResultCount, maxSuggestionCount, maxRankedResultCount = %ld %ld %ld\n", q,
        (long)[c maxResultCount], (long)[c maxSuggestionCount], (long)[c maxRankedResultCount]));
    STEP(q, printf("S: %s fetchAttributes = %s\n", q, Str([c fetchAttributes])));
    STEP(q, printf("S: %s filterQueries = %s\n", q, Str([c filterQueries])));
    STEP(q, printf("S: %s keyboardLanguage = %s\n", q, Str([c keyboardLanguage])));
    STEP(q, printf("S: %s sourceOptions = %ld\n", q, (long)[c sourceOptions]));
}

static void trips(const char *name, CSUserQueryContext *c)
{
    STEP(name, {
        CSUserQueryContext *copy = [[c copy] autorelease];
        printf("S: %s copy is same pointer = %d, class = %s\n", name, copy == c, Str([copy class]));
        char label[64];
        snprintf(label, sizeof label, "copy of %s", name);
        context(label, copy);
    });
    STEP(name, {
        NSError *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:c requiringSecureCoding:YES error:&error];
        printf("S: %s archive length / error = %lu / %s\n", name, (unsigned long)[data length], Err(error));
        error = nil;
        CSUserQueryContext *d = data == nil ? nil
            : [NSKeyedUnarchiver unarchivedObjectOfClass:[CSUserQueryContext class] fromData:data error:&error];
        printf("S: %s decode error = %s\n", name, Err(error));
        char label[64];
        snprintf(label, sizeof label, "decoded %s", name);
        context(label, d);
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    STEP("fresh", {
        CSUserQueryContext *c = [CSUserQueryContext userQueryContext];
        context("fresh", c);
        trips("fresh", c);
    });
    STEP("alloc", context("alloc init", [[[CSUserQueryContext alloc] init] autorelease]));
    STEP("set", {
        CSUserQueryContext *c = [CSUserQueryContext userQueryContext];
        [c setFetchAttributes:[NSArray arrayWithObject:@"title"]];
        [c setFilterQueries:[NSArray arrayWithObject:@"title == \"a\""]];
        [c setKeyboardLanguage:@"en"];
        [c setMaxResultCount:3];
        [c setMaxSuggestionCount:4];
        [c setMaxRankedResultCount:5];
        [c setEnableRankedResults:![c enableRankedResults]];
        [c setDisableSemanticSearch:![c disableSemanticSearch]];
        context("set", c);
        trips("set", c);
    });
    STEP("bare suggestion", {
        CSSuggestion *a = [[[CSSuggestion alloc] init] autorelease];
        CSSuggestion *b = [[[CSSuggestion alloc] init] autorelease];
        printf("S: bare suggestion kind = %ld\n", (long)[a suggestionKind]);
        printf("S: bare suggestion text is nil = %d, string = %s\n", [a localizedAttributedSuggestion] == nil,
            Str([[a localizedAttributedSuggestion] string]));
        STEP("compare self", printf("S: bare compare: itself = %ld\n", (long)[a compare:a]));
        STEP("compare other", printf("S: bare compare: another bare, both directions = %ld %ld\n",
            (long)[a compare:b], (long)[b compare:a]));
        STEP("rank self", printf("S: bare compareByRank: itself = %ld\n", (long)[a compareByRank:a]));
        STEP("rank other", printf("S: bare compareByRank: another bare, both directions = %ld %ld\n",
            (long)[a compareByRank:b], (long)[b compareByRank:a]));
        STEP("equal", printf("S: bare isEqual: itself, another = %d %d\n", [a isEqual:a], [a isEqual:b]));
    });
    [pool drain];
    return 0;
}
