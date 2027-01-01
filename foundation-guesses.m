// What does Foundation do in cases where our changes guess? Public Foundation only; prints numbers, booleans and our
// own words. Every case runs in its own process, so a crash or a hang loses one line.
//
// Build and run: clang -fno-objc-arc -framework Foundation foundation-guesses.m -o probe && ./probe
#import <Foundation/Foundation.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static const char *caseName;

static void line(const char *text) {
    printf("CASE %s = %s\n", caseName, text);
    fflush(stdout);
}

static void values(const char *a, long x, const char *b, long y, const char *c, long z) {
    printf("CASE %s = %s=%ld %s=%ld %s=%ld\n", caseName, a, x, b, y, c, z);
    fflush(stdout);
}

// Asks an archive which of our guessed key names it has.
@interface KeyAsker : NSObject <NSCoding>
@end
@implementation KeyAsker
- (instancetype)initWithCoder:(NSCoder *)coder {
    values("startDate", [coder containsValueForKey:@"NS.startDate"], "endDate", [coder containsValueForKey:@"NS.endDate"],
           "duration", [coder containsValueForKey:@"NS.duration"]);
    printf("CASE %s = madeUpKey=%d\n", caseName, [coder containsValueForKey:@"NS.probeMadeUp"]);
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
}
@end

static void dateIntervalKeys(void) {
    NSDateInterval *interval = [[NSDateInterval alloc] initWithStartDate:[NSDate dateWithTimeIntervalSince1970:0]
                                                                duration:60];
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:interval];
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingWithData:data];
    [unarchiver setClass:[KeyAsker class] forClassName:NSStringFromClass([interval classForKeyedArchiver])];
    id root = [unarchiver decodeObjectForKey:@"root"];
    printf("CASE %s = askedOurClass=%d\n", caseName, [root isKindOfClass:[KeyAsker class]]);
}

static void sortWithNull(const char *how) {
    NSArray *source = [NSArray arrayWithObjects:[NSNumber numberWithInt:2], [NSNull null], [NSNumber numberWithInt:1], nil];
    __block long calls = 0, sawNull = 0, sawNil = 0;
    NSSortDescriptor *descriptor;
    if (!strcmp(how, "block")) {
        descriptor = [NSSortDescriptor sortDescriptorWithKey:nil ascending:YES comparator:^NSComparisonResult(id a, id b) {
            calls++;
            if (a == [NSNull null] || b == [NSNull null])
                sawNull++;
            if (a == nil || b == nil)
                sawNil++;
            if (![a isKindOfClass:[NSNumber class]] || ![b isKindOfClass:[NSNumber class]])
                return NSOrderedSame;
            return [a compare:b];
        }];
    } else {
        descriptor = [NSSortDescriptor sortDescriptorWithKey:@"self" ascending:!strcmp(how, "up") selector:@selector(compare:)];
    }
    NSArray *sorted = [source sortedArrayUsingDescriptors:[NSArray arrayWithObject:descriptor]];
    if (!strcmp(how, "block"))
        values("called", calls > 0, "sawNSNull", sawNull > 0, "sawNil", sawNil > 0);
    else
        values("count", [sorted count], "nullAt", [sorted indexOfObjectIdenticalTo:[NSNull null]], "raised", 0);
}

static void affine(const char *how) {
    NSAffineTransform *transform = [NSAffineTransform transform];
    [transform translateXBy:5 yBy:7];
    NSAffineTransform *nothing = nil;
    if (!strcmp(how, "init")) {
        NSAffineTransform *made = [[NSAffineTransform alloc] initWithTransform:nothing];
        NSAffineTransformStruct s = [made transformStruct];
        values("raised", 0, "nil", made == nil, "identity",
               s.m11 == 1 && s.m12 == 0 && s.m21 == 0 && s.m22 == 1 && s.tX == 0 && s.tY == 0);
        return;
    }
    if (!strcmp(how, "append"))
        [transform appendTransform:nothing];
    else
        [transform prependTransform:nothing];
    NSAffineTransformStruct s = [transform transformStruct];
    values("raised", 0, "unchanged", s.m11 == 1 && s.m22 == 1 && s.tX == 5 && s.tY == 7, "allZero",
           s.m11 == 0 && s.m22 == 0 && s.tX == 0 && s.tY == 0);
}

static void value(const char *how) {
    int number = 1;
    const void *bytes = &number;
    const char *type = @encode(int);
    if (!strcmp(how, "nullType"))
        type = NULL;
    else if (!strcmp(how, "nullBytes"))
        bytes = NULL;
    NSValue *made = [NSValue valueWithBytes:bytes objCType:type];
    values("raised", 0, "nil", made == nil, "done", 1);
}

static void between(const char *how) {
    NSNumber *one = [NSNumber numberWithInt:1], *five = [NSNumber numberWithInt:5];
    NSArray *bounds = [NSArray arrayWithObjects:!strcmp(how, "lower") ? (id)[NSNull null] : (id)one,
                                                !strcmp(how, "upper") ? (id)[NSNull null] : (id)five, nil];
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF BETWEEN %@", bounds];
    values("raised", 0, "result", [predicate evaluateWithObject:[NSNumber numberWithInt:3]], "done", 1);
}

