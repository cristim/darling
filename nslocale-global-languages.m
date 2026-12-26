// CFLAGS: -framework Cocoa
// Guest test: +[NSLocale _globalPreferredLanguages], which News calls. On macOS 26.7.3 the method comes
// from InternationalSupport, which AppKit brings in. It gives the user's global AppleLanguages unchanged,
// not the process's own -AppleLanguages, and "en" when there is no list or an empty one.
// Changes the user's global AppleLanguages while it runs and puts the old value back.
#import <Cocoa/Cocoa.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>

@interface NSLocale (InternationalSupportSPI)
+ (NSArray *)_globalPreferredLanguages;
@end

extern char **environ;
static int failures;

static id globalValue(void)
{
    return CFBridgingRelease(CFPreferencesCopyValue(CFSTR("AppleLanguages"), kCFPreferencesAnyApplication,
                                                    kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
}

static void setGlobalValue(id value)
{
    CFPreferencesSetValue(CFSTR("AppleLanguages"), (__bridge CFTypeRef)value, kCFPreferencesAnyApplication,
                          kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}

static void expect(const char *label, NSArray *expected)
{
    NSArray *result = [NSLocale _globalPreferredLanguages];
    BOOL ok = [result isEqual:expected];
    printf("%s %s: (%s)\n", ok ? "PASS" : "FAIL", label, [[result componentsJoinedByString:@","] UTF8String]);
    failures += !ok;
}

int main(int argc, char **argv)
{
    @autoreleasepool {
        if (![NSLocale respondsToSelector:@selector(_globalPreferredLanguages)]) {
            printf("FAIL the method is missing in a process that links AppKit\n");
            return 1;
        }
        NSArray *list = @[ @"zh_Hans_CN", @"pt" ];
        if (argc > 1) {
            expect("a process with its own -AppleLanguages", list);
            return failures != 0;
        }

        id saved = globalValue();
        setGlobalValue(list);
        expect("the global list, unchanged", list);
        char *child[] = { argv[0], "-AppleLanguages", "(xx-YY)", NULL };
        pid_t pid;
        int status = -1;
        fflush(stdout);
        if (posix_spawn(&pid, argv[0], NULL, NULL, child, environ) != 0 || waitpid(pid, &status, 0) != pid || status != 0) {
            printf("FAIL the process with its own languages, status %d\n", status);
            failures++;
        }
        setGlobalValue(@[]);
        expect("an empty list", @[ @"en" ]);
        setGlobalValue(nil);
        expect("no list", @[ @"en" ]);
        setGlobalValue(saved);
    }
    printf("%d failures\n", failures);
    return failures != 0;
}
