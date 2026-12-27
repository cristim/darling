// Three private AppKit classes that Mail links. Also passes on macOS 26.7.3.
// Prints PASS, or the failures with a non-zero exit status.
#import <AppKit/AppKit.h>
#include <stdio.h>

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { printf("FAIL line %d: %s\n", __LINE__, #__VA_ARGS__); failures++; } } while (0)

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        Class history = NSClassFromString(@"NSInputContextHistory");
        CHECK(history != Nil && [history superclass] == [NSObject class]);
        CHECK([[[history new] autorelease] isMemberOfClass: history]);

        NSView *overlay = [[[NSClassFromString(@"NSTextIndicatorOverlay") alloc] initWithFrame: NSMakeRect(1, 2, 30, 40)] autorelease];
        CHECK([overlay superclass] == [NSView class] && NSEqualRects([overlay frame], NSMakeRect(1, 2, 30, 40)));
        CHECK([overlay isFlipped] && ![overlay isOpaque] && [overlay wantsLayer]);

        Class bitmapContext = NSClassFromString(@"NSBitmapGraphicsContext");
        CHECK([bitmapContext isSubclassOfClass: [NSGraphicsContext class]]);
        NSBitmapImageRep *rep = [[[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 8 pixelsHigh: 8 bitsPerSample: 8
            samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSDeviceRGBColorSpace bytesPerRow: 0 bitsPerPixel: 0] autorelease];
        NSGraphicsContext *context = [NSGraphicsContext graphicsContextWithBitmapImageRep: rep];
        CHECK([context isMemberOfClass: bitmapContext]);
        NSGraphicsContext *flipped = [NSGraphicsContext graphicsContextWithCGContext: [context CGContext] flipped: YES];
        CHECK([flipped isMemberOfClass: bitmapContext] && [flipped isFlipped]);

        // A context that does not draw into a bitmap is of another class.
        CGContextRef pdf = CGPDFContextCreate(CGDataConsumerCreateWithCFData((CFMutableDataRef)[NSMutableData data]), NULL, NULL);
        CHECK(pdf != NULL);
        CHECK(![[NSGraphicsContext graphicsContextWithCGContext: pdf flipped: NO] isKindOfClass: bitmapContext]);
        CGContextRelease(pdf);

        // It still draws.
        [NSGraphicsContext saveGraphicsState];
        [NSGraphicsContext setCurrentContext: context];
        CHECK([NSGraphicsContext currentContext] == context);
        [[NSColor colorWithDeviceRed: 1 green: 0 blue: 0 alpha: 1] set];
        NSRectFill(NSMakeRect(0, 0, 8, 8));
        [context flushGraphics];
        [NSGraphicsContext restoreGraphicsState];
        NSColor *color = [rep colorAtX: 4 y: 4];
        CHECK([color redComponent] > 0.9 && [color greenComponent] < 0.1 && [color alphaComponent] > 0.9);
    }
    puts(failures ? "FAILED" : "PASS");
    return failures != 0;
}