static void variable(const char *how) {
    NSExpression *expression = [NSExpression expressionForVariable:@"v"];
    if (!strcmp(how, "evaluate")) {
        id result = [expression expressionValueWithObject:nil context:nil];
        values("raised", 0, "nil", result == nil, "done", 1);
    } else if (!strcmp(how, "evaluateEmpty")) {
        id result = [expression expressionValueWithObject:nil context:[NSMutableDictionary dictionary]];
        values("raised", 0, "nil", result == nil, "done", 1);
    } else {
        NSString *format = !strcmp(how, "substitute") ? @"SELF == $v" : @"SELF IN {$v, 1}";
        NSPredicate *made = [[NSPredicate predicateWithFormat:format]
            predicateWithSubstitutionVariables:[NSDictionary dictionary]];
        values("raised", 0, "nil", made == nil, "done", 1);
    }
}

static void progress(const char *how) {
    NSProgress *parent = [[NSProgress alloc] initWithParent:nil userInfo:nil];
    parent.totalUnitCount = 100;
    NSProgress *child = [[NSProgress alloc] initWithParent:nil userInfo:nil];
    child.totalUnitCount = 10;
    if (!strcmp(how, "addNil")) {
        NSProgress *nothing = nil;
        [parent addChild:nothing withPendingUnitCount:10];
    } else if (!strcmp(how, "addSelf")) {
        [parent addChild:parent withPendingUnitCount:10];
    } else {
        [parent addChild:child withPendingUnitCount:40];
        if (!strcmp(how, "cycle")) {
            [child addChild:parent withPendingUnitCount:1];
        } else {
            child.completedUnitCount = 10;
            values("completed", (long)parent.completedUnitCount, "permille", (long)(parent.fractionCompleted * 1000),
                   "step", 1);
            if (!strcmp(how, "again"))
                child.completedUnitCount = 10;
            else
                child.completedUnitCount = 5;
        }
    }
    values("completed", (long)parent.completedUnitCount, "permille", (long)(parent.fractionCompleted * 1000), "raised", 0);
}

static volatile int mainRan;

@interface ProbeThread : NSThread
@end
@implementation ProbeThread
- (void)main {
    mainRan = 1;
}
@end

static void thread(const char *how) {
    NSThread *made = [[ProbeThread alloc] init];
    if (!strcmp(how, "cancelled"))
        [made cancel];
    [made start];
    for (int i = 0; i < 200 && ![made isFinished]; i++)
        usleep(10000);
    values("mainRan", mainRan, "isCancelled", [made isCancelled], "isFinished", [made isFinished]);
}

static void defaults(const char *how) {
    NSUserDefaults *store = [NSUserDefaults standardUserDefaults];
    NSString *key = nil;
    if (!strcmp(how, "remove"))
        [store removeObjectForKey:key];
    else if (!strcmp(how, "setNil"))
        [store setObject:nil forKey:key];
    else
        [store setObject:@"x" forKey:key];
    values("raised", 0, "returned", 1, "done", 1);
}

static void run(void) {
    char text[128];
    snprintf(text, sizeof text, "%s", caseName);
    const char *what = strtok(text, ":"), *how = strtok(NULL, ":");
    @try {
        if (!strcmp(what, "controlRaise"))
            [NSException raise:NSInvalidArgumentException format:@"ours"];
        else if (!strcmp(what, "dateIntervalKeys"))
            dateIntervalKeys();
        else if (!strcmp(what, "sort"))
            sortWithNull(how);
        else if (!strcmp(what, "affine"))
            affine(how);
        else if (!strcmp(what, "value"))
            value(how);
        else if (!strcmp(what, "between"))
            between(how);
        else if (!strcmp(what, "variable"))
            variable(how);
        else if (!strcmp(what, "progress"))
            progress(how);
        else if (!strcmp(what, "thread"))
            thread(how);
        else if (!strcmp(what, "defaults"))
            defaults(how);
        else
            line("unknownCase=1");
    } @catch (NSException *exception) {
        printf("CASE %s = raised=1 invalidArgument=%d\n", caseName,
               [[exception name] isEqualToString:NSInvalidArgumentException]);
    }
    fflush(stdout);
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc > 1) {
            caseName = argv[1];
            alarm(20);
            run();
            return 0;
        }
        static const char *cases[] = {
            // controls: our own exception, and the ordinary form of several cases
            "controlRaise:x", "value:ordinary", "between:neither", "thread:ordinary",
            "dateIntervalKeys:x",
            "sort:block", "sort:up", "sort:down",
            "affine:init", "affine:append", "affine:prepend",
            "value:nullType", "value:nullBytes",
            "between:lower", "between:upper",
            "variable:evaluate", "variable:evaluateEmpty", "variable:substitute", "variable:substituteAggregate",
            "progress:again", "progress:lower", "progress:addNil", "progress:addSelf", "progress:cycle",
            "thread:cancelled",
            "defaults:remove", "defaults:setNil", "defaults:setValue",
        };
        char path[4096];
        uint32_t size = sizeof path;
        if (_NSGetExecutablePath(path, &size) != 0)
            return 2;
        for (size_t i = 0; i < sizeof cases / sizeof cases[0]; i++) {
            char *arguments[] = {path, (char *)cases[i], NULL};
            pid_t child;
            int status = 0;
            fflush(stdout);
            if (posix_spawn(&child, path, NULL, NULL, arguments, environ) != 0 || waitpid(child, &status, 0) != child) {
                printf("CASE %s = notRun=1\n", cases[i]);
                continue;
            }
            // 14 is the alarm
            if (WIFSIGNALED(status))
                printf("\nCASE %s = signal=%d\n", cases[i], WTERMSIG(status));
        }
    }
    return 0;
}
