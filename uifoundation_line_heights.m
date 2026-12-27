// CFLAGS: -framework AppKit
//
// The height of a line and the place of its baseline, with the line height attributes of the paragraph style,
// NSBaselineOffsetAttributeName and attachments. Observed on macOS 26 (black-box):
//  - a line is as high as the most that its glyphs need above the baseline plus the most that they need below it. An offset adds to
//    one of the two; an attachment needs what its bounds, or its cell's baseline offset and size, say;
//  - lineHeightMultiple, minimumLineHeight and maximumLineHeight change that height in this order;
//  - what is added or taken is above the glyphs.
// The expected values derive from a plain line of the same font.
#import <AppKit/AppKit.h>
#include <math.h>
#include <stdio.h>

static int failures;
#define CHECK(cond, name) do { if (!(cond)) { failures++; printf("FAIL %s: %s\n", name, #cond); } } while (0)
#define NEAR(a, b) (fabs((double) (a) - (double) (b)) < 0.01)

@interface SizedCell : NSTextAttachmentCell {
@public
    CGFloat y, height;
}
@end
@implementation SizedCell
- (NSSize) cellSize { return NSMakeSize(10, height); }
- (NSPoint) cellBaselineOffset { return NSMakePoint(0, y); }
- (void) drawWithFrame: (NSRect) frame inView: (NSView *) view characterIndex: (NSUInteger) index layoutManager: (NSLayoutManager *) manager {}
@end

@interface RecordingLayoutManager : NSLayoutManager {
@public
    NSRect shown;
}
@end
@implementation RecordingLayoutManager
- (void) showAttachmentCell: (NSCell *) cell inRect: (NSRect) rect characterIndex: (NSUInteger) index { shown = rect; }
@end

static NSFont *font;
static NSMutableAttributedString *text;
static NSMutableParagraphStyle *style;
static NSTextStorage *storage;
static RecordingLayoutManager *manager;
static CGFloat above, below; // of a plain line, from its baseline

static void start(NSString *string) {
    text = [[[NSMutableAttributedString alloc] initWithString: string
                                                   attributes: [NSDictionary dictionaryWithObject: font forKey: NSFontAttributeName]] autorelease];
    style = [[[NSMutableParagraphStyle alloc] init] autorelease];
}

static void set(NSString *name, id value, NSUInteger location, NSUInteger length) {
    [text addAttribute: name value: value range: NSMakeRange(location, length)];
}

static void attach(CGFloat y, CGFloat height, NSUInteger location) {
    NSTextAttachment *attachment = [[[NSTextAttachment alloc] init] autorelease];
    SizedCell *cell = [[[SizedCell alloc] initTextCell: @""] autorelease];
    cell->y = y;
    cell->height = height;
    [attachment setAttachmentCell: cell];
    set(NSAttachmentAttributeName, attachment, location, 1);
}

static void layOut(CGFloat width) {
    [text addAttribute: NSParagraphStyleAttributeName value: style range: NSMakeRange(0, [text length])];
    storage = [[NSTextStorage alloc] initWithAttributedString: text];
    manager = [[RecordingLayoutManager alloc] init];
    NSTextContainer *container = [[[NSTextContainer alloc] initWithContainerSize: NSMakeSize(width, 1e6)] autorelease];
    [container setLineFragmentPadding: 0];
    [manager addTextContainer: container];
    [storage addLayoutManager: manager];
    [manager ensureLayoutForTextContainer: container];
}

static NSRect line(NSUInteger glyph) { return [manager lineFragmentRectForGlyphAtIndex: glyph effectiveRange: NULL]; }
static CGFloat y(NSUInteger glyph) { return [manager locationForGlyphAtIndex: glyph].y; }

// The line of the first glyph has this height, and its glyphs without an offset are this far above its bottom.
static void expectLine(const char *name, CGFloat height, CGFloat bottom) {
    if (!NEAR(line(0).size.height, height) || !NEAR(line(0).size.height - y(0), bottom)) {
        failures++;
        printf("FAIL %s: height %g and %g below the baseline, expected %g and %g\n", name, line(0).size.height, line(0).size.height - y(0),
               height, bottom);
    }
}

static void styled(const char *name, CGFloat multiple, CGFloat minimum, CGFloat maximum, CGFloat height) {
    start(@"First\nSecond");
    [style setLineHeightMultiple: multiple];
    [style setMinimumLineHeight: minimum];
    [style setMaximumLineHeight: maximum];
    layOut(200);
    expectLine(name, height, below);
    CHECK(NEAR(line(6).origin.y, height), name);
    CHECK(NEAR(line(6).size.height, height), name);
}

static void raised(const char *name, CGFloat offset) {
    start(@"First\nSecond");
    set(NSBaselineOffsetAttributeName, [NSNumber numberWithDouble: offset], 2, 2);
    layOut(200);
    expectLine(name, above + below + fabs(offset), below + MAX(-offset, 0));
    CHECK(NEAR(y(2), y(0) - offset), name);
    CHECK(NEAR(y(4), y(0)), name);
    CHECK(NEAR(line(6).size.height, above + below), name);
}

static void attached(const char *name, CGFloat offset, CGFloat height) {
    start(@"ab\uFFFCcd\nnext");
    attach(offset, height, 2);
    layOut(200);
    CGFloat bottom = MAX(below, -offset);
    expectLine(name, MAX(above, offset + height) + bottom, bottom);
    CHECK(NEAR(y(2), y(0) - offset), name);
    CHECK(NEAR(y(3), y(0)), name);
}


static void draw(CGFloat offset, CGFloat height, CGFloat multiple, NSNumber *base, BOOL flipped, CGFloat at) {
    start(@"ab\uFFFCcd"); attach(offset, height, 2); [style setLineHeightMultiple: multiple]; if (base) set(NSBaselineOffsetAttributeName, base, 2, 1); layOut(200);
    NSImage *image = [[[NSImage alloc] initWithSize: NSMakeSize(200, 200)] autorelease]; [image lockFocusFlipped: flipped];
    [manager drawGlyphsForGlyphRange: NSMakeRange(0, 5) atPoint: NSMakePoint(0, at)]; [image unlockFocus];
    NSRect r = manager->shown;
    printf("D y %g h %g multiple %g base %s flipped %d at %g: line h %g loc text %g att %g; drawn y %g..%g\n", offset, height, multiple, base ? [[base description] UTF8String] : "-", flipped, at, line(0).size.height, y(0), y(2), NSMinY(r), NSMaxY(r));
}
int main(void) { @autoreleasepool {
    font = [NSFont fontWithName: @"Helvetica" size: 20];
    for (int f = 1; f >= 0; f--) for (int m = 0; m < 3; m++) for (int o = -4; o <= 4; o += 4) { draw(o, 40, m == 0 ? 0 : m == 1 ? 1.5 : 0.5, nil, f, 0); draw(o, 10, m == 0 ? 0 : m == 1 ? 1.5 : 0.5, nil, f, 0); }
    draw(4, 40, 0, @6, YES, 0); draw(4, 40, 0, @-6, YES, 0); draw(0, 10, 0, @6, YES, 0); draw(4, 40, 0, nil, YES, 30); draw(4, 40, 0, nil, NO, 30);
    } return 0; }
