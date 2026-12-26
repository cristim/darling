// Calls small functions that apps import, each in a child process.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <ImageIO/ImageIO.h>
#include <dlfcn.h>
#include <signal.h>
#include <sys/wait.h>
#include <sysdir.h>
static void *f(const char *lib, const char *n) { void *h = dlopen(lib, RTLD_NOW); if (!h) { printf("SF %s no library %s\n", n, lib); return NULL; } void *p = dlsym(h, n); if (!p) printf("SF %s missing\n", n); return p; }
#define T(name, ...) do { fflush(stdout); pid_t c = fork(); if (!c) { alarm(20); @autoreleasepool { __VA_ARGS__; } fflush(stdout); _exit(0); } int st; waitpid(c, &st, 0); if (WIFSIGNALED(st)) printf("SF %s signal %d\n", name, WTERMSIG(st)); } while (0)
#define PF(x) "/System/Library/PrivateFrameworks/" x ".framework/" x
#define FW(x) "/System/Library/Frameworks/" x ".framework/" x
static void number(const char *lib, const char *n) { T(n, unsigned long (*p)(void) = f(lib, n); if (p) { unsigned long v = p(); printf("SF %s int 0x%lx low byte %d\n", n, v, (int)(v & 0xff)); }); }
int main(void) { setvbuf(stdout, NULL, _IOLBF, 0); @autoreleasepool {
	number(PF("UniversalAccess"), "UAHeadMouseIsEnabled"); number(PF("UniversalAccess"), "UASystemSpringingEnabled");
	T("UASystemGetSpringingDelay", double (*d)(void) = f(PF("UniversalAccess"), "UASystemGetSpringingDelay"); if (d) { double v = d(); float g = ((float (*)(void))d)(); printf("SF UASystemGetSpringingDelay double %.17g float %.9g\n", v, g); });
	number(PF("GraphicsServices"), "GSEventIsHardwareKeyboardAttached"); number(PF("AssistantServices"), "AFDeviceSupportsSystemAssistantExperience"); number(FW("AppKit"), "NSColorControlAccentIsDefaultColor"); number(PF("AXRuntime"), "AXRequestingClient");
	T("GSSendAppPreferencesChanged", void (*p)(CFStringRef, CFStringRef) = f(PF("GraphicsServices"), "GSSendAppPreferencesChanged"); if (p) { p(CFSTR("org.darlinghq.none"), CFSTR("key")); puts("SF GSSendAppPreferencesChanged returned"); });
	for (NSString *s in @[@"com.apple.Maps", @"org.darlinghq.x", @"", @"a/b"]) T("CPCopySharedResourcesPreferencesDomainForDomain", CFStringRef (*p)(CFStringRef) = f(PF("AppSupport"), "CPCopySharedResourcesPreferencesDomainForDomain"); if (p) { id v = (__bridge id)p((__bridge CFStringRef)s); printf("SF CPCopy [%s] = %s same %d\n", s.UTF8String, v ? [[v description] UTF8String] : "nil", v == s); });
	T("_CFNetworkCopyDefaultUserAgentString", CFStringRef (*p)(void *) = f("/System/Library/Frameworks/CFNetwork.framework/CFNetwork", "_CFNetworkCopyDefaultUserAgentString"); if (p) { id v = (__bridge id)p(NULL); printf("SF user agent %s\n", v ? [[v description] UTF8String] : "nil"); });
	T("CACornerRadiiEqualToRadii", typedef struct { CGSize a, b, c, d; } R; BOOL (*p)(R, R) = f(FW("QuartzCore"), "CACornerRadiiEqualToRadii"); if (p) { R r = {{1, 2}, {3, 4}, {5, 6}, {7, 8}}; for (int i = -1; i < 8; i++) { R q = r; if (i >= 0) ((CGFloat *)&q)[i] += 1e-9; printf("SF radii change %d equal %d\n", i, p(r, q)); } R n = r; n.a.width = NAN; printf("SF radii nan equal %d\n", p(n, n)); R z = r; z.a.width = 0; R y = z; y.a.width = -0.0; printf("SF radii zero equal %d\n", p(z, y)); });
	T("CGImageSourceIsColorOptimizedForSharing", BOOL (*p)(CGImageSourceRef) = f(FW("ImageIO"), "CGImageSourceIsColorOptimizedForSharing"); if (p) for (int k = 0; k < 4; k++) {
		CGColorSpaceRef sp = CGColorSpaceCreateWithName((CFStringRef[]){kCGColorSpaceSRGB, kCGColorSpaceDisplayP3, kCGColorSpaceGenericGrayGamma2_2, kCGColorSpaceAdobeRGB1998}[k]); CGContextRef x = CGBitmapContextCreate(NULL, 8, 8, 8, 0, sp, k == 2 ? kCGImageAlphaNone : kCGImageAlphaPremultipliedLast); CGImageRef im = CGBitmapContextCreateImage(x);
		for (NSString *type in @[@"public.png", @"public.jpeg"]) { NSMutableData *d = [NSMutableData data]; CGImageDestinationRef o = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)d, (__bridge CFStringRef)type, 1, NULL); CGImageDestinationAddImage(o, im, NULL); CGImageDestinationFinalize(o);
			printf("SF sharing space %d %s: %d", k, type.UTF8String, p(CGImageSourceCreateWithData((__bridge CFDataRef)d, NULL)));
			NSMutableData *e = [NSMutableData data]; o = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)e, (__bridge CFStringRef)type, 1, NULL); CGImageDestinationAddImage(o, im, (__bridge CFDictionaryRef)@{(id)kCGImageDestinationOptimizeColorForSharing: @YES}); CGImageDestinationFinalize(o); printf(" optimized: %d\n", p(CGImageSourceCreateWithData((__bridge CFDataRef)e, NULL))); } });
	T("CGImageSourceIsColorOptimizedForSharing NULL", BOOL (*p)(CGImageSourceRef) = f(FW("ImageIO"), "CGImageSourceIsColorOptimizedForSharing"); if (p) printf("SF sharing NULL %d\n", p(NULL)));
	T("sysdir private", sysdir_search_path_enumeration_state (*p)(sysdir_search_path_directory_t, sysdir_search_path_domain_mask_t) = f("/usr/lib/libSystem.B.dylib", "sysdir_start_search_path_enumeration_private"); if (p) for (int dir = 1; dir < 105; dir++) for (int m = 1; m < 32; m <<= 1) { char a[1024], b[1024]; NSMutableArray *u = [NSMutableArray array], *v = [NSMutableArray array]; sysdir_search_path_enumeration_state s = p(dir, m); while ((s = sysdir_get_next_search_path_enumeration(s, a))) [u addObject:@(a)]; s = sysdir_start_search_path_enumeration(dir, m); while ((s = sysdir_get_next_search_path_enumeration(s, b))) [v addObject:@(b)]; if (![u isEqual:v]) printf("SF sysdir %d mask %d private %s public %s\n", dir, m, [[u componentsJoinedByString:@":"] UTF8String], [[v componentsJoinedByString:@":"] UTF8String]); });
	T("DDScannerCopyResultsOptionsForActiveUse", int *p = f(PF("DataDetectorsCore"), "DDScannerCopyResultsOptionsForActiveUse"); if (p) printf("SF DD options 0x%x\n", *p));
	for (NSString *n in @[@"WebURLPboardType", @"WebURLNamePboardType"]) T(n.UTF8String, id __unsafe_unretained *p = (id __unsafe_unretained *)f(FW("WebKit"), n.UTF8String); if (p) printf("SF %s = %s\n", n.UTF8String, *p ? [[*p description] UTF8String] : "nil"));
	puts("SF end"); } return 0; }
