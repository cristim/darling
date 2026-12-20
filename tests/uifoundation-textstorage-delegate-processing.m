// CFLAGS: -framework AppKit
// Guest test: -[NSTextStorage processEditing] sends the NSTextStorageDelegate methods
// -textStorage:willProcessEditing:range:changeInLength: and -textStorage:didProcessEditing:range:changeInLength:
// (macOS 10.11 and later) to a delegate that implements them, once per processing, with the edited mask, edited range
// and change in length of the processing. Notes' note object is the delegate of its editor's text storage and
// implements only these methods; without them its title stayed "New Note" while the text changed.
// Provenance: NSTextStorage.h and the NSTextStorageDelegate documentation (public). The order of a delegate method and
// the notification of the same phase is not asserted, nor whether a character edit alone also reports attributes
// (both unprobed).
//
// Built without ARC (-fno-objc-arc). Prints PASS or FAIL lines, then ALL PASSED or FAILED n.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <string.h>

static int failures;
#define CHECK(c) do { if (c) printf("PASS %s\n", #c); else { printf("FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)

@interface ModernDelegate : NSObject <NSTextStorageDelegate> {
@public
    int willCount, didCount;
    NSTextStorageEditActions willMask, didMask;
    NSRange willRange, didRange;
    NSInteger willDelta, didDelta;
    char order[16];
    int orderLen;
}
@end

@implementation ModernDelegate
- (void) textStorage: (NSTextStorage *) storage willProcessEditing: (NSTextStorageEditActions) mask
               range: (NSRange) range changeInLength: (NSInteger) delta {
    willCount++;
    willMask = mask;
    willRange = range;
    willDelta = delta;
    if (orderLen < 15) order[orderLen++] = 'w';
}
- (void) textStorage: (NSTextStorage *) storage didProcessEditing: (NSTextStorageEditActions) mask
               range: (NSRange) range changeInLength: (NSInteger) delta {
    didCount++;
    didMask = mask;
    didRange = range;
    didDelta = delta;
    if (orderLen < 15) order[orderLen++] = 'd';
}
@end

int main(void) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    NSTextStorage *storage = [[NSTextStorage alloc] initWithString: @"New Note"];
    ModernDelegate *delegate = [ModernDelegate new];
    [storage setDelegate: delegate];

    // One unbatched character edit: replace "New Note" by "Table test"
    [storage replaceCharactersInRange: NSMakeRange(0, 8) withString: @"Table test"];
    CHECK(delegate->willCount == 1);
    CHECK(delegate->didCount == 1);
    CHECK(strcmp(delegate->order, "wd") == 0);
    CHECK((delegate->didMask & NSTextStorageEditedCharacters) != 0);
    CHECK(NSEqualRanges(delegate->didRange, NSMakeRange(0, 10)));
    CHECK(delegate->didDelta == 2);
    CHECK((delegate->willMask & NSTextStorageEditedCharacters) != 0);
    CHECK(NSEqualRanges(delegate->willRange, NSMakeRange(0, 10)));
    CHECK(delegate->willDelta == 2);
    CHECK([[storage string] isEqualToString: @"Table test"]);

    // A batched character and attribute edit is processed once, at the final endEditing
    delegate->willCount = delegate->didCount = 0;
    [storage beginEditing];
    [storage replaceCharactersInRange: NSMakeRange(10, 0) withString: @"!"];
    [storage addAttribute: NSForegroundColorAttributeName value: [NSColor redColor] range: NSMakeRange(0, 5)];
    CHECK(delegate->didCount == 0);
    [storage endEditing];
    CHECK(delegate->willCount == 1);
    CHECK(delegate->didCount == 1);
    CHECK(delegate->didMask == (NSTextStorageEditedCharacters | NSTextStorageEditedAttributes));
    CHECK(NSEqualRanges(delegate->didRange, NSMakeRange(0, 11)));
    CHECK(delegate->didDelta == 1);

    // No delegate methods after the delegate is removed
    delegate->willCount = delegate->didCount = 0;
    [storage setDelegate: nil];
    [storage replaceCharactersInRange: NSMakeRange(0, 1) withString: @"t"];
    CHECK(delegate->willCount == 0 && delegate->didCount == 0);

    [storage release];
    [delegate release];
    [pool release];
    if (failures) printf("FAILED %d\n", failures); else printf("ALL PASSED\n");
    return failures ? 1 : 0;
}
