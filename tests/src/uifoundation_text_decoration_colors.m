// Underline and strikethrough use their own colour attribute, and without one the foreground colour, with temporary
// attributes (syntax colouring) laid over the storage attributes. Documented in NSAttributedString "Character
// Attributes" and NSLayoutManager "Temporary attributes". Before the fix strikethrough read NSUnderlineColorAttributeName
// and fell back to the default text colour. The text is spaces so that only the decoration line leaves ink.
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <stdlib.h>

static int failures;
static void expect(BOOL ok, const char *what)
{
    if (!ok) { fprintf(stderr, "FAIL: %s\n", what); failures++; }
}

// Draws spaces with the attributes into a flipped 200x60 bitmap and returns the number of pixels dominated by one channel
// (0 red, 1 green, 2 blue). The decoration line is not pixel aligned, so it is anti-aliased into a tint of its colour.
static int inkDominatedBy(NSDictionary *attributes, NSDictionary *temporary, int channel)
{
    NSTextStorage *storage = [[[NSTextStorage alloc] initWithString:@"        " attributes:attributes] autorelease];
    NSLayoutManager *layout = [[[NSLayoutManager alloc] init] autorelease];
    NSTextContainer *container = [[[NSTextContainer alloc] initWithContainerSize:NSMakeSize(200, 1e6)] autorelease];
    [layout addTextContainer:container];
    [storage addLayoutManager:layout];
    if (temporary != nil)
        [layout addTemporaryAttributes:temporary forCharacterRange:NSMakeRange(0, [storage length])];
    NSRange glyphs = [layout glyphRangeForTextContainer:container];

    int w = 200, h = 60;
    unsigned char *px = calloc(w * h, 4);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(px, w, h, 8, w * 4, cs, kCGImageAlphaPremultipliedLast);
    CGContextSetRGBFillColor(ctx, 1, 1, 1, 1);
    CGContextFillRect(ctx, CGRectMake(0, 0, w, h));
    CGContextTranslateCTM(ctx, 0, h);
    CGContextScaleCTM(ctx, 1, -1);
    NSGraphicsContext *gc = [NSGraphicsContext graphicsContextWithGraphicsPort:ctx flipped:YES];
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext:gc];
    [layout drawGlyphsForGlyphRange:glyphs atPoint:NSZeroPoint];
    [NSGraphicsContext restoreGraphicsState];
    int n = 0;
    for (int i = 0; i < w * h; i++) {
        unsigned char *p = px + i * 4;
        int others = 0;
        for (int c = 0; c < 3; c++)
            if (c != channel && p[c] > others)
                others = p[c];
        if (p[channel] - others > 40)
            n++;
    }
    CGContextRelease(ctx);
    CGColorSpaceRelease(cs);
    free(px);
    return n;
}

int main(void)
{
    @autoreleasepool {
        NSFont *font = [NSFont fontWithName:@"Helvetica" size:30];
        NSNumber *single = @(NSUnderlineStyleSingle);
        NSColor *red = [NSColor colorWithDeviceRed:1 green:0 blue:0 alpha:1];
        NSColor *blue = [NSColor colorWithDeviceRed:0 green:0 blue:1 alpha:1];
        NSColor *green = [NSColor colorWithDeviceRed:0 green:1 blue:0 alpha:1];

        int plain = inkDominatedBy(@{ NSFontAttributeName : font, NSForegroundColorAttributeName : blue }, nil, 2);
        expect(plain == 0, "spaces leave no ink without a decoration");

        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSStrikethroughStyleAttributeName : single,
                          NSStrikethroughColorAttributeName : red, NSForegroundColorAttributeName : blue },
                       nil, 0) > 20,
               "strikethrough uses NSStrikethroughColorAttributeName");
        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSStrikethroughStyleAttributeName : single,
                          NSStrikethroughColorAttributeName : red, NSUnderlineColorAttributeName : green,
                          NSForegroundColorAttributeName : blue },
                       nil, 1) == 0,
               "strikethrough ignores NSUnderlineColorAttributeName");
        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSStrikethroughStyleAttributeName : single,
                          NSForegroundColorAttributeName : blue },
                       nil, 2) > 20,
               "strikethrough without a colour uses the foreground colour");
        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSStrikethroughStyleAttributeName : single,
                          NSForegroundColorAttributeName : blue },
                       @{ NSForegroundColorAttributeName : red }, 0) > 20,
               "strikethrough without a colour follows a temporary foreground colour");
        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSStrikethroughStyleAttributeName : single,
                          NSStrikethroughColorAttributeName : red, NSForegroundColorAttributeName : blue },
                       @{ NSStrikethroughColorAttributeName : green }, 1) > 20,
               "a temporary strikethrough colour overrides the stored one");

        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSUnderlineStyleAttributeName : single,
                          NSUnderlineColorAttributeName : red, NSForegroundColorAttributeName : blue },
                       nil, 0) > 20,
               "underline uses NSUnderlineColorAttributeName");
        expect(inkDominatedBy(@{ NSFontAttributeName : font, NSUnderlineStyleAttributeName : single,
                          NSForegroundColorAttributeName : blue },
                       @{ NSForegroundColorAttributeName : red }, 0) > 20,
               "underline without a colour follows a temporary foreground colour");
    }
    return failures ? 1 : 0;
}
