// CFLAGS: -framework Cocoa
// fixFontAttributeInRange: gives a composed character sequence one font. The sequences below need the emoji font, or a font
// other than Helvetica that has all of it. Expected values: macOS 26. In Darling this needs an installed emoji font with
// colour bitmaps, such as Noto Color Emoji.
#import <Cocoa/Cocoa.h>
#include <stdio.h>

static int failures;
#define CHECK(condition, what) do { if (!(condition)) { \
    printf("FAIL %s: %s\n", what, #condition); failures++; \
} } while (0)

static BOOL isEmoji(NSFont *font) {
    return ([[font fontDescriptor] symbolicTraits] & kCTFontTraitColorGlyphs) != 0;
}

static NSMutableAttributedString *fixed(NSString *text, NSRange range) {
    NSFont *font = [NSFont fontWithName: @"Helvetica" size: 20];
    NSDictionary *attributes = [NSDictionary dictionaryWithObject: font forKey: NSFontAttributeName];
    NSMutableAttributedString *string =
            [[[NSMutableAttributedString alloc] initWithString: text attributes: attributes] autorelease];
    [string fixFontAttributeInRange: range];
    return string;
}

// The text stands between two letters, which keep their font.
static void checkText(const char *what, NSString *sequence, BOOL emoji) {
    NSUInteger length = [sequence length];
    NSString *text = [NSString stringWithFormat: @"a%@b", sequence];
    NSMutableAttributedString *string = fixed(text, NSMakeRange(0, length + 2));
    NSFont *first = [string attribute: NSFontAttributeName atIndex: 1 effectiveRange: NULL];
    CHECK(isEmoji(first) == emoji, what);
    CHECK([first pointSize] == 20, what);
    for (NSUInteger i = 0; i < length + 2; i++) {
        NSFont *font = [string attribute: NSFontAttributeName atIndex: i effectiveRange: NULL];
        if (i > 0 && i <= length)
            CHECK([[font fontName] isEqual: [first fontName]], what);
        else
            CHECK(!isEmoji(font), what);
    }
}

int main(void) {
    @autoreleasepool {
        checkText("heart", @"\u2764", NO);
        checkText("heart as emoji", @"\u2764\uFE0F", YES);
        checkText("heart as text", @"\u2764\uFE0E", NO);
        checkText("flag", @"\U0001F1E9\U0001F1EA", YES);
        checkText("family", @"\U0001F468\u200D\U0001F469\u200D\U0001F467", YES);
        checkText("keycap", @"1\uFE0F\u20E3", YES);
        checkText("skin tone", @"\U0001F44D\U0001F3FD", YES);
        checkText("heart on fire", @"\u2764\uFE0F\u200D\U0001F525", YES);
        checkText("accent", @"e\u0301", NO);
        checkText("Hebrew with a point", @"\u05D0\u05B8", NO);

        // A range that ends inside a sequence is extended to all of it.
        NSMutableAttributedString *string = fixed(@"\U0001F468\u200D\U0001F469", NSMakeRange(0, 2));
        CHECK(isEmoji([string attribute: NSFontAttributeName atIndex: 4 effectiveRange: NULL]), "part of a sequence");

        // So is a run of attributes.
        string = fixed(@"\U0001F468\u200D\U0001F469x", NSMakeRange(0, 0));
        [string addAttribute: NSFontAttributeName value: [NSFont fontWithName: @"Courier" size: 20] range: NSMakeRange(2, 4)];
        [string fixFontAttributeInRange: NSMakeRange(0, 6)];
        for (NSUInteger i = 0; i < 5; i++)
            CHECK(isEmoji([string attribute: NSFontAttributeName atIndex: i effectiveRange: NULL]), "two fonts");
        CHECK(!isEmoji([string attribute: NSFontAttributeName atIndex: 5 effectiveRange: NULL]), "two fonts");
    }
    printf(failures == 0 ? "PASS\n" : "%d failures\n", failures);
    return failures == 0 ? 0 : 1;
}
