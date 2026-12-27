#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#define P "/System/Library/PrivateFrameworks/"
static void *sym(const char *l, const char *n) { void *h = dlopen([NSString stringWithFormat:@P "%s.framework/%s", l, l].UTF8String, RTLD_NOW); return h ? dlsym(h, n) : NULL; }
static void chain(const char *l, const char *c) {
	sym(l, c); Class k = objc_getClass(c); printf("%s", c);
	for (Class s = k ? class_getSuperclass(k) : Nil; s; s = class_getSuperclass(s)) printf(" < %s", class_getName(s));
	const char *image = k ? class_getImageName(k) : NULL; printf(" [%s]\n", image ? image : "missing");
}
static void show(const char *what, CFTypeRef v) {
	if (!v) { printf("%s -> NULL\n", what); return; }
	if (CFGetTypeID(v) == CGImageGetTypeID()) {
		CGImageRef i = (CGImageRef)v; size_t w = CGImageGetWidth(i), h = CGImageGetHeight(i);
		printf("%s -> CGImage %zux%zu bpc %zu bpp %zu alpha %d", what, w, h, CGImageGetBitsPerComponent(i), CGImageGetBitsPerPixel(i), CGImageGetAlphaInfo(i));
		if (w && h && w < 2000 && h < 2000) {
			unsigned char *b = calloc(w * h, 4); CGColorSpaceRef s = CGImageGetColorSpace(i); CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(); (void)s;
			CGContextRef c = CGBitmapContextCreate(b, w, h, 8, w * 4, rgb, kCGImageAlphaPremultipliedLast); CGContextDrawImage(c, CGRectMake(0, 0, w, h), i);
			size_t xs[] = { 0, w / 4, w / 2, w - 1 }, ys[] = { 0, h / 2, h - 1 };
			for (int y = 0; y < 3; y++) for (int x = 0; x < 4; x++) { unsigned char *p = b + (ys[y] * w + xs[x]) * 4; printf("%s%02x%02x%02x%02x", x ? " " : " | ", p[0], p[1], p[2], p[3]); }
		}
		puts(""); return;
	}
	printf("%s -> %s %.150s\n", what, class_getName(object_getClass((id)v)), [[(id)v description] UTF8String]);
}
static CGImageRef picture(size_t w, size_t h) {
	CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB(); CGContextRef c = CGBitmapContextCreate(NULL, w, h, 8, 0, rgb, kCGImageAlphaPremultipliedLast);
	CGContextSetRGBFillColor(c, 1, 0, 0, 1); CGContextFillRect(c, CGRectMake(0, 0, w / 2, h)); CGContextSetRGBFillColor(c, 0, 0, 1, 1); CGContextFillRect(c, CGRectMake(w / 2, 0, w - w / 2, h));
	return CGBitmapContextCreateImage(c);
}
int main(int argc, char **argv) {
	setvbuf(stdout, NULL, _IOLBF, 0); NSAutoreleasePool *pool = [NSAutoreleasePool new]; NSString *m = @(argv[1]);
	if ([m isEqual:@"chains"]) {
		chain("CharacterPicker", "CPKEmojiDataSource"); chain("CharacterPicker", "CPKPopover");
		chain("ContactsAutocompleteUI", "CNAutocompleteResultFormatter"); chain("ContactsAutocompleteUI", "CNAutocompleteSuggestionsViewController"); chain("ContactsAutocompleteUI", "CNExtendedAutocompleteResultWindow");
		for (int i = 0; i < 7; i++) chain("PassKitCore", (const char *[]){ "PKPass", "PKPassLibrary", "PKObject", "PKPaymentRequest", "PKPayment", "PKPaymentAuthorizationViewController", "PKPaymentSummaryItem" }[i]);
		dlopen("/System/Library/Frameworks/PassKit.framework/PassKit", RTLD_NOW); puts("with PassKit:"); chain("PassKitCore", "PKPass"); chain("PassKitCore", "PKPaymentAuthorizationViewController");
	} else if ([m isEqual:@"image"]) {
		CFTypeRef (*f)(CGImageRef, CGSize) = sym("LoginUIKit", "LUICreateImageOfSizeFromCGImage"); CGSize s = CGSizeMake(atof(argv[4]), atof(argv[5]));
		CGImageRef i = atoi(argv[2]) ? picture(atoi(argv[2]), atoi(argv[3])) : NULL;
		show([NSString stringWithFormat:@"image %s x %s to %s x %s", argv[2], argv[3], argv[4], argv[5]].UTF8String, f(i, s));
	} else if ([m isEqual:@"desktop"]) {
		CFTypeRef (*f)(void *, void *, void *) = sym("LoginUIKit", "LUICopyDesktopPictureForScreenLock"); [NSApplication sharedApplication];
		show("desktop picture, no arguments", f(NULL, NULL, NULL));
	} else if ([m isEqual:@"transit"]) {
		CFTypeRef (*f)(long) = sym("PassKitCore", "PKLegacyTransitNetworkIdentifierForCredentialType");
		for (long i = atol(argv[2]); i < atol(argv[3]); i++) { CFTypeRef v = f(i); if (v || i < 3) show([NSString stringWithFormat:@"transit %ld", i].UTF8String, v); }
	}
	puts("end"); return 0;
}
