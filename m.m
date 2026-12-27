// undo of marked text; own texts only
#import <AppKit/AppKit.h>
#include <stdio.h>
@interface D : NSObject <NSTextViewDelegate> { @public NSUndoManager *um; int ask, change; BOOL no; } @end
@implementation D
- (BOOL) textView: (NSTextView *) v shouldChangeTextInRanges: (NSArray *) r replacementStrings: (NSArray *) s { ask++; NSRange x = [r[0] rangeValue]; printf("  ask {%lu,%lu} %s\n", x.location, x.length, s ? [s[0] UTF8String] : "nil"); return !no; }
- (NSUndoManager *) undoManagerForTextView: (NSTextView *) t { return um; }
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
 start("other action in the same event", @"ab", NSMakeRange(1, 0)); [v insertText: @"x" replacementRange: none]; [u registerUndoWithTarget: d selector: @selector(other:) object: nil]; ev(); INR(@"y"); show("done"); undoAll();
 for (int keep = 0; keep < 2; keep++) { NSPasteboard *p = [NSPasteboard pasteboardWithName: @"fontbook-probe"]; [p clearContents]; [p setString: @"p" forType: NSPasteboardTypeString];
  start("read a string from a pasteboard", @"ab", NSMakeRange(1, 0)); INR(@"x"); if (keep) [v readSelectionFromPasteboard: p]; else [v readSelectionFromPasteboard: p type: NSPasteboardTypeString]; ev(); INR(@"y"); show("done"); undoAll(); }
 for (int brk = 0; brk < 2; brk++) for (int mk = 0; mk < 2; mk++) { start("document", @"ab", NSMakeRange(1, 0)); NSDocument *doc = [NSDocument new]; d->um = doc.undoManager; u = v.undoManager; printf("S  own manager %d\n", u == doc.undoManager); [u removeAllActions]; ev();
  INR(@"x"); printf("S  brk %d mark %d: edited after typing %d\n", brk, mk, doc.documentEdited); [doc updateChangeCount: NSChangeCleared]; if (brk) [v breakUndoCoalescing]; printf("S  saved %d\n", doc.documentEdited);
  if (mk) { MARK(@"n", 1, 0); ev(); } INR(@"y"); printf("S  edited after more text %d\n", doc.documentEdited); show("done"); undoAll(); }
} return 0; }
