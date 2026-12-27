#import <AppKit/AppKit.h>
#include <stdio.h>
static int one, several, asked; static BOOL answer = YES; static char first[200];
@interface V : NSTextView
@end
@implementation V
- (BOOL) shouldChangeTextInRange: (NSRange) r replacementString: (NSString *) s { one++; return [super shouldChangeTextInRange: r replacementString: s]; }
- (BOOL) shouldChangeTextInRanges: (NSArray *) r replacementStrings: (NSArray *) s {
    if (several++ == 0) { NSRange a = [r[0] rangeValue]; snprintf(first, sizeof first, "%d range(s) first {%d, %d} new length %d", (int) [r count], (int) a.location, (int) a.length, s ? (int) [s[0] length] : -1); }
    return answer && [super shouldChangeTextInRanges: r replacementStrings: s];
}
@end
@interface D : NSObject <NSTextViewDelegate>
@end
@implementation D
- (BOOL) textView: (NSTextView *) v shouldChangeTextInRanges: (NSArray *) r replacementStrings: (NSArray *) s { asked++; return YES; }
@end

static void show(NSString *s) { for (NSUInteger i = 0; i < s.length; i++) { unichar c = [s characterAtIndex: i]; if (c < 0x7f && c > 0x1f) putchar(c); else printf("\\u%04X", c); } }
static V *make(NSString *text, NSUInteger caret, NSUInteger length)
{
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 400, 300) styleMask: 0 backing: NSBackingStoreBuffered defer: NO];
    w.releasedWhenClosed = NO; static NSMutableArray *keep; if (!keep) keep = [NSMutableArray new]; [keep addObject: w];
    V *v = [[V alloc] initWithFrame: NSMakeRect(0, 0, 400, 300)]; v.allowsUndo = YES; [w setContentView: v]; [w makeFirstResponder: v];
    v.string = text; v.selectedRange = NSMakeRange(caret, length); one = several = asked = 0; strcpy(first, "nothing"); return v;
}
static void go(NSString *name, NSString *text, NSUInteger caret, NSUInteger length)
{
    V *v = make(text, caret, length); SEL s = NSSelectorFromString(name);
    @try { ((void (*)(id, SEL, id)) [v methodForSelector: s])(v, s, nil); } @catch (NSException *e) { printf("raised "); }
    printf("T %s \"", name.UTF8String); show(text); printf("\" {%d, %d}: one %d several %d %s -> \"", (int) caret, (int) length, one, several, first); show(v.string);
    printf("\" sel {%d, %d}\n", (int) v.selectedRange.location, (int) v.selectedRange.length); fflush(stdout);
}
static void undoAll(const char *what, V *v) { printf("U %s: \"", what); show(v.string); putchar('"'); for (int i = 0; i < 6 && v.undoManager.canUndo; i++) { [v.undoManager undo]; printf(" -> \""); show(v.string); putchar('"'); } printf("\n"); fflush(stdout); }

