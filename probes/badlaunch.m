// What do NSWorkspace and LaunchServices report for an application whose executable can't be run?
// Black-box output only; public API only.
// Build: clang -fno-objc-arc -framework AppKit -framework CoreServices badlaunch.m -o badlaunch
#import <AppKit/AppKit.h>
#import <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

static void must(BOOL ok, const char *what) {
    if (!ok) {
        printf("setup failed: %s\n", what);
        exit(2);
    }
}

// contents nil: no executable file. Every case and every call has its own bundle, so none is known from before.
static NSURL *makeApplication(NSString *directory, NSString *name, NSData *contents, mode_t mode) {
    NSString *app = [directory stringByAppendingPathComponent: [name stringByAppendingPathExtension: @"app"]];
    NSString *macos = [app stringByAppendingPathComponent: @"Contents/MacOS"];
    NSString *executable = [macos stringByAppendingPathComponent: @"Probe"];
    NSDictionary *info = [NSDictionary dictionaryWithObjectsAndKeys:
            [@"org.darlinghq.test.badlaunch." stringByAppendingString: name], @"CFBundleIdentifier",
            @"Probe", @"CFBundleExecutable", name, @"CFBundleName", @"APPL", @"CFBundlePackageType",
            @"YES", @"BadLaunchCopy", nil];

    must([[NSFileManager defaultManager] createDirectoryAtPath: macos withIntermediateDirectories: YES
                                                    attributes: nil error: NULL], "mkdir");
    must([info writeToFile: [app stringByAppendingPathComponent: @"Contents/Info.plist"] atomically: YES], "Info.plist");
    if (contents != nil) {
        must([contents writeToFile: executable atomically: YES], "executable");
        must(chmod([executable fileSystemRepresentation], mode) == 0, "chmod");
    }
    return [NSURL fileURLWithPath: app isDirectory: YES];
}

static void show(const char *call, NSString *name, NSRunningApplication *app, NSError *error) {
    NSError *underlying = [[error userInfo] objectForKey: NSUnderlyingErrorKey];
    printf("%-5s %-9s app=%s error=%s %ld underlying=%s %ld\n", call, [name UTF8String], app ? "object" : "nil",
           error ? [[error domain] UTF8String] : "none", (long) [error code],
           underlying ? [[underlying domain] UTF8String] : "none", (long) [underlying code]);
    fflush(stdout);
}

int main(void) {
    @autoreleasepool {
        // The working case is a copy of this program: it just ends.
        if ([[NSBundle mainBundle] objectForInfoDictionaryKey: @"BadLaunchCopy"] != nil)
            return 0;

        char template[] = "/tmp/badlaunch-XXXXXX";
        must(mkdtemp(template) != NULL, "mkdtemp");
        NSString *directory = [NSString stringWithUTF8String: template];
        NSData *program = [NSData dataWithContentsOfFile: [[NSBundle mainBundle] executablePath]];
        must(program != nil, "read this program");
        // The start of a Mach-O executable for PowerPC, without anything after it.
        static const unsigned char powerpc[28] = { 0xfe, 0xed, 0xfa, 0xce, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 2 };
        NSArray *names = [NSArray arrayWithObjects: @"works", @"script", @"garbage", @"empty", @"missing", @"noexec",
                @"cut", @"powerpc", nil];

        for (NSString *name in names) {
            NSData *contents = program;
            mode_t mode = 0755;
            if ([name isEqualToString: @"script"])
                contents = [@"#!/bin/sh\nexit 0\n" dataUsingEncoding: NSUTF8StringEncoding];
            else if ([name isEqualToString: @"garbage"])
                contents = [NSData dataWithBytes: "\x7f" "BAD" length: 4];
            else if ([name isEqualToString: @"empty"])
                contents = [NSData data];
            else if ([name isEqualToString: @"missing"])
                contents = nil;
            else if ([name isEqualToString: @"noexec"])
                mode = 0644;
            else if ([name isEqualToString: @"cut"])
                contents = [program subdataWithRange: NSMakeRange(0, 64)];
            else if ([name isEqualToString: @"powerpc"])
                contents = [NSData dataWithBytes: powerpc length: sizeof(powerpc)];

            NSError *error = nil;
            NSURL *url = makeApplication(directory, [name stringByAppendingString: @"-sync"], contents, mode);
            NSRunningApplication *app = [[NSWorkspace sharedWorkspace]
                    launchApplicationAtURL: url options: NSWorkspaceLaunchDefault
                             configuration: [NSDictionary dictionary] error: &error];
            show("sync", name, app, error);

            url = makeApplication(directory, [name stringByAppendingString: @"-async"], contents, mode);
            dispatch_semaphore_t done = dispatch_semaphore_create(0);
            NSString *label = name;
            [[NSWorkspace sharedWorkspace] openApplicationAtURL: url
                                                  configuration: [NSWorkspaceOpenConfiguration configuration]
                                              completionHandler: ^(NSRunningApplication *opened, NSError *failure) {
                show("async", label, opened, failure);
                dispatch_semaphore_signal(done);
            }];
            if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC)) != 0)
                printf("async %s no answer in 15 s\n", [name UTF8String]);

            url = makeApplication(directory, [name stringByAppendingString: @"-ls"], contents, mode);
            printf("ls    %-9s status=%d\n", [name UTF8String], (int) LSOpenCFURLRef((CFURLRef) url, NULL));
            fflush(stdout);
        }
        printf("END\n");
    }
    return 0;
}
