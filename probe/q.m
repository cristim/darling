// q.m CASE: numbers, lengths and equality only, never a text.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { setbuf(stdout, NULL); int k = atoi(v[1]);
#if TARGET_OS_MACCATALYST
	if (k == 0) { id *s = dlsym(dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/DataDetectorsUI.framework/DataDetectorsUI", RTLD_NOW), "kDataDetectorsSourceRectKey"); printf("source rect equal %d\n", s && [*s isEqual:@"sourceRect"]); }
	else { void *m = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/TSReading.framework/TSReading", RTLD_NOW); CGContextRef (*f)(int, CGSize) = dlsym(m, "TSDBitmapContextCreate"); if (!f) { puts("no function"); return 1; }
		CGSize z = k == 40 ? CGSizeMake(10.4, 20.6) : k == 41 ? CGSizeZero : k == 42 ? CGSizeMake(-3, 5) : CGSizeMake(10, 20); int o = k >= 40 ? 0 : k - 1;
		CGContextRef x = f(o, z); printf("options %d size %g %g: ", o, z.width, z.height); if (!x) { puts("NULL"); return 0; }
		CGAffineTransform t = CGContextGetCTM(x); CGColorSpaceRef s = CGBitmapContextGetColorSpace(x), g = CGColorSpaceCreateWithName(kCGColorSpaceSRGB), p = CGColorSpaceCreateDeviceRGB();
		printf("%zu x %zu bits %zu/%zu row %zu info %#x model %d srgb %d device %d ctm %g %g %g %g %g %g retain %ld\n", CGBitmapContextGetWidth(x), CGBitmapContextGetHeight(x), CGBitmapContextGetBitsPerComponent(x), CGBitmapContextGetBitsPerPixel(x), CGBitmapContextGetBytesPerRow(x), CGBitmapContextGetBitmapInfo(x), s ? CGColorSpaceGetModel(s) : -9, s && CFEqual(s, g), s && CFEqual(s, p), t.a, t.b, t.c, t.d, t.tx, t.ty, CFGetRetainCount(x)); }
#else
	if (k == 0) { id *s = dlsym(dlopen("/System/Library/PrivateFrameworks/StoreFoundation.framework/StoreFoundation", RTLD_NOW), "kDefaultsInAppReviewEnabledKey"); printf("review equal %d\n", s && [*s isEqual:@"InAppReviewEnabled"]);
		int32_t *n = dlsym(dlopen("/System/Library/Frameworks/ClassKit.framework/ClassKit", RTLD_NOW), "CLSContextThumbnailMaximumAllowedDimension"); if (n) printf("thumbnail %lld\n", *(long long *)n); }
	if (k == 1) { CGFloat (*f)(CGColorRef) = dlsym(dlopen("/System/Library/PrivateFrameworks/UIKitServices.framework/UIKitServices", RTLD_NOW), "UISColorLuminance"); CGFloat q[] = { 1, 0, 0, 1 }, w[] = { .5, .5, .5, 1 }, y[] = { 0, 1, 0, 0, 1 }, e[] = { 1.5, 1.5, 1.5, 1 }, b[] = { .5, 1 };
		CFStringRef n[] = { kCGColorSpaceDisplayP3, kCGColorSpaceGenericRGB, kCGColorSpaceExtendedSRGB, kCGColorSpaceLinearSRGB }; for (int i = 0; i < 4; i++) { CGColorSpaceRef s = CGColorSpaceCreateWithName(n[i]); printf("space %d red %.9g gray %.9g over %.9g\n", i, f(CGColorCreate(s, q)), f(CGColorCreate(s, w)), f(CGColorCreate(s, e))); }
		printf("device red %.9g device gray %.9g gamma22 gray %.9g cmyk %.9g\n", f(CGColorCreate(CGColorSpaceCreateDeviceRGB(), q)), f(CGColorCreate(CGColorSpaceCreateDeviceGray(), b)), f(CGColorCreate(CGColorSpaceCreateWithName(kCGColorSpaceGenericGrayGamma2_2), b)), f(CGColorCreateGenericCMYK(0, 1, 0, 0, 1))); }
#endif
	return 0; } }