@interface Info : NSObject <NSDraggingInfo> { @public NSPasteboard *p; NSPoint at; id source; NSWindow *w; }
@end
@implementation Info
@synthesize draggingFormation, animatesToDestination, numberOfValidItemsForDrop;
- (NSWindow *) draggingDestinationWindow { return w; }
- (NSDragOperation) draggingSourceOperationMask { return NSDragOperationCopy | NSDragOperationMove | NSDragOperationGeneric; }
- (NSPoint) draggingLocation { return at; }
- (NSPoint) draggedImageLocation { return at; }
- (NSImage *) draggedImage { return nil; }
- (NSPasteboard *) draggingPasteboard { return p; }
- (id) draggingSource { return source; }
- (NSInteger) draggingSequenceNumber { return 7; }
- (void) slideDraggedImageTo: (NSPoint) q {}
- (NSArray *) namesOfPromisedFilesDroppedAtDestination: (NSURL *) u { return nil; }
- (NSSpringLoadingHighlight) springLoadingHighlight { return 0; }
- (void) resetSpringLoading {}
- (void) enumerateDraggingItemsWithOptions: (NSDraggingItemEnumerationOptions) o forView: (NSView *) v classes: (NSArray *) c searchOptions: (NSDictionary *) d usingBlock: (void (^)(NSDraggingItem *, NSInteger, BOOL *)) b {}
@end
static int changed; 
static void drop(const char *what, NSUInteger target, NSUInteger caret, NSUInteger length, BOOL own, BOOL editable)
{
    V *v = make(@"abcdef ghi", caret, length); v.editable = editable;
    Info *i = [Info new]; i->p = [NSPasteboard pasteboardWithUniqueName]; [i->p clearContents]; [i->p setString: own ? [v.string substringWithRange: NSMakeRange(caret, length)] : @"XY" forType: NSPasteboardTypeString];
    i->w = v.window; i->source = own ? v : nil;
    NSRect r = [v firstRectForCharacterRange: NSMakeRange(target, 0) actualRange: NULL]; r = [v.window convertRectFromScreen: r]; i->at = NSMakePoint(r.origin.x + 0.5, NSMidY(r));
    int e = -1, u = -1, a = -1, b = -1;
    @try { e = (int) [v draggingEntered: i]; u = (int) [v draggingUpdated: i]; a = [v prepareForDragOperation: i]; if (a) b = [v performDragOperation: i]; if (b == 1) [v concludeDragOperation: i]; } @catch (NSException *x) { printf("raised "); }
    printf("D %s: entered %d updated %d prepare %d perform %d, one %d several %d %s, \"", what, e, u, a, b, one, several, first); show(v.string); printf("\" sel {%d, %d} undo %d", (int) v.selectedRange.location, (int) v.selectedRange.length, (int) v.undoManager.canUndo);
    if (v.undoManager.canUndo) { [v.undoManager undo]; printf(" undone \""); show(v.string); putchar('"'); } printf("\n"); fflush(stdout);
}
int main(void)
{
    [NSApplication sharedApplication];
    for (int refuse = 0; refuse < 2; refuse++) { answer = !refuse; printf("D %s\n", refuse ? "REFUSED" : "allowed");
        drop("text at 3", 3, 0, 0, NO, YES); drop("text at 0, selection", 0, 7, 3, NO, YES); drop("text inside the selection", 3, 1, 4, NO, YES); drop("not editable", 3, 0, 0, NO, NO); drop("own later", 10, 0, 3, YES, YES); drop("own earlier", 1, 7, 3, YES, YES); drop("own onto itself", 2, 1, 4, YES, YES);
        for (int f = 0; f < 2; f++) for (NSNumber *m in @[@(NSReturnTextMovement), @(NSOtherTextMovement), @(NSCancelTextMovement), @(NSDownTextMovement), @(NSTabTextMovement)]) {
            V *v = make(@"one tw", 6, 0); [v insertCompletion: @"twelve" forPartialWordRange: NSMakeRange(4, 2) movement: m.integerValue isFinal: f]; one = one;
            printf("C final %d movement %d: one %d several %d %s, \"", f, m.intValue, one, several, first); show(v.string); printf("\" sel {%d, %d} undo %d", (int) v.selectedRange.location, (int) v.selectedRange.length, (int) v.undoManager.canUndo);
            if (v.undoManager.canUndo) { [v.undoManager undo]; printf(" undone \""); show(v.string); putchar('"'); } printf("\n"); fflush(stdout); }
        V *v = make(@"one tw", 6, 0); v.editable = NO; [v insertCompletion: @"twelve" forPartialWordRange: NSMakeRange(4, 2) movement: NSReturnTextMovement isFinal: YES]; printf("C not editable one %d several %d \"", one, several); show(v.string); printf("\"\n");
    }
    return 0;
}
