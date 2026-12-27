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

int main(void)
{
    [NSApplication sharedApplication];
    for (NSString *t in @[@"a\n\nb", @"\nb", @"x\u2764\uFE0F y"]) for (NSUInteger c = 0; c <= t.length; c++) { go(@"transpose:", t, c, 0); go(@"deleteWordBackward:", t, c, 0); }
    for (NSString *t in @[@"hello a", @"obj.me x", @"don't  c-d", @" one\n\ntwo  "]) for (NSUInteger c = 0; c <= t.length; c++) {
        V *v = make(t, c, 0); NSRange r = v.rangeForUserCompletion; printf("M \""); show(t); printf("\" %d completion {%d, %d}", (int) c, r.location == NSNotFound ? -1 : (int) r.location, (int) r.length);
        for (NSString *n in @[@"moveWordBackward:", @"moveWordForward:", @"moveWordLeft:", @"moveWordRight:"]) {
            v.selectedRange = NSMakeRange(c, 0); SEL s = NSSelectorFromString(n); ((void (*)(id, SEL, id)) [v methodForSelector: s])(v, s, nil); printf(" %d", (int) v.selectedRange.location); }
        NSTextStorage *st = v.textStorage; printf(" next %d", (int) [st nextWordFromIndex: c forward: YES]); printf(" previous %d\n", (int) [st nextWordFromIndex: c forward: NO]); fflush(stdout);
    }
    return 0;
}
