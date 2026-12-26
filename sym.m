// Copyright (C) 2026 Lubos Dolezel
//
// +[NSImage imageWithSystemSymbolName:accessibilityDescription:] draws the shape of the named symbol. The
// documentation (https://developer.apple.com/documentation/appkit/nsimage/init(systemsymbolname:accessibilitydescription:))
// names the symbol by its SF Symbols name; the shape drawn for "plus" is a plus sign (two bars crossing at the
// centre, nothing in the corners), for "xmark" a cross of two diagonal strokes (nothing at the middles of the
// edges), and for "magnifyingglass" a lens with a handle towards the bottom right. Observed on macOS 26.7.3
// (x86_64) by drawing the template image in black into a 32 x 32 bitmap: for "plus" the centre and the
// middles of the four arms are opaque and the four corners clear; for "xmark" the centre is opaque and the
// middle of the top edge clear; for "magnifyingglass" the bottom right corner region has ink and the top right
// corner is clear.
// Build: clang -framework AppKit appkit-system-symbol-glyphs.m (no ARC)
#import <AppKit/AppKit.h>
#include <stdio.h>
#include <string.h>

static int failures;
#define CHECK(c) do { printf("%s %s\n", (c) ? "ok  " : "FAIL", #c); if (!(c)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)

// The symbol drawn into a 32 x 32 RGBA bitmap; pixel (x, y) from the top left.
static NSBitmapImageRep *render(NSString *name) {
    NSImage *image = [NSImage imageWithSystemSymbolName: name accessibilityDescription: nil];
    if (image == nil)
        return nil;
    NSBitmapImageRep *rep = [[[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 32 pixelsHigh: 32
            bitsPerSample: 8 samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSDeviceRGBColorSpace
            bytesPerRow: 128 bitsPerPixel: 32] autorelease];
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext: [NSGraphicsContext graphicsContextWithBitmapImageRep: rep]];
    [[NSColor blackColor] set];
    [image drawInRect: NSMakeRect(0, 0, 32, 32) fromRect: NSZeroRect operation: NSCompositingOperationSourceOver fraction: 1];
    [NSGraphicsContext restoreGraphicsState];
    return rep;
}

// Whether any pixel of the 5 x 5 block around (x, y) has alpha above 100 / is clear.
static BOOL inkAround(NSBitmapImageRep *rep, int x, int y) {
    for (int dy = -2; dy <= 2; dy++)
        for (int dx = -2; dx <= 2; dx++)
            if ([rep bitmapData][(y + dy) * [rep bytesPerRow] + (x + dx) * 4 + 3] > 100)
                return YES;
    return NO;
}

static BOOL clearAround(NSBitmapImageRep *rep, int x, int y) {
    for (int dy = -1; dy <= 1; dy++)
        for (int dx = -1; dx <= 1; dx++)
            if ([rep bitmapData][(y + dy) * [rep bytesPerRow] + (x + dx) * 4 + 3] > 40)
                return NO;
    return YES;
}

static BOOL clearAt(NSBitmapImageRep *rep, int x, int y) {
    return [rep bitmapData][y * [rep bytesPerRow] + x * 4 + 3] <= 40;
}

static BOOL sameBitmap(NSBitmapImageRep *a, NSBitmapImageRep *b) {
    return a != nil && b != nil && memcmp([a bitmapData], [b bitmapData], 32 * [a bytesPerRow]) == 0;
}

int main(void) {
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    [NSApplication sharedApplication];
    for (NSString *n in @[ @"list.triangle", @"person.crop.circle", @"plus", @"list.made.up.name" ])
        printf("name %s %d\n", [n UTF8String], [NSImage imageWithSystemSymbolName: n accessibilityDescription: nil] != nil);
    for (NSString *name in @[ @"list.triangle", @"person.crop.circle" ])
        { CHECK([[NSImage imageWithSystemSymbolName: name accessibilityDescription: nil] isTemplate]); }

    // Three lines, each with a triangle before it.
    NSBitmapImageRep *list = render(@"list.triangle");
    { CHECK(list != nil); }
    if (list != nil) {
        for (int y = 7; y <= 25; y += 9)
            { CHECK(inkAround(list, 5, y)); CHECK(inkAround(list, 22, y)); CHECK(clearAt(list, 10, y)); }
        { CHECK(clearAt(list, 5, 11)); CHECK(clearAround(list, 22, 11)); CHECK(clearAt(list, 5, 20)); CHECK(clearAround(list, 22, 21)); }
    }

    // A head and shoulders in a circle, with room between them.
    NSBitmapImageRep *person = render(@"person.crop.circle");
    { CHECK(person != nil); }
    if (person != nil) {
        { CHECK(inkAround(person, 16, 4)); CHECK(inkAround(person, 4, 16)); CHECK(inkAround(person, 28, 16)); CHECK(inkAround(person, 16, 28)); }
        { CHECK(!clearAt(person, 16, 13)); CHECK(!clearAt(person, 16, 24)); CHECK(clearAt(person, 16, 18)); }
        { CHECK(clearAround(person, 8, 11)); CHECK(clearAround(person, 24, 11)); CHECK(clearAround(person, 3, 3)); CHECK(clearAround(person, 28, 28)); }
    }

    (void)sameBitmap;
    printf("done-sym failures %d\n", failures);
    [pool release];
    return 0;
}
