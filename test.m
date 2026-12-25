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
/* Functions and constants that applications bind in UIKit without a public declaration, as on macOS 26.7.3.  Looked up
 * at run time: UIKit is an iOSSupport framework. */
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { printf("FAIL line %d: %s\n", __LINE__, #condition); failures++; } } while (0)

static void *find(const char *name)
{
	void *address = dlsym(RTLD_DEFAULT, name);
	if (address == NULL) {
		printf("FAIL: no %s\n", name);
		exit(1);
	}
	return address;
}

#define CALL(type, name, types, ...) (((type (*) types)find(name))(__VA_ARGS__))
#define NEAR(a, b) (fabs((a) - (b)) < 1e-4)

static NSString *language(NSString *mode) { return CALL(NSString *, "UIKeyboardInputModeGetBaseLanguage", (id), mode); }

static BOOL fits(CGSize size, CGSize target, CGFloat scale)
{
	CGAffineTransform t = CALL(CGAffineTransform, "_UIScaleTransformForAspectFitOfSizeInTargetSize", (CGSize, CGSize),
		size, target);
	return NEAR(t.a, scale) && NEAR(t.d, scale) && t.b == 0 && t.c == 0 && t.tx == 0 && t.ty == 0;
}

static CGFloat tableRadius(NSInteger idiom)
{
	id traits = ((id (*)(id, SEL, NSInteger))objc_msgSend)(NSClassFromString(@"UITraitCollection"),
		NSSelectorFromString(@"traitCollectionWithUserInterfaceIdiom:"), idiom);
	return CALL(CGFloat, "_UITableViewDefaultSectionCornerRadiusForTraitCollection", (id), traits);
}

int main(void)
{
	@autoreleasepool {
		if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) {
			printf("FAIL: dlopen: %s\n", dlerror());
			return 1;
		}
		CHECK(*(const CGFloat *)find("_UISheetCornerRadius") == 8);
		CHECK(*(const CGFloat *)find("_UICollectionListLayoutUnavailable") == -1000);

		/* YES on macOS 26; NO in Darling, which does not draw that design. */
		printf("_UISolariumEnabled is %d\n", CALL(BOOL, "_UISolariumEnabled", (void)));
		CHECK(CALL(BOOL, "_UIEnhancedMainMenuEnabled", (void)));
		CHECK(!CALL(BOOL, "_UIApplicationIsExtension", (void)));
		CHECK(!CALL(BOOL, "_UIAccessibilityFullKeyboardAccessEnabled", (void)));
		CHECK(CALL(float, "UIAnimationDragCoefficient", (void)) == 1);
		CHECK(CALL(CGFloat, "UIInterfaceGetContentDisabledAlpha", (void)) == 0.4);
		id root = CALL(id, "UISystemRootDirectory", (void));
		CHECK([root isKindOfClass:[NSString class]] && [root isEqual:@"/"]);
		CHECK(CALL(id, "UIITunesStoreResolvedURLForHTTPURL", (id), [NSURL URLWithString:@"https://example.com/a"]) == nil);

		NSString *large = @"UICTContentSizeCategoryL", *small = @"UICTContentSizeCategoryXS";
		NSString *accessibility = @"UICTContentSizeCategoryAccessibilityM";
		const char *compare = "_UIContentSizeCategoryCompareToContentSizeCategory";
		CHECK(CALL(NSInteger, compare, (id, id), large, small) == 1);
		CHECK(CALL(NSInteger, compare, (id, id), large, accessibility) == -1);
		CHECK(CALL(NSInteger, compare, (id, id), large, large) == 0);
		CHECK(CALL(BOOL, "_UIContentSizeCategoryIsAccessibilityContentSizeCategory", (id), accessibility));
		CHECK(!CALL(BOOL, "_UIContentSizeCategoryIsAccessibilityContentSizeCategory", (id), large));

		CHECK([language(@"en_US@sw=QWERTY;hw=US") isEqualToString:@"en"]);
		CHECK([language(@"zh-Hant") isEqualToString:@"zh"] && [language(@"emoji@sw=Emoji") isEqualToString:@"emoji"]);
		CHECK([language(@"EN_us") isEqualToString:@"en"] && language(@"") == nil && language(nil) == nil);

		CHECK(fits(CGSizeMake(10, 20), CGSizeMake(200, 50), 2.5));
		CHECK(fits(CGSizeMake(1, 1), CGSizeMake(5000, 5000), 5000));
		CHECK(fits(CGSizeMake(10, 20), CGSizeMake(0, 100), 0.01));
		CHECK(fits(CGSizeMake(0, 20), CGSizeMake(10, 10), 1));

		/* Phone, pad, CarPlay, Mac, Vision. */
		CHECK(tableRadius(0) == 26 && tableRadius(1) == 26 && tableRadius(3) == 10 && tableRadius(6) == 16);
		CHECK(NEAR(tableRadius(5), 15.5844));

		/* Half-transparent red over opaque blue, for each operation. */
		static const uint32_t expected[] = {
			0x00000000, 0x80000080, 0xff7f0080, 0x80000080, 0x00000000, 0xff7f0080, 0xffff0000, 0x80800000, 0x7f7f0000,
			0x80800000, 0x7f7f0000, 0xff7f0000, 0xffff0080, 0xff7f0000, 0xffff0080, 0xffff0000, 0xff7f0000, 0xffff0080,
		};
		uint32_t pixel = 0;
		CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
		CGContextRef context = CGBitmapContextCreate(&pixel, 1, 1, 8, 4, space, kCGImageAlphaPremultipliedLast);
		CGContextSetRGBFillColor(context, 1, 0, 0, 0.5);
		CALL(void, "UIGraphicsPushContext", (CGContextRef), context);
		for (int i = 0; i < (int)(sizeof(expected) / sizeof(expected[0])); i++) {
			pixel = 0xffff0000;
			CALL(void, "UIRectFillUsingOperation", (CGRect, int), CGRectMake(0, 0, 1, 1), i);
			for (int shift = 0; shift < 32; shift += 8) {
				if (abs((int)(pixel >> shift & 0xff) - (int)(expected[i] >> shift & 0xff)) > 1) {
					printf("FAIL: operation %d gives %08x, not %08x\n", i, pixel, expected[i]);
					failures++;
					break;
				}
			}
		}
		CALL(void, "UIGraphicsPopContext", (void));
		CGContextRelease(context);
		CGColorSpaceRelease(space);
	}
	printf(failures == 0 ? "PASS\n" : "%d checks failed\n", failures);
	return failures != 0;
}
