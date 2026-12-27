// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

static CGFloat linear(CGFloat value)
{
	value = MIN(MAX(value, 0), 1);
	return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4);
}

// The luminance Y of the XYZ color space with the white point D50, without the alpha. The factors are those of the sRGB
// profile. macOS gives more for a color outside of sRGB, which is cut off here.
EXPORT CGFloat UISColorLuminance(CGColorRef color)
{
	CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
	CGColorRef matched = color ? CGColorCreateCopyByMatchingToColorSpace(space, kCGRenderingIntentDefault, color, NULL) : NULL;
	CGColorSpaceRelease(space);
	if (!matched) {
		// macOS traps for NULL.
		NSLog(@"UISColorLuminance: %@ has no color in sRGB", color);
		return 0;
	}
	const CGFloat *parts = CGColorGetComponents(matched);
	CGFloat luminance = 0.2225 * linear(parts[0]) + 0.7169 * linear(parts[1]) + 0.0606 * linear(parts[2]);
	CGColorRelease(matched);
	return luminance;
}
