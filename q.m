// What a monitored account store answers on a machine without accounts. Plain calls of names only.
// Prints yes/no, nil/non-nil, counts, times and the class of the returned collection.
#import <Accounts/Accounts.h>
#import <Foundation/Foundation.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

@interface NSObject (Probe)
- (id) initWithAccountTypes: (id) types delegate: (id) delegate;
- (void) registerWithCompletion: (void (^)(void *, void *)) completion;
- (id) monitoredAccounts;
@end

@interface Delegate : NSObject
@end
@implementation Delegate
@end

static void timedOut(int sig) {
    static const char line[] = "R time limit hit\n";

    write(1, line, sizeof(line) - 1);
    _exit(3);
}

static void accounts(id store, const char *when) {
    alarm(10);
    @try {
        id list = [store monitoredAccounts];

        if (!list)
            printf("R monitoredAccounts %s: nil\n", when);
        else if ([list respondsToSelector: @selector(count)])
            printf("R monitoredAccounts %s: count %lu class %s\n", when, (unsigned long) [list count],
                   [NSStringFromClass([list class]) UTF8String]);
        else
            printf("R monitoredAccounts %s: no count, class %s\n", when,
                   [NSStringFromClass([list class]) UTF8String]);
    } @catch (id raised) {
        printf("R monitoredAccounts %s: raised\n", when);
    }
    alarm(0);
    fflush(stdout);
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, timedOut);
    @autoreleasepool {
        int which = argc > 1 ? argv[1][0] - '0' : 0;
        const char *names[] = { "empty set", "empty array", "set of Twitter and Facebook",
                                "array of Twitter and Facebook" };
        id types = nil;

        alarm(10);
        @try {
            if (which == 0)
                types = [NSSet set];
            else if (which == 1)
                types = [NSArray array];
            else {
                NSArray *two = @[ ACAccountTypeIdentifierTwitter, ACAccountTypeIdentifierFacebook ];

                types = which == 2 ? (id) [NSSet setWithArray: two] : two;
            }
        } @catch (id raised) {
            printf("R types raised\n");
        }
        alarm(0);
        printf("R case %d: %s\n", which, names[which]);

        Class cls = NSClassFromString(@"ACMonitoredAccountStore");
        Delegate *delegate = [Delegate new];
        id store = nil;

        printf("R class found: %s\n", cls ? "yes" : "no");
        alarm(10);
        @try {
            store = [[cls alloc] initWithAccountTypes: types delegate: delegate];
            printf("R init: %s\n", store ? "non-nil" : "nil");
        } @catch (id raised) {
            printf("R init: raised\n");
        }
        alarm(0);
        if (!store)
            return 0;
        accounts(store, "before register");

        __block int calls = 0;
        CFAbsoluteTime start = CFAbsoluteTimeGetCurrent();

        alarm(20);
        @try {
            [store registerWithCompletion: ^(void *first, void *second) {
                printf("R completion: main thread %s, after %.0f ms, first %s, second %s\n",
                       [NSThread isMainThread] ? "yes" : "no", (CFAbsoluteTimeGetCurrent() - start) * 1000,
                       first ? "non-nil" : "nil", second ? "non-nil" : "nil");
                calls++;
            }];
            printf("R register returned, completion calls so far %d\n", calls);
            // serve the main run loop and queue, so that an answer for the main thread can arrive
            while (CFAbsoluteTimeGetCurrent() - start < 10) {
                CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
                usleep(10000);
            }
            printf("R completion calls in 10 s: %d\n", calls);
        } @catch (id raised) {
            printf("R register: raised\n");
        }
        alarm(0);
        accounts(store, "after register");
        [delegate self];
    }
    return 0;
}
