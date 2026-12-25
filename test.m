// CFLAGS: -framework Foundation -framework CoreGraphics
/*
This file is part of Darling.

Copyright (C) 2026 Lubos Dolezel

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/
/* The private UIKit classes that Apple's applications subclass or extend: they exist, have the superclasses and show
 * the behaviour that macOS 26.7.3 has.  Needs no window server. */
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { printf("FAIL line %d: %s\n", __LINE__, #condition); failures++; } } while (0)

static const char *const chains[] = {
	"_UIContentUnavailableView UIView",
	"_UIPortalView UIView",
	"_UIVisualEffectBackdropView _UIVisualEffectSubview UIView",
	"_UICollectionViewListCell UICollectionViewListCell UICollectionViewCell UICollectionReusableView UIView",
	"_UINavigationBarPalette UIView",
	"_UINavigationBarTitleView UIView",
	"_UIFormSheetPresentationController _UISheetPresentationController UISheetPresentationController UIPresentationController NSObject",
	"_UISheetAnimationController NSObject",
	"_UITabElement _UITab UITab NSObject",
	"UITableViewCellLayoutManager NSObject",
	"UIContentSizeCategoryPreference NSObject",
	"UIOpenURLAction UISOpenURLAction BSAction NSObject",
};

/* What an application's own subclass needs at load time: the superclass, by name, and a working realization. */
static void checkChain(NSArray<NSString *> *names)
{
	Class cls = NSClassFromString(names[0]);
	if (cls == Nil) {
		printf("FAIL: no class %s\n", [names[0] UTF8String]);
		failures++;
		return;
	}
	for (NSUInteger i = 1; i < [names count]; i++) {
		cls = class_getSuperclass(cls);
		if (cls == Nil || strcmp(class_getName(cls), [names[i] UTF8String]) != 0) {
			printf("FAIL: %s: superclass %lu is %s, not %s\n", [names[0] UTF8String], (unsigned long)i,
			       cls != Nil ? class_getName(cls) : "none", [names[i] UTF8String]);
			failures++;
			return;
		}
	}
}

static BOOL raises(NSString *expected, void (^block)(void))
{
	@try {
		block();
	} @catch (NSException *exception) {
		return [[exception name] isEqualToString:expected];
	}
	return NO;
}

static UIView *view(NSString *name)
{
	return [[NSClassFromString(name) alloc] initWithFrame:CGRectMake(0, 0, 100, 50)];
}

int main(void)
{
	@autoreleasepool {
		/* UIKit is an iOSSupport framework, so it is not linked by default. */
		if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) {
			printf("FAIL: dlopen: %s\n", dlerror());
			return 1;
		}
		for (size_t i = 0; i < sizeof(chains) / sizeof(chains[0]); i++)
			checkChain([@(chains[i]) componentsSeparatedByString:@" "]);

		for (NSString *name in @[@"_UIPortalView", @"_UIVisualEffectBackdropView", @"_UINavigationBarPalette",
		                         @"_UINavigationBarTitleView"]) {
			UIView *made = view(name);
			CHECK(made != nil && CGRectEqualToRect([made frame], CGRectMake(0, 0, 100, 50)));
			CHECK([made isUserInteractionEnabled] == ![name isEqualToString:@"_UIVisualEffectBackdropView"]);
			CHECK([[made subviews] count] == 0 && [made backgroundColor] == nil);
		}
		CHECK(view(@"_UICollectionViewListCell") != nil);
		CHECK([[view(@"_UIPortalView") layer] isKindOfClass:NSClassFromString(@"CAPortalLayer")]);
		CHECK([[view(@"_UIVisualEffectBackdropView") layer] isKindOfClass:NSClassFromString(@"CABackdropLayer")]);
		CHECK(raises(NSInternalInconsistencyException, ^{ view(@"_UIContentUnavailableView"); }));

		CHECK([[NSClassFromString(@"UITableViewCellLayoutManager") alloc] init] != nil);
		CHECK([[NSClassFromString(@"_UISheetAnimationController") alloc] init] != nil);
		CHECK([[NSClassFromString(@"_UITabElement") alloc] init] != nil);
		Class preference = NSClassFromString(@"UIContentSizeCategoryPreference");
		CHECK(preference != Nil && [[preference alloc] init] == nil);
		CHECK(raises(NSInternalInconsistencyException, ^{ (void)[[NSClassFromString(@"UIOpenURLAction") alloc] init]; }));
		CHECK(raises(NSInvalidArgumentException, ^{
			(void)[[NSClassFromString(@"_UIFormSheetPresentationController") alloc] init];
		}));

		/* A method that Darling does not have must not look as if it worked. */
		SEL unknown = NSSelectorFromString(@"darlingUnknownMethod");
		void (*call)(id, SEL) = (void (*)(id, SEL))objc_msgSend;
		CHECK(raises(NSInvalidArgumentException, ^{ call(view(@"_UINavigationBarPalette"), unknown); }));
		CHECK(raises(NSInvalidArgumentException, ^{ call(NSClassFromString(@"UIOpenURLAction"), unknown); }));
		CHECK(raises(NSInvalidArgumentException, ^{ call([NSClassFromString(@"UIOpenURLAction") alloc], unknown); }));
	}
	printf(failures == 0 ? "PASS\n" : "%d checks failed\n", failures);
	return failures != 0;
}
