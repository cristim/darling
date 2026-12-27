// Black-box probe of public AppKit: when a control asks its delegate before editing begins and ends.
#import <AppKit/AppKit.h>
#include <stdio.h>
@interface R : NSObject { @public BOOL noBegin, noEnd; } @end
@implementation R
- (void) controlTextDidBeginEditing: (NSNotification *) n { printf(" began"); }
- (void) controlTextDidChange: (NSNotification *) n { printf(" changed"); }
- (void) controlTextDidEndEditing: (NSNotification *) n { printf(" ended"); }
- (BOOL) control: (NSControl *) c textShouldBeginEditing: (NSText *) e { printf(" begin?"); return !noBegin; }
- (BOOL) control: (NSControl *) c textShouldEndEditing: (NSText *) e { printf(" end?"); return !noEnd; }
- (void) textDidBeginEditing: (NSNotification *) n { printf(" began"); }
- (void) textDidChange: (NSNotification *) n { printf(" changed"); }
- (void) textDidEndEditing: (NSNotification *) n { printf(" ended"); }
- (BOOL) textShouldBeginEditing: (NSText *) e { printf(" begin?"); return !noBegin; }
- (BOOL) textShouldEndEditing: (NSText *) e { printf(" end?"); return !noEnd; }
- (BOOL) textView: (NSTextView *) v shouldChangeTextInRange: (NSRange) r replacementString: (NSString *) s { printf(" change?"); return YES; }
@end
static NSWindow *w; static R *r;
static NSTextView *ed(id c) { return [c isKindOfClass: [NSTextView class]] ? c : (NSTextView *) [c currentEditor]; }
#define STEP(n) printf("\n  %s:", n)
static void type(id c, NSString *s) { [ed(c) insertText: s replacementRange: NSMakeRange(NSNotFound, 0)]; }
static void state(id c) { NSTextView *e = ed(c); printf(" [editor %d len %d first %d]", e != nil, (int) [[e string] length], [w firstResponder] == (id) (e ? e : c)); }
static void run(const char *name, id c) {
    printf("%s", name); [(NSTextField *) c setDelegate: (id) r]; if ([c superview] == nil) [[w contentView] addSubview: c];
    r->noBegin = r->noEnd = NO;
    STEP("focus"); printf(" ret %d", [w makeFirstResponder: c]); state(c);
    if (ed(c) == nil) { printf("\n"); return; }
    r->noBegin = YES;
    STEP("no begin, type a"); type(c, @"a"); state(c);
    STEP("again"); type(c, @"b"); state(c);
    STEP("shouldChange"); printf(" ret %d", [ed(c) shouldChangeTextInRange: NSMakeRange(0, 0) replacementString: @"q"]); state(c);
    STEP("setString by program"); [ed(c) setString: @"zz"]; state(c);
    STEP("deleteBackward"); [ed(c) deleteBackward: nil]; state(c);
    STEP("leave"); printf(" ret %d", [w makeFirstResponder: nil]); state(c);
    r->noBegin = NO; [w makeFirstResponder: c];
    STEP("yes, type a"); type(c, @"a"); state(c);
    STEP("type b"); type(c, @"b"); state(c);
    r->noEnd = YES;
    STEP("no end, leave"); printf(" ret %d", [w makeFirstResponder: nil]); state(c);
    STEP("endEditingFor nil"); [w endEditingFor: nil]; state(c);
    if (ed(c) == nil) { [w makeFirstResponder: c]; STEP("type c"); type(c, @"c"); }
    r->noEnd = NO;
    STEP("leave"); printf(" ret %d", [w makeFirstResponder: nil]); state(c);
    STEP("focus, leave without a change"); [w makeFirstResponder: c]; [w makeFirstResponder: nil]; state(c);
    [(NSTextField *) c setDelegate: nil]; [c removeFromSuperview]; printf("\n");
}
static NSMatrix *matrix(NSMatrixMode mode) {
    NSTextFieldCell *cell = [[[NSTextFieldCell alloc] initTextCell: @""] autorelease]; [cell setEditable: YES];
    NSMatrix *m = [[[NSMatrix alloc] initWithFrame: NSMakeRect(10, 50, 150, 48) mode: mode prototype: cell numberOfRows: 2 numberOfColumns: 1] autorelease];
    return m;
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; r = [[R alloc] init];
    w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    run("field", [[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 150, 24)] autorelease]);
    run("textview", [[[NSTextView alloc] initWithFrame: NSMakeRect(10, 10, 150, 80)] autorelease]);
    for (int mode = 0; mode < 4; mode++) {
        NSMatrix *m = matrix(mode); printf("matrix mode %d: selected row %d, key cell row ", mode, (int) [m selectedRow]);
        NSInteger row = -1, col = -1; if ([m keyCell]) [m getRow: &row column: &col ofCell: [m keyCell]]; printf("%d; ", (int) row); run("", m);
    }
    NSMatrix *m = matrix(NSRadioModeMatrix); [m setDelegate: (id) r]; [[w contentView] addSubview: m]; r->noBegin = r->noEnd = NO;
    printf("two cells"); STEP("select 0"); [m selectTextAtRow: 0 column: 0]; state(m); type(m, @"a"); r->noEnd = YES;
    STEP("no end, select 1"); printf(" ret %d", [m selectTextAtRow: 1 column: 0] != nil); printf(" row %d", (int) [m selectedRow]); state(m);
    r->noEnd = NO; STEP("yes, select 1"); printf(" ret %d", [m selectTextAtRow: 1 column: 0] != nil); printf(" row %d", (int) [m selectedRow]); state(m);
    printf("\ndone\n");
} return 0; }
