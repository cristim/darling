#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>
typedef struct { CGFloat top, left, bottom, right; } Insets;
#define F(type, name, ...) ((type (*)(__VA_ARGS__))dlsym(RTLD_DEFAULT, name))
#define NUM(name) do { const double *d = dlsym(RTLD_DEFAULT, name); if (d) printf("%s = %g / %lld\n", name, d[0], *(const long long *)d); fflush(stdout); } while (0)
#define FOUR(name) do { const double *d = dlsym(RTLD_DEFAULT, name); if (d) printf("%s = %g %g %g %g\n", name, d[0], d[1], d[2], d[3]); fflush(stdout); } while (0)
#define P(...) do { printf(__VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
static void r(const char *n, CGRect a) { P("%s = {%g, %g, %g, %g}", n, a.origin.x, a.origin.y, a.size.width, a.size.height); }
static void i4(const char *n, Insets a) { P("%s = {%g, %g, %g, %g}", n, a.top, a.left, a.bottom, a.right); }
int main(void)
{
	@autoreleasepool {
		if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) return 1;
		NUM("UICellAccessoryStandardDimensionDisclosure"); NUM("_UICollectionViewListLayoutSectionAutomaticDimension");
		NUM("UIHUDWindowLevel"); NUM("UIImageSymbolSizeMedium"); NUM("UIKeyboardForceOrderOutAutomaticAnimated");
		NUM("UINavigationItemSearchBarPlacementInlineCenterPreferred"); NUM("UIScrollTestParametersLengthAutomatic");
		NUM("UITableViewDefaultRowHeight"); NUM("_UISheetFormSize"); FOUR("UIEdgeInsetsNull");
		FOUR("_UICollectionViewListSectionSeparatorInsetHidden"); FOUR("UIRectCornerRadiiZero");
		Insets a = {1, 2, 3, 4}, b = {10, 20, 30, 40};
		CGRect in = {{0, 0}, {5, 7}}, out = {{10, 20}, {100, 50}}, odd = {{1.26, 2.74}, {3.3, 4.6}};
		for (double s = 0; s <= 3; s++) {
			P("scale %g: round 1.26 %g 1.75 %g -1.25 %g -1.75 %g; ceil 1.26 %g -1.26 %g", s,
			  F(CGFloat, "UIRoundToScale", CGFloat, CGFloat)(1.26, s), F(CGFloat, "UIRoundToScale", CGFloat, CGFloat)(1.75, s),
			  F(CGFloat, "UIRoundToScale", CGFloat, CGFloat)(-1.25, s), F(CGFloat, "UIRoundToScale", CGFloat, CGFloat)(-1.75, s),
			  F(CGFloat, "UICeilToScale", CGFloat, CGFloat)(1.26, s), F(CGFloat, "UICeilToScale", CGFloat, CGFloat)(-1.26, s));
			r("  centeredX", F(CGRect, "UIRectCenteredXInRectScale", CGRect, CGRect, CGFloat)(in, out, s));
			r("  centeredY", F(CGRect, "UIRectCenteredYInRectScale", CGRect, CGRect, CGFloat)(in, out, s));
			r("  integral", F(CGRect, "UIRectCenteredIntegralRectScale", CGRect, CGRect, CGFloat)(in, out, s));
		}
		r("UIRectCenteredYInRect", F(CGRect, "UIRectCenteredYInRect", CGRect, CGRect)(in, out));
		r("UIRectCenteredIntegralRect", F(CGRect, "UIRectCenteredIntegralRect", CGRect, CGRect)(in, out));
		CGPoint c = F(CGPoint, "UIRectGetCenter", CGRect)(out); P("UIRectGetCenter = {%g, %g}", c.x, c.y);
		P("UIDistanceBetweenPoints = %g", F(CGFloat, "UIDistanceBetweenPoints", CGPoint, CGPoint)((CGPoint){0, 0}, (CGPoint){3, 4}));
		r("UIRectInset(1,2,3,4)", F(CGRect, "UIRectInset", CGRect, CGFloat, CGFloat, CGFloat, CGFloat)(out, 1, 2, 3, 4));
		for (unsigned long e = 0; e <= 16; e = e ? e * 2 : 1) {
			i4("add", F(Insets, "UIEdgeInsetsAdd", Insets, Insets, NSUInteger)(a, b, e));
			i4("subtract", F(Insets, "UIEdgeInsetsSubtract", Insets, Insets, NSUInteger)(b, a, e));
			i4("replace", F(Insets, "UIEdgeInsetsReplace", Insets, Insets, NSUInteger)(a, b, e));
			i4("make", F(Insets, "UIEdgeInsetsMakeWithEdges", CGFloat, NSUInteger)(9, e));
			P("edge %lu: %s", e, [F(id, "_NSStringFromUIRectEdge", NSUInteger)(e) UTF8String]);
		}
		i4("add all", F(Insets, "UIEdgeInsetsAdd", Insets, Insets, NSUInteger)(a, b, 15));
		P("edges 15: %s; 5: %s", [F(id, "_NSStringFromUIRectEdge", NSUInteger)(15) UTF8String], [F(id, "_NSStringFromUIRectEdge", NSUInteger)(5) UTF8String]);
		id view = [[NSClassFromString(@"UIView") alloc] init];
		P("view scale: round %g ceil %g floor %g (nil: %g %g %g)", F(CGFloat, "UIRoundToViewScale", CGFloat, id)(1.3, view),
		  F(CGFloat, "UICeilToViewScale", CGFloat, id)(1.3, view), F(CGFloat, "UIFloorToViewScale", CGFloat, id)(1.8, view),
		  F(CGFloat, "UIRoundToViewScale", CGFloat, id)(1.3, nil), F(CGFloat, "UICeilToViewScale", CGFloat, id)(1.3, nil), F(CGFloat, "UIFloorToViewScale", CGFloat, id)(1.8, nil));
		r("UIRectRoundToViewScale", F(CGRect, "UIRectRoundToViewScale", CGRect, id)(odd, view));
		c = F(CGPoint, "UIPointRoundToViewScale", CGPoint, id)((CGPoint){1.3, 2.8}, view); P("UIPointRoundToViewScale = {%g, %g}", c.x, c.y);
		P("UIAnimationDragCoefficient = float %g", F(float, "UIAnimationDragCoefficient", void)());
		P("_UISolariumEnabled = %d", F(BOOL, "_UISolariumEnabled", void)());
		P("_UIApplicationIsExtension = %d", F(BOOL, "_UIApplicationIsExtension", void)());
		P("_UIEnhancedMainMenuEnabled = %d", F(BOOL, "_UIEnhancedMainMenuEnabled", void)());
		P("UIRoundToScreenScale(1.3, nil) = %g", F(CGFloat, "UIRoundToScreenScale", CGFloat, id)(1.3, nil));
	}
	return 0;
}
