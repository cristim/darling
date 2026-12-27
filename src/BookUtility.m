// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <darling-stub-class.h>
#include <math.h>
#include <stdlib.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

// Stubs: the methods of these classes are not known, so there are no accounts, restrictions or archives.
DARLING_STUB_CLASS(BUAccountsProvider)
DARLING_STUB_CLASS(BUAppGroup)
DARLING_STUB_CLASS(BUBag)
DARLING_STUB_CLASS(BUCoalescingCallBlock)
DARLING_STUB_CLASS(BUNetworkMonitor)
DARLING_STUB_CLASS(BURestrictionsProvider)
DARLING_STUB_CLASS(BUZipArchive)
DARLING_STUB_SUBCLASS(BUZipFileArchive, BUZipArchive)

EXPORT NSString *const BUBooksGroupContainerIdentifier = @"group.com.apple.iBooks";

EXPORT BOOL BUIsRunningTests(void)
{
	return NO;
}

// On macOS the answer was YES for a user without an acknowledgement. Nothing records one here, so Books must not ask.
EXPORT BOOL BUIsGDPRAcknowledgementNeededForBooks(void)
{
	return NO;
}

EXPORT NSArray *BUOnboardingAllBundleIDs(void)
{
	return [NSArray arrayWithObject:@"com.apple.onboarding.ibooks"];
}

EXPORT id BUDynamicCast(Class class, id object)
{
	return [object isKindOfClass:class] ? object : nil;
}

EXPORT id BUProtocolCast(Protocol *protocol, id object)
{
	return [object conformsToProtocol:protocol] ? object : nil;
}

// The object if it has this class and conforms to all of the protocols
EXPORT id BUClassAndProtocolCast(id object, Class class, NSUInteger count, ...)
{
	BOOL right = [object isKindOfClass:class];
	va_list protocols;
	va_start(protocols, count);
	for (NSUInteger i = 0; right && i < count; i++) right = [object conformsToProtocol:va_arg(protocols, Protocol *)];
	va_end(protocols);
	return right ? object : nil;
}

// The number at the start of a string, or the integer part of a number. 0 for anything else.
EXPORT long long BUStoreIdFromObject(id object)
{
	if ([object isKindOfClass:[NSString class]]) return strtoull([object UTF8String], NULL, 10);
	return [object isKindOfClass:[NSNumber class]] ? [object longLongValue] : 0;
}

EXPORT NSString *BUStoreIdStringFromObject(id object)
{
	if ([object isKindOfClass:[NSString class]]) return object;
	return [object isKindOfClass:[NSNumber class]] ? [object stringValue] : nil;
}

EXPORT CGPoint CGPointAdd(CGPoint a, CGPoint b)
{
	return CGPointMake(a.x + b.x, a.y + b.y);
}

EXPORT CGPoint CGPointSubtract(CGPoint a, CGPoint b)
{
	return CGPointMake(a.x - b.x, a.y - b.y);
}

EXPORT CGPoint CGPointMultiply(CGPoint point, CGFloat factor)
{
	return CGPointMake(point.x * factor, point.y * factor);
}

// To whole pixels. A scale of 0 counts as 1.
static CGFloat roundForScale(CGFloat value, CGFloat scale)
{
	if (scale == 0) scale = 1;
	return round(value * scale) / scale;
}

EXPORT CGPoint CGPointRoundForScale(CGPoint point, CGFloat scale)
{
	return CGPointMake(roundForScale(point.x, scale), roundForScale(point.y, scale));
}

// The origin and the size are rounded each on its own.
EXPORT CGRect CGRectRoundedForScale(CGRect rect, CGFloat scale)
{
	return CGRectMake(roundForScale(rect.origin.x, scale), roundForScale(rect.origin.y, scale), roundForScale(rect.size.width, scale), roundForScale(rect.size.height, scale));
}

EXPORT CGSize CGSizeCeilForScale(CGSize size, CGFloat scale)
{
	if (scale == 0) scale = 1;
	return CGSizeMake(ceil(size.width * scale) / scale, ceil(size.height * scale) / scale);
}

EXPORT CGSize CGSizeScale(CGSize size, CGFloat factor)
{
	return CGSizeMake(size.width * factor, size.height * factor);
}

EXPORT CGFloat CGSizeScaleThatFitsInCGSize(CGSize size, CGSize target)
{
	return fmin(target.width / size.width, target.height / size.height);
}

EXPORT CGFloat CGSizeScaleThatFillsInCGSize(CGSize size, CGSize target)
{
	return fmax(target.width / size.width, target.height / size.height);
}

EXPORT CGSize CGSizeScaledToFillInSize(CGSize size, CGSize target)
{
	return CGSizeScale(size, CGSizeScaleThatFillsInCGSize(size, target));
}

EXPORT CGRect CGRectMakeWithOriginSize(CGPoint origin, CGSize size)
{
	return (CGRect){ origin, size };
}

EXPORT CGRect CGRectMakeWithSize(CGSize size)
{
	return (CGRect){ CGPointZero, size };
}

EXPORT CGRect CGRectMakeWithCenterAndSize(CGPoint center, CGSize size)
{
	return CGRectMake(center.x - size.width / 2, center.y - size.height / 2, size.width, size.height);
}

EXPORT CGPoint CGRectGetCenterNoRounding(CGRect rect)
{
	return CGPointMake(rect.origin.x + rect.size.width / 2, rect.origin.y + rect.size.height / 2);
}

// Halves are rounded up, also below 0.
EXPORT CGPoint CGRectGetCenter(CGRect rect)
{
	CGPoint center = CGRectGetCenterNoRounding(rect);
	return CGPointMake(floor(center.x + 0.5), floor(center.y + 0.5));
}

EXPORT CGRect CGRectCenterRectInRect(CGRect rect, CGRect target)
{
	return CGRectMakeWithCenterAndSize(CGRectGetCenterNoRounding(target), rect.size);
}

// As large as possible with the same proportions, in the middle of the target.
// QUIRK: a negative side of the rect stays negative in the size, but the origin is that of the positive size.
EXPORT CGRect CGRectFitRectInRectAbsoluteNoRounding(CGRect rect, CGRect target)
{
	CGFloat scale = CGSizeScaleThatFitsInCGSize(rect.size, target.size);
	CGSize size = isfinite(scale) ? CGSizeScale(rect.size, scale) : CGSizeZero;
	CGPoint center = CGRectGetCenterNoRounding(target);
	return CGRectMake(center.x - fabs(size.width) / 2, center.y - fabs(size.height) / 2, size.width, size.height);
}

// QUIRK: for the two functions below the origin of the target does not count, the result is relative to it.
static CGRect fitInSize(CGRect rect, CGSize target)
{
	CGRect fit = CGRectFitRectInRectAbsoluteNoRounding(rect, CGRectMakeWithSize(target));
	fit.size = CGSizeMake(fabs(fit.size.width), fabs(fit.size.height));
	return fit;
}

// Rounded outwards
EXPORT CGRect CGRectFitRectInRect(CGRect rect, CGRect target)
{
	return CGRectIntegral(fitInSize(rect, target.size));
}

// The origin and the size rounded down
EXPORT CGRect CGRectFitRectInRectClip(CGRect rect, CGRect target)
{
	CGRect fit = fitInSize(rect, target.size);
	return CGRectMake(floor(fit.origin.x), floor(fit.origin.y), floor(fit.size.width), floor(fit.size.height));
}
