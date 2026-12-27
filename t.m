#import <Cocoa/Cocoa.h>
#include <objc/runtime.h>
#include <stdio.h>
#define P(...) printf("GC " __VA_ARGS__)
static void show(const char *n, NSGraphicsContext *g) { P("%s: %s screen %d flipped %d attributes %d\n", n, g ? object_getClassName(g) : "nil", g.isDrawingToScreen, g.isFlipped, g.attributes != nil); }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(30); [NSApplication sharedApplication]; int w = atoi(argv[1]);
	CGContextRef pdf = CGPDFContextCreate(CGDataConsumerCreateWithCFData((CFMutableDataRef)[NSMutableData data]), NULL, NULL); CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(); CGContextRef bmp = CGBitmapContextCreate(NULL, 8, 8, 8, 0, rgb, kCGImageAlphaPremultipliedLast);
	if (w == 0) { show("cg pdf", [NSGraphicsContext graphicsContextWithCGContext:pdf flipped:NO]); show("cg bitmap", [NSGraphicsContext graphicsContextWithCGContext:bmp flipped:YES]); }
	if (w == 1) { show("port pdf", [NSGraphicsContext graphicsContextWithGraphicsPort:pdf flipped:NO]); show("port bitmap", [NSGraphicsContext graphicsContextWithGraphicsPort:bmp flipped:NO]); }
	if (w == 2) { @try { show("cg nil", [NSGraphicsContext graphicsContextWithCGContext:NULL flipped:NO]); } @catch (NSException *e) { P("cg nil raises %s\n", e.name.UTF8String); } }
	if (w == 3) { @try { show("rep nil", [NSGraphicsContext graphicsContextWithBitmapImageRep:nil]); } @catch (NSException *e) { P("rep nil raises %s\n", e.name.UTF8String); } }
	if (w == 4) { NSWindow *n = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 50, 50) styleMask:0 backing:NSBackingStoreBuffered defer:NO]; show("window", [NSGraphicsContext graphicsContextWithWindow:n]); NSImage *i = [[NSImage alloc] initWithSize:NSMakeSize(8, 8)]; [i lockFocus]; show("image focus", [NSGraphicsContext currentContext]); [i unlockFocus]; }
	if (w == 5) { NSImage *i = [NSImage imageWithSize:NSMakeSize(8, 8) flipped:NO drawingHandler:^BOOL(NSRect r) { show("drawing handler", [NSGraphicsContext currentContext]); return YES; }]; [i TIFFRepresentation]; NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 8, 8)]; show("subclass", [NSClassFromString(@"NSBitmapGraphicsContext") graphicsContextWithCGContext:bmp flipped:NO]); }
	return 0; }
