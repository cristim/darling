// A question: what state is NSUndoManager in after an undo or redo action raises? Public API, our own target.
// It prints numbers and booleans only. "ran" lists the numbers of the actions that ran, two digits each.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>

static long long ran;
static int armed, didUndo, didRedo, willClose;

@interface PTarget : NSObject {
@public
    NSUndoManager *manager;
}
- (void)act:(NSNumber *)number;
- (void)didUndo:(NSNotification *)note;
- (void)didRedo:(NSNotification *)note;
- (void)willClose:(NSNotification *)note;
@end

@implementation PTarget
// Registers its inverse first; number 9 then raises when armed.
- (void)act:(NSNumber *)number
{
    ran = ran * 100 + [number intValue];
    [manager registerUndoWithTarget: self selector: @selector(act:) object: number];
    if ([number intValue] == 9 && armed)
        [NSException raise: @"PException" format: @"ours"];
}
- (void)didUndo:(NSNotification *)note { didUndo++; }
- (void)didRedo:(NSNotification *)note { didRedo++; }
- (void)willClose:(NSNotification *)note { willClose++; }
@end

static void spin(void)
{
    [[NSRunLoop currentRunLoop] runMode: NSDefaultRunLoopMode beforeDate: [NSDate dateWithTimeIntervalSinceNow: 0.1]];
}

static void state(NSUndoManager *um, const char *when)
{
    long level = (long) [um groupingLevel];
    printf("p: %s: undoing %d, redoing %d, level %ld, canUndo %d, canRedo %d, ran %lld, didUndo %d, didRedo %d,"
        " willClose %d\n", when, [um isUndoing], [um isRedoing], level, [um canUndo], [um canRedo], ran, didUndo,
        didRedo, willClose);
}

static void run(NSUndoManager *um, const char *what)
{
    ran = 0;
    int raised = 0;
    @try {
        if (strcmp(what, "undo") == 0)
            [um undo];
        else if (strcmp(what, "redo") == 0)
            [um redo];
        else
            [um undoNestedGroup];
    } @catch (NSException *e) {
        raised = [[e name] isEqualToString: @"PException"] ? 1 : 2;
    }
    printf("p: %s raised %d\n", what, raised);
    state(um, what);
}

static void group(PTarget *target, int first, int second, int third)
{
    NSUndoManager *um = target->manager;
    [um beginUndoGrouping];
    int numbers[] = { first, second, third };
    for (int i = 0; i < 3; i++)
        if (numbers[i] != 0)
            [um registerUndoWithTarget: target selector: @selector(act:)
                object: [NSNumber numberWithInt: numbers[i]]];
    [um endUndoGrouping];
}

// byEvent 0|1; op undo|redo|nested; next undo|redo|register
int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    setvbuf(stdout, NULL, _IONBF, 0);
    if (argc != 4)
        return 1;
    NSUndoManager *um = [[NSUndoManager alloc] init];
    [um setGroupsByEvent: argv[1][0] == '1'];
    PTarget *target = [[PTarget alloc] init];
    target->manager = um;
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver: target selector: @selector(didUndo:) name: NSUndoManagerDidUndoChangeNotification object: um];
    [center addObserver: target selector: @selector(didRedo:) name: NSUndoManagerDidRedoChangeNotification object: um];
    [center addObserver: target selector: @selector(willClose:) name: NSUndoManagerWillCloseUndoGroupNotification
        object: um];
    group(target, 1, 0, 0);
    spin();
    group(target, 2, 9, 3);
    spin();
    if (strcmp(argv[2], "redo") == 0)
        run(um, "undo");
    state(um, "before");
    armed = 1;
    didUndo = didRedo = willClose = 0;
    run(um, argv[2]);
    armed = 0;
    spin();
    state(um, "after a run loop turn");
    if (strcmp(argv[3], "register") == 0) {
        int raised = 0;
        @try {
            group(target, 4, 0, 0);
        } @catch (NSException *e) {
            raised = 1;
        }
        spin();
        printf("p: register raised %d\n", raised);
        state(um, "registered");
        run(um, "undo");
    } else {
        run(um, argv[3]);
    }
    spin();
    run(um, "undo");
    run(um, "redo");
    printf("p: done\n");
    [pool drain];
    return 0;
}
