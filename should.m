#import <Cocoa/Cocoa.h>
static BOOL allow = YES;
@interface D : NSObject <NSTextViewDelegate> @end
@implementation D - (BOOL)textView:(NSTextView *)v shouldChangeTextInRanges:(NSArray *)r replacementStrings:(NSArray *)s { return allow; } @end
static NSString *desc(NSTextView *v) { NSMutableString *m = [NSMutableString string]; NSTextStorage *t = v.textStorage; for (NSUInteger i = 0; i < t.length; i++) { [m appendString:[t.string substringWithRange:NSMakeRange(i, 1)]]; if ([t attribute:NSUnderlineStyleAttributeName atIndex:i effectiveRange:NULL]) [m appendString:@"_"]; } return [NSString stringWithFormat:@"\"%@\" sel %@", m, NSStringFromRange(v.selectedRange)]; }
static void run(const char *n, BOOL undoOn, void (^edit)(NSTextView *, NSTextStorage *)) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 400, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
    NSTextView *v = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 400, 300)]; v.allowsUndo = undoOn; [w.contentView addSubview:v]; [w makeFirstResponder:v]; static D *d; d = [D new]; v.delegate = d;
    [v.textStorage replaceCharactersInRange:NSMakeRange(0, 0) withString:@"abcdefgh"]; v.selectedRange = NSMakeRange(8, 0);
    NSUndoManager *u = v.undoManager; [u removeAllActions]; u.groupsByEvent = NO; [u beginUndoGrouping];
    printf("T %s\n", n); @try { edit(v, v.textStorage); } @catch (NSException *e) { printf("  raised %s\n", e.name.UTF8String); }
    [u endUndoGrouping]; printf("  edited %s canUndo %d name '%s'\n", desc(v).UTF8String, u.canUndo, u.undoActionName.UTF8String);
    if (u.canUndo) { @try { [u undo]; printf("  undone %s canRedo %d\n", desc(v).UTF8String, u.canRedo); if (u.canRedo) { [u redo]; printf("  redone %s\n", desc(v).UTF8String); } } @catch (NSException *e) { printf("  undo raised %s\n", e.name.UTF8String); } }
}
#define R(a, b) NSMakeRange(a, b)
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication];
    run("storage only", YES, ^(NSTextView *v, NSTextStorage *t) { [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    run("should, storage, did", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    run("should, view, did", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; [v replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    run("should, storage, no did", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; });
    run("should only", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; });
    run("should, did, no change", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; [v didChangeText]; });
    run("should with a string of another length", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"X"]; [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    run("attributes, nil string", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:nil]; [t addAttribute:NSUnderlineStyleAttributeName value:@1 range:R(1, 2)]; [v didChangeText]; });
    run("two ranges", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRanges:@[[NSValue valueWithRange:R(1, 2)], [NSValue valueWithRange:R(5, 1)]] replacementStrings:@[@"XYZ", @""]]; [t replaceCharactersInRange:R(5, 1) withString:@""]; [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    run("two ranges, nil strings", YES, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRanges:@[[NSValue valueWithRange:R(1, 2)], [NSValue valueWithRange:R(5, 1)]] replacementStrings:nil]; [t addAttribute:NSUnderlineStyleAttributeName value:@1 range:R(5, 1)]; [t addAttribute:NSUnderlineStyleAttributeName value:@1 range:R(1, 2)]; [v didChangeText]; });
    run("two sequences", YES, ^(NSTextView *v, NSTextStorage *t) { for (int i = 0; i < 2; i++) { [v shouldChangeTextInRange:R(1 + 4 * i, 2) replacementString:@"XYZ"]; [t replaceCharactersInRange:R(1 + 4 * i, 2) withString:@"XYZ"]; [v didChangeText]; } });
    run("should, insertText", YES, ^(NSTextView *v, NSTextStorage *t) { v.selectedRange = R(1, 2); [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; [v insertText:@"XYZ" replacementRange:R(1, 2)]; });
    run("insertText alone", YES, ^(NSTextView *v, NSTextStorage *t) { v.selectedRange = R(1, 2); [v insertText:@"XYZ" replacementRange:R(1, 2)]; });
    run("allowsUndo NO", NO, ^(NSTextView *v, NSTextStorage *t) { [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]; [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    run("not editable", YES, ^(NSTextView *v, NSTextStorage *t) { v.editable = NO; printf("  answer %d\n", [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]); v.editable = YES; [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
    allow = NO; run("refused", YES, ^(NSTextView *v, NSTextStorage *t) { printf("  answer %d\n", [v shouldChangeTextInRange:R(1, 2) replacementString:@"XYZ"]); [t replaceCharactersInRange:R(1, 2) withString:@"XYZ"]; [v didChangeText]; });
} return 0; }
