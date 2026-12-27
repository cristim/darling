// CFLAGS: -framework AppKit
//
// A layout manager gets an edit through -processEditingForTextStorage:..., with the range that was edited before the attributes were
// fixed; what the delegate changes after that only adds to the invalidated range. Temporary attributes outside the edited range stay.
// Every expectation was observed on macOS 26 (black-box).
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;

typedef enum { Nothing, ColorEnd, StyleStart } Change;

static void change(NSTextStorage *storage, Change what) {
    if (what == ColorEnd)
        [storage addAttribute: NSForegroundColorAttributeName value: [NSColor redColor] range: NSMakeRange(11, 2)];
    else if (what == StyleStart)
        [storage addAttribute: NSUnderlineStyleAttributeName value: [NSNumber numberWithInt: 1] range: NSMakeRange(0, 1)];
}

@interface Delegate : NSObject <NSTextStorageDelegate> {
@public
    Change will, did;
}
@end

@implementation Delegate
- (void) textStorage: (NSTextStorage *) storage willProcessEditing: (NSTextStorageEditActions) mask range: (NSRange) range
      changeInLength: (NSInteger) delta {
    change(storage, will);
}
- (void) textStorage: (NSTextStorage *) storage didProcessEditing: (NSTextStorageEditActions) mask range: (NSRange) range
      changeInLength: (NSInteger) delta {
    change(storage, did);
}
@end

@interface Layout : NSLayoutManager {
@public
    int calls;
    NSRange edited, invalidated;
    NSInteger delta;
}
@end

@implementation Layout
- (void) processEditingForTextStorage: (NSTextStorage *) storage edited: (NSTextStorageEditActions) mask range: (NSRange) range
                       changeInLength: (NSInteger) change invalidatedRange: (NSRange) invalid {
    calls++;
    edited = range;
    invalidated = invalid;
    delta = change;
    [super processEditingForTextStorage: storage edited: mask range: range changeInLength: change invalidatedRange: invalid];
}
@end

static void expect(const char *what, Change will, Change did, NSRange edited, NSRange invalidated, BOOL keepsMark) {
    NSTextStorage *storage = [[[NSTextStorage alloc] initWithString: @"abcd\nefgh\nijkl" attributes:
            [NSDictionary dictionaryWithObject: [NSFont fontWithName: @"Helvetica" size: 12] forKey: NSFontAttributeName]] autorelease];
    Layout *layout = [[[Layout alloc] init] autorelease];
    NSTextContainer *container = [[[NSTextContainer alloc] initWithContainerSize: NSMakeSize(500, 1e6)] autorelease];
    Delegate *delegate = [[[Delegate alloc] init] autorelease];
    [layout addTextContainer: container];
    [storage addLayoutManager: layout];
    [layout ensureLayoutForTextContainer: container];
    [layout addTemporaryAttribute: @"Mark" value: @"x" forCharacterRange: NSMakeRange(8, 1)];
    delegate->will = will;
    delegate->did = did;
    [storage setDelegate: delegate];

    [storage replaceCharactersInRange: NSMakeRange(2, 0) withString: @"x"];
    if (layout->calls != 1 || layout->delta != 1 || !NSEqualRanges(layout->edited, edited) || !NSEqualRanges(layout->invalidated, invalidated)) {
        failures++;
        printf("FAIL %s: %d calls, delta %ld, edited %s, invalidated %s; expected %s and %s\n", what, layout->calls, (long) layout->delta,
               [NSStringFromRange(layout->edited) UTF8String], [NSStringFromRange(layout->invalidated) UTF8String],
               [NSStringFromRange(edited) UTF8String], [NSStringFromRange(invalidated) UTF8String]);
    }
    BOOL marked = [layout temporaryAttribute: @"Mark" atCharacterIndex: 9 effectiveRange: NULL] != nil;
    if (marked != keepsMark) {
        failures++;
        printf("FAIL %s: the temporary attribute %s\n", what, marked ? "stayed" : "is gone");
    }
    [storage setDelegate: nil];
}

int main(void) {
    @autoreleasepool {
        expect("plain edit", Nothing, Nothing, NSMakeRange(2, 1), NSMakeRange(2, 1), YES);
        expect("change before fixing", ColorEnd, Nothing, NSMakeRange(2, 11), NSMakeRange(2, 11), NO);
        expect("change after fixing", Nothing, ColorEnd, NSMakeRange(2, 1), NSMakeRange(2, 11), YES);
        expect("change after fixing, before the edit", Nothing, StyleStart, NSMakeRange(2, 1), NSMakeRange(0, 3), YES);
    }
    printf(failures ? "FAILED %d\n" : "PASS\n", failures);
    return failures != 0;
}
