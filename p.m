// Black-box probe of public AppKit: which changes ask the delegate before editing begins. Prints message names, lengths and booleans.
#import <AppKit/AppKit.h>
#include <stdio.h>
static BOOL noBegin, noEnd, noChange, leaveInBegin, typeInBegin, clearInBegan; static NSWindow *w; static id V;
static NSTextView *ed(id v) { return [v isKindOfClass: [NSTextView class]] ? v : (NSTextView *) [v currentEditor]; }
static void type(id v, NSString *s) { [ed(v) insertText: s replacementRange: NSMakeRange(NSNotFound, 0)]; }
@interface R : NSObject @end
@implementation R
- (BOOL) b { printf(" begin?"); if (leaveInBegin) { leaveInBegin = NO; [w makeFirstResponder: nil]; } if (typeInBegin) { typeInBegin = NO; type(V, @"Q"); } return !noBegin; }
- (BOOL) e { printf(" end?"); return !noEnd; }
- (void) controlTextDidBeginEditing: (NSNotification *) n { printf(" began"); if (clearInBegan) [ed(V) setString: @""]; }
- (void) controlTextDidChange: (NSNotification *) n { printf(" changed"); }
- (void) controlTextDidEndEditing: (NSNotification *) n { printf(" ended"); }
- (BOOL) control: (NSControl *) c textShouldBeginEditing: (NSText *) t { return [self b]; }
- (BOOL) control: (NSControl *) c textShouldEndEditing: (NSText *) t { return [self e]; }
- (BOOL) control: (NSControl *) c didFailToFormatString: (NSString *) s errorDescription: (NSString *) d { printf(" badformat"); return NO; }
- (void) comboBoxSelectionDidChange: (NSNotification *) n { printf(" selection"); }
- (void) textDidBeginEditing: (NSNotification *) n { printf(" began"); if (clearInBegan) [ed(V) setString: @""]; }
- (void) textDidChange: (NSNotification *) n { printf(" changed"); }
- (void) textDidEndEditing: (NSNotification *) n { printf(" ended"); }
- (BOOL) textShouldBeginEditing: (NSText *) t { return [self b]; }
- (BOOL) textShouldEndEditing: (NSText *) t { return [self e]; }
- (BOOL) textView: (NSTextView *) v shouldChangeTextInRange: (NSRange) r replacementString: (NSString *) s { printf(s ? " change?" : " attributes?"); return !noChange; }
- (NSArray *) textView: (NSTextView *) v completions: (NSArray *) c forPartialWordRange: (NSRange) r indexOfSelectedItem: (NSInteger *) i { return [NSArray arrayWithObjects: @"alphabet", @"alpine", nil]; }
@end
@interface Drag : NSObject { @public NSPasteboard *p; NSPoint at; } @end
@implementation Drag
- (NSWindow *) draggingDestinationWindow { return w; }
- (NSDragOperation) draggingSourceOperationMask { return NSDragOperationCopy; }
- (NSPoint) draggingLocation { return at; } - (NSPoint) draggedImageLocation { return at; } - (NSImage *) draggedImage { return nil; }
- (NSPasteboard *) draggingPasteboard { return p; } - (id) draggingSource { return nil; } - (NSInteger) draggingSequenceNumber { return 1; }
- (NSInteger) numberOfValidItemsForDrop { return 1; } - (void) setNumberOfValidItemsForDrop: (NSInteger) n {} - (BOOL) animatesToDestination { return NO; } - (void) setAnimatesToDestination: (BOOL) b {}
- (NSInteger) draggingFormation { return 0; } - (void) setDraggingFormation: (NSInteger) f {} - (NSInteger) springLoadingHighlight { return 0; } - (void) resetSpringLoading {}
- (void) slideDraggedImageTo: (NSPoint) p {}
- (void) enumerateDraggingItemsWithOptions: (NSUInteger) o forView: (NSView *) v classes: (NSArray *) c searchOptions: (NSDictionary *) s usingBlock: (id) b {}
@end
static R *r;
static NSTextView *fresh(NSString *text, BOOL rich) {
    noBegin = noEnd = noChange = leaveInBegin = typeInBegin = clearInBegan = NO; [w makeFirstResponder: nil]; [V removeFromSuperview];
    NSTextView *v = [[[NSTextView alloc] initWithFrame: NSMakeRect(10, 10, 200, 100)] autorelease]; V = v;
    [v setRichText: rich]; [v setAllowsUndo: YES]; [v setAutomaticQuoteSubstitutionEnabled: NO]; [[w contentView] addSubview: v]; [v setString: text]; [v setDelegate: (id) r];
    [w makeFirstResponder: v]; [v setSelectedRange: NSMakeRange([text length], 0)]; return v;
}
typedef void (^B)(NSTextView *);
static void both(const char *name, NSString *text, BOOL rich, NSRange sel, B block) {
    for (int refuse = 1; refuse >= 0; refuse--) {
        NSTextView *v = fresh(text, rich); if (sel.location != NSNotFound) [v setSelectedRange: sel]; noBegin = refuse;
        NSInteger pc = [[NSPasteboard generalPasteboard] changeCount]; NSColor *c = [v textColor]; NSFont *f = [v font];
        printf("%s, %s:", name, refuse ? "refused" : "agreed");
        @try { block(v); } @catch (id e) { printf(" RAISED"); }
        BOOL same = [[v string] isEqual: text]; NSInteger al = [v alignment];
        printf(" | %s, pasteboard %s, colour %s, font %s, alignment %d, undo %d | leave", same ? "same" : "text changed", pc == [[NSPasteboard generalPasteboard] changeCount] ? "same" : "changed", c == [v textColor] || [c isEqual: [v textColor]] ? "same" : "changed", f == [v font] || [f isEqual: [v font]] ? "same" : "changed", (int) al, [[v undoManager] canUndo]);
        [w makeFirstResponder: nil]; printf("\n");
    }
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; r = [[R alloc] init];
    w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    NSRange N = NSMakeRange(NSNotFound, 0); NSPasteboard *g = [NSPasteboard generalPasteboard];
    both("cut", @"one two", YES, NSMakeRange(0, 3), ^(NSTextView *v) { [v cut: nil]; });
    [g clearContents]; [g setString: @"P" forType: NSPasteboardTypeString];
    both("paste", @"one two", YES, N, ^(NSTextView *v) { [v paste: nil]; });
    both("marked", @"one two", YES, N, ^(NSTextView *v) { [v setMarkedText: @"m" selectedRange: NSMakeRange(1, 0) replacementRange: NSMakeRange(NSNotFound, 0)]; printf(" marked %d", [v hasMarkedText]); [v unmarkText]; });
    both("insertCompletion", @"alp", YES, N, ^(NSTextView *v) { [v insertCompletion: @"alphabet" forPartialWordRange: NSMakeRange(0, 3) movement: NSRightTextMovement isFinal: YES]; });
    both("insertCompletion not final", @"alp", YES, N, ^(NSTextView *v) { [v insertCompletion: @"alphabet" forPartialWordRange: NSMakeRange(0, 3) movement: NSOtherTextMovement isFinal: NO]; });
    both("transpose", @"one two", YES, NSMakeRange(2, 0), ^(NSTextView *v) { [v transpose: nil]; });
    both("transposeWords", @"one two", YES, NSMakeRange(3, 0), ^(NSTextView *v) { [v transposeWords: nil]; });
    both("deleteForward at the end", @"one two", YES, N, ^(NSTextView *v) { [v deleteForward: nil]; });
    both("deleteBackward at the start", @"one two", YES, NSMakeRange(0, 0), ^(NSTextView *v) { [v deleteBackward: nil]; });
    both("deleteToEndOfLine at the end", @"one two", YES, N, ^(NSTextView *v) { [v deleteToEndOfLine: nil]; });
    both("alignment range", @"one two", YES, N, ^(NSTextView *v) { [v setAlignment: NSTextAlignmentRight range: NSMakeRange(0, 7)]; });
    both("alignRight", @"one two", YES, N, ^(NSTextView *v) { [v alignRight: nil]; });
    both("direction range", @"one two", YES, N, ^(NSTextView *v) { [v setBaseWritingDirection: NSWritingDirectionRightToLeft range: NSMakeRange(0, 7)]; });
    NSData *rtf = [[[[NSAttributedString alloc] initWithString: @"R"] autorelease] RTFFromRange: NSMakeRange(0, 1) documentAttributes: [NSDictionary dictionary]];
    both("replace with RTF", @"one two", YES, N, ^(NSTextView *v) { [v replaceCharactersInRange: NSMakeRange(0, 3) withRTF: rtf]; });
    both("replace with string", @"one two", YES, N, ^(NSTextView *v) { [v replaceCharactersInRange: NSMakeRange(0, 3) withString: @"x"]; });
    both("setTextColor", @"one two", NO, N, ^(NSTextView *v) { [v setTextColor: [NSColor redColor]]; });
    both("underline", @"one two", YES, NSMakeRange(0, 3), ^(NSTextView *v) { [v underline: nil]; });
    NSColorPanel *cp = [NSColorPanel sharedColorPanel];
    both("changeColor plain", @"one two", NO, NSMakeRange(0, 3), ^(NSTextView *v) { [cp setColor: [NSColor redColor]]; [v changeColor: cp]; });
    both("changeColor rich", @"one two", YES, NSMakeRange(0, 3), ^(NSTextView *v) { [cp setColor: [NSColor blueColor]]; [v changeColor: cp]; });
    both("insertNewline", @"one", YES, N, ^(NSTextView *v) { [v insertNewline: nil]; });
    for (int refuse = 1; refuse >= 0; refuse--) {
        NSTextView *v = fresh(@"one", YES); type(v, @"x"); [v breakUndoCoalescing]; [w makeFirstResponder: nil]; [w makeFirstResponder: v]; noBegin = refuse;
        printf("\nundo first, %s:", refuse ? "refused" : "agreed"); NSUInteger l = [[v string] length]; [[v undoManager] undo]; printf(" | length %d to %d | leave", (int) l, (int) [[v string] length]); [w makeFirstResponder: nil]; printf("\n");
    }
    NSTextView *v = fresh(@"one", YES); noChange = YES; printf("agrees, refuses the change:"); type(v, @"x"); printf(" | again"); type(v, @"y"); printf(" | leave"); [w makeFirstResponder: nil]; printf("\n");
    v = fresh(@"one", YES); [w makeFirstResponder: nil]; noBegin = YES; printf("not focused after leaving without a change:"); type(v, @"x"); printf(" | length %d", (int) [[v string] length]); noBegin = NO; type(v, @"x"); printf(" | agreed, length %d\n", (int) [[v string] length]);
    v = fresh(@"one", YES); type(v, @"z"); [w makeFirstResponder: nil]; noBegin = YES; printf("\nnot focused after editing:"); type(v, @"x"); printf(" | length %d\n", (int) [[v string] length]);
    fresh(@"", YES); v = [[[NSTextView alloc] initWithFrame: NSMakeRect(10, 10, 200, 100)] autorelease]; [w makeFirstResponder: nil]; [v setDelegate: (id) r]; [[w contentView] addSubview: v]; noBegin = YES; printf("\nnever focused:"); type(v, @"x"); printf(" | length %d", (int) [[v string] length]); noBegin = NO; type(v, @"x"); printf(" | agreed, length %d | again", (int) [[v string] length]); type(v, @"y"); printf("\n"); [v removeFromSuperview];
    v = fresh(@"one", YES); [v setFieldEditor: YES]; printf("field editor Return without a change:"); [v insertNewline: nil]; printf(" first %d | type", [w firstResponder] == v); type(v, @"x"); printf(" | Return"); [v insertNewline: nil]; printf(" | type"); type(v, @"y"); printf(" | Tab"); [v insertTab: nil]; printf(" | leave"); [w makeFirstResponder: nil]; printf("\n");
    v = fresh(@"one", YES); leaveInBegin = YES; printf("leaves in begin:"); type(v, @"x"); printf(" | length %d first %d\n", (int) [[v string] length], [w firstResponder] == v);
    v = fresh(@"one", YES); typeInBegin = YES; printf("types in begin:"); type(v, @"x"); printf(" | length %d | leave", (int) [[v string] length]); [w makeFirstResponder: nil]; printf("\n");
    v = fresh(@"placeholder", YES); clearInBegan = YES; printf("clears in began, type:"); @try { type(v, @"x"); } @catch (id e) { printf(" RAISED"); } printf(" | length %d\n", (int) [[v string] length]);
    v = fresh(@"placeholder", YES); clearInBegan = YES; printf("clears in began, marked:"); @try { [v setMarkedText: @"m" selectedRange: NSMakeRange(1, 0) replacementRange: NSMakeRange(NSNotFound, 0)]; } @catch (id e) { printf(" RAISED"); } printf(" | length %d\n", (int) [[v string] length]);
    v = fresh(@"placeholder", YES); clearInBegan = YES; printf("clears in began, paste:"); @try { [v paste: nil]; } @catch (id e) { printf(" RAISED"); } printf(" | length %d\n", (int) [[v string] length]);
    fresh(@"", YES); [V removeFromSuperview];
    NSTextField *f = [[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 150, 24)] autorelease]; V = f; [[w contentView] addSubview: f]; [f setStringValue: @"abc"]; [f setDelegate: (id) r]; [f setFormatter: [[[NSNumberFormatter alloc] init] autorelease]];
    printf("field, Return without a change:"); [w makeFirstResponder: f]; [ed(f) insertNewline: nil]; printf(" | Tab"); [ed(f) insertTab: nil]; printf("\nfield, number formatter, set by program:"); [w makeFirstResponder: nil]; [w makeFirstResponder: f]; [ed(f) setString: @"abc"]; printf(" ret %d", [w makeFirstResponder: nil]); printf("\nfield, number formatter, typed:"); [w makeFirstResponder: f]; [ed(f) selectAll: nil]; type(f, @"abc"); printf(" ret %d\n", [w makeFirstResponder: nil]); [ed(f) setString: @"1"]; [w makeFirstResponder: nil]; [f removeFromSuperview];
    NSComboBox *c = [[[NSComboBox alloc] initWithFrame: NSMakeRect(10, 10, 150, 26)] autorelease]; V = c; [[w contentView] addSubview: c]; [c addItemsWithObjectValues: [NSArray arrayWithObjects: @"red", @"green", nil]]; [c setDelegate: (id) r];
    printf("combo, select by program:"); [w makeFirstResponder: c]; [c selectItemAtIndex: 1]; printf(" | leave"); [w makeFirstResponder: nil];
    for (int refuse = 1; refuse >= 0; refuse--) { noBegin = NO; [w makeFirstResponder: c]; noBegin = refuse; printf("\ncombo, moveDown, %s:", refuse ? "refused" : "agreed"); [ed(c) doCommandBySelector: @selector(moveDown:)]; printf(" | length %d index %d | again", (int) [[ed(c) string] length], (int) [c indexOfSelectedItem]); [ed(c) doCommandBySelector: @selector(moveDown:)]; printf(" | leave"); [w makeFirstResponder: nil]; }
    printf("\n"); [c removeFromSuperview];
    NSPasteboard *dp = [NSPasteboard pasteboardWithUniqueName]; [dp clearContents]; [dp setString: @"D" forType: NSPasteboardTypeString];
    both("drop", @"one two", YES, N, ^(NSTextView *t) { Drag *d = [[[Drag alloc] init] autorelease]; d->p = dp; d->at = [t convertPoint: NSMakePoint(10, 8) toView: nil]; printf(" entered %d", (int) [t draggingEntered: (id) d]); BOOL ok = [t prepareForDragOperation: (id) d]; printf(" prepare %d", ok); if (ok) printf(" perform %d", [t performDragOperation: (id) d]); });
    printf("done\n");
} return 0; }
