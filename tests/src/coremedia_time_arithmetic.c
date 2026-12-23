// CFLAGS: -framework CoreMedia -framework CoreFoundation -DDARLING=1
// Copyright (C) 2026 Darling developers
//
// CMTimeMultiplyByFloat64, CMTimeMultiplyByRatio and the two range mappings. The expected values
// follow Apple's documentation; what it leaves open is under DARLING. Prints PASS when everything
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

	// The timescale is doubled until it is at least 65536.
	CMTime t = CMTimeMultiplyByFloat64(CMTimeMake(3, 1000), 0.5);
	EXPECT(t.timescale == 128000 && t.value == 192 && !ROUNDED(t));
	t = CMTimeMultiplyByFloat64(CMTimeMake(7, 90000), 3.0);
	EXPECT(t.timescale == 90000 && t.value == 21 && !ROUNDED(t));
	// Rounding, half away from zero, sets the flag.
	t = CMTimeMultiplyByFloat64(CMTimeMake(-3, 90000), 0.5);
	EXPECT(t.timescale == 90000 && t.value == -2 && ROUNDED(t));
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

	// The exact rational value is kept.
	EXPECT(same(CMTimeMultiplyByRatio(CMTimeMake(10, 600), 3, 2), CMTimeMake(15, 600)));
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
	// The end maps to the end, also where the ratio of the ranges is not exact.
	CMTimeRange longFrom = CMTimeRangeMake(kCMTimeZero, CMTimeMake(10010000001LL, 1000000000));
	CMTimeRange shortTo = CMTimeRangeMake(kCMTimeZero, CMTimeMake(20, 3));
	EXPECT(same(CMTimeMapTimeFromRangeToRange(longFrom.duration, longFrom, shortTo), shortTo.duration));
	EXPECT(CMTIME_IS_INVALID(CMTimeMapDurationFromRangeToRange(CMTimeMakeWithEpoch(3, 1, 1), from, to)));

#ifdef DARLING
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByFloat64(CMTimeMake(1, 600), NAN)));
	EXPECT(CMTIME_IS_INVALID(CMTimeMultiplyByRatio(CMTimeMake(0, 600), 1, 0)));
	EXPECT(CMTIME_IS_NEGATIVE_INFINITY(CMTimeMultiplyByRatio(CMTimeMake(-1, 600), 1, 0)));
	EXPECT(CMTimeMultiplyByRatio(CMTimeMake(10, 600), 3, 2).timescale == 600);
	EXPECT(CMTimeMultiplyByRatio(CMTimeMake(1, 600), 1, 7).timescale == 4200);
	// The exact timescale is too large: the largest one is used, with rounding.
	t = CMTimeMultiplyByRatio(CMTimeMake(1, 1000000000), 1, 3);
	EXPECT(t.timescale == INT32_MAX && t.value == 1 && ROUNDED(t));
	EXPECT(CMTIME_IS_INVALID(CMTimeMapDurationFromRangeToRange(CMTimeMake(3, 1), empty, to)));
#endif

	if (failures == 0)
		printf("PASS\n");
	return failures;
}
