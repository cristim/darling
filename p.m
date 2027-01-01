// Second question: a redo stack across a revert, documents that only take data at a symbolic link, and saves of a
// file with the Locked flag. Public API, our own subclasses. It prints numbers and booleans only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static int writes, failRead;

@interface PDocument : NSDocument
- (void)act:(id)object;
@end

@implementation PDocument
+ (BOOL)autosavesInPlace { return YES; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    writes++;
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)type error:(NSError **)error
{
    if (failRead && error != NULL)
        *error = [NSError errorWithDomain: NSCocoaErrorDomain code: NSFileReadCorruptFileError userInfo: nil];
    return !failRead;
}
- (BOOL)presentError:(NSError *)error { return NO; }
- (void)act:(id)object
{
    [[self undoManager] registerUndoWithTarget: self selector: @selector(act:) object: nil];
}
@end

// Reads only with the old method that takes data.
@interface POldReader : NSDocument
@end

@implementation POldReader
- (BOOL)loadDataRepresentation:(NSData *)data ofType:(NSString *)type { return YES; }
- (NSData *)dataRepresentationOfType:(NSString *)type { return [@"ours" dataUsingEncoding: NSUTF8StringEncoding]; }
@end

static void spin(NSTimeInterval seconds)
{
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: seconds];
    while ([limit timeIntervalSinceNow] > 0)
        [[NSRunLoop currentRunLoop] runMode: NSDefaultRunLoopMode beforeDate: limit];
}

static void redo(const char *result, NSString *path)
{
    PDocument *document = [[[PDocument alloc] init] autorelease];
    NSURL *url = [NSURL fileURLWithPath: path];
    [document saveToURL: url ofType: @"public.plain-text" forSaveOperation: NSSaveOperation error: NULL];
    NSUndoManager *manager = [document undoManager];
    [manager registerUndoWithTarget: document selector: @selector(act:) object: nil];
    spin(0.2);
    [manager undo];
    spin(0.2);
    printf("p: before: canUndo %d, canRedo %d, edited %d\n", [manager canUndo], [manager canRedo],
        [document isDocumentEdited]);
    failRead = strcmp(result, "ok") != 0;
    printf("p: returned %d\n", [document revertToContentsOfURL: url ofType: @"public.plain-text" error: NULL]);
    printf("p: after: canUndo %d, canRedo %d, edited %d\n", [manager canUndo], [manager canRedo],
        [document isDocumentEdited]);
}

static void linked(const char *reader, NSString *folder)
{
    Class kind = strcmp(reader, "old") == 0 ? [POldReader class] : [PDocument class];
    NSString *real = [folder stringByAppendingPathComponent: @"real.txt"];
    NSString *link = [folder stringByAppendingPathComponent: @"link.txt"];
    [@"theirs" writeToFile: real atomically: NO encoding: NSUTF8StringEncoding error: NULL];
    symlink([real fileSystemRepresentation], [link fileSystemRepresentation]);
    NSURL *url = [NSURL fileURLWithPath: link];
    NSError *error = nil;
    int opened = 0, reverted = 0, raised = 0;
    @try {
        opened = [[[kind alloc] initWithContentsOfURL: url ofType: @"public.plain-text" error: &error] autorelease] != nil;
    } @catch (NSException *e) {
        raised = 1;
    }
    printf("p: open at a link: opened %d, raised %d, error %ld\n", opened, raised, (long) [error code]);
    error = nil;
    raised = 0;
    NSDocument *document = [[[kind alloc] init] autorelease];
    [document setFileURL: url];
    @try {
        reverted = [document revertToContentsOfURL: url ofType: @"public.plain-text" error: &error];
    } @catch (NSException *e) {
        raised = 1;
    }
    printf("p: revert at a link: returned %d, raised %d, error %ld\n", reverted, raised, (long) [error code]);
}

// operation save|autosave|saveas
static void locked(const char *operation, NSString *folder)
{
    NSString *path = [folder stringByAppendingPathComponent: @"doc.txt"];
    PDocument *document = [[[PDocument alloc] init] autorelease];
    NSURL *url = [NSURL fileURLWithPath: path];
    NSSaveOperationType kind = NSSaveOperation;
    if (strcmp(operation, "saveas") == 0) {
        kind = NSSaveAsOperation;
    } else {
        [document saveToURL: url ofType: @"public.plain-text" forSaveOperation: NSSaveOperation error: NULL];
        [document updateChangeCount: NSChangeDone];
        if (strcmp(operation, "autosave") == 0)
            kind = NSAutosaveInPlaceOperation;
    }
    [@"theirs" writeToFile: path atomically: NO encoding: NSUTF8StringEncoding error: NULL];
    if (kind != NSSaveAsOperation)
        [document setFileModificationDate: [[[NSFileManager defaultManager] attributesOfItemAtPath: path error: NULL]
            fileModificationDate]];
    printf("p: flag set %d\n", chflags([path fileSystemRepresentation], UF_IMMUTABLE) == 0);
    writes = 0;
    NSError *error = nil;
    BOOL saved = [document saveToURL: url ofType: @"public.plain-text" forSaveOperation: kind error: &error];
    spin(1);
    struct stat info = {0};
    stat([path fileSystemRepresentation], &info);
    NSString *now = [NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL];
    printf("p: saved %d, cocoa %d, code %ld, writes %d, unchanged %d, flag %d\n", saved,
        [[error domain] isEqualToString: NSCocoaErrorDomain], (long) [error code], writes,
        [now isEqualToString: @"theirs"], (info.st_flags & UF_IMMUTABLE) != 0);
    chflags([path fileSystemRepresentation], 0);
}

int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    char name[1024];
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"probe.XXXXXX"] fileSystemRepresentation]);
    if (argc != 3 || mkdtemp(name) == NULL)
        return 1;
    NSString *folder = [NSString stringWithUTF8String: name];
    [NSApplication sharedApplication];
    if (strcmp(argv[1], "redo") == 0)
        redo(argv[2], [folder stringByAppendingPathComponent: @"doc.txt"]);
    else if (strcmp(argv[1], "link") == 0)
        linked(argv[2], folder);
    else if (strcmp(argv[1], "locked") == 0)
        locked(argv[2], folder);
    printf("p: done\n");
    [pool drain];
    return 0;
}
