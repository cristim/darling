#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdlib.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>
extern char **environ;
#define F(type, name, ...) ((type (*)(__VA_ARGS__))dlsym(RTLD_DEFAULT, name))
#define P(...) do { printf(__VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
#define CASE(text) if (n++ == which && (printf("%s: ", text), fflush(stdout), 1))
static const char *where(const char *name)
{
	const uint8_t *p = dlsym(RTLD_DEFAULT, name); Dl_info i;
	if (!p) return "absent";
	if (!dladdr(p, &i)) return "?";
	const char *s[] = {"__text", "__const", "__cstring", "__literal8", "__literal16"};
	for (int k = 0; k < 5; k++) { unsigned long size; const uint8_t *b = getsectiondata(i.dli_fbase, "__TEXT", s[k], &size); if (b && p >= b && p < b + size) return s[k]; }
	return "other";
}
static const char *str(id o) { return o ? [[o description] UTF8String] : "nil"; }
static int run(int which)
{
	int n = 0;
	id view = [[NSClassFromString(@"UIView") alloc] init], TC = NSClassFromString(@"UITraitCollection");
	id (*tc)(id, SEL, NSInteger) = (void *)objc_msgSend; SEL idiom = NSSelectorFromString(@"traitCollectionWithUserInterfaceIdiom:");
	NSString *L = @"UICTContentSizeCategoryL", *XS = @"UICTContentSizeCategoryXS", *AX = @"UICTContentSizeCategoryAccessibilityM";
	CASE("sections") { for (NSString *s in @[@"_UISheetCornerRadius", @"_UISheetMinimumTopInset", @"_UISheetFormSize", @"UIKeyboardForceOrderOutAutomaticAnimated", @"UIInterfaceGetContentDisabledAlpha", @"_UICollectionListLayoutUnavailable", @"UISystemRootDirectory", @"_UISolariumEnabled"]) printf("%s %s; ", [s UTF8String], where([s UTF8String])); P(""); return 1; }
	CASE("constants") { const double *r = dlsym(RTLD_DEFAULT, "_UISheetCornerRadius"); const NSInteger *u = dlsym(RTLD_DEFAULT, "_UICollectionListLayoutUnavailable"); P("%s %g; %s %ld", where("_UISheetCornerRadius"), *r, where("_UICollectionListLayoutUnavailable"), (long)*u); return 1; }
	CASE("form size of views 300x400, 700x500, 1000x800, 1400x1000, 2000x1500, 0x0") { CGSize (*f)(id) = dlsym(RTLD_DEFAULT, "_UISheetFormSize"); CGSize v[] = {{300, 400}, {700, 500}, {1000, 800}, {1400, 1000}, {2000, 1500}, {0, 0}};
		for (int k = 0; k < 6; k++) { id w = ((id (*)(id, SEL, CGRect))objc_msgSend)([NSClassFromString(@"UIView") alloc], NSSelectorFromString(@"initWithFrame:"), (CGRect){{0, 0}, v[k]}); CGSize s = f(w); printf("%gx%g ", s.width, s.height); } P(""); return 1; }
	CASE("form size nil") { CGSize s = F(CGSize, "_UISheetFormSize", id)(nil); P("%g %g", s.width, s.height); return 1; }
	CASE("aspect fit") { CGAffineTransform (*f)(CGSize, CGSize) = dlsym(RTLD_DEFAULT, "_UIScaleTransformForAspectFitOfSizeInTargetSize"); CGSize q[][2] = {{{10, 20}, {0, 100}}, {{10, 20}, {100, 0}}, {{10, 20}, {1, 1}}, {{10, 20}, {0.05, 0.05}}, {{100, 100}, {0, 0}}, {{1000, 1000}, {1, 1}}, {{0, 0}, {10, 10}}, {{0, 20}, {10, 10}}, {{0.01, 0.01}, {10, 10}}, {{10, 20}, {-5, -5}}, {{1, 1}, {5000, 5000}}};
		for (int k = 0; k < 11; k++) { CGAffineTransform m = f(q[k][0], q[k][1]); printf("%g/%g ", m.a, m.d); } P(""); return 1; }
	CASE("compare all") { NSInteger (*f)(id, id) = dlsym(RTLD_DEFAULT, "_UIContentSizeCategoryCompareToContentSizeCategory"); P("AX L %ld; L nil %ld; nil nil %ld; bogus L %ld; L bogus %ld; bogus bogus2 %ld; unspecified L %ld; L unspecified %ld", (long)f(AX, L), (long)f(L, nil), (long)f(nil, nil), (long)f(@"x", L), (long)f(L, @"x"), (long)f(@"x", @"y"), (long)f(@"_UICTContentSizeCategoryUnspecified", L), (long)f(L, @"_UICTContentSizeCategoryUnspecified")); return 1; }
	CASE("public compare, same arguments") { NSInteger (*f)(id, id) = dlsym(RTLD_DEFAULT, "UIContentSizeCategoryCompareToCategory"); P("L XS %ld; XS L %ld; L L %ld", (long)f(L, XS), (long)f(XS, L), (long)f(L, L)); return 1; }
	CASE("corner radius: unspecified, tv, carplay, vision") { CGFloat (*f)(id) = dlsym(RTLD_DEFAULT, "_UITableViewDefaultSectionCornerRadiusForTraitCollection"); P("%g %g %g %g", f([TC new]), f(tc(TC, idiom, 2)), f(tc(TC, idiom, 3)), f(tc(TC, idiom, 6))); return 1; }
	CASE("disabled alpha with idioms") { CGFloat (*f)(NSInteger) = dlsym(RTLD_DEFAULT, "UIInterfaceGetContentDisabledAlpha"); for (int k = 0; k < 7; k++) printf("%g ", f(k)); P(""); return 1; }
	CASE("top inset again") { P("%g %g", F(CGFloat, "_UISheetMinimumTopInset", id)(view), F(CGFloat, "_UISheetMinimumTopInset", id)(tc(TC, idiom, 1))); return 1; }
	CASE("base language odd") { id (*f)(id) = dlsym(RTLD_DEFAULT, "UIKeyboardInputModeGetBaseLanguage"); for (id s in @[@"", @"zh-Hant", @"sr_Latn", @"yue_Hant-Cangjie", @"dictation", @"EN_us"]) printf("'%s' ", str(f(s))); P(""); return 1; }
	CASE("fill operations a") {
		CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB(); uint32_t px[4] = {0};
		CGContextRef c = CGBitmapContextCreate(px, 2, 2, 8, 8, space, kCGImageAlphaPremultipliedLast);
		F(void, "UIGraphicsPushContext", CGContextRef)(c); CGContextSetRGBFillColor(c, 1, 0, 0, 0.5);
		for (int m = 14; m < 32; m++) { px[0] = 0xffff0000; F(void, "UIRectFillUsingOperation", CGRect, int)(CGRectMake(0, 0, 2, 2), m); printf("%d:%08x ", m, px[0]); } P(""); return 1; }
	CASE("fill blend modes") {
		CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB(); uint32_t px[4] = {0};
		CGContextRef c = CGBitmapContextCreate(px, 2, 2, 8, 8, space, kCGImageAlphaPremultipliedLast);
		CGContextSetRGBFillColor(c, 1, 0, 0, 0.5);
		for (int m = 0; m < 28; m++) { px[0] = 0xffff0000; CGContextSetBlendMode(c, m); CGContextFillRect(c, CGRectMake(0, 0, 2, 2)); printf("%d:%08x ", m, px[0]); } P(""); return 1; }
	return 0;
}
int main(int argc, char **argv)
{
	@autoreleasepool {
		if (argc > 1) {
			if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) return 1;
			return run(atoi(argv[1])) ? 0 : 3;
		}
		for (int k = 0; k < 40; k++) {
			char number[8]; snprintf(number, sizeof(number), "%d", k); char *args[] = {argv[0], number, NULL}; pid_t pid; int status = 0;
			if (posix_spawn(&pid, argv[0], NULL, NULL, args, environ)) return 2;
			waitpid(pid, &status, 0);
			if (WIFSIGNALED(status)) P("  -> signal %d", WTERMSIG(status));
			else if (WEXITSTATUS(status) == 3) break;
		}
	}
	return 0;
}
