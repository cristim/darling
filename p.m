// A question: what does macOS do when a document is saved over something that is not its own file, through a symbolic
// link, into an unwritable folder, or with no attributes to set? argv[1] picks the case, argv[2] and argv[3] the
// details. It prints results, yes or no, modes and error codes only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static NSString *folder;
static int writes;
static int sawOriginal;
static NSString *originalPath;

@interface PDocument : NSDocument {
@public
    BOOL package;
    BOOL noAttributes;
}
@end

@implementation PDocument
+ (BOOL)autosavesInPlace { return YES; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (NSFileWrapper *)fileWrapperOfType:(NSString *)type error:(NSError **)error
{
    if (!package)
        return [super fileWrapperOfType: type error: error];
    NSFileWrapper *wrapper = [[[NSFileWrapper alloc] initDirectoryWithFileWrappers: [NSDictionary dictionary]]
        autorelease];
    [wrapper addRegularFileWithContents: [@"ours" dataUsingEncoding: NSUTF8StringEncoding] preferredFilename: @"ours"];
    return wrapper;
}
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)type error:(NSError **)error { return YES; }
- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)type forSaveOperation:(NSSaveOperationType)operation
    originalContentsURL:(NSURL *)original error:(NSError **)error
{
    writes++;
    sawOriginal = original != nil;
    originalPath = [[original path] copy];
    return [super writeToURL: url ofType: type forSaveOperation: operation originalContentsURL: original error: error];
}
- (NSDictionary *)fileAttributesToWriteToURL:(NSURL *)url ofType:(NSString *)type
    forSaveOperation:(NSSaveOperationType)operation originalContentsURL:(NSURL *)original error:(NSError **)error
{
    if (noAttributes)
        return nil;
    return [super fileAttributesToWriteToURL: url ofType: type forSaveOperation: operation originalContentsURL: original
        error: error];
}
- (BOOL)presentError:(NSError *)error { return NO; }
@end

static void put(NSString *path, NSString *text)
{
    [text writeToFile: path atomically: NO encoding: NSUTF8StringEncoding error: NULL];
}

static int holds(NSString *path, NSString *text)
{
    return [[NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL] isEqualToString: text];
}

static void makeFolder(NSString *path)
{
    mkdir([path fileSystemRepresentation], 0755);
}

static void save(PDocument *document, NSString *path, NSString *type, NSSaveOperationType operation)
{
    writes = 0;
    NSError *error = nil;
    BOOL saved = [document saveToURL: [NSURL fileURLWithPath: path] ofType: type forSaveOperation: operation
        error: &error];
    NSError *under = [[error userInfo] objectForKey: NSUnderlyingErrorKey];
    printf("p: saved %d, writer calls %d, error %s %ld, under %s %ld\n", saved, writes,
        error == nil ? "none" : [[error domain] UTF8String], (long) [error code],
        under == nil ? "none" : [[under domain] UTF8String], (long) [under code]);
}

// What is at path, without printing any name that is not ours.
static void after(NSString *path)
{
    struct stat info;
    if (lstat([path fileSystemRepresentation], &info) != 0) {
        printf("p: after: nothing there\n");
        return;
    }
    const char *kind = S_ISLNK(info.st_mode) ? "link" : S_ISDIR(info.st_mode) ? "directory" : "file";
    NSString *theirs = S_ISDIR(info.st_mode) ? [path stringByAppendingPathComponent: @"theirs"] : path;
    NSString *ours = S_ISDIR(info.st_mode) ? [path stringByAppendingPathComponent: @"ours"] : path;
    printf("p: after: %s, mode %o, theirs still %d, ours %d\n", kind, info.st_mode & 07777,
        holds(theirs, @"theirs"), holds(ours, @"ours"));
}

static void listing(NSString *path)
{
    printf("p: entries in the case's folder: %lu\n",
        (unsigned long) [[[NSFileManager defaultManager] contentsOfDirectoryAtPath: path error: NULL] count]);
}

