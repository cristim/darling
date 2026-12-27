#import <AppKit/AppKit.h>
#include <dlfcn.h>
int main(int argc, char **argv) {
	setvbuf(stdout, NULL, _IONBF, 0); NSAutoreleasePool *outer = [NSAutoreleasePool new];
	void *h = dlopen("/System/Library/PrivateFrameworks/LoginUIKit.framework/LoginUIKit", RTLD_NOW);
	NSImage *(*f)(CGImageRef, CGSize) = dlsym(h, "LUICreateImageOfSizeFromCGImage");
	CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(); CGContextRef c = CGBitmapContextCreate(NULL, 100, 50, 8, 400, rgb, kCGImageAlphaPremultipliedLast); CGImageRef p = CGBitmapContextCreateImage(c);
	if (!strcmp(argv[1], "own")) {
		NSAutoreleasePool *pool = [NSAutoreleasePool new]; NSImage *i = f(p, CGSizeMake(40, 40)); printf("after the call %ld\n", (long)CFGetRetainCount(i));
		[i retain]; [pool drain]; printf("one retain more, pool drained %ld (1: autoreleased, 2: owned by the caller)\n", (long)CFGetRetainCount(i));
		NSAutoreleasePool *p2 = [NSAutoreleasePool new]; NSImage *k = [[NSImage alloc] initWithCGImage:p size:NSMakeSize(40, 40)]; [k retain]; [p2 drain]; printf("control, alloc init: %ld\n", (long)CFGetRetainCount(k));
	} else if (!strcmp(argv[1], "size")) {
		NSImage *i = f(p, CGSizeMake(atof(argv[2]), atof(argv[3]))); NSSize s = [i size]; printf("%s x %s -> %s %g x %g, reps %lu\n", argv[2], argv[3], i ? class_getName([i class]) : "nil", s.width, s.height, (unsigned long)[[i representations] count]);
	} else if (!strcmp(argv[1], "null")) printf("NULL picture, 0 x 0 -> %p\n", f(NULL, CGSizeZero));
	else if (!strcmp(argv[1], "screen")) {
		[NSApplication sharedApplication]; NSScreen *s = [NSScreen mainScreen]; printf("screen %g x %g scale %g\n", [s frame].size.width, [s frame].size.height, [s backingScaleFactor]);
	}
	puts("end"); return 0;
}
