// A question: what does macOS do on closing a document whose only changes are discardable, and does
// revertToContentsOfURL call an override of the old revert method? argv[1] picks the case. It prints yes or no,
// counts and codes only.
#import <Cocoa/Cocoa.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int asked;
static int writes;
static int oldReverts;

@interface PDocument : NSDocument {
@public
    int decided;
    int shouldClose;
}
@end

@implementation PDocument
+ (BOOL)autosavesInPlace { return YES; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    writes++;
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)type error:(NSError **)error { return YES; }
- (BOOL)presentError:(NSError *)error { return NO; }
- (void)document:(NSDocument *)document shouldClose:(BOOL)flag contextInfo:(void *)info
{
    decided++;
    shouldClose = flag;
}
@end

@interface PManualDocument : PDocument
@end

@implementation PManualDocument
+ (BOOL)autosavesInPlace { return NO; }
@end

@interface POldDocument : PDocument
@end

@implementation POldDocument
- (BOOL)revertToSavedFromFile:(NSString *)path ofType:(NSString *)type
{
    oldReverts++;
    return YES;
}
@end

// Any question is counted and answered with the second button, or by stopping the session.
static NSModalResponse alertRun(id self, SEL _cmd)
{
    asked++;
    return NSAlertSecondButtonReturn;
}

static void alertSheet(id self, SEL _cmd, id window, void (^handler)(NSModalResponse))
{
    asked++;
    if (handler != nil)
        handler(NSAlertSecondButtonReturn);
}

static NSModalResponse modalRun(id self, SEL _cmd, id window)
{
    asked++;
    return NSModalResponseAbort;
}

static void standIns(void)
{
    method_setImplementation(class_getInstanceMethod([NSAlert class], @selector(runModal)), (IMP) alertRun);
    method_setImplementation(class_getInstanceMethod([NSAlert class],
        @selector(beginSheetModalForWindow:completionHandler:)), (IMP) alertSheet);
    method_setImplementation(class_getInstanceMethod([NSApplication class], @selector(runModalForWindow:)),
        (IMP) modalRun);
}

static void spin(NSTimeInterval seconds)
{
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: seconds];
    while ([limit timeIntervalSinceNow] > 0)
        [[NSRunLoop currentRunLoop] runMode: NSDefaultRunLoopMode beforeDate: limit];
}

static void state(PDocument *document, NSString *path, const char *when)
{
    NSString *now = [NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL];
    printf("p: %s: edited %d, unautosaved %d, writes %d, asked %d, file %s\n", when, [document isDocumentEdited],
        [document hasUnautosavedChanges], writes, asked,
        now == nil ? "none" : [now isEqualToString: @"ours"] ? "ours" : "theirs");
}

// kind inplace|manual; file saved|untitled|locked; change discardable|done|undone
static void closing(const char *kind, const char *file, const char *change, NSString *folder)
{
    Class class = strcmp(kind, "manual") == 0 ? [PManualDocument class] : [PDocument class];
    PDocument *document = [[[class alloc] init] autorelease];
    NSString *path = [folder stringByAppendingPathComponent: @"doc.txt"];
    if (strcmp(file, "untitled") != 0) {
        NSError *error = nil;
        [document saveToURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text"
            forSaveOperation: NSSaveOperation error: &error];
        [@"theirs" writeToFile: path atomically: NO encoding: NSUTF8StringEncoding error: NULL];
        [document setFileModificationDate: [[[NSFileManager defaultManager] attributesOfItemAtPath: path error: NULL]
            fileModificationDate]];
        if (strcmp(file, "locked") == 0)
            chmod([path fileSystemRepresentation], 0444);
    }
    writes = asked = 0;
    [document updateChangeCount: NSChangeDone | NSChangeDiscardable];
    if (strcmp(change, "done") == 0)
        [document updateChangeCount: NSChangeDone];
    if (strcmp(change, "undone") == 0)
        [document updateChangeCount: NSChangeUndone | NSChangeDiscardable];
    state(document, path, "changed");
    [document canCloseDocumentWithDelegate: document
                       shouldCloseSelector: @selector(document:shouldClose:contextInfo:) contextInfo: NULL];
    spin(5);
    printf("p: close: decided %d, may close %d\n", document->decided, document->shouldClose);
    state(document, path, "after close");
}

// An autosave that is asked for, with only discardable changes.
static void autosaving(const char *kind, NSString *folder)
{
    Class class = strcmp(kind, "manual") == 0 ? [PManualDocument class] : [PDocument class];
    PDocument *document = [[[class alloc] init] autorelease];
    NSString *path = [folder stringByAppendingPathComponent: @"doc.txt"];
    [document saveToURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text" forSaveOperation: NSSaveOperation
        error: NULL];
    writes = asked = 0;
    [document updateChangeCount: NSChangeDone | NSChangeDiscardable];
    __block int called = 0;
    [document autosaveWithImplicitCancellability: NO completionHandler: ^(NSError *error) {
        called++;
        printf("p: autosave: error %s %ld\n", error == nil ? "none" : [[error domain] UTF8String],
            (long) [error code]);
    }];
    spin(5);
    printf("p: autosave: called %d\n", called);
    state(document, path, "after autosave");
}

static void reverting(NSString *folder)
{
    POldDocument *document = [[[POldDocument alloc] init] autorelease];
    NSString *path = [folder stringByAppendingPathComponent: @"doc.txt"];
    [document saveToURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text" forSaveOperation: NSSaveOperation
        error: NULL];
    BOOL done = [document revertToContentsOfURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text"
        error: NULL];
    printf("p: revert: returned %d, old method calls %d\n", done, oldReverts);
}

int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    char name[1024];
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"probe.XXXXXX"] fileSystemRepresentation]);
    if (argc < 2 || mkdtemp(name) == NULL)
        return 1;
    NSString *folder = [NSString stringWithUTF8String: name];
    [NSApplication sharedApplication];
    standIns();
    if (strcmp(argv[1], "close") == 0 && argc == 5)
        closing(argv[2], argv[3], argv[4], folder);
    else if (strcmp(argv[1], "autosave") == 0 && argc == 3)
        autosaving(argv[2], folder);
    else if (strcmp(argv[1], "revert") == 0)
        reverting(folder);
    printf("p: done\n");
    [pool drain];
    return 0;
}
