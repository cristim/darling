#import <Cocoa/Cocoa.h>
static NSString *N = @"NSParagraphStyle";
static NSParagraphStyle *ps(int n) { NSMutableParagraphStyle *p = [NSMutableParagraphStyle new]; p.lineSpacing = n; return p; }
static void out(const char *w, NSTextView *v) { NSAttributedString *t = v.textStorage; printf("  %s: ", w); for (NSUInteger i = 0; i < t.length; i++) { NSParagraphStyle *p = [t attribute:N atIndex:i effectiveRange:NULL]; printf("%c", p ? '0' + (int) p.lineSpacing : '.'); }
    printf(" \"%s\" sel %s\n", [[t.string stringByReplacingOccurrencesOfString:@"\n" withString:@"|"] stringByReplacingOccurrencesOfString:@"\u2028" withString:@"~"].UTF8String, NSStringFromRange(v.selectedRange).UTF8String); }
static void run(const char *name, NSString *s, NSUInteger second, NSRange sel, void (^edit)(NSTextView *)) {
    printf("T %s\n", name); NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
    NSTextView *v = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 400, 300)]; v.allowsUndo = YES; [w.contentView addSubview:v]; [w makeFirstResponder:v];
    NSMutableAttributedString *a = [[NSMutableAttributedString alloc] initWithString:s attributes:@{N:ps(1), NSFontAttributeName:[NSFont fontWithName:@"Helvetica" size:12]}]; [a addAttribute:N value:ps(2) range:NSMakeRange(second, s.length - second)];
    [v.textStorage setAttributedString:a]; v.selectedRange = sel; out("start", v); printf("  paragraph change %s\n", NSStringFromRange(v.rangeForUserParagraphAttributeChange).UTF8String);
    NSUndoManager *u = v.undoManager; [u removeAllActions]; u.groupsByEvent = NO; [u beginUndoGrouping]; edit(v); [v breakUndoCoalescing]; [u endUndoGrouping]; out("edited", v);
    if (u.canUndo) { [u undo]; out("undone", v); if (u.canRedo) { [u redo]; out("redone", v); } } else printf("  no undo\n");
}
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication];
    NSString *two = @"abcd\nefgh";
    run("join by backspace", two, 5, NSMakeRange(5, 0), ^(NSTextView *v) { [v deleteBackward:nil]; });
    run("join by typing over", two, 5, NSMakeRange(3, 3), ^(NSTextView *v) { [v insertText:@"x" replacementRange:NSMakeRange(NSNotFound, 0)]; });
    run("join by delete", two, 5, NSMakeRange(3, 3), ^(NSTextView *v) { [v delete:nil]; });
    run("delete across three", @"abcd\nmid\nefgh", 5, NSMakeRange(2, 8), ^(NSTextView *v) { [v delete:nil]; });
    run("align after line separator", @"ab\u2028cd\nefgh", 6, NSMakeRange(4, 0), ^(NSTextView *v) { [v alignCenter:nil]; });
} return 0; }
