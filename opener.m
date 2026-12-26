// Black-box probe: calls the messages that macOS Preview sends to a QLSeamlessDocumentOpener (seen in the log of Darling's
// own stubs) and prints the class and value that displayState returns. Nothing is looked up about the class but its name.
// Build: clang -fobjc-exceptions -framework Foundation -framework Quartz opener.m   (no ARC: return types are not known)
#import <Foundation/Foundation.h>
#import <objc/message.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static id opener;
static void plain(NSString *name) { ((void (*)(id, SEL))objc_msgSend)(opener, NSSelectorFromString(name)); }
static void adjust(BOOL flag) {
    ((void (*)(id, SEL, BOOL))objc_msgSend)(opener, NSSelectorFromString(@"setAutomaticallyAdjustWindowPosition:"), flag);
}
static void state(const char *when) {
    uintptr_t raw = ((uintptr_t (*)(id, SEL))objc_msgSend)(opener, NSSelectorFromString(@"displayState"));
    if (raw < 65536) { // nil, or a number
        printf("%s: %s%lu\n", when, raw ? "number " : "nil or ", (unsigned long)raw);
        return;
    }
    printf("%s: not nil\n", when); // stays if what follows crashes, as it does when this is not an object
    id value = (id)raw;
    NSString *text = [[[value description] componentsSeparatedByCharactersInSet: [NSCharacterSet newlineCharacterSet]] componentsJoinedByString: @" "];
    printf("%s: class %s value %.600s\n", when, [NSStringFromClass([value class]) UTF8String], [text UTF8String]);
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(10);
    @autoreleasepool {
        const char *part = argc > 1 ? argv[1] : "";
        NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent: @"probe.txt"];
        [@"probe" writeToFile: path atomically: YES encoding: NSUTF8StringEncoding error: NULL];
        @try {
            Class cls = NSClassFromString(@"QLSeamlessDocumentOpener");
            opener = [((id (*)(id, SEL, id))objc_msgSend)(cls, NSSelectorFromString(@"seamlessDocumentOpenerForURL:"), [NSURL fileURLWithPath: path]) retain];
            printf("opener: %s\n", opener ? "made" : "nil");
            if (!opener)
                return 0;
            if (!strcmp(part, "sequence")) { // the order in which Preview sends them
                state("fresh");
                plain(@"beginDocumentOpening"); state("after beginDocumentOpening");
                plain(@"beginDocumentLoading"); state("after beginDocumentLoading");
                plain(@"endDocumentOpening"); state("after endDocumentOpening");
                adjust(NO); state("after setAutomaticallyAdjustWindowPosition: NO");
                adjust(YES); state("after setAutomaticallyAdjustWindowPosition: YES");
            } else if (!strcmp(part, "end")) {
                plain(@"endDocumentOpening"); state("after an end without a begin");
            } else if (!strcmp(part, "twice")) {
                plain(@"beginDocumentOpening"); plain(@"beginDocumentOpening"); state("after two begins");
                plain(@"endDocumentOpening"); state("after one end");
            }
            printf("done %s\n", part);
        } @catch (NSException *exception) {
            printf("raised %s\n", [[exception name] UTF8String]);
        }
    }
    return 0;
}
