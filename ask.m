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
static void run(const char *name, NSRange selection, void (^command)(V *))
{
    for (int refuse = 0; refuse < 2; refuse++) {
        @autoreleasepool {
            NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 400, 300) styleMask: 0 backing: NSBackingStoreBuffered defer: NO];
            V *v = [[V alloc] initWithFrame: NSMakeRect(0, 0, 400, 300)]; D *d = [D new];
            v.allowsUndo = YES; v.delegate = d; [w setContentView: v]; [w makeFirstResponder: v];
            v.string = @"one two\nthree four five\nsix"; v.selectedRange = selection;
            one = several = asked = 0; answer = !refuse; strcpy(first, "nothing");
            @try { command(v); } @catch (NSException *e) { printf("raised "); }
            printf("%s%s: one %d several %d delegate %d, %s, length %d, selection {%d, %d}, undo %d\n", name, refuse ? " refused" : "", one, several, asked, first,
                   (int) v.string.length, (int) v.selectedRange.location, (int) v.selectedRange.length, (int) v.undoManager.canUndo);
            fflush(stdout);
        }
    }
}
int main(void)
{
    [NSApplication sharedApplication];
    NSRange caret = NSMakeRange(13, 0), word = NSMakeRange(8, 5), start = NSMakeRange(0, 0), end = NSMakeRange(27, 0), line = NSMakeRange(8, 0);
    NSArray *names = @[@"deleteBackward:", @"deleteForward:", @"deleteWordBackward:", @"deleteWordForward:", @"deleteToBeginningOfLine:", @"deleteToEndOfLine:",
        @"deleteToBeginningOfParagraph:", @"deleteToEndOfParagraph:", @"deleteBackwardByDecomposingPreviousCharacter:", @"cut:", @"delete:", @"transpose:", @"insertNewline:",
        @"insertTab:", @"insertLineBreak:", @"insertNewlineIgnoringFieldEditor:", @"insertTabIgnoringFieldEditor:", @"uppercaseWord:", @"capitalizeWord:", @"yank:"];
    for (NSString *n in names) {
        SEL s = NSSelectorFromString(n);
        void (^c)(V *) = ^(V *v) { ((void (*)(id, SEL, id)) [v methodForSelector: s])(v, s, nil); };
        run([n stringByAppendingString: @" caret"].UTF8String, caret, c); run([n stringByAppendingString: @" selection"].UTF8String, word, c);
        run([n stringByAppendingString: @" start"].UTF8String, start, c); run([n stringByAppendingString: @" end"].UTF8String, end, c);
        run([n stringByAppendingString: @" line start"].UTF8String, line, c);
    }
    run("insertText:", word, ^(V *v) { [v insertText: @"XY"]; });
    run("insertText:replacementRange:", caret, ^(V *v) { [v insertText: @"XY" replacementRange: NSMakeRange(0, 3)]; });
    run("setMarkedText", word, ^(V *v) { [v setMarkedText: @"XY" selectedRange: NSMakeRange(2, 0) replacementRange: NSMakeRange(NSNotFound, 0)]; });
    run("unmarkText", word, ^(V *v) { [v setMarkedText: @"XY" selectedRange: NSMakeRange(2, 0) replacementRange: NSMakeRange(NSNotFound, 0)]; [v unmarkText]; });
    run("paste:", word, ^(V *v) { NSPasteboard *p = NSPasteboard.generalPasteboard; [p clearContents]; [p setString: @"XY" forType: NSPasteboardTypeString]; [v paste: nil]; });
    run("kill, yank", caret, ^(V *v) { [v deleteToEndOfParagraph: nil]; [v yank: nil]; });
    return 0;
}
