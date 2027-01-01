// What macOS does when a document that autosaves in place finds its file changed by another program.
// Usage: xq <timer|close|save> <none|older|newer>. Public API only; prints results, errors by domain and code.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static void report(const char* what, NSError* error) {
    NSError* under = [[error userInfo] objectForKey: NSUnderlyingErrorKey];
    printf("q %s: error %s %ld, underlying %s %ld\n", what, error ? [[error domain] UTF8String] : "none",
           (long) [error code], under ? [[under domain] UTF8String] : "none", (long) [under code]);
}

@interface QDocument : NSDocument
@end

@implementation QDocument
+ (BOOL)autosavesInPlace { return YES; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (void)saveToURL:(NSURL *)url ofType:(NSString *)type forSaveOperation:(NSSaveOperationType)operation
    completionHandler:(void (^)(NSError *))handler
{
    printf("q save operation %d\n", (int) operation);
    [super saveToURL: url ofType: type forSaveOperation: operation completionHandler: ^(NSError *error) {
        report("save finished", error);
        handler(error);
    }];
}
- (BOOL)presentError:(NSError *)error
{
    report("presentError", error);
    return NO;
}
- (void)presentError:(NSError *)error modalForWindow:(NSWindow *)window delegate:(id)delegate
    didPresentSelector:(SEL)selector contextInfo:(void *)info
{
    report("presentError on a window", error);
}
@end

static NSString *path;
static volatile int called;

static const char *holds(void)
{
    NSString *text = [NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL];
    return text == nil ? "nothing" : [text isEqualToString: @"ours"] ? "ours"
        : [text isEqualToString: @"theirs"] ? "theirs" : "other";
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    if (argc != 3)
        return 2;
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    [NSApplication sharedApplication];
    char name[1024];
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"conflict.XXXXXX"] fileSystemRepresentation]);
    if (mkdtemp(name) == NULL)
        return 1;
    NSString *folder = [NSString stringWithUTF8String: name];
    path = [[folder stringByAppendingPathComponent: @"doc.txt"] retain];
    QDocument *document = [[QDocument alloc] init];
    [[NSDocumentController sharedDocumentController] addDocument: document];
    NSError *error = nil;
    BOOL first = [document saveToURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text"
                    forSaveOperation: NSSaveOperation error: &error];
    report("first save", error);
    printf("q first save returned %d\n", first);

    if (strcmp(argv[2], "none") != 0) {
        // Another program writes the file and dates it.
        char command[1400];
        snprintf(command, sizeof(command), "printf theirs > '%s' && touch -t %s '%s'", [path fileSystemRepresentation],
            strcmp(argv[2], "older") == 0 ? "200101010000" : "203501010000", [path fileSystemRepresentation]);
        if (system(command) != 0)
            return 1;
    }
    [document updateChangeCount: NSChangeDone];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), ^{
        printf("q still waiting: handler called %d, modal window %d, file: %s\n", called, [NSApp modalWindow] != nil,
            holds());
        _exit(0);
    });

    if (strcmp(argv[1], "save") == 0) {
        [document saveToURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text"
           forSaveOperation: NSAutosaveInPlaceOperation completionHandler: ^(NSError *e) {
            called = 1;
            report("handler", e);
        }];
    } else {
        [document autosaveWithImplicitCancellability: strcmp(argv[1], "timer") == 0 completionHandler: ^(NSError *e) {
            called = 1;
            report("handler", e);
        }];
    }
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: 20];
    while (!called && [limit timeIntervalSinceNow] > 0)
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05]];
    // Anything reported after the handler.
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 2]];

    printf("q handler called %d, file: %s, edited %d, same URL %d, files in the folder %lu, windows %lu\n", called,
        holds(), [document isDocumentEdited], [[[document fileURL] lastPathComponent] isEqualToString: @"doc.txt"],
        (unsigned long) [[[NSFileManager defaultManager] contentsOfDirectoryAtPath: folder error: NULL] count],
        (unsigned long) [[NSApp windows] count]);
    [[NSFileManager defaultManager] removeItemAtPath: folder error: NULL];
    [pool drain];
    return 0;
}
