// A question: which saves does macOS refuse over another program's change for a document that does not autosave in
// place? argv[1] picks the case. It prints results and error codes only.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

@interface QDocument : NSDocument
@end

@implementation QDocument
+ (BOOL)autosavesInPlace { return NO; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
@end

static int holds(NSString *path, NSString *text)
{
    return [[NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL] isEqualToString: text];
}

int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    const char *names[] = { "save", "autosave elsewhere", "save as" };
    const NSSaveOperationType operations[] = { NSSaveOperation, NSAutosaveElsewhereOperation, NSSaveAsOperation };
    int which = argc > 1 ? atoi(argv[1]) : 0;
    char name[1024];
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"question.XXXXXX"] fileSystemRepresentation]);
    if (which < 0 || which > 2 || mkdtemp(name) == NULL)
        return 1;
    NSString *folder = [NSString stringWithUTF8String: name];
    NSString *path = [folder stringByAppendingPathComponent: @"mine.txt"];
    NSString *other = which == 0 ? path : [folder stringByAppendingPathComponent: @"other.txt"];
    NSString *type = @"public.plain-text";

    printf("step: %s, first save\n", names[which]);
    QDocument *document = [[[QDocument alloc] init] autorelease];
    BOOL first = [document saveToURL: [NSURL fileURLWithPath: path] ofType: type
                    forSaveOperation: NSSaveAsOperation error: NULL];
    [document updateChangeCount: NSChangeDone];
    [@"theirs" writeToFile: path atomically: YES encoding: NSUTF8StringEncoding error: NULL];
    [[NSFileManager defaultManager] setAttributes: [NSDictionary dictionaryWithObject:
        [NSDate dateWithTimeIntervalSince1970: 1000000] forKey: NSFileModificationDate] ofItemAtPath: path error: NULL];

    printf("step: %s, over the change\n", names[which]);
    NSError *error = nil;
    BOOL saved = [document saveToURL: [NSURL fileURLWithPath: other] ofType: type
                    forSaveOperation: operations[which] error: &error];
    printf("q: %s: first %d, returned %d, error %s %ld, changed file theirs %d, target ours %d, edited %d\n",
        names[which], first, saved, error == nil ? "none" : [[error domain] UTF8String], (long) [error code],
        holds(path, @"theirs"), holds(other, @"ours"), [document isDocumentEdited]);
    [[NSFileManager defaultManager] removeItemAtPath: folder error: NULL];
    [pool drain];
    return 0;
}
