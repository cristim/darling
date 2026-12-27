// undo of marked text; own texts only
#import <AppKit/AppKit.h>
#include <stdio.h>
@interface D : NSObject <NSTextViewDelegate> { @public int ask, change; BOOL no; } @end
@implementation D
- (BOOL) textView: (NSTextView *) v shouldChangeTextInRanges: (NSArray *) r replacementStrings: (NSArray *) s { ask++; NSRange x = [r[0] rangeValue]; printf("  ask {%lu,%lu} %s\n", x.location, x.length, s ? [s[0] UTF8String] : "nil"); return !no; }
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
 start("insertText twice", @"ab", NSMakeRange(1, 0)); INS(@"x"); INS(@"y"); show("done"); undoAll();
 start("insertText:replacementRange: twice", @"ab", NSMakeRange(1, 0)); INR(@"x"); INR(@"y"); show("done"); undoAll();
 start("over a selection, then more", @"abcd", NSMakeRange(1, 2)); INR(@"x"); INR(@"y"); show("done"); undoAll();
 start("insert, delete back", @"ab", NSMakeRange(1, 0)); INR(@"x"); INR(@"y"); [v deleteBackward: nil]; ev(); show("done"); undoAll();
 start("two deletes back", @"abcd", NSMakeRange(3, 0)); [v deleteBackward: nil]; ev(); [v deleteBackward: nil]; ev(); show("done"); undoAll();
 start("two deletes forward", @"abcd", NSMakeRange(1, 0)); [v deleteForward: nil]; ev(); [v deleteForward: nil]; ev(); show("done"); undoAll();
 start("insert, move away and back, insert", @"ab", NSMakeRange(1, 0)); INR(@"x"); v.selectedRange = NSMakeRange(0, 0); ev(); v.selectedRange = NSMakeRange(2, 0); ev(); INR(@"y"); show("done"); undoAll();
 start("insert, explicit range elsewhere", @"abcd", NSMakeRange(1, 0)); INR(@"x"); [v insertText: @"y" replacementRange: NSMakeRange(4, 1)]; ev(); show("done"); undoAll();
 start("insert, newline, insert", @"ab", NSMakeRange(1, 0)); INR(@"x"); [v insertNewline: nil]; ev(); INR(@"y"); show("done"); undoAll();
 start("mark, empty, commit", @"ab", NSMakeRange(1, 0)); MARK(@"n", 1, 0); ev(); MARK(@"", 0, 0); [v insertText: @"X" replacementRange: none]; ev(); show("done"); undoAll();
 start("mark over selection, empty, commit", @"abcd", NSMakeRange(1, 2)); MARK(@"n", 1, 0); ev(); MARK(@"", 0, 0); ev(); [v insertText: @"X" replacementRange: none]; ev(); show("done"); undoAll();
 start("insert, removeAllActions, insert", @"ab", NSMakeRange(1, 0)); INR(@"x"); [u removeAllActions]; INR(@"y"); show("done"); undoAll();
} return 0; }
