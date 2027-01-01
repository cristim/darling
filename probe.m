// Public API only: what IKImageView does with a picture of our own that carries an EXIF orientation.
// Prints numbers only. Colour codes: 4 red, 2 green, 1 blue, 7 white, 0 black; grey background is 7 or 0.
#import <Cocoa/Cocoa.h>
#import <Quartz/Quartz.h>
#import <ImageIO/ImageIO.h>
#import <QuartzCore/QuartzCore.h>
#include <dlfcn.h>

static void spin(double s) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }

static CGImageRef makeImage(int w, int h)
{
	CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
	CGContextRef c = CGBitmapContextCreate(NULL, w, h, 8, w * 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
	const CGFloat col[4][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}, {1, 1, 1}};
	for (int i = 0; i < 4; i++) {
		CGContextSetRGBFillColor(c, col[i][0], col[i][1], col[i][2], 1);
		CGContextFillRect(c, CGRectMake((i & 1) * w / 2, (i / 2) * h / 2, w / 2, h / 2));
	}
	CGImageRef image = CGBitmapContextCreateImage(c);
	CGContextRelease(c);
	CGColorSpaceRelease(space);
	return image;
}

static NSURL *writeFile(NSString *name, CFStringRef type, CGImageRef image, int orientation)
{
	NSURL *url = [NSURL fileURLWithPath: [NSTemporaryDirectory() stringByAppendingPathComponent: name]];
	CGImageDestinationRef d = CGImageDestinationCreateWithURL((CFURLRef)url, type, 1, NULL);
	NSDictionary *p = orientation ? @{(id)kCGImagePropertyOrientation: @(orientation),
		(id)kCGImageDestinationLossyCompressionQuality: @1.0} : @{};
	CGImageDestinationAddImage(d, image, (CFDictionaryRef)p);
	if (!CGImageDestinationFinalize(d))
		printf("write failed\n");
	CFRelease(d);
	return url;
}

static int code(NSColor *color)
{
	NSColor *c = [color colorUsingColorSpace: [NSColorSpace sRGBColorSpace]];
	return ([c redComponent] > 0.6 ? 4 : 0) | ([c greenComponent] > 0.6 ? 2 : 0) | ([c blueComponent] > 0.6 ? 1 : 0);
}

// Quadrant colours of a bitmap at (fx, fy) from the top left, in the order lower left, lower right, upper left, upper right.
static void quad(const char *label, NSBitmapImageRep *rep, double d, double side)
{
	if (!rep) { printf(" %s=none", label); return; }
	printf(" %s=", label);
	for (int i = 0; i < 4; i++) {
		double x = side / 2 + ((i & 1) ? d : -d), y = side / 2 + ((i / 2) ? d : -d);
		double sx = [rep pixelsWide] / side, sy = [rep pixelsHigh] / side;
		printf("%d", code([rep colorAtX: x * sx y: [rep pixelsHigh] - 1 - (int)(y * sy)]));
	}
}

static void shown(IKImageView *view, NSWindow *window)
{
	double side = [view bounds].size.width;
	[window display];
	[CATransaction flush];
	spin(1.5);
	CGImageRef (*grab)(CGRect, uint32_t, uint32_t, uint32_t) = dlsym(RTLD_DEFAULT, "CGWindowListCreateImage");
	CGImageRef shot = grab ? grab(CGRectNull, 1 << 3, (uint32_t)[window windowNumber], 1) : NULL;
	quad("window", shot ? [[[NSBitmapImageRep alloc] initWithCGImage: shot] autorelease] : nil, side / 8, side);
	if (shot)
		CGImageRelease(shot);
	CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
	CGContextRef c = CGBitmapContextCreate(NULL, side, side, 8, side * 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
	[[view layer] renderInContext: c];
	CGImageRef drawn = CGBitmapContextCreateImage(c);
	quad("layer", [view layer] ? [[[NSBitmapImageRep alloc] initWithCGImage: drawn] autorelease] : nil, side / 8, side);
	CGImageRelease(drawn);
	CGContextRelease(c);
	CGColorSpaceRelease(space);
}

@interface Control : NSView
@end
@implementation Control
- (void)drawRect:(NSRect)r { [[NSColor colorWithSRGBRed: 1 green: 0 blue: 0 alpha: 1] set]; NSRectFill([self bounds]); }
@end

static void cgcolors(CGImageRef image)
{
	if (!image) { printf(" cg=none"); return; }
	size_t w = CGImageGetWidth(image), h = CGImageGetHeight(image);
	NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithCGImage: image];
	printf(" cg=%zux%zu:", w, h);
	for (int i = 0; i < 4; i++)
		printf("%d", code([rep colorAtX: w / 4 + (i & 1) * w / 2 y: h - 1 - (h / 4 + (i / 2) * h / 2)]));
}

