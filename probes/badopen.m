// What do NSWorkspace's calls that open an item report when the application for it has an unusable executable?
// Black-box output only; public API only. Follow-up of badlaunch.m.
// Build: clang -fno-objc-arc -framework AppKit -framework CoreServices badopen.m -o badopen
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

// An application that owns the file name extension `extension`. contents nil: no executable file.
static NSURL *makeApplication(NSString *directory, NSString *extension, NSData *contents) {
    NSString *app = [directory stringByAppendingPathComponent: [extension stringByAppendingPathExtension: @"app"]];
    NSString *macos = [app stringByAppendingPathComponent: @"Contents/MacOS"];
    NSString *executable = [macos stringByAppendingPathComponent: @"Probe"];
    NSDictionary *type = [NSDictionary dictionaryWithObjectsAndKeys:
            [NSArray arrayWithObject: extension], @"CFBundleTypeExtensions", extension, @"CFBundleTypeName",
            @"Viewer", @"CFBundleTypeRole", @"Owner", @"LSHandlerRank", nil];
    NSDictionary *info = [NSDictionary dictionaryWithObjectsAndKeys:
            [@"org.darlinghq.test.badopen." stringByAppendingString: extension], @"CFBundleIdentifier",
            @"Probe", @"CFBundleExecutable", extension, @"CFBundleName", @"APPL", @"CFBundlePackageType",
            [NSArray arrayWithObject: type], @"CFBundleDocumentTypes", @"YES", @"BadOpenCopy", nil];

    must([[NSFileManager defaultManager] createDirectoryAtPath: macos withIntermediateDirectories: YES
                                                    attributes: nil error: NULL], "mkdir");
    must([info writeToFile: [app stringByAppendingPathComponent: @"Contents/Info.plist"] atomically: YES], "Info.plist");
    if (contents != nil) {
        must([contents writeToFile: executable atomically: YES], "executable");
        must(chmod([executable fileSystemRepresentation], 0755) == 0, "chmod");
    }
    return [NSURL fileURLWithPath: app isDirectory: YES];
}

// Whether the application becomes the default one for the document within 10 s.
static BOOL becomesDefault(NSURL *application, NSURL *document) {
    LSRegisterURL((CFURLRef) application, true);
    for (int i = 0; i < 100; i++) {
        NSURL *found = [[NSWorkspace sharedWorkspace] URLForApplicationToOpenURL: document];
        if ([[found lastPathComponent] isEqualToString: [application lastPathComponent]])
            return YES;
        usleep(100 * 1000);
    }
    return NO;
}

static void show(const char *name, const char *call, NSRunningApplication *app, NSError *error) {
    NSError *underlying = [[error userInfo] objectForKey: NSUnderlyingErrorKey];
    printf("%-8s %-14s app=%s error=%s %ld underlying=%s %ld\n", name, call, app ? "object" : "nil",
           error ? [[error domain] UTF8String] : "none", (long) [error code],
           underlying ? [[underlying domain] UTF8String] : "none", (long) [underlying code]);
    fflush(stdout);
}

int main(void) {
    @autoreleasepool {
        // The working case is a copy of this program: it just ends.
        if ([[NSBundle mainBundle] objectForInfoDictionaryKey: @"BadOpenCopy"] != nil)
            return 0;

        char template[] = "/tmp/badopen-XXXXXX";
        must(mkdtemp(template) != NULL, "mkdtemp");
        NSString *directory = [NSString stringWithUTF8String: template];
        NSData *program = [NSData dataWithContentsOfFile: [[NSBundle mainBundle] executablePath]];
        must(program != nil, "read this program");
        static const char *const names[] = { "works", "garbage", "missing" };
        static const char *const calls[] = { "url-bool", "url-sync", "url-async", "with-app-sync", "with-app-async" };
        NSWorkspace *workspace = [NSWorkspace sharedWorkspace];

        for (int n = 0; n < 3; n++) {
            NSData *contents = n == 0 ? program : n == 1 ? [NSData dataWithBytes: "\x7f" "BAD" length: 4] : nil;

            for (int c = 0; c < 5; c++) {
                const char *name = names[n], *call = calls[c];
                NSString *extension = [NSString stringWithFormat: @"bo%d%d%d", getpid(), n, c];
                NSURL *application = makeApplication(directory, extension, contents);
                NSURL *document = [NSURL fileURLWithPath: [directory stringByAppendingPathComponent:
                        [@"document" stringByAppendingPathExtension: extension]]];
                NSArray *documents = [NSArray arrayWithObject: document];
                NSError *error = nil;
                NSRunningApplication *app;
                dispatch_semaphore_t done = dispatch_semaphore_create(0);
                void (^handler)(NSRunningApplication *, NSError *) = ^(NSRunningApplication *opened, NSError *failure) {
                    show(name, call, opened, failure);
                    dispatch_semaphore_signal(done);
                };

                must([@"text" writeToURL: document atomically: YES encoding: NSUTF8StringEncoding error: NULL], "document");
                // Without this an open would go to no application, or ask the user for one.
                if (c < 3 && !becomesDefault(application, document)) {
                    printf("%-8s %-14s skipped: not the default application\n", name, call);
                    continue;
                }
                switch (c) {
                case 0:
                    printf("%-8s %-14s result=%d\n", name, call, [workspace openURL: document]);
                    fflush(stdout);
                    continue;
                case 1:
                    app = [workspace openURL: document options: NSWorkspaceLaunchDefault
                               configuration: [NSDictionary dictionary] error: &error];
                    show(name, call, app, error);
                    continue;
                case 3:
                    app = [workspace openURLs: documents withApplicationAtURL: application options: NSWorkspaceLaunchDefault
                                configuration: [NSDictionary dictionary] error: &error];
                    show(name, call, app, error);
                    continue;
                case 2:
                    [workspace openURL: document configuration: [NSWorkspaceOpenConfiguration configuration]
                        completionHandler: handler];
                    break;
                case 4:
                    [workspace openURLs: documents withApplicationAtURL: application
                          configuration: [NSWorkspaceOpenConfiguration configuration] completionHandler: handler];
                    break;
                }
                if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC)) != 0)
                    printf("%-8s %-14s no answer in 15 s\n", name, call);
            }
        }
        printf("END\n");
    }
    return 0;
}