// over saveas|saveto rofile|folder|package file|package
static void over(const char *how, const char *what, const char *writer)
{
    PDocument *document = [[[PDocument alloc] init] autorelease];
    document->package = strcmp(writer, "package") == 0;
    NSString *type = document->package ? @"com.apple.rtfd" : @"public.plain-text";
    NSString *extension = document->package ? @"rtfd" : @"txt";
    save(document, [folder stringByAppendingPathComponent: [@"own." stringByAppendingString: extension]], type,
        NSSaveOperation);
    [document updateChangeCount: NSChangeDone];

    NSString *target;
    if (strcmp(what, "rofile") == 0) {
        target = [folder stringByAppendingPathComponent: [@"target." stringByAppendingString: extension]];
        put(target, @"theirs");
        chmod([target fileSystemRepresentation], 0444);
    } else {
        NSString *name = strcmp(what, "package") == 0 ? @"target.rtfd" : @"target";
        target = [folder stringByAppendingPathComponent: name];
        makeFolder(target);
        put([target stringByAppendingPathComponent: @"theirs"], @"theirs");
    }
    save(document, target, type, strcmp(how, "saveas") == 0 ? NSSaveAsOperation : NSSaveToOperation);
    after(target);
    listing(folder);
    printf("p: edited %d\n", [document isDocumentEdited]);
}

static void throughLink(void)
{
    NSString *real = [folder stringByAppendingPathComponent: @"real.txt"];
    NSString *link = [folder stringByAppendingPathComponent: @"link.txt"];
    put(real, @"theirs");
    symlink("real.txt", [link fileSystemRepresentation]);
    NSError *error = nil;
    PDocument *document = [[[PDocument alloc] initWithContentsOfURL: [NSURL fileURLWithPath: link]
        ofType: @"public.plain-text" error: &error] autorelease];
    printf("p: opened %d, fileURL is the link %d, is the target %d\n", document != nil,
        [[[document fileURL] path] isEqualToString: link], [[[document fileURL] path] isEqualToString: real]);
    [document updateChangeCount: NSChangeDone];
    save(document, [[document fileURL] path], @"public.plain-text", NSSaveOperation);
    printf("p: original given %d, equals fileURL %d, equals the link %d, equals the target %d\n", sawOriginal,
        [originalPath isEqualToString: [[document fileURL] path]], [originalPath isEqualToString: link],
        [originalPath isEqualToString: real]);
    after(link);
    after(real);
}

// locked save|autosave|saveas: a folder without write permission.
static void locked(const char *how)
{
    NSString *inner = [folder stringByAppendingPathComponent: @"inner"];
    makeFolder(inner);
    PDocument *document = [[[PDocument alloc] init] autorelease];
    NSString *path = [inner stringByAppendingPathComponent: @"doc.txt"];
    save(document, path, @"public.plain-text", NSSaveOperation);
    put(path, @"theirs");
    [document setFileModificationDate: [[[NSFileManager defaultManager] attributesOfItemAtPath: path error: NULL]
        fileModificationDate]];
    [document updateChangeCount: NSChangeDone];
    chmod([inner fileSystemRepresentation], 0555);
    NSSaveOperationType operation = NSSaveOperation;
    if (strcmp(how, "autosave") == 0)
        operation = NSAutosaveInPlaceOperation;
    if (strcmp(how, "saveas") == 0) {
        operation = NSSaveAsOperation;
        path = [inner stringByAppendingPathComponent: @"new.txt"];
    }
    save(document, path, @"public.plain-text", operation);
    after(path);
    listing(inner);
    chmod([inner fileSystemRepresentation], 0755);
}

static void noAttributes(void)
{
    PDocument *document = [[[PDocument alloc] init] autorelease];
    NSString *path = [folder stringByAppendingPathComponent: @"doc.txt"];
    save(document, path, @"public.plain-text", NSSaveOperation);
    put(path, @"theirs");
    [document setFileModificationDate: [[[NSFileManager defaultManager] attributesOfItemAtPath: path error: NULL]
        fileModificationDate]];
    [document updateChangeCount: NSChangeDone];
    document->noAttributes = YES;
    save(document, path, @"public.plain-text", NSSaveOperation);
    after(path);
}

int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    char name[1024], real[1024];
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"probe.XXXXXX"] fileSystemRepresentation]);
    if (argc < 2 || mkdtemp(name) == NULL || realpath(name, real) == NULL)
        return 1;
    folder = [NSString stringWithUTF8String: real];
    printf("p: root %d\n", geteuid() == 0);
    if (strcmp(argv[1], "over") == 0 && argc == 5)
        over(argv[2], argv[3], argv[4]);
    else if (strcmp(argv[1], "link") == 0)
        throughLink();
    else if (strcmp(argv[1], "locked") == 0 && argc == 3)
        locked(argv[2]);
    else if (strcmp(argv[1], "attributes") == 0)
        noAttributes();
    printf("p: done\n");
    [pool drain];
    return 0;
}
