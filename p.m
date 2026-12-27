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
    NSRange N = NSMakeRange(NSNotFound, 0);
    fresh(@"", YES); [V removeFromSuperview];
    NSTextField *f = [[[NSTextField alloc] initWithFrame: NSMakeRect(10, 10, 150, 24)] autorelease]; V = f; [[w contentView] addSubview: f]; [f setStringValue: @"abc"]; [f setDelegate: (id) r]; [f setFormatter: [[[NSNumberFormatter alloc] init] autorelease]];
    printf("field, Return without a change:"); [w makeFirstResponder: f]; [ed(f) insertNewline: nil]; printf(" | Tab"); [ed(f) insertTab: nil]; printf("\nfield, number formatter, set by program:"); [w makeFirstResponder: nil]; [w makeFirstResponder: f]; [ed(f) setString: @"abc"]; printf(" ret %d", [w makeFirstResponder: nil]); printf("\nfield, number formatter, typed:"); [w makeFirstResponder: f]; [ed(f) selectAll: nil]; type(f, @"abc"); printf(" ret %d\n", [w makeFirstResponder: nil]); [ed(f) setString: @"1"]; [w makeFirstResponder: nil]; [f removeFromSuperview];
    NSComboBox *c = [[[NSComboBox alloc] initWithFrame: NSMakeRect(10, 10, 150, 26)] autorelease]; V = c; [[w contentView] addSubview: c]; [c addItemsWithObjectValues: [NSArray arrayWithObjects: @"red", @"green", nil]]; [c setDelegate: (id) r];
    printf("combo, select by program:"); [w makeFirstResponder: c]; [c selectItemAtIndex: 1]; printf(" | leave"); [w makeFirstResponder: nil];
    printf("\n"); [c removeFromSuperview];
    NSPasteboard *dp = [NSPasteboard pasteboardWithUniqueName]; [dp clearContents]; [dp setString: @"D" forType: NSPasteboardTypeString];
    both("drop", @"one two", YES, N, ^(NSTextView *t) { Drag *d = [[[Drag alloc] init] autorelease]; d->p = dp; d->at = [t convertPoint: NSMakePoint(10, 8) toView: nil]; printf(" entered %d", (int) [t draggingEntered: (id) d]); BOOL ok = [t prepareForDragOperation: (id) d]; printf(" prepare %d", ok); if (ok) printf(" perform %d", [t performDragOperation: (id) d]); });
    { NSTextView *v = fresh(@"one", YES); type(v, @"x"); printf("\nundo while editing:"); [[v undoManager] undo]; printf(" | leave"); [w makeFirstResponder: nil]; printf("\n"); }
    { NSTextView *v = fresh(@"one", YES); [w makeFirstResponder: nil]; printf("\nunfocused, refuses the end:"); noEnd = YES; type(v, @"x"); printf(" | again"); type(v, @"y"); printf(" | length %d\n", (int) [[v string] length]); }
    { NSTextView *v = fresh(@"one", YES); [w makeFirstResponder: nil]; printf("unfocused, refuses the change:"); noChange = YES; type(v, @"x"); printf(" | again"); type(v, @"y"); printf(" | focus"); noChange = NO; [w makeFirstResponder: v]; type(v, @"z"); printf("\n"); }
    { NSTextView *v = fresh(@"one", YES); [w makeFirstResponder: nil]; printf("\nunfocused, attributes:"); [v alignRight: nil]; printf(" | marked"); [v setMarkedText: @"m" selectedRange: NSMakeRange(1, 0) replacementRange: NSMakeRange(NSNotFound, 0)]; printf(" | unmark"); [v unmarkText]; printf("\n"); }
    printf("done\n");
} return 0; }
