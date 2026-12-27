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
 start("mark n, ni, commit X", @"ab", NSMakeRange(1, 0)); MARK(@"n", 1, 0); show("mark"); ev(); MARK(@"ni", 2, 0); show("mark"); ev(); [v insertText: @"X" replacementRange: none]; show("commit"); undoAll();
 start("mark over a selection, commit", @"abcd", NSMakeRange(1, 2)); MARK(@"n", 1, 0); show("mark"); ev(); [v insertText: @"X" replacementRange: none]; show("commit"); undoAll();
 start("mark, unmark", @"ab", NSMakeRange(1, 0)); MARK(@"n", 1, 0); ev(); [v unmarkText]; show("unmark"); undoAll();
 start("mark, cancel with empty", @"ab", NSMakeRange(1, 0)); MARK(@"n", 1, 0); ev(); MARK(@"", 0, 0); show("empty"); undoAll();
 start("mark over selection, cancel", @"abcd", NSMakeRange(1, 2)); MARK(@"n", 1, 0); ev(); MARK(@"", 0, 0); show("empty"); undoAll();
 start("mark, undo while marked", @"ab", NSMakeRange(1, 0)); MARK(@"n", 1, 0); ev(); MARK(@"ni", 2, 0); undoAll();
 start("typed, mark, commit, typed", @"", NSMakeRange(0, 0)); [v insertText: @"a" replacementRange: none]; ev(); MARK(@"n", 1, 0); ev(); [v insertText: @"X" replacementRange: none]; ev(); [v insertText: @"b" replacementRange: none]; show("typed"); undoAll();
 start("two commits", @"", NSMakeRange(0, 0)); MARK(@"n", 1, 0); ev(); [v insertText: @"X" replacementRange: none]; ev(); MARK(@"m", 1, 0); ev(); [v insertText: @"Y" replacementRange: none]; show("two"); undoAll();
 start("replacement range", @"abcd", NSMakeRange(4, 0)); [v setMarkedText: @"n" selectedRange: NSMakeRange(1, 0) replacementRange: NSMakeRange(1, 1)]; show("mark"); ev(); [v insertText: @"X" replacementRange: none]; show("commit"); undoAll();
 start("refused", @"abcd", NSMakeRange(1, 2)); d->no = YES; MARK(@"n", 1, 0); show("mark"); ev(); d->no = NO; undoAll();
 start("refused commit", @"abcd", NSMakeRange(1, 2)); MARK(@"n", 1, 0); ev(); d->no = YES; [v insertText: @"X" replacementRange: none]; show("commit"); d->no = NO; undoAll();
 start("delete while marked", @"ab", NSMakeRange(1, 0)); MARK(@"ni", 2, 0); ev(); [v deleteBackward: nil]; show("delete"); undoAll();
} return 0; }
