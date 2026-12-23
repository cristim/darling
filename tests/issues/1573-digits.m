// CFLAGS: -framework Cocoa
// darlinghq/darling#1573: digits are blank where a program asks for Lucida Grande and no Apple font is installed.
// Drawn as text, in a text field and on a button. Exit code: 0 not reproduced, 1 reproduced, 3 cannot tell.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <string.h>

enum { kSide = 60 };

static NSBitmapImageRep *blankImage(void) {
	NSBitmapImageRep *image = [[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:kSide pixelsHigh:kSide bitsPerSample:8
		samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0] autorelease];
	memset([image bitmapData], 0, [image bytesPerRow] * kSide);
	return image;
}

static NSData *drawn(int how, NSString *text, NSFont *font, NSView *parent) {
	NSBitmapImageRep *image = blankImage();
	if (how == 0) {
		[NSGraphicsContext saveGraphicsState];
		[NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:image]];
		[text drawAtPoint:NSMakePoint(10, 10) withAttributes:@{NSFontAttributeName: font, NSForegroundColorAttributeName: [NSColor blackColor]}];
		[[NSGraphicsContext currentContext] flushGraphics];
		[NSGraphicsContext restoreGraphicsState];
	} else {
		NSRect frame = NSMakeRect(0, 0, kSide, kSide);
		NSControl *control = how == 1 ? (NSControl *) [[[NSTextField alloc] initWithFrame:frame] autorelease]
		                              : (NSControl *) [[[NSButton alloc] initWithFrame:frame] autorelease];
		[control setFont:font];
		if (how == 1)
			[control setStringValue:text];
		else
			[(NSButton *) control setTitle:text];
		[parent addSubview:control];
		[control cacheDisplayInRect:frame toBitmapImageRep:image];
		[control removeFromSuperview];
	}
	return [NSData dataWithBytes:[image bitmapData] length:[image bytesPerRow] * kSide];
}

int main(void) {
	NSAutoreleasePool *pool = [NSAutoreleasePool new];
	[NSApplication sharedApplication];
	NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 100, 100) styleMask:NSWindowStyleMaskTitled
	                                                 backing:NSBackingStoreBuffered defer:NO];
	const char *ways[] = { "text", "text field", "button" };
	int lucida = 0, blank = 0, alike = 0, unsure = 0;
	for (NSString *name in @[@"LucidaGrande", @"LucidaGrande-Bold", @"Lucida Grande"]) {
		NSFont *font = [NSFont fontWithName:name size:24];
		if (font == nil) {
			printf("%s: no such font\n", [name UTF8String]);
			continue;
		}
		lucida++;
		for (int how = 0; how < 3; how++) {
			NSData *space = drawn(how, @" ", font, [window contentView]);
			// Letters show whether this way of drawing works here at all.
			NSData *a = drawn(how, @"A", font, [window contentView]);
			int letters = ![a isEqual:space] && ![a isEqual:drawn(how, @"B", font, [window contentView])];
			NSMutableSet *images = [NSMutableSet set];
			int empty = 0;
			for (int digit = 0; digit < 10; digit++) {
				NSData *image = drawn(how, [NSString stringWithFormat:@"%d", digit], font, [window contentView]);
				empty += [image isEqual:space];
				[images addObject:image];
			}
			printf("%s is %s, %s: letters %s, %d blank digits, %d different ones\n", [name UTF8String], [[font fontName] UTF8String],
			       ways[how], letters ? "drawn" : "blank or alike", empty, (int) [images count]);
			if (!letters)
				unsure++;
			else {
				blank += empty;
				alike += [images count] != 10;
			}
		}
	}
	[pool drain];
	if (blank || alike) {
		printf("RESULT 1573: reproduced: %d blank digits, %d times digits that look the same\n", blank, alike);
		return 1;
	}
	if (lucida == 0 || unsure) {
		puts("RESULT 1573: cannot tell: no font for the name Lucida Grande, or nothing at all is drawn");
		return 3;
	}
	puts("RESULT 1573: not reproduced: every digit is drawn in the font given for Lucida Grande (EdenMath itself was not run)");
	return 0;
}
