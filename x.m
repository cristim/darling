// CFLAGS: -framework Cocoa
// An NSDocument that autosaves in place must not overwrite a file another program changed: neither an autosave nor
// closing does. Apple documents the check only for an explicit save (the alert of
// -saveDocumentWithDelegate:didSaveSelector:contextInfo:); failing the autosave and asking on close is our choice.
// No window is made: the question asked on closing is answered by a stand-in for NSAlert.
#import <Cocoa/Cocoa.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static int failures;
static int questions;
static NSModalResponse answer;

// A save or a question may answer after the call returns.
static void waitFor(const BOOL *done)
{
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: 10];
    while (!*(volatile const BOOL *) done && [limit timeIntervalSinceNow] > 0)
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.01]];
}

static void expect(BOOL ok, NSString *what)
{
    if (!ok) {
        printf("FAIL: %s\n", [what UTF8String]);
        failures++;
    }
}

// A real alert makes a panel, which needs a window server.
@interface ECAlert : NSObject
@end

@implementation ECAlert
- (void)setMessageText:(NSString *)text {}
- (void)setInformativeText:(NSString *)text {}
- (id)addButtonWithTitle:(NSString *)title { return nil; }
- (NSModalResponse)runModal
{
    questions++;
    return answer;
}
@end

static id standInAlloc(id self, SEL _cmd)
{
    return [ECAlert alloc];
}

@interface ECDocument : NSDocument {
@public
    BOOL decided;
    BOOL mayClose;
}
@end

@implementation ECDocument
+ (BOOL)autosavesInPlace { return YES; }
- (NSData *)dataOfType:(NSString *)type error:(NSError **)error
{
    return [@"ours" dataUsingEncoding: NSUTF8StringEncoding];
}
- (void)document:(NSDocument *)document shouldClose:(BOOL)shouldClose contextInfo:(void *)info
{
    decided = YES;
    mayClose = shouldClose;
}
@end

static NSString *folder;
static NSString *const type = @"public.plain-text";

static BOOL save(ECDocument *document, NSString *path, NSSaveOperationType operation, NSError **error)
{
    return [document saveToURL: [NSURL fileURLWithPath: path] ofType: type forSaveOperation: operation error: error];
}

static ECDocument *editedDocument(NSString *name, NSString **path)
{
    *path = [folder stringByAppendingPathComponent: name];
    ECDocument *document = [[[ECDocument alloc] init] autorelease];
    expect(save(document, *path, NSSaveOperation, NULL), [name stringByAppendingString: @": first save"]);
    [document updateChangeCount: NSChangeDone];
    return document;
}

// Writes the file as another program would, with a date that differs whatever the resolution of the file system.
static void changeElsewhere(NSString *path)
{
    [@"theirs" writeToFile: path atomically: YES encoding: NSUTF8StringEncoding error: NULL];
    [[NSFileManager defaultManager]
        setAttributes: [NSDictionary dictionaryWithObject: [NSDate dateWithTimeIntervalSince1970: 1000000]
                                                   forKey: NSFileModificationDate]
         ofItemAtPath: path error: NULL];
}

static BOOL holds(NSString *path, NSString *text)
{
    return [[NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: NULL] isEqualToString: text];
}

static NSError *autosave(ECDocument *document)
{
    __block NSError *result = nil;
    __block BOOL called = NO;
    [document autosaveWithImplicitCancellability: NO completionHandler: ^(NSError *error) {
        called = YES;
        result = [error retain];
    }];
    while (!called)
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.01]];
    printf("autosave error: %s %ld\n", result == nil ? "none" : [[result domain] UTF8String], (long) [result code]);
    expect(called, @"autosave: completion handler called");
    return [result autorelease];
}

static void close_(ECDocument *document, NSModalResponse response)
{
    answer = response;
    questions = 0;
    document->decided = NO;
    [document canCloseDocumentWithDelegate: document
                       shouldCloseSelector: @selector(document:shouldClose:contextInfo:)
                               contextInfo: NULL];
    waitFor(&document->decided);
    printf("close: %d questions, decided %d, may close %d\n", questions, document->decided, document->mayClose);
}

int main(void)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    if (!class_addMethod(object_getClass([NSAlert class]), @selector(alloc), (IMP) standInAlloc, "@@:")) {
        printf("FAIL: NSAlert has its own alloc, no stand-in\n");
        return 1;
    }

    char name[1024];
    // NSTemporaryDirectory() ends in a slash.
    snprintf(name, sizeof(name), "%s",
        [[NSTemporaryDirectory() stringByAppendingPathComponent: @"external.XXXXXX"] fileSystemRepresentation]);
    if (mkdtemp(name) == NULL) {
        perror("mkdtemp");
        return 1;
    }
    folder = [NSString stringWithUTF8String: name];
    NSString *path;

    // The autosave of the timer.
    printf("step: %s\n", "autosave");
    ECDocument *document = editedDocument(@"autosave.txt", &path);
    changeElsewhere(path);
    NSError *error = autosave(document);
    expect(error != nil, @"changed file: autosave fails");
    expect([[error localizedDescription] length] > 0, @"changed file: the error says why");
    expect(holds(path, @"theirs"), @"changed file: autosave keeps it");
    expect([document isDocumentEdited], @"changed file: still edited");
    error = nil;
    expect(!save(document, path, NSAutosaveInPlaceOperation, &error) && error != nil, @"changed file: save in place");

    // Closing asks, and the answer is obeyed.
    close_(document, NSAlertSecondButtonReturn);
    expect(questions == 1 && document->decided && !document->mayClose, @"changed file: close asks, Cancel keeps");
    close_(document, NSAlertThirdButtonReturn);
    expect(questions == 1 && document->decided && document->mayClose, @"changed file: can be closed without saving");
    expect(holds(path, @"theirs"), @"changed file: closing keeps it");

    // An explicit save (the application has asked) writes, and autosaving works again.
    expect(save(document, path, NSSaveOperation, NULL) && holds(path, @"ours"), @"changed file: Save writes");
    [document updateChangeCount: NSChangeDone];
    expect(autosave(document) == nil && ![document isDocumentEdited], @"after Save: autosave");

    // A file nobody else touched is saved on closing, without a question.
    printf("step: %s\n", "unchanged file");
    document = editedDocument(@"close.txt", &path);
    [@"stale" writeToFile: path atomically: NO encoding: NSUTF8StringEncoding error: NULL];
    [document setFileModificationDate: [[[NSFileManager defaultManager] attributesOfItemAtPath: path error: NULL]
        fileModificationDate]];
    close_(document, NSAlertSecondButtonReturn);
    expect(questions == 0 && document->decided && document->mayClose, @"unchanged file: closes without asking");
    expect(holds(path, @"ours"), @"unchanged file: saved on close");

    // No recorded date: nothing says that the file changed.
    printf("step: %s\n", "no date");
    document = editedDocument(@"nodate.txt", &path);
    changeElsewhere(path);
    [document setFileModificationDate: nil];
    expect(autosave(document) == nil && holds(path, @"ours"), @"no date: autosave writes");

    [[NSFileManager defaultManager] removeItemAtPath: folder error: NULL];
    printf("%s\n", failures ? "FAILED" : "PASSED");
    [pool drain];
    return failures ? 1 : 0;
}
