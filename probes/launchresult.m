// What do NSWorkspace's launch methods return when the launched application exits at once, connects to the
// window system late, or never does? Black-box output only; public API only.
// Build: clang -fno-objc-arc -framework AppKit launchresult.m -o launchresult
// The program copies itself into small .app bundles; the bundle's ProbeMode key says how the copy behaves.
#import <AppKit/AppKit.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

static int runAsApplication(NSString *mode) {
    alarm(40); // never outlive the test
    if ([mode isEqualToString: @"exit0"])
        return 0;
    if ([mode isEqualToString: @"exit3"])
        return 3;
    if ([mode isEqualToString: @"abort"]) {
        signal(SIGABRT, SIG_DFL);
        abort();
    }
    if ([mode isEqualToString: @"never"]) {
        sleep(20);
        return 0;
    }
    if ([mode isEqualToString: @"late"])
        sleep(8);
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
    [NSApp run];
    return 0;
}

static NSURL *makeApplication(NSString *directory, NSString *name, NSString *mode, BOOL executable) {
    NSFileManager *files = [NSFileManager defaultManager];
    NSString *app = [directory stringByAppendingPathComponent: [name stringByAppendingPathExtension: @"app"]];
    NSString *macos = [app stringByAppendingPathComponent: @"Contents/MacOS"];
    NSString *target = [macos stringByAppendingPathComponent: @"Probe"];
    NSError *error = nil;

    if (![files createDirectoryAtPath: macos withIntermediateDirectories: YES attributes: nil error: &error]) {
        printf("setup failed: %s\n", [[error description] UTF8String]);
        exit(2);
    }
    if (executable) {
        if (![files copyItemAtPath: [[NSBundle mainBundle] executablePath] toPath: target error: &error]) {
            printf("setup failed: %s\n", [[error description] UTF8String]);
            exit(2);
        }
    } else {
        // Executable permission, but no program any loader accepts.
        [[NSData dataWithBytes: "\x7f" "BAD" length: 4] writeToFile: target atomically: YES];
        chmod([target fileSystemRepresentation], 0755);
    }
    NSDictionary *info = [NSDictionary dictionaryWithObjectsAndKeys:
            [@"org.darlinghq.test.launchresult." stringByAppendingString: name], @"CFBundleIdentifier",
            @"Probe", @"CFBundleExecutable", name, @"CFBundleName", @"APPL", @"CFBundlePackageType",
            mode, @"ProbeMode", nil];
    if (![info writeToFile: [app stringByAppendingPathComponent: @"Contents/Info.plist"] atomically: YES]) {
        printf("setup failed: Info.plist\n");
        exit(2);
    }
    return [NSURL fileURLWithPath: app];
}

static void report(const char *call, NSString *name, NSRunningApplication *app, NSError *error, NSTimeInterval seconds) {
    printf("%-6s %-10s app=%s error=%s code=%ld seconds=%.1f", call, [name UTF8String], app ? "object" : "nil",
           error ? [[error domain] UTF8String] : "nil", (long) [error code], seconds);
    if (app != nil)
        printf(" pid>0=%d finishedLaunching=%d terminated=%d", [app processIdentifier] > 0,
               [app isFinishedLaunching], [app isTerminated]);
    printf("\n");
    fflush(stdout);
    if (app != nil && [app processIdentifier] > 0 && ![app isTerminated])
        kill([app processIdentifier], SIGKILL);
}

int main(void) {
    @autoreleasepool {
        NSString *mode = [[NSBundle mainBundle] objectForInfoDictionaryKey: @"ProbeMode"];
        if (mode != nil)
            return runAsApplication(mode);

        char template[] = "/tmp/launchresult-XXXXXX";
        if (mkdtemp(template) == NULL) {
            perror("mkdtemp");
            return 2;
        }
        NSString *directory = [NSString stringWithUTF8String: template];
        NSWorkspace *workspace = [NSWorkspace sharedWorkspace];
        NSArray *modes = [NSArray arrayWithObjects: @"normal", @"exit0", @"exit3", @"abort", @"late", @"never", @"badexec", nil];

        for (NSString *name in modes) {
            BOOL executable = ![name isEqualToString: @"badexec"];
            NSURL *first = makeApplication(directory, [name stringByAppendingString: @"1"], name, executable);
            NSURL *second = makeApplication(directory, [name stringByAppendingString: @"2"], name, executable);
            // A sentinel shows whether the method writes the error at all when it returns nil.
            NSError *sentinel = [NSError errorWithDomain: @"untouched" code: 12345 userInfo: nil];
            NSError *error = sentinel;
            NSDate *start = [NSDate date];
            NSRunningApplication *app = [workspace launchApplicationAtURL: first
                                                                  options: NSWorkspaceLaunchDefault
                                                            configuration: [NSDictionary dictionary]
                                                                    error: &error];
            report("sync", name, app, error, -[start timeIntervalSinceNow]);

            dispatch_semaphore_t done = dispatch_semaphore_create(0);
            NSString *label = name;
            start = [NSDate date];
            [workspace openApplicationAtURL: second
                              configuration: [NSWorkspaceOpenConfiguration configuration]
                          completionHandler: ^(NSRunningApplication *opened, NSError *failure) {
                report("async", label, opened, failure, -[start timeIntervalSinceNow]);
                dispatch_semaphore_signal(done);
            }];
            if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 25 * NSEC_PER_SEC)) != 0)
                printf("async  %-10s no completion in 25 s\n", [name UTF8String]);
        }
        printf("END\n");
    }
    return 0;
}
