#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
int main(int argc, char **argv) { @autoreleasepool { void *h = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_NOW); BOOL (*p)(void) = dlsym(h, "NSColorControlAccentIsDefaultColor");
	CFStringRef (*u)(CFAllocatorRef) = dlsym(dlopen("/System/Library/Frameworks/CFNetwork.framework/CFNetwork", RTLD_NOW), "_CFNetworkCopyDefaultUserAgentString");
	NSColor *c = [NSColor.controlAccentColor colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
	printf("AC %s: default %d accent %.3f %.3f %.3f tint %ld\n", argv[1], p(), c.redComponent, c.greenComponent, c.blueComponent, (long)NSColor.currentControlTint);
	if (argc > 2) printf("AC agent [%s]\n", [(__bridge id)u(NULL) UTF8String]); } return 0; }
