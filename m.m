// undo of marked text; own texts only
#import <AppKit/AppKit.h>
#include <stdio.h>
@interface D : NSObject <NSTextViewDelegate> { @public int ask, change; BOOL no; } @end
@implementation D
- (BOOL) textView: (NSTextView *) v shouldChangeTextInRanges: (NSArray *) r replacementStrings: (NSArray *) s { ask++; NSRange x = [r[0] rangeValue]; printf("  ask {%lu,%lu} %s\n", x.location, x.length, s ? [s[0] UTF8String] : "nil"); return !no; }
- (void) other: (id) x { printf("S   other undone\n"); }
- (void) textDidChange: (NSNotification *) n { change++; }
@end
static NSTextView *v; static D *d; static NSUndoManager *u; static NSWindow *w;
static void show(const char *what) { NSRange s = v.selectedRange, m = v.markedRange; printf("S %s: \"%s\" sel {%lu,%lu} marked {%ld,%lu} canUndo %d canRedo %d ask %d change %d level %ld\n", what, v.string.UTF8String, s.location, s.length, m.location == NSNotFound ? -1L : (long) m.location, m.length, u.canUndo, u.canRedo, d->ask, d->change, (long) u.groupingLevel); fflush(stdout); }
static void start(const char *name, NSString *t, NSRange s) { printf("S == %s\n", name); w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 300, 200) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO]; v = [[NSTextView alloc] initWithFrame: NSMakeRect(0, 0, 300, 200)]; v.allowsUndo = YES; [w.contentView addSubview: v]; [w makeFirstResponder: v]; v.string = t; v.selectedRange = s; d = [D new]; v.delegate = d; u = v.undoManager; [u removeAllActions]; u.groupsByEvent = YES; }
static void ev(void) { [NSRunLoop.currentRunLoop runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.02]]; }
static NSRange none = {NSNotFound, 0};
#define MARK(t, a, b) [v setMarkedText: t selectedRange: NSMakeRange(a, b) replacementRange: none]
static void undoAll(void) { ev(); for (int i = 0; i < 6 && u.canUndo; i++) { [u undo]; ev(); show("undo"); } for (int i = 0; i < 6 && u.canRedo; i++) { [u redo]; ev(); show("redo"); } }
int main(void) { @autoreleasepool { [NSApplication sharedApplication];
#define INS(t) [v insertText: t]; ev()
#define INR(t) [v insertText: t replacementRange: none]; ev()
 start("two explicit groups", @"ab", NSMakeRange(1, 0)); ev(); u.groupsByEvent = NO; [u beginUndoGrouping]; INR(@"x"); [u endUndoGrouping]; [u beginUndoGrouping]; INR(@"y"); [u endUndoGrouping]; show("done"); undoAll(); u.groupsByEvent = YES;
 start("other action between", @"ab", NSMakeRange(1, 0)); INR(@"x"); [u registerUndoWithTarget: d selector: @selector(other:) object: nil]; ev(); INR(@"y"); show("done"); undoAll();
 start("removeAllActions, other action, insert", @"ab", NSMakeRange(1, 0)); INR(@"x"); [u removeAllActions]; [u registerUndoWithTarget: d selector: @selector(other:) object: nil]; ev(); INR(@"y"); show("done"); undoAll();
 start("breakUndoCoalescing", @"ab", NSMakeRange(1, 0)); INR(@"x"); [v breakUndoCoalescing]; INR(@"y"); show("done"); undoAll();
 start("mark, removeAllActions, commit", @"ab", NSMakeRange(1, 0)); MARK(@"n", 1, 0); ev(); [u removeAllActions]; INR(@"X"); show("done"); undoAll();
} return 0; }
