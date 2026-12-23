// CFLAGS: -framework CoreMedia -framework CoreFoundation -DDARLING=1
// Copyright (C) 2026 Darling developers
//
// CMTimeMultiplyByFloat64, CMTimeMultiplyByRatio and the two range mappings. The expected values
// follow Apple's documentation and what macOS 26.7.3 answered
// (https://github.com/cristim/darling/actions/runs/51299916754); the rest is under DARLING. Prints PASS when everything
// holds; the exit code is the number of failed checks.
#include <CoreMedia/CoreMedia.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>

static int failures;

static void expect(int ok, const char *what, int line)
{
	if (!ok) {
		printf("FAIL line %d: %s\n", line, what);
		failures++;
	}
}
#define EXPECT(c) expect((c) != 0, #c, __LINE__)

static int same(CMTime a, CMTime b)
{
	return CMTIME_IS_NUMERIC(a) && CMTimeCompare(a, b) == 0;
}

#define ROUNDED(t) (((t).flags & kCMTimeFlags_HasBeenRounded) != 0)

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);

	// An exact result keeps its timescale, another one is rounded to a billion per second.
	CMTime t = CMTimeMultiplyByFloat64(CMTimeMake(7, 90000), 3.0);
	EXPECT(t.timescale == 90000 && t.value == 21 && !ROUNDED(t));
	t = CMTimeMultiplyByFloat64(CMTimeMake(3, 90000), 0.5);
	EXPECT(t.timescale == 1000000000 && t.value == 16667 && ROUNDED(t));
	// A value that does not fit halves the timescale; at 1 it is infinite.
	t = CMTimeMultiplyByFloat64(CMTimeMake(INT64_C(1) << 62, 90000), 4.0);
	EXPECT(t.timescale < 90000 && t.timescale > 0 && CMTIME_IS_NUMERIC(t));
	EXPECT(CMTIME_IS_POSITIVE_INFINITY(CMTimeMultiplyByFloat64(CMTimeMake(1, 1), 1e300)));
	EXPECT(CMTIME_IS_NEGATIVE_INFINITY(CMTimeMultiplyByFloat64(CMTimeMake(1, 1), -1e300)));
	t = CMTimeMake(1, 90000);
	t.flags |= kCMTimeFlags_HasBeenRounded;
	EXPECT(ROUNDED(CMTimeMultiplyByFloat64(t, 2.0)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByFloat64(kCMTimeInvalid, 2.0)));
	EXPECT(CMTIME_IS_INDEFINITE(CMTimeMultiplyByFloat64(kCMTimeIndefinite, 2.0)));
	EXPECT(CMTIME_IS_NEGATIVE_INFINITY(CMTimeMultiplyByFloat64(kCMTimePositiveInfinity, -2.0)));
	EXPECT(CMTIME_IS_POSITIVE_INFINITY(CMTimeMultiplyByFloat64(kCMTimeNegativeInfinity, -2.0)));
	EXPECT(CMTIME_IS_NEGATIVE_INFINITY(CMTimeMultiplyByFloat64(kCMTimePositiveInfinity, NAN)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByFloat64(CMTimeMake(1, 600), NAN)));

	// The exact rational value is kept.
	t = CMTimeMultiplyByRatio(CMTimeMake(10, 600), 3, 2);
	EXPECT(t.value == 30 && t.timescale == 1200);
	// A negative timescale can only be set by hand.
	t = CMTimeMake(1, 600);
	t.timescale = -600;
	t = CMTimeMultiplyByRatio(t, 1, 2);
	EXPECT(t.value == -1 && t.timescale == 1200);
	// The exact timescale does not fit: rounded at a billion per second.
	t = CMTimeMultiplyByRatio(CMTimeMake(1, 1000000000), 1, 3);
	EXPECT(t.value == 0 && t.timescale == 1000000000 && ROUNDED(t));
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByRatio(CMTimeMake(0, 600), 1, 0)));
	EXPECT(CMTIME_IS_NEGATIVE_INFINITY(CMTimeMultiplyByRatio(CMTimeMake(-1, 600), 1, 0)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByRatio(kCMTimePositiveInfinity, 0, 1)));
	t = CMTimeMultiplyByRatio(CMTimeMake(1, 600), 1, 7);
	EXPECT(same(t, CMTimeMake(1, 4200)) && !ROUNDED(t));
	// Exact, although the timescale times the divisor does not fit 32 bits.
	t = CMTimeMultiplyByRatio(CMTimeMake(1000000000, 1000000000), 1, 30);
	EXPECT(same(t, CMTimeMake(1, 30)) && !ROUNDED(t));
	// The product does not fit 64 bits, the quotient does.
	t = CMTimeMultiplyByRatio(CMTimeMake(INT64_C(1) << 62, 600), 1000, 1000);
	EXPECT(same(t, CMTimeMake(INT64_C(1) << 62, 600)) && !ROUNDED(t));
	EXPECT(CMTIME_IS_POSITIVE_INFINITY(CMTimeMultiplyByRatio(CMTimeMake(INT64_MAX, 1), 2, 1)));
	EXPECT(CMTIME_IS_NEGATIVE_INFINITY(CMTimeMultiplyByRatio(CMTimeMake(INT64_MAX, 1), 2, -1)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByRatio(kCMTimeInvalid, 1, 2)));
	EXPECT(CMTIME_IS_INDEFINITE(CMTimeMultiplyByRatio(kCMTimeIndefinite, 1, 2)));
	EXPECT(CMTIME_IS_POSITIVE_INFINITY(CMTimeMultiplyByRatio(kCMTimePositiveInfinity, 1, 2)));

	CMTimeRange from = CMTimeRangeMake(CMTimeMake(10, 1), CMTimeMake(4, 1));
	CMTimeRange to = CMTimeRangeMake(CMTimeMake(100, 1), CMTimeMake(8, 1));
	CMTimeRange empty = CMTimeRangeMake(CMTimeMake(10, 1), kCMTimeZero);
	EXPECT(same(CMTimeMapTimeFromRangeToRange(CMTimeMake(10, 1), from, to), CMTimeMake(100, 1)));
	EXPECT(same(CMTimeMapTimeFromRangeToRange(CMTimeMake(14, 1), from, to), CMTimeMake(108, 1)));
	EXPECT(same(CMTimeMapTimeFromRangeToRange(CMTimeMake(9, 1), from, to), CMTimeMake(98, 1)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMapTimeFromRangeToRange(CMTimeMake(11, 1), empty, to)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMapTimeFromRangeToRange(CMTimeMake(11, 1), from, empty)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMapTimeFromRangeToRange(CMTimeMakeWithEpoch(11, 1, 1), from, to)));
	CMTimeRange fromOpen = CMTimeRangeMake(CMTimeMake(10, 1), kCMTimePositiveInfinity);
	CMTimeRange toOpen = CMTimeRangeMake(CMTimeMake(100, 1), kCMTimePositiveInfinity);
	EXPECT(same(CMTimeMapTimeFromRangeToRange(CMTimeMake(13, 1), fromOpen, toOpen), CMTimeMake(103, 1)));
	EXPECT(same(CMTimeMapDurationFromRangeToRange(CMTimeMake(3, 1), from, to), CMTimeMake(6, 1)));
	// Apple's page promises the end of the target for the end of the source; macOS rounds.
	CMTimeRange longFrom = CMTimeRangeMake(kCMTimeZero, CMTimeMake(10010000001LL, 1000000000));
	CMTimeRange shortTo = CMTimeRangeMake(kCMTimeZero, CMTimeMake(20, 3));
	t = CMTimeMapTimeFromRangeToRange(longFrom.duration, longFrom, shortTo);
	EXPECT(t.value == 6666666667LL && t.timescale == 1000000000);
	EXPECT(CMTIME_IS_INVALID(CMTimeMapDurationFromRangeToRange(CMTimeMake(3, 1), empty, to)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMapDurationFromRangeToRange(CMTimeMakeWithEpoch(3, 1, 1), from, to)));

#ifdef DARLING
	t = CMTimeMultiplyByFloat64(CMTimeMake(3, 1000), 0.5);
	EXPECT(t.timescale == 1000000000 && t.value == 1500000 && !ROUNDED(t));
	t = CMTimeMultiplyByFloat64(CMTimeMake(-3, 90000), 0.5);
	EXPECT(t.timescale == 1000000000 && t.value == -16667 && ROUNDED(t));
#endif

	if (failures == 0)
		printf("PASS\n");
	return failures;
}
