// Sizes and further options of the bitmap function. Numbers only.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool { setbuf(stdout, NULL); CGContextRef (*f)(uint32_t, CGSize) = dlsym(dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/TSReading.framework/TSReading", RTLD_NOW), "TSDBitmapContextCreate"); if (!f) return 1;
	struct { uint32_t o; CGFloat w, h; } t[] = { {17,10,20}, {33,10,20}, {65,10,20}, {129,10,20}, {257,10,20}, {19,10,20}, {35,10,20}, {67,10,20}, {131,10,20}, {1,10.4,20.6}, {9,10.4,20.6}, {1,.4,.4}, {1,.6,.6}, {1,0,0}, {1,-3,5}, {2,33,1}, {3,8,1}, {3,9,1} };
	for (int i = 0; i < 18; i++) { CGContextRef x = f(t[i].o, CGSizeMake(t[i].w, t[i].h)); printf("options %u size %g %g: ", t[i].o, t[i].w, t[i].h); if (!x) { puts("NULL"); continue; } CGAffineTransform m = CGContextGetCTM(x); printf("%zu x %zu bits %zu row %zu info %#x ctm %g %g %g %g\n", CGBitmapContextGetWidth(x), CGBitmapContextGetHeight(x), CGBitmapContextGetBitsPerPixel(x), CGBitmapContextGetBytesPerRow(x), CGBitmapContextGetBitmapInfo(x), m.a, m.d, m.tx, m.ty); } } return 0; }
