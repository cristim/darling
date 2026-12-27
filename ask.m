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
    for (NSString *t in @[@"ab\U0001F600", @"a\U0001F600b", @"\U0001F600\U0001F601", @"abe\u0301", @"e\u0301b", @"ab\n", @"a\nb", @"a\r\nb", @"ab\r\n"])
        for (NSUInteger c = 0; c <= t.length; c++) go(@"transpose:", t, c, 0);
    for (NSString *t in @[@"one two  three, four.", @"a.b c-d don't  x", @"  lead", @"one\n\ntwo", @"tail  "])
        for (NSUInteger c = 0; c <= t.length; c++) { go(@"deleteWordBackward:", t, c, 0); go(@"deleteWordForward:", t, c, 0); }
    for (NSString *t in @[@"one two three", @"one  two"]) for (NSUInteger c = 0; c <= t.length; c++) go(@"transposeWords:", t, c, 0);
    go(@"transposeWords:", @"one two three", 0, 7); go(@"transposeWords:", @"one two three", 2, 4);
    V *v = make(@"abcdef", 2, 0); [v deleteForward: nil]; [v deleteForward: nil]; undoAll("deleteForward twice", v);
    v = make(@"abcdef", 4, 0); [v deleteBackward: nil]; [v deleteBackward: nil]; undoAll("deleteBackward twice", v);
    v = make(@"abcdef", 3, 0); [v deleteBackward: nil]; [v deleteForward: nil]; undoAll("backward, forward", v);
    v = make(@"abcdef", 3, 0); [v insertText: @"X"]; [v deleteForward: nil]; undoAll("type, forward", v);
    v = make(@"abcdef", 3, 0); [v insertText: @"X"]; [v insertText: @"Y"]; [v deleteBackward: nil]; undoAll("type two, backward", v);
    v = make(@"one tw", 4, 2); [v insertCompletion: @"two" forPartialWordRange: NSMakeRange(4, 2) movement: NSReturnTextMovement isFinal: YES]; printf("C final: one %d several %d %s\n", one, several, first);
    v = make(@"one tw", 4, 2); [v insertCompletion: @"two" forPartialWordRange: NSMakeRange(4, 2) movement: NSReturnTextMovement isFinal: NO]; printf("C not final: one %d several %d %s\n", one, several, first);
    NSData *rtf = [[[NSAttributedString alloc] initWithString: @"XY"] RTFFromRange: NSMakeRange(0, 2) documentAttributes: @{}];
    v = make(@"abcdef", 2, 0); [v replaceCharactersInRange: NSMakeRange(1, 2) withRTF: rtf]; printf("R one %d several %d %s, length %d, undo %d\n", one, several, first, (int) v.string.length, (int) v.undoManager.canUndo);
    v = make(@"abcdef", 2, 0); v.editable = NO; [v replaceCharactersInRange: NSMakeRange(1, 2) withRTF: rtf]; printf("R not editable: length %d\n", (int) v.string.length);
    return 0;
}
