// Which initialisers does an NSDictionary subclass get when it is made from another dictionary? Public Foundation
// only; prints numbers and our own words. Every case runs in its own process, so a crash or a hang loses one line.
//
// Codes in "order": I = -init, O<n> = -initWithObjects:forKeys:count: with n entries, D = -initWithDictionary:,
// C0 / C1 = -initWithDictionary:copyItems: with NO / YES.
#import <Foundation/Foundation.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

enum { DEPTH_LIMIT = 8 };

static const char *caseName;
static char order[256];
static int depth;

static void note(const char *code) {
    if (strlen(order) + strlen(code) + 2 < sizeof order) {
        if (order[0])
            strcat(order, ",");
        strcat(order, code);
    }
}

// Every initialiser of ours goes through here: a chain that calls itself ends the process with a line of its own.
static void enter(const char *code) {
    note(code);
    if (++depth > DEPTH_LIMIT) {
        printf("CASE %s = order=%s limit=1\n", caseName, order);
        fflush(stdout);
        _exit(0);
    }
}

// count, objectForKey:, keyEnumerator and -init; no primitive initialiser
@interface Bare : NSDictionary {
@public
    NSDictionary *store;
}
@end
@implementation Bare
- (instancetype)init {
    enter("I");
    depth--;
    return self;
}
- (NSUInteger)count {
    return [store count];
}
- (id)objectForKey:(id)key {
    return [store objectForKey:key];
}
- (NSEnumerator *)keyEnumerator {
    return [(store ? store : [NSDictionary dictionary]) keyEnumerator];
}
@end

// Bare plus the primitive initialiser
@interface Plain : Bare
@end
@implementation Plain
- (instancetype)initWithObjects:(const id[])objects forKeys:(const id<NSCopying>[])keys count:(NSUInteger)count {
    char code[24];
    snprintf(code, sizeof code, "O%lu", (unsigned long)count);
    enter(code);
    store = [[NSDictionary alloc] initWithObjects:objects forKeys:keys count:count];
    depth--;
    return self;
}
@end

// Plain that also records the dictionary initialisers and passes them on
@interface Spy : Plain
@end
@implementation Spy
- (instancetype)initWithDictionary:(NSDictionary *)other {
    enter("D");
    self = [super initWithDictionary:other];
    depth--;
    return self;
}
- (instancetype)initWithDictionary:(NSDictionary *)other copyItems:(BOOL)copy {
    enter(copy ? "C1" : "C0");
    self = [super initWithDictionary:other copyItems:copy];
    depth--;
    return self;
}
@end

// An override of -initWithDictionary:copyItems: that goes back to -initWithDictionary:
@interface Back : Plain
@end
@implementation Back
- (instancetype)initWithDictionary:(NSDictionary *)other {
    enter("D");
    self = [super initWithDictionary:other];
    depth--;
    return self;
}
- (instancetype)initWithDictionary:(NSDictionary *)other copyItems:(BOOL)copy {
    enter(copy ? "C1" : "C0");
    self = [super initWithDictionary:other];
    depth--;
    return self;
}
@end

// For the control of the depth limit
@interface Loop : Plain
@end
@implementation Loop
- (instancetype)initWithDictionary:(NSDictionary *)other {
    enter("D");
    return [self initWithDictionary:other];
}
@end

static void run(void) {
    // "what:how:class", see the list in main
    char text[128];
    snprintf(text, sizeof text, "%s", caseName);
    const char *what = strtok(text, ":"), *how = strtok(NULL, ":"), *kind = strtok(NULL, ":");
    Class class = NSClassFromString([NSString stringWithUTF8String:kind]);
    NSDictionary *source = [NSDictionary dictionaryWithObjectsAndKeys:@"x", @"a", @"y", @"b", nil];
    id argument = source;

    if (!strcmp(what, "emptyArray"))
        argument = [NSArray array];
    else if (!strcmp(what, "array"))
        argument = [NSArray arrayWithObject:@"x"];
    else if (!strcmp(what, "number"))
        argument = [NSNumber numberWithInt:7];
    else if (!strcmp(what, "uncopyable"))
        argument = [NSDictionary dictionaryWithObject:[[NSObject new] autorelease] forKey:@"a"];

    @try {
        NSDictionary *result;
        if (!strcmp(what, "controlRaise"))
            [NSException raise:NSInvalidArgumentException format:@"ours"];
        if (!strcmp(how, "factory"))
            result = [class dictionaryWithDictionary:argument];
        else if (!strcmp(how, "init"))
            result = [[class alloc] initWithDictionary:argument];
        else
            result = [[class alloc] initWithDictionary:argument copyItems:!strcmp(how, "copy")];
        printf("CASE %s = order=%s raised=0 nil=%d", caseName, order[0] ? order : "none", result == nil);
        fflush(stdout);
        if (result != nil)
            printf(" count=%lu ownClass=%d", (unsigned long)[result count], [result isKindOfClass:class]);
        printf("\n");
    } @catch (NSException *exception) {
        printf("CASE %s = order=%s raised=1 invalidArgument=%d\n", caseName, order[0] ? order : "none",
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
            // controls: a plain dictionary, our own exception, our own endless chain
            "dictionary:init:NSDictionary",
            "dictionary:copy:NSDictionary",
            "controlRaise:init:NSDictionary",
            "dictionary:init:Loop",
            // 1
            "dictionary:init:Plain",
            "dictionary:factory:Plain",
            "dictionary:copy:Plain",
            "dictionary:nocopy:Plain",
            "dictionary:init:Spy",
            "dictionary:factory:Spy",
            "dictionary:copy:Spy",
            "dictionary:nocopy:Spy",
            // 2
            "dictionary:init:Bare",
            "dictionary:factory:Bare",
            "dictionary:copy:Bare",
            "dictionary:nocopy:Bare",
            // 3
            "dictionary:init:Back",
            "dictionary:factory:Back",
            "dictionary:copy:Back",
            "dictionary:nocopy:Back",
            // 4
            "emptyArray:init:NSDictionary",
            "emptyArray:factory:NSDictionary",
            "emptyArray:init:Plain",
            "array:init:NSDictionary",
            "array:factory:NSDictionary",
            "number:init:NSDictionary",
            "number:factory:NSDictionary",
            "number:init:Plain",
            "uncopyable:copy:NSDictionary",
            "uncopyable:nocopy:NSDictionary",
            "uncopyable:copy:Plain",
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
