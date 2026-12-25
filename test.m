#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>
#define F(type, name, ...) ((type (*)(__VA_ARGS__))dlsym(RTLD_DEFAULT, name))
#define P(...) do { printf(__VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
static void r(const char *n, CGRect a) { P("%s = {%.6g, %.6g, %.6g, %.6g}", n, a.origin.x, a.origin.y, a.size.width, a.size.height); }
int main(void)
{
	@autoreleasepool {
		if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) return 1;
		CGRect in = {{3.3, 4.4}, {5.3, 7.7}}, out = {{10.1, 20.2}, {100.5, 50.9}}, neg = {{-60, -70}, {10, 21}};
		for (double s = 0; s <= 3; s++) {
			P("scale %g", s);
			r("X", F(CGRect, "UIRectCenteredXInRectScale", CGRect, CGRect, CGFloat)(in, out, s));
			r("Y", F(CGRect, "UIRectCenteredYInRectScale", CGRect, CGRect, CGFloat)(in, out, s));
			r("I", F(CGRect, "UIRectCenteredIntegralRectScale", CGRect, CGRect, CGFloat)(in, out, s));
			r("X neg", F(CGRect, "UIRectCenteredXInRectScale", CGRect, CGRect, CGFloat)(in, neg, s));
			r("I neg", F(CGRect, "UIRectCenteredIntegralRectScale", CGRect, CGRect, CGFloat)(in, neg, s));
			for (double v = -2.5; v <= 2.5; v += 0.25)
				printf("%g:%g/%g ", v, F(CGFloat, "UIRoundToScale", CGFloat, CGFloat)(v, s), F(CGFloat, "UICeilToScale", CGFloat, CGFloat)(v, s));
			P("%s", "");
			P("near ceil: 1.0000001 %.9g 1.001 %.9g 1.0001 %.9g; near round 0.4999999 %.9g", F(CGFloat, "UICeilToScale", CGFloat, CGFloat)(1.0000001, s),
			  F(CGFloat, "UICeilToScale", CGFloat, CGFloat)(1.001, s), F(CGFloat, "UICeilToScale", CGFloat, CGFloat)(1.0001, s), F(CGFloat, "UIRoundToScale", CGFloat, CGFloat)(0.4999999, s));
		}
		r("YInRect", F(CGRect, "UIRectCenteredYInRect", CGRect, CGRect)(in, out));
		r("Integral", F(CGRect, "UIRectCenteredIntegralRect", CGRect, CGRect)(in, out));
		r("Inset null", F(CGRect, "UIRectInset", CGRect, CGFloat, CGFloat, CGFloat, CGFloat)(CGRectNull, 1, 2, 3, 4));
		r("Inset too much", F(CGRect, "UIRectInset", CGRect, CGFloat, CGFloat, CGFloat, CGFloat)((CGRect){{0, 0}, {4, 4}}, 5, 6, 7, 8));
		r("Inset negative size", F(CGRect, "UIRectInset", CGRect, CGFloat, CGFloat, CGFloat, CGFloat)((CGRect){{10, 10}, {-6, -4}}, 1, 1, 1, 1));
		for (NSUInteger e = 0; e <= 31; e++) printf("%lu:%s; ", (unsigned long)e, [F(id, "_NSStringFromUIRectEdge", NSUInteger)(e) UTF8String]);
		P("%s", "");
		id view = [[NSClassFromString(@"UIView") alloc] init];
		id screen = ((id (*)(id, SEL))objc_msgSend)(NSClassFromString(@"UIScreen"), NSSelectorFromString(@"mainScreen"));
		P("screen scale %g view contentScaleFactor %g", [[screen valueForKey:@"scale"] doubleValue], [[view valueForKey:@"contentScaleFactor"] doubleValue]);
		[view setValue:@1 forKey:@"contentScaleFactor"];
		P("after contentScaleFactor 1: round 1.3 = %g", F(CGFloat, "UIRoundToViewScale", CGFloat, id)(1.3, view));
		[view setValue:@3 forKey:@"contentScaleFactor"];
		P("after contentScaleFactor 3: round 1.3 = %g", F(CGFloat, "UIRoundToViewScale", CGFloat, id)(1.3, view));
		r("round rect negative", F(CGRect, "UIRectRoundToViewScale", CGRect, id)((CGRect){{-1.26, -2.74}, {3.3, 4.6}}, view));
		P("UIRoundToScreenScale(1.3, main) = %g", F(CGFloat, "UIRoundToScreenScale", CGFloat, id)(1.3, screen));
	}
	return 0;
}
