// CFLAGS: -framework AppKit
// Copyright (C) 2026 Lubos Dolezel
//
// All glyphs of a line have a line fragment rectangle of the same height at the same place, however many fonts, colours and
// directions the line has. The expected values derive from a plain line, so the test also runs on macOS.
#import <AppKit/AppKit.h>
#include <math.h>
#include <stdio.h>

static int failures;

static BOOL near(CGFloat a, CGFloat b) { return fabs(a - b) < 0.01; }

static void checkLines(const char *name, NSString *string, NSUInteger lineLength, NSTextAlignment alignment, NSWritingDirection direction) {
    NSFont *font = [NSFont fontWithName: @"Helvetica" size: 20];
    NSMutableParagraphStyle *style = [[[NSMutableParagraphStyle alloc] init] autorelease];
    [style setLineSpacing: 5];
    [style setParagraphSpacingBefore: 3];
    [style setParagraphSpacing: 7];
    [style setAlignment: alignment];
    [style setBaseWritingDirection: direction];
    NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys: font, NSFontAttributeName, style, NSParagraphStyleAttributeName, nil];
    NSTextStorage *storage = [[[NSTextStorage alloc] initWithString: string attributes: attributes] autorelease];
    NSLayoutManager *manager = [[[NSLayoutManager alloc] init] autorelease];
    NSTextContainer *container = [[[NSTextContainer alloc] initWithContainerSize: NSMakeSize(300, 1e6)] autorelease];
    [container setLineFragmentPadding: 0];
    [manager addTextContainer: container];
    [storage addLayoutManager: manager];
    // Two of the letters of each line have a colour of their own.
    for (NSUInteger start = 0; start < [string length]; start += lineLength)
        [storage addAttribute: NSForegroundColorAttributeName value: [NSColor redColor] range: NSMakeRange(start + 1, 2)];
    [manager ensureLayoutForTextContainer: container];

    CGFloat height = [manager defaultLineHeightForFont: font], top = 0;
    for (NSUInteger start = 0; start < [string length]; start += lineLength) {
        // Spacing before the first paragraph of a container does not count.
        CGFloat before = start > 0 ? 3 : 0, expected = before + height + 5 + 7;
        for (NSUInteger glyph = start; glyph < start + lineLength; glyph++) {
            NSRect line = [manager lineFragmentRectForGlyphAtIndex: glyph effectiveRange: NULL];
            NSRect used = [manager lineFragmentUsedRectForGlyphAtIndex: glyph effectiveRange: NULL];
            if (!near(line.origin.y, top) || !near(line.size.height, expected)) {
                printf("FAIL %s: glyph %lu has a line at %g, height %g, expected %g and %g\n", name, (unsigned long) glyph, line.origin.y,
                       line.size.height, top, expected);
                failures++;
            }
            if (!near(used.origin.y, top + before) || !near(used.size.height, height + 5)) {
                printf("FAIL %s: glyph %lu has a used part at %g, height %g, expected %g and %g\n", name, (unsigned long) glyph,
                       used.origin.y, used.size.height, top + before, height + 5);
                failures++;
            }
        }
        top += expected;
    }
}

int main(void) {
    @autoreleasepool {
        checkLines("left", @"abcde\nabcde\nabcde\n", 6, NSLeftTextAlignment, NSWritingDirectionLeftToRight);
        checkLines("centered", @"abcde\nabcde\n", 6, NSCenterTextAlignment, NSWritingDirectionLeftToRight);
        checkLines("right", @"abcde\nabcde\n", 6, NSRightTextAlignment, NSWritingDirectionLeftToRight);
        checkLines("justified", @"ab de\nab de\n", 6, NSJustifiedTextAlignment, NSWritingDirectionLeftToRight);
        checkLines("two directions", @"\u05D0\u05D1\u05D2 ab\n\u05D0\u05D1\u05D2 ab\n", 7, NSNaturalTextAlignment, NSWritingDirectionRightToLeft);
    }
    if (failures == 0)
        printf("PASS\n");
    else
        printf("%d failures\n", failures);
    return failures != 0;
}
