// A question: what does macOS do when a document whose file is read-only (0444) is saved or autosaved in place?
// argv[1] picks the application's writer, argv[2] the operation. It prints results, modes and error codes only.
#import <Cocoa/Cocoa.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static const char *writer;
static NSString *path;
static int writes;
static int givenDocumentPath;

static BOOL inPlace(NSURL *url, NSError **error)
{
    writes++;
    givenDocumentPath = [[url path] isEqualToString: path];
    FILE *file = fopen([[url path] fileSystemRepresentation], "w");
    if (file == NULL) {
        if (error != NULL)
            *error = [NSError errorWithDomain: NSPOSIXErrorDomain code: errno userInfo: nil];
        return NO;
    }
    fputs("ours", file);
    fclose(file);
    return YES;
}

@interface RODocument : NSDocument
@end

@implementation RODocument
+ (BOOL)autosavesInPlace { return YES; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (BOOL)readFromData:(NSData *)data ofType:(NSString *)type error:(NSError **)error { return YES; }
- (BOOL)presentError:(NSError *)error { return NO; }
@end

// An atomic writer of its own.
@interface ROAtomic : RODocument
@end

@implementation ROAtomic
- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)type error:(NSError **)error
{
    writes++;
    givenDocumentPath = [[url path] isEqualToString: path];
    return [[@"ours" dataUsingEncoding: NSUTF8StringEncoding] writeToURL: url options: NSDataWritingAtomic
                                                                   error: error];
}
@end

// A writer that opens the path it is given and writes there.
@interface ROInPlace : RODocument
@end

@implementation ROInPlace
- (BOOL)writeToURL:(NSURL *)url ofType:(NSString *)type error:(NSError **)error { return inPlace(url, error); }
@end

// One that takes over the whole safe write, and so writes into the document's own file.
@interface ROOwnSafeWrite : RODocument
@end

@implementation ROOwnSafeWrite
- (BOOL)writeSafelyToURL:(NSURL *)url ofType:(NSString *)type forSaveOperation:(NSSaveOperationType)operation
    error:(NSError **)error
{
    return inPlace(url, error);
}
@end

static void report(const char *operation, BOOL returned, NSError *error, NSDocument *document)
{
    NSError *cause = [[error userInfo] objectForKey: NSUnderlyingErrorKey];
    struct stat info;
    int found = stat([path fileSystemRepresentation], &info) == 0;
    NSString *content = [NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL];
    printf("ro: %s %s: returned %d, error %s %ld, cause %s %ld, mode %o, file ours %d, old %d, edited %d, "
        "writer calls %d, given the document's path %d\n",
        writer, operation, returned, error == nil ? "none" : [[error domain] UTF8String], (long) [error code],
        cause == nil ? "none" : [[cause domain] UTF8String], (long) [cause code],
        found ? (int) (info.st_mode & 07777) : -1, [content isEqualToString: @"ours"],
        [content isEqualToString: @"old"], [document isDocumentEdited], writes, givenDocumentPath);
}

int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    if (argc < 3)
        return 1;
    writer = argv[1];
    BOOL autosave = strcmp(argv[2], "autosave") == 0;
    Class kind = strcmp(writer, "atomic") == 0 ? [ROAtomic class]
        : strcmp(writer, "inplace") == 0 ? [ROInPlace class]
        : strcmp(writer, "ownsafewrite") == 0 ? [ROOwnSafeWrite class] : [RODocument class];
    char name[1024];
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"readonly.XXXXXX"] fileSystemRepresentation]);
    if (mkdtemp(name) == NULL)
        return 1;
    NSString *folder = [NSString stringWithUTF8String: name];
    path = [folder stringByAppendingPathComponent: @"locked.txt"];
    [@"old" writeToFile: path atomically: NO encoding: NSUTF8StringEncoding error: NULL];
    chmod([path fileSystemRepresentation], 0444);

    printf("step: %s %s, open\n", writer, argv[2]);
    NSDocument *document = [[[kind alloc] initWithContentsOfURL: [NSURL fileURLWithPath: path]
                                                        ofType: @"public.plain-text" error: NULL] autorelease];
    if (document == nil)
        return 1;
    [document updateChangeCount: NSChangeDone];

    printf("step: %s %s, save\n", writer, argv[2]);
    if (!autosave) {
        NSError *error = nil;
        BOOL returned = [document saveToURL: [NSURL fileURLWithPath: path] ofType: @"public.plain-text"
                           forSaveOperation: NSSaveOperation error: &error];
        report("save", returned, error, document);
    } else {
        __block BOOL called = NO;
        __block NSError *error = nil;
        [document autosaveWithImplicitCancellability: NO completionHandler: ^(NSError *result) {
            error = [result retain];
            called = YES;
        }];
        NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: 10];
        while (!called && [limit timeIntervalSinceNow] > 0)
            [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.01]];
        report("autosave in place", called && error == nil, error, document);
    }

    chmod([path fileSystemRepresentation], 0644);
    [[NSFileManager defaultManager] removeItemAtPath: folder error: NULL];
    [pool drain];
    return 0;
}