static void report(const char *label, IKImageView *view)
{
	NSSize s = [view imageSize];
	NSDictionary *p = [view imageProperties];
	printf("%s size=%gx%g angle=%.4f zoom=%.4f orient=%d", label, s.width, s.height, [view rotationAngle],
		[view zoomFactor], [[p objectForKey: (id)kCGImagePropertyOrientation] intValue]);
	cgcolors([view image]);
	NSPoint pts[3] = {{0, 0}, {s.width, 0}, {0, s.height}};
	for (int i = 0; i < 3; i++) {
		NSPoint v = [view convertImagePointToViewPoint: pts[i]];
		printf(" p%d=(%.1f,%.1f)", i, v.x, v.y);
	}
}

@interface Watch : NSObject { @public NSPoint at; int count; } @end
@implementation Watch
- (void)observeValueForKeyPath:(NSString *)k ofObject:(id)o change:(NSDictionary *)c context:(void *)x
{
	count++;
	at = [(IKImageView *)o convertImagePointToViewPoint: NSMakePoint(0, 0)];
}
@end

static NSWindow *window;
static IKImageView *fresh(void)
{
	IKImageView *view = [[IKImageView alloc] initWithFrame: NSMakeRect(0, 0, 200, 200)];
	[window setContentView: view];
	return view;
}

int main(void)
{
	@autoreleasepool {
		setvbuf(stdout, NULL, _IOLBF, 0);
		[NSApplication sharedApplication];
		[NSApp setActivationPolicy: NSApplicationActivationPolicyAccessory];
		window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 200, 200)
			styleMask: NSWindowStyleMaskBorderless backing: NSBackingStoreBuffered defer: NO];
		[window orderFrontRegardless];
		CGImageRef image = makeImage(40, 20);
		[window setContentView: [[Control alloc] initWithFrame: NSMakeRect(0, 0, 200, 200)]];
		printf("control");
		shown((IKImageView *)[window contentView], window);
		printf("\n");
		NSString *types[2] = {@"public.tiff", @"public.jpeg"};
		for (int t = 0; t < 2; t++)
			for (int o = 1; o <= 8; o++) {
				NSURL *url = writeFile([NSString stringWithFormat: @"o%d.%d", o, t], (CFStringRef)types[t], image, o);
				IKImageView *view = fresh();
				[view setImageWithURL: url];
				spin(0.5);
				char label[32];
				snprintf(label, sizeof label, "file type=%d o=%d", t, o);
				report(label, view);
				shown(view, window);
				[view zoomImageToFit: nil];
				spin(0.2);
				printf(" fit=%.4f\n", [view zoomFactor]);
			}
		// The same tag given with a CGImage.
		IKImageView *view = fresh();
		[view setImage: image imageProperties: @{(id)kCGImagePropertyOrientation: @6}];
		spin(0.5);
		report("cgimage o=6", view);
		shown(view, window);
		printf("\n");
		// A tagged picture, then an upright one, then a turn by hand.
		view = fresh();
		[view setImageWithURL: writeFile(@"six", CFSTR("public.tiff"), image, 6)];
		spin(0.5);
		[view rotateImageLeft: nil];
		spin(0.5);
		report("o=6 then left", view);
		shown(view, window);
		printf("\n");
		[view setImageWithURL: writeFile(@"one", CFSTR("public.tiff"), image, 1)];
		spin(0.5);
		report("then o=1", view);
		printf("\n");
		// Turning an upright picture by hand.
		view = fresh();
		[view setImageWithURL: writeFile(@"turn", CFSTR("public.tiff"), image, 1)];
		spin(0.5);
		[view rotateImageLeft: nil];
		spin(1.5);
		report("o=1 then left", view);
		shown(view, window);
		printf("\n");
		[view setRotationAngle: M_PI_2];
		spin(1.0);
		report("o=1 setRotationAngle", view);
		printf("\n");
		// Zoom to fit of a large and of a tiny picture.
		int sizes[3][2] = {{4000, 2000}, {4, 2}, {40, 20}};
		view = fresh();
		for (int i = 0; i < 3; i++) {
			CGImageRef other = makeImage(sizes[i][0], sizes[i][1]);
			[view setImageWithURL: writeFile([NSString stringWithFormat: @"s%d", i], CFSTR("public.tiff"), other, 0)];
			spin(0.5);
			printf("fit %dx%d loaded=%.4f", sizes[i][0], sizes[i][1], [view zoomFactor]);
			[view zoomImageToFit: nil];
			spin(0.3);
			printf(" tofit=%.4f\n", [view zoomFactor]);
			CGImageRelease(other);
		}
		// What an observer of zoomFactor converts while it is told.
		view = fresh();
		[view setImageWithURL: writeFile(@"kvo", CFSTR("public.tiff"), image, 1)];
		spin(0.3);
		Watch *watch = [[Watch alloc] init];
		[view addObserver: watch forKeyPath: @"zoomFactor" options: 0 context: NULL];
		[view setZoomFactor: 2];
		NSPoint after = [view convertImagePointToViewPoint: NSMakePoint(0, 0)];
		printf("kvo count=%d during=(%.1f,%.1f) after=(%.1f,%.1f)\n", watch->count, watch->at.x, watch->at.y, after.x, after.y);
		[view removeObserver: watch forKeyPath: @"zoomFactor"];
		printf("done\n");
	}
	return 0;
}
