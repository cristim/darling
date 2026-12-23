// CFLAGS: -framework Cocoa
// darlinghq/darling#1573: digits are blank where a program asks for Lucida Grande and no Apple font is installed.
#import <Cocoa/Cocoa.h>
#include <stdio.h>

static int ink(NSString *text, NSFont *font) {
	NSBitmapImageRep *image = [[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:60 pixelsHigh:60 bitsPerSample:8
		samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0] autorelease];
	memset([image bitmapData], 0, [image bytesPerRow] * 60);
	[NSGraphicsContext saveGraphicsState];
	[NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:image]];
	[text drawAtPoint:NSMakePoint(10, 10) withAttributes:@{NSFontAttributeName: font, NSForegroundColorAttributeName: [NSColor blackColor]}];
	[[NSGraphicsContext currentContext] flushGraphics];
	[NSGraphicsContext restoreGraphicsState];
	int count = 0;
	for (NSInteger i = 0; i < [image bytesPerRow] * 60; i++)
		count += [image bitmapData][i] != 0;
	return count;
}

int main(void) {
	NSAutoreleasePool *pool = [NSAutoreleasePool new];
	[NSApplication sharedApplication];
	int blank = 0;
	for (NSString *name in @[@"LucidaGrande", @"Lucida Grande", @"LucidaGrande-Bold", @"Helvetica", @"Monaco", @"system"]) {
		NSFont *font = [name isEqual:@"system"] ? [NSFont systemFontOfSize:24] : [NSFont fontWithName:name size:24];
		if (font == nil) {
			// Where fontWithName: gives nil a program falls back to its own choice; only shown.
			printf("%s: no such font\n", [name UTF8String]);
			continue;
		}
		printf("%s is %s:", [name UTF8String], [[font fontName] UTF8String]);
		int space = ink(@" ", font);
		for (int digit = 0; digit < 10; digit++) {
			int count = ink([NSString stringWithFormat:@"%d", digit], font);
			printf(" %d", count);
			blank += count <= space;
		}
		printf(" (space %d)\n", space);
	}
	printf("RESULT 1573: %d blank digits\n", blank);
	[pool drain];
	return blank != 0;
}
