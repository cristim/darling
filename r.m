#import <AppKit/AppKit.h>
int main(int c, char **v) { @autoreleasepool { [NSApplication sharedApplication]; NSColor *k = [NSColor.keyboardFocusIndicatorColor colorUsingColorSpace:NSColorSpace.sRGBColorSpace], *s = [NSColor.selectedContentBackgroundColor colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
	printf("RG %s: ring %.3f %.3f %.3f %.3f content %.3f %.3f %.3f\n", v[1], k.redComponent, k.greenComponent, k.blueComponent, k.alphaComponent, s.redComponent, s.greenComponent, s.blueComponent); } }
