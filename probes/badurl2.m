// What do NSWorkspace's calls that open a URL with its default application report when the executable of that
// application became unusable AFTER it became the default? Black-box output only; public API only. Follow-up of badurl.m:
// macOS does not make an application the default when its executable is unusable from the start.
// Build: clang -fno-objc-arc -framework AppKit -framework CoreServices badurl2.m -o badurl2
// Takes at most about 5 min and ends with END.
#import <AppKit/AppKit.h>
#import <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static void must(BOOL ok, const char *what) {
    if (!ok) {
        printf("setup failed: %s\n", what);
        exit(2);
    }
}

// An application that owns the file name extension and the URL scheme `extension`. contents nil: no executable file.
static NSURL *makeApplication(NSString *directory, NSString *extension, NSData *contents) {
    NSString *app = [directory stringByAppendingPathComponent: [extension stringByAppendingPathExtension: @"app"]];
    NSString *macos = [app stringByAppendingPathComponent: @"Contents/MacOS"];
    NSString *executable = [macos stringByAppendingPathComponent: @"Probe"];
    NSDictionary *type = [NSDictionary dictionaryWithObjectsAndKeys:
            [NSArray arrayWithObject: [@"org.darlinghq.test.badurl.type." stringByAppendingString: extension]], @"LSItemContentTypes",
            extension, @"CFBundleTypeName",
            @"Viewer", @"CFBundleTypeRole", @"Owner", @"LSHandlerRank", nil];
    NSDictionary *exported = [NSDictionary dictionaryWithObjectsAndKeys:
            [@"org.darlinghq.test.badurl.type." stringByAppendingString: extension], @"UTTypeIdentifier",
            extension, @"UTTypeDescription", [NSArray arrayWithObject: @"public.data"], @"UTTypeConformsTo",
            [NSDictionary dictionaryWithObject: [NSArray arrayWithObject: extension] forKey: @"public.filename-extension"],
            @"UTTypeTagSpecification", nil];
    NSDictionary *scheme = [NSDictionary dictionaryWithObjectsAndKeys: extension, @"CFBundleURLName",
            [NSArray arrayWithObject: extension], @"CFBundleURLSchemes", nil];
    NSDictionary *info = [NSDictionary dictionaryWithObjectsAndKeys:
            [@"org.darlinghq.test.badurl." stringByAppendingString: extension], @"CFBundleIdentifier",
            @"Probe", @"CFBundleExecutable", extension, @"CFBundleName", @"APPL", @"CFBundlePackageType",
            [NSArray arrayWithObject: type], @"CFBundleDocumentTypes",
            [NSArray arrayWithObject: exported], @"UTExportedTypeDeclarations",
            [NSArray arrayWithObject: scheme], @"CFBundleURLTypes", @"YES", @"BadURLCopy", nil];

    must([[NSFileManager defaultManager] createDirectoryAtPath: macos withIntermediateDirectories: YES
                                                    attributes: nil error: NULL], "mkdir");
    must([info writeToFile: [app stringByAppendingPathComponent: @"Contents/Info.plist"] atomically: YES], "Info.plist");
    if (contents != nil) {
        must([contents writeToFile: executable atomically: YES], "executable");
        must(chmod([executable fileSystemRepresentation], 0755) == 0, "chmod");
    }
    return [NSURL fileURLWithPath: app isDirectory: YES];
}

// Whether the application becomes the default one for the URL within 8 s.
static BOOL becomesDefault(NSURL *application, NSURL *url) {
    NSURL *found = nil;
    OSStatus status = LSRegisterURL((CFURLRef) application, true);
    for (int i = 0; i < 80; i++) {
        found = [[NSWorkspace sharedWorkspace] URLForApplicationToOpenURL: url];
        if ([[found lastPathComponent] isEqualToString: [application lastPathComponent]])
            return YES;
        usleep(100 * 1000);
    }
    printf("not the default: register=%d, default is %s\n", (int) status, found ? [[found lastPathComponent] UTF8String] : "none");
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
        if ([[NSBundle mainBundle] objectForInfoDictionaryKey: @"BadURLCopy"] != nil)
            return 0;

        NSString *directory = [NSHomeDirectory() stringByAppendingPathComponent: [NSString stringWithFormat: @"badurl-%d", getpid()]];
        NSData *program = [NSData dataWithContentsOfFile: [[NSBundle mainBundle] executablePath]];
        must(program != nil, "read this program");
        static const char *const names[] = { "works", "garbage", "missing" };
        static const char *const calls[] = { "bool", "sync", "async" };
        NSWorkspace *workspace = [NSWorkspace sharedWorkspace];

        for (int i = 0; i < 18; i++) {
            int n = i % 9 / 3, c = i % 3;
            BOOL file = i < 9;
            char label[32];
            snprintf(label, sizeof(label), "%s-%s", file ? "file" : "scheme", calls[c]);
            const char *name = names[n], *call = strdup(label);
            NSString *extension = [NSString stringWithFormat: @"bu%dx%d", getpid(), i];
            NSURL *application = makeApplication(directory, extension, program);
            NSString *path = [directory stringByAppendingPathComponent: [@"document" stringByAppendingPathExtension: extension]];
            NSURL *url = file ? [NSURL fileURLWithPath: path] : [NSURL URLWithString: [extension stringByAppendingString: @"://test"]];

            must([@"text" writeToFile: path atomically: YES encoding: NSUTF8StringEncoding error: NULL], "document");
            // Without this an open would go to no application, or ask the user for one.
            if (!becomesDefault(application, url)) {
                printf("%-8s %-14s skipped\n", name, call);
                continue;
            }
            if (n != 0) {
                NSString *executable = [[application path] stringByAppendingPathComponent: @"Contents/MacOS/Probe"];
                must([[NSFileManager defaultManager] removeItemAtPath: executable error: NULL], "remove the executable");
                if (n == 1) {
                    must([[NSData dataWithBytes: "\x7f" "BAD" length: 4] writeToFile: executable atomically: YES], "garbage");
                    must(chmod([executable fileSystemRepresentation], 0755) == 0, "chmod");
                }
                NSURL *now = [workspace URLForApplicationToOpenURL: url];
                printf("%-8s %-14s default after breaking it: %s\n", name, call,
                       now == nil ? "none" : [[now lastPathComponent] isEqualToString: [application lastPathComponent]] ? "the same" : "another");
                // Another application would open the URL, or macOS would ask the user.
                if (now != nil && ![[now lastPathComponent] isEqualToString: [application lastPathComponent]])
                    continue;
            }
            if (c == 0) {
                printf("%-8s %-14s result=%d\n", name, call, [workspace openURL: url]);
                fflush(stdout);
            } else if (c == 1) {
                NSError *error = nil;
                NSRunningApplication *app = [workspace openURL: url options: NSWorkspaceLaunchDefault
                                                 configuration: [NSDictionary dictionary] error: &error];
                show(name, call, app, error);
            } else {
                dispatch_semaphore_t done = dispatch_semaphore_create(0);
                [workspace openURL: url configuration: [NSWorkspaceOpenConfiguration configuration]
                    completionHandler: ^(NSRunningApplication *opened, NSError *failure) {
                    show(name, call, opened, failure);
                    dispatch_semaphore_signal(done);
                }];
                if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC)) != 0)
                    printf("%-8s %-14s no answer in 15 s\n", name, call);
            }
        }
        [[NSFileManager defaultManager] removeItemAtPath: directory error: NULL];
        printf("END\n");
    }
    return 0;
}
