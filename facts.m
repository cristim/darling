// Public facts of the UIKit classes in names.h: the public UIKit protocols they adopt, and a few values.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#include "names.h"
static void chain(const char *n)
{
	for (Class c = objc_getClass(n); c; c = class_getSuperclass(c)) printf("%s ", class_getName(c));
	printf("\n");
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		NSArray *protocols = @[@"UITraitDefinition", @"UIInteraction", @"UIViewControllerAnimatedTransitioning",
			@"UIViewControllerInteractiveTransitioning", @"UIViewControllerContextTransitioning",
			@"UIViewControllerTransitionCoordinator", @"UIViewControllerTransitionCoordinatorContext",
			@"UIContentView", @"UIContentConfiguration", @"NSCopying", @"NSMutableCopying", @"NSSecureCoding",
			@"UIGestureRecognizerDelegate", @"UIScrollViewDelegate", @"UISearchSuggestion"];
		for (unsigned i = 0; i < sizeof(names) / sizeof(*names); i++) {
			Class c = objc_getClass(names[i]), s = class_getSuperclass(c);
			printf("%s:", names[i]);
			for (NSString *p in protocols) {
				Protocol *q = NSProtocolFromString(p);
				if (!q) { if (i == 0) printf(" [no protocol %s]", p.UTF8String); continue; }
				if ([c conformsToProtocol:q] && ![s conformsToProtocol:q]) printf(" %s", p.UTF8String);
			}
			printf("\n");
		}
		chain("_UIBackdropViewLayer");
		Class t = objc_getClass("_UITraitGlassElevationLevel");
		if ([t respondsToSelector:@selector(identifier)]) printf("trait identifier %s\n", [[t identifier] UTF8String]);
		if ([t respondsToSelector:@selector(name)]) printf("trait name %s\n", [[t name] UTF8String]);
		if ([t conformsToProtocol:@protocol(UICGFloatTraitDefinition)]) printf("trait CGFloat %g\n", [(Class<UICGFloatTraitDefinition>)t defaultValue]);
		else if ([t conformsToProtocol:@protocol(UINSIntegerTraitDefinition)]) printf("trait integer %ld\n", (long)[(Class<UINSIntegerTraitDefinition>)t defaultValue]);
		else if ([t conformsToProtocol:@protocol(UIObjectTraitDefinition)]) printf("trait object %s\n", [[(id)[(Class<UIObjectTraitDefinition>)t defaultValue] description] UTF8String]);
		else printf("trait of another kind\n");
		UISheetPresentationControllerDetent *d = [objc_getClass("_UISheetDetent") new];
		printf("detent identifier %s\n", d.identifier.UTF8String);
		for (NSValue *v in @[@(CGRectMake(0, 0, 10, 20)), @(CGRectMake(0, 0, 400, 300))]) {
			UIView *k = [[objc_getClass("UIKeyboard") alloc] initWithFrame:v.CGRectValue];
			printf("keyboard frame %s intrinsic %s\n", NSStringFromCGRect(k.frame).UTF8String, NSStringFromCGSize(k.intrinsicContentSize).UTF8String);
		}
		UIView *g = [[objc_getClass("_UIGrabber") alloc] initWithFrame:CGRectMake(0, 0, 100, 50)];
		printf("grabber fits {10,2} %s\n", NSStringFromCGSize([g sizeThatFits:CGSizeMake(10, 2)]).UTF8String);
		UIMenuElement *m = [objc_getClass("UICustomViewMenuElement") new];
		printf("menu element title '%s'\n", m.title.UTF8String);
		for (NSString *n in @[@"_UIBackgroundViewConfiguration", @"_UIBlurThroughEffect", @"_UICellAccessoryConfigurationCheckmark",
			@"_UICollectionViewListLayoutSectionConfiguration", @"UIScrollTestParameters", @"_UISliderFluidConfiguration", @"_UIViewControllerTransition"]) {
			id o = [NSClassFromString(n) new];
			printf("%s copy same %d equal %d\n", n.UTF8String, [o copy] == o, [[o copy] isEqual:o]);
		}
	}
	return 0;
}
