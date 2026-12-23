// Which framework layouts let NSBundle find default.metallib, and does +bundleForClass: name the right framework?
// Build: clang -fno-objc-arc -framework Foundation bundlelookup.m -o bundlelookup
// Usage: bundlelookup [framework-binary class-name]
// Without arguments: synthetic layouts only. With them: also loads that framework and looks up its class.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static NSFileManager *files;

static void must(BOOL ok, const char *what) {
    if (!ok) {
        printf("setup failed: %s\n", what);
        exit(2);
    }
}

static void makeDirectory(NSString *path) {
    must([files createDirectoryAtPath: path withIntermediateDirectories: YES attributes: nil error: NULL], "mkdir");
}

static void makeLink(NSString *path, NSString *destination) {
    must([files createSymbolicLinkAtPath: path withDestinationPath: destination error: NULL], "symlink");
}

static void fillResources(NSString *resources, NSString *name) {
    makeDirectory(resources);
    NSDictionary *info = [NSDictionary dictionaryWithObjectsAndKeys:
            [@"org.darlinghq.test.bundlelookup." stringByAppendingString: name], @"CFBundleIdentifier",
            @"FMWK", @"CFBundlePackageType", nil];
    must([info writeToFile: [resources stringByAppendingPathComponent: @"Info.plist"] atomically: YES], "Info.plist");
    must([[NSData dataWithBytes: "MTLB" length: 4]
            writeToFile: [resources stringByAppendingPathComponent: @"default.metallib"] atomically: YES], "metallib");
}

static void show(const char *label, NSBundle *bundle) {
    NSURL *url = [bundle URLForResource: @"default" withExtension: @"metallib"];
    printf("%-22s bundle=%s identifier=%s metallib=%s\n", label, bundle ? "yes" : "nil",
           [bundle bundleIdentifier] ? "yes" : "nil", url ? "FOUND" : "missing");
}

int main(int argc, char **argv) {
    @autoreleasepool {
        files = [NSFileManager defaultManager];
        char template[] = "/tmp/bundlelookup-XXXXXX";
        must(mkdtemp(template) != NULL, "mkdtemp");
        NSString *root = [NSString stringWithUTF8String: template];

        // The normal layout: Versions/A, Versions/Current -> A, Resources -> Versions/Current/Resources.
        NSString *normal = [root stringByAppendingPathComponent: @"Normal.framework"];
        fillResources([normal stringByAppendingPathComponent: @"Versions/A/Resources"], @"Normal");
        makeLink([normal stringByAppendingPathComponent: @"Versions/Current"], @"A");
        makeLink([normal stringByAppendingPathComponent: @"Resources"], @"Versions/Current/Resources");
        show("normal", [NSBundle bundleWithPath: normal]);

        // Every link lost, as after a copy that skips symbolic links.
        NSString *bare = [root stringByAppendingPathComponent: @"NoLinks.framework"];
        fillResources([bare stringByAppendingPathComponent: @"Versions/A/Resources"], @"NoLinks");
        show("no links", [NSBundle bundleWithPath: bare]);
        show("no links, Versions/A", [NSBundle bundleWithPath: [bare stringByAppendingPathComponent: @"Versions/A"]]);

        // Links turned into small text files, as some archive tools do.
        NSString *text = [root stringByAppendingPathComponent: @"TextLinks.framework"];
        fillResources([text stringByAppendingPathComponent: @"Versions/A/Resources"], @"TextLinks");
        must([@"A" writeToFile: [text stringByAppendingPathComponent: @"Versions/Current"] atomically: YES
                      encoding: NSUTF8StringEncoding error: NULL], "text link");
        must([@"Versions/Current/Resources" writeToFile: [text stringByAppendingPathComponent: @"Resources"]
                                             atomically: YES encoding: NSUTF8StringEncoding error: NULL], "text link");
        show("links as text files", [NSBundle bundleWithPath: text]);

        // Links replaced by copies of what they name, as cp -RL does.
        NSString *copied = [root stringByAppendingPathComponent: @"Copied.framework"];
        fillResources([copied stringByAppendingPathComponent: @"Versions/A/Resources"], @"Copied");
        fillResources([copied stringByAppendingPathComponent: @"Resources"], @"Copied");
        show("links as copies", [NSBundle bundleWithPath: copied]);

        if (argc == 3) {
            if (dlopen(argv[1], RTLD_NOW | RTLD_LOCAL) == NULL) {
                printf("real framework: dlopen failed: %s\n", dlerror());
            } else {
                Class class = NSClassFromString([NSString stringWithUTF8String: argv[2]]);
                NSBundle *bundle = class ? [NSBundle bundleForClass: class] : nil;
                printf("real framework: class=%s bundle name=%s\n", class ? "yes" : "nil",
                       bundle ? [[[bundle bundlePath] lastPathComponent] UTF8String] : "nil");
                show("real framework", bundle);
            }
        }
        printf("END\n");
    }
    return 0;
}
