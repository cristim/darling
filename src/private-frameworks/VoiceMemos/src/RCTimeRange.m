// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#include <float.h>
#include <math.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

// Begin and end in seconds
typedef struct {
	NSTimeInterval begin, end;
} RCTimeRange;

EXPORT const RCTimeRange RCTimeRangeZero = { 0, 0 };
EXPORT const RCTimeRange RCTimeRangeEverything = { -DBL_MAX, DBL_MAX };
EXPORT const RCTimeRange RCTimeRangeInvalid = { DBL_MAX, -DBL_MAX };

EXPORT RCTimeRange RCTimeRangeMake(NSTimeInterval begin, NSTimeInterval end)
{
	return (RCTimeRange){ begin, end };
}

EXPORT RCTimeRange RCTimeRangeFromCMTimeRange(CMTimeRange range)
{
	return RCTimeRangeMake(CMTimeGetSeconds(range.start), CMTimeGetSeconds(CMTimeRangeGetEnd(range)));
}

EXPORT NSTimeInterval RCTimeRangeDeltaWithExactPrecision(RCTimeRange range)
{
	return range.end - range.begin;
}

// Rounded to four decimals
EXPORT NSTimeInterval RCTimeRangeDeltaWithUIPrecision(RCTimeRange range)
{
	return round((range.end - range.begin) * 1e4) / 1e4;
}

EXPORT NSTimeInterval RCTimeRangeDelta(RCTimeRange range)
{
	return RCTimeRangeDeltaWithUIPrecision(range);
}

EXPORT NSTimeInterval RCTimeRangeGetMidTime(RCTimeRange range)
{
	return (range.begin + range.end) / 2;
}

EXPORT BOOL RCTimeRangeEqualToTimeRange(RCTimeRange a, RCTimeRange b)
{
	return fabs(a.begin - b.begin) < FLT_EPSILON && fabs(a.end - b.end) < FLT_EPSILON;
}

EXPORT BOOL RCTimeRangeContainsTime(RCTimeRange range, NSTimeInterval time)
{
	return time >= range.begin && time <= range.end;
}

EXPORT BOOL RCTimeRangeContainsRange(RCTimeRange range, RCTimeRange other)
{
	return other.begin >= range.begin && other.end <= range.end;
}

// Ranges that only touch each other intersect.
EXPORT BOOL RCTimeRangeIntersectsRange(RCTimeRange a, RCTimeRange b)
{
	return a.begin <= b.end && b.begin <= a.end;
}

EXPORT RCTimeRange RCTimeRangeIntersectTimeRange(RCTimeRange a, RCTimeRange b)
{
	RCTimeRange range = { a.begin < b.begin ? b.begin : a.begin, a.end < b.end ? a.end : b.end };
	return range.end < range.begin ? RCTimeRangeInvalid : range;
}

EXPORT NSTimeInterval RCTimeRangeConstrainTime(RCTimeRange range, NSTimeInterval time)
{
	NSTimeInterval late = range.begin < time ? time : range.begin;
	return late < range.end ? late : range.end;
}

// macOS has a longer text if a time is 100 or more. Its form is not known.
EXPORT NSString *NSStringFromRCTimeRange(RCTimeRange range)
{
	return [NSString stringWithFormat:@"[%g - %g]", range.begin, range.end];
}

// GUESS: a time that is negative, no number or too large counts as 0.
static NSTimeInterval shownTime(NSTimeInterval time)
{
	return time >= 0 && time < 1e14 ? time : 0;
}

// Two minus signs stand for a hidden part.
static NSString *const hiddenPart = @"\u2212\u2212";

// Hours only if there are any, such as 1:02:05. Minutes have two digits after hours or if padded.
// Any hidden component hides the seconds, but only from one minute on.
EXPORT NSString *RCLocalizedDurationWithHiddenComponents(NSTimeInterval duration, NSInteger hidden, BOOL padded)
{
	long seconds = shownTime(duration), hours = seconds / 3600, minutes = seconds / 60 % 60;
	NSString *rest = hidden && seconds >= 60 ? hiddenPart : [NSString stringWithFormat:@"%02ld", seconds % 60];
	if (hours) return [NSString stringWithFormat:@"%ld:%02ld:%@", hours, minutes, rest];
	return [NSString stringWithFormat:padded ? @"%02ld:%@" : @"%ld:%@", minutes, rest];
}

EXPORT NSString *RCLocalizedDuration(NSTimeInterval duration)
{
	return RCLocalizedDurationWithHiddenComponents(duration, 0, NO);
}

// Seconds and hundredths, which are cut off. There are minutes from three components on, and hours from four on.
// QUIRK: without padding, a time below one hour has one digit for minutes even after hours, as in 0:0:05.25.
static NSString *playbackText(NSTimeInterval time, NSTimeInterval longest, NSInteger components, BOOL hidden, BOOL padded)
{
	// The longest time decides how many components there are at least. NaN counts as long, as on macOS.
	if (!(longest < 3600)) components = 4;
	else if (longest >= 60 && components < 3) components = 3;

	long hundredths = floor(shownTime(time) * 100), seconds = hundredths / 100, hours = seconds / 3600;
	NSString *fraction = hidden ? hiddenPart : [NSString stringWithFormat:@"%02ld", hundredths % 100];
	if (components < 3) return [NSString stringWithFormat:@"%02ld.%@", seconds, fraction];
	NSString *rest = [NSString stringWithFormat:@"%@.%@", hidden && seconds >= 60 ? hiddenPart : [NSString stringWithFormat:@"%02ld", seconds % 60], fraction];
	if (components == 3) return [NSString stringWithFormat:padded ? @"%02ld:%@" : @"%ld:%@", seconds / 60, rest];
	return [NSString stringWithFormat:padded || hours ? @"%ld:%02ld:%@" : @"%ld:%ld:%@", hours, seconds / 60 % 60, rest];
}

EXPORT NSString *RCLocalizedPlaybackTimeWithMinimumComponents(NSTimeInterval time, NSTimeInterval longest, NSInteger components, BOOL padded)
{
	return playbackText(time, longest, components, NO, padded);
}

// If hidden, the hundredths are not shown, and from one minute on neither are the seconds.
EXPORT NSString *RCLocalizedPlaybackTime(NSTimeInterval time, NSTimeInterval longest, BOOL hidden, BOOL padded)
{
	return playbackText(time, longest, 3, hidden, padded);
}
