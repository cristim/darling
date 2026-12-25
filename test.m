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
	CASE("compare L XS, XS L, L L, L AX, nil L") { NSInteger (*f)(id, id) = dlsym(RTLD_DEFAULT, "_UIContentSizeCategoryCompareToContentSizeCategory"); P("%ld %ld %ld %ld %ld", (long)f(L, XS), (long)f(XS, L), (long)f(L, L), (long)f(L, AX), (long)f(nil, L)); return 1; }
	CASE("accessibility category L AX nil bogus") { BOOL (*f)(id) = dlsym(RTLD_DEFAULT, "_UIContentSizeCategoryIsAccessibilityContentSizeCategory"); P("%d %d %d %d", f(L), f(AX), f(nil), f(@"x")); return 1; }
	CASE("disabled alpha idiom arg 0") { P("%g", F(CGFloat, "UIInterfaceGetContentDisabledAlpha", id)(nil)); return 1; }
	CASE("full keyboard access") { P("%d", F(BOOL, "_UIAccessibilityFullKeyboardAccessEnabled", void)()); return 1; }
	CASE("system root") { P("%s", str(F(id, "UISystemRootDirectory", void)())); return 1; }
	CASE("base language en_US@sw=QWERTY;hw=US, fr_FR, emoji, zh-Hans-Pinyin, nil") { id (*f)(id) = dlsym(RTLD_DEFAULT, "UIKeyboardInputModeGetBaseLanguage"); for (id s in @[@"en_US@sw=QWERTY;hw=US", @"fr_FR", @"emoji@sw=Emoji", @"zh_Hans-Pinyin@sw=Pinyin10-Simplified;hw=US", @"pt-BR"]) printf("%s ", str(f(s))); fflush(stdout); P("nil:%s", str(f(nil))); return 1; }
	CASE("iTunes URL http, https, itms, example") { id (*f)(id) = dlsym(RTLD_DEFAULT, "UIITunesStoreResolvedURLForHTTPURL"); for (NSString *s in @[@"http://itunes.apple.com/us/app/id1", @"https://apps.apple.com/us/app/id1", @"https://books.apple.com/us/book/id1", @"https://example.com/a"]) printf("%s ", str(f([NSURL URLWithString:s]))); P(""); return 1; }
	CASE("aspect fit transform 10x20 in 100x100, 200x50, 5x5, zero") { CGAffineTransform (*f)(CGSize, CGSize) = dlsym(RTLD_DEFAULT, "_UIScaleTransformForAspectFitOfSizeInTargetSize"); CGSize t[] = {{100, 100}, {200, 50}, {5, 5}, {0, 0}}; for (int k = 0; k < 4; k++) { CGAffineTransform m = f((CGSize){10, 20}, t[k]); printf("[%g %g %g %g %g %g] ", m.a, m.b, m.c, m.d, m.tx, m.ty); } P(""); return 1; }
	CASE("table corner radius mac, pad, phone, nil") { CGFloat (*f)(id) = dlsym(RTLD_DEFAULT, "_UITableViewDefaultSectionCornerRadiusForTraitCollection"); P("%g %g %g", f(tc(TC, idiom, 5)), f(tc(TC, idiom, 1)), f(tc(TC, idiom, 0))); P("nil %g", f(nil)); return 1; }
	CASE("list layout unavailable") { P("%d", F(BOOL, "_UICollectionListLayoutUnavailable", void)()); return 1; }
	CASE("sheet corner radius (none)") { P("%g", F(CGFloat, "_UISheetCornerRadius", void)()); return 1; }
	CASE("sheet corner radius (traits)") { P("%g", F(CGFloat, "_UISheetCornerRadius", id)(tc(TC, idiom, 1))); return 1; }
	CASE("sheet top inset (none)") { P("%g", F(CGFloat, "_UISheetMinimumTopInset", void)()); return 1; }
	CASE("sheet form size (none)") { CGSize s = F(CGSize, "_UISheetFormSize", void)(); P("%g %g", s.width, s.height); return 1; }
	CASE("sheet form size (traits)") { CGSize s = F(CGSize, "_UISheetFormSize", id)(tc(TC, idiom, 1)); P("%g %g", s.width, s.height); return 1; }
	CASE("fill using operation copy red over blue") {
		CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB(); uint32_t px[4] = {0};
		CGContextRef c = CGBitmapContextCreate(px, 2, 2, 8, 8, space, kCGImageAlphaPremultipliedLast);
		F(void, "UIGraphicsPushContext", CGContextRef)(c); CGContextSetRGBFillColor(c, 1, 0, 0, 0.5);
		for (int m = 0; m < 28; m++) { px[0] = 0xffff0000; F(void, "UIRectFillUsingOperation", CGRect, int)(CGRectMake(0, 0, 2, 2), m); printf("%d:%08x ", m, px[0]); } P(""); return 1; }
	CASE("solarium, enhanced menu, extension, drag") { P("%d %d %d %g", F(BOOL, "_UISolariumEnabled", void)(), F(BOOL, "_UIEnhancedMainMenuEnabled", void)(), F(BOOL, "_UIApplicationIsExtension", void)(), F(float, "UIAnimationDragCoefficient", void)()); return 1; }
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
