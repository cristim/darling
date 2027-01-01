// A question: what does a revert of an NSDocument do to its undo stack on macOS? Public API, our own
// subclass. It prints numbers and booleans only.
#import <Cocoa/Cocoa.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int asked, undone, setManagerCalls;
static int failRead, cancelRead, registerInRead;

@interface PDocument : NSDocument
- (void)act:(id)object;
@end

@implementation PDocument
+ (BOOL)autosavesInPlace { return NO; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)type error:(NSError **)error
{
    if (registerInRead)
        [[self undoManager] registerUndoWithTarget: self selector: @selector(act:) object: nil];
    if (failRead && error != NULL)
        *error = [NSError errorWithDomain: NSCocoaErrorDomain
            code: cancelRead ? NSUserCancelledError : NSFileReadCorruptFileError userInfo: nil];
    return !failRead;
}
- (void)setUndoManager:(NSUndoManager *)manager
{
    setManagerCalls++;
    [super setUndoManager: manager];
}
- (BOOL)presentError:(NSError *)error { return NO; }
- (void)act:(id)object { undone++; }
@end

static NSModalResponse alertRun(id self, SEL _cmd)
{
    asked++;
    return NSAlertFirstButtonReturn;
}

static void alertSheet(id self, SEL _cmd, id window, void (^handler)(NSModalResponse))
{
    asked++;
    if (handler != nil)
        handler(NSAlertFirstButtonReturn);
}

static void spin(NSTimeInterval seconds)
{
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: seconds];
    while ([limit timeIntervalSinceNow] > 0)
        [[NSRunLoop currentRunLoop] runMode: NSDefaultRunLoopMode beforeDate: limit];
}

static void state(PDocument *document, NSUndoManager *manager, const char *when)
{
    // Read before canRedo, which posts a checkpoint.
    long level = (long) [manager groupingLevel];
    printf("p: %s: level %ld, canUndo %d, canRedo %d, edited %d, same manager %d\n", when, level,
        [manager canUndo], [manager canRedo], [document isDocumentEdited], [document undoManager] == manager);
}

// manager default|own; result ok|fail|cancel; how url|saved; stack open|closed|redo|during|groups
static void reverting(const char *who, const char *result, const char *how, const char *stack, NSString *path)
{
    PDocument *document = [[[PDocument alloc] init] autorelease];
    NSURL *url = [NSURL fileURLWithPath: path];
    printf("p: saved %d\n", [document saveToURL: url ofType: @"public.plain-text" forSaveOperation: NSSaveOperation
        error: NULL]);
    if (strcmp(who, "own") == 0)
        [document setUndoManager: [[[NSUndoManager alloc] init] autorelease]];
    NSUndoManager *manager = [document undoManager];
    spin(0.2);
    printf("p: fresh: level %ld, groupsByEvent %d\n", (long) [manager groupingLevel], [manager groupsByEvent]);
    if (strcmp(stack, "groups") == 0) {
        [manager beginUndoGrouping];
        [manager registerUndoWithTarget: document selector: @selector(act:) object: nil];
        [manager beginUndoGrouping];
        [manager registerUndoWithTarget: document selector: @selector(act:) object: nil];
    } else if (strcmp(stack, "during") != 0) {
        [manager registerUndoWithTarget: document selector: @selector(act:) object: nil];
    }
    if (strcmp(stack, "closed") == 0 || strcmp(stack, "redo") == 0)
        spin(0.2);
    if (strcmp(stack, "redo") == 0) {
        [manager undo];
        spin(0.2);
    }
    state(document, manager, "before");

    failRead = strcmp(result, "ok") != 0;
    cancelRead = strcmp(result, "cancel") == 0;
    registerInRead = strcmp(stack, "during") == 0;
    asked = undone = setManagerCalls = 0;
    if (strcmp(how, "saved") == 0) {
        [document revertDocumentToSaved: nil];
    } else {
        NSError *error = nil;
        printf("p: returned %d\n", [document revertToContentsOfURL: url ofType: @"public.plain-text" error: &error]);
    }
    registerInRead = 0;
    printf("p: asked %d, setUndoManager calls %d\n", asked, setManagerCalls);
    state(document, manager, "after");
    spin(0.2);
    state(document, manager, "later");
    if ([manager canUndo]) {
        [manager undo];
        spin(0.2);
        printf("p: undo ran actions %d\n", undone);
        state(document, manager, "after undo");
    }
}

// A document whose undo manager was never asked for.
static void untouched(const char *result, NSString *path)
{
    PDocument *document = [[[PDocument alloc] init] autorelease];
    NSURL *url = [NSURL fileURLWithPath: path];
    [@"ours" writeToFile: path atomically: NO encoding: NSUTF8StringEncoding error: NULL];
    failRead = strcmp(result, "ok") != 0;
    setManagerCalls = 0;
    printf("p: returned %d\n", [document revertToContentsOfURL: url ofType: @"public.plain-text" error: NULL]);
    printf("p: hasUndoManager %d, setUndoManager calls %d\n", [document hasUndoManager], setManagerCalls);
}

// NSUndoManager alone: removeAllActions with groups open.
static void manager(int byEvent, int depth)
{
    PDocument *target = [[[PDocument alloc] init] autorelease];
    NSUndoManager *um = [[[NSUndoManager alloc] init] autorelease];
    [um setGroupsByEvent: byEvent];
    for (int i = 0; i < depth; i++) {
        [um beginUndoGrouping];
        [um registerUndoWithTarget: target selector: @selector(act:) object: nil];
    }
    long before = (long) [um groupingLevel];
    [um disableUndoRegistration];
    [um removeAllActions];
    printf("p: level %ld then %ld, canUndo %d, registration %d\n", before, (long) [um groupingLevel], [um canUndo],
        [um isUndoRegistrationEnabled]);
    int raised = 0;
    @try {
        for (int i = 0; i < depth; i++)
            [um endUndoGrouping];
    } @catch (NSException *e) {
        raised = 1;
    }
    printf("p: ends raised %d, canUndo %d, level %ld\n", raised, [um canUndo], (long) [um groupingLevel]);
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
    NSString *path = [[NSString stringWithUTF8String: name] stringByAppendingPathComponent: @"doc.txt"];
    [NSApplication sharedApplication];
    method_setImplementation(class_getInstanceMethod([NSAlert class], @selector(runModal)), (IMP) alertRun);
    method_setImplementation(class_getInstanceMethod([NSAlert class],
        @selector(beginSheetModalForWindow:completionHandler:)), (IMP) alertSheet);
    if (strcmp(argv[1], "revert") == 0 && argc == 6)
        reverting(argv[2], argv[3], argv[4], argv[5], path);
    else if (strcmp(argv[1], "untouched") == 0 && argc == 3)
        untouched(argv[2], path);
    else if (strcmp(argv[1], "manager") == 0 && argc == 4)
        manager(atoi(argv[2]), atoi(argv[3]));
    printf("p: done\n");
    [pool drain];
    return 0;
}
