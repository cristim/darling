// CFLAGS: -framework AppKit
// The horizontal alignment that goes with each public alignment, both ways, and where the text is drawn.
#import <AppKit/AppKit.h>

@interface NSParagraphStyle (HorizontalAlignment)
- (NSInteger) horizontalAlignment;
@end
@interface NSMutableParagraphStyle (HorizontalAlignment)
- (void) setHorizontalAlignment: (NSInteger) alignment;
@end

static double startOfLine(NSParagraphStyle *style) {
    NSTextStorage *storage = [[NSTextStorage alloc] initWithString: @"W"
            attributes: @{NSFontAttributeName: [NSFont fontWithName: @"Helvetica" size: 12], NSParagraphStyleAttributeName: style}];
    NSLayoutManager *manager = [NSLayoutManager new];
    NSTextContainer *container = [[NSTextContainer alloc] initWithContainerSize: NSMakeSize(200, 1000)];
    [container setLineFragmentPadding: 0];
    [manager addTextContainer: container];
    [storage addLayoutManager: manager];
    [manager glyphRangeForTextContainer: container];
    return [manager lineFragmentUsedRectForGlyphAtIndex: 0 effectiveRange: NULL].origin.x;
}

int main(void) {
    @autoreleasepool {
#if defined(__arm64__)
        printf("arm64\n");
#else
        printf("x86_64\n");
#endif
        printf("left %ld center %ld right %ld justified %ld natural %ld\n", (long) NSTextAlignmentLeft, (long) NSTextAlignmentCenter,
                (long) NSTextAlignmentRight, (long) NSTextAlignmentJustified, (long) NSTextAlignmentNatural);
        for (NSInteger value = 0; value <= 4; value++) {
            NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
            [style setAlignment: (NSTextAlignment) value];
            printf("alignment %ld: horizontal %ld x %.1f\n", (long) value, (long) [style horizontalAlignment], startOfLine(style));
        }
        for (NSInteger value = -1; value <= 6; value++) {
            for (int before = 0; before < 2; before++) {
                NSMutableParagraphStyle *style = [NSMutableParagraphStyle new];
                if (before)
                    [style setAlignment: NSTextAlignmentJustified];
                [style setHorizontalAlignment: value];
                printf("horizontal %ld after %s: alignment %ld horizontal %ld x %.1f\n", (long) value, before ? "justified" : "natural",
                        (long) [style alignment], (long) [style horizontalAlignment], startOfLine(style));
            }
        }
    }
    return 0;
}
