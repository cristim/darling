// What does the NSRunningApplication returned by a launch say at once, and after the application has ended?
// Black-box output only; public API only.
// Build: clang -fno-objc-arc -framework AppKit launchedobject.m -o launchedobject
#import <AppKit/AppKit.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static void show(const char *when, NSString *mode, NSRunningApplication *app, NSString *identifier) {
    printf("%-9s %-6s pid=%s identifier=%s bundleURL=%s executableURL=%s name=%s launchDate=%s policy=%ld "
           "finished=%d terminated=%d lookup=%s\n",
           when, [mode UTF8String], [app processIdentifier] > 0 ? "positive" : [app processIdentifier] == -1 ? "-1" : "0",
           [[app bundleIdentifier] isEqualToString: identifier] ? "right" : [app bundleIdentifier] ? "other" : "nil",
           [app bundleURL] ? "set" : "nil", [app executableURL] ? "set" : "nil", [app localizedName] ? "set" : "nil",
           [app launchDate] ? "set" : "nil", (long) [app activationPolicy], [app isFinishedLaunching], [app isTerminated],
           [app processIdentifier] > 0 &&
                           [NSRunningApplication runningApplicationWithProcessIdentifier: [app processIdentifier]]
                   ? "found" : "nil");
    fflush(stdout);
}

int main(void) {
    @autoreleasepool {
        NSString *mode = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"ProbeMode"];
        if ([mode isEqualToString: @"exit"])
            return 0;
        if ([mode isEqualToString: @"never"]) {
            alarm(30);
            sleep(25);
            return 0;
        }

        char template[] = "/tmp/launchedobject-XXXXXX";
        if (mkdtemp(template) == NULL)
            return 2;
        NSFileManager *files = [NSFileManager defaultManager];
        for (NSString *name in [NSArray arrayWithObjects: @"exit", @"never", nil]) {
            NSString *app = [NSString stringWithFormat: @"%s/%@.app", template, name];
            NSString *macos = [app stringByAppendingPathComponent: @"Contents/MacOS"];
            NSString *identifier = [@"org.darlinghq.test.launchedobject." stringByAppendingString: name];
            NSDictionary *info = [NSDictionary dictionaryWithObjectsAndKeys: identifier, @"CFBundleIdentifier",
                    @"Probe", @"CFBundleExecutable", name, @"CFBundleName", @"APPL", @"CFBundlePackageType",
                    name, @"ProbeMode", nil];
            if (![files createDirectoryAtPath: macos withIntermediateDirectories: YES attributes: nil error: NULL] ||
                ![files copyItemAtPath: [[NSBundle mainBundle] executablePath]
                                toPath: [macos stringByAppendingPathComponent: @"Probe"] error: NULL] ||
                ![info writeToFile: [app stringByAppendingPathComponent: @"Contents/Info.plist"] atomically: YES]) {
                printf("setup failed\n");
                return 2;
            }
            NSRunningApplication *running = [[NSWorkspace sharedWorkspace]
                    launchApplicationAtURL: [NSURL fileURLWithPath: app] options: NSWorkspaceLaunchDefault
                             configuration: [NSDictionary dictionary] error: NULL];
            pid_t pid = [running processIdentifier];
            show("at once", name, running, identifier);
            // Properties may only change in a run loop.
            [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 3]];
            show("after 3 s", name, running, identifier);
            if (pid > 0 && kill(pid, 0) == 0) {
                kill(pid, SIGKILL);
                [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 3]];
                show("killed", name, running, identifier);
            }
        }
        printf("END\n");
    }
    return 0;
}
