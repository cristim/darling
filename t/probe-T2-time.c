// CFLAGS: -framework CoreMedia -framework CoreFoundation
// What do the time multiplication and range mapping calls answer where the documentation is silent?
#include <CoreMedia/CoreMedia.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

static void show(const char *what, CMTime t)
{
	printf("T2: %s = value %lld, timescale %d, flags %u, epoch %lld\n", what, (long long)t.value,
		(int)t.timescale, (unsigned)t.flags, (long long)t.epoch);
}
#define SHOW(expr) show(#expr, expr)

int main(void)
{
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);
	CMTime one = CMTimeMake(1, 600), zero = CMTimeMake(0, 600), minus = CMTimeMake(-1, 600);
	CMTime pos = kCMTimePositiveInfinity, neg = kCMTimeNegativeInfinity, ind = kCMTimeIndefinite;

	SHOW(CMTimeMultiplyByFloat64(one, NAN));
	SHOW(CMTimeMultiplyByFloat64(one, INFINITY));
	SHOW(CMTimeMultiplyByFloat64(one, -INFINITY));
	SHOW(CMTimeMultiplyByFloat64(zero, INFINITY));
	SHOW(CMTimeMultiplyByFloat64(zero, -2.0));
	SHOW(CMTimeMultiplyByFloat64(one, -0.0));
	SHOW(CMTimeMultiplyByFloat64(pos, 0.0));
	SHOW(CMTimeMultiplyByFloat64(pos, -0.0));
	SHOW(CMTimeMultiplyByFloat64(neg, 0.0));
	SHOW(CMTimeMultiplyByFloat64(pos, NAN));
	SHOW(CMTimeMultiplyByFloat64(ind, NAN));
	SHOW(CMTimeMultiplyByFloat64(CMTimeMake(1, 3), 1.0 / 3));
	SHOW(CMTimeMultiplyByFloat64(CMTimeMake(3, 90000), 0.5));
	SHOW(CMTimeMultiplyByFloat64(CMTimeMake(3000000000000000001LL, 90000), 1.0));
	SHOW(CMTimeMultiplyByFloat64(CMTimeMake(INT64_MAX, 90001), 3.0));
	SHOW(CMTimeMultiplyByFloat64(CMTimeMake(INT64_MIN, 1), 1.0));
	SHOW(CMTimeMultiplyByFloat64(CMTimeMakeWithEpoch(1, 600, 5), 2.0));

	SHOW(CMTimeMultiplyByRatio(zero, 2, 3));
	SHOW(CMTimeMultiplyByRatio(zero, 1, 0));
	SHOW(CMTimeMultiplyByRatio(one, 0, 0));
	SHOW(CMTimeMultiplyByRatio(one, 1, 0));
	SHOW(CMTimeMultiplyByRatio(minus, 1, 0));
	SHOW(CMTimeMultiplyByRatio(one, -1, 0));
	CMTime noScale = one;
	noScale.timescale = 0;
	SHOW(CMTimeMultiplyByRatio(noScale, 1, 2));
	noScale.value = 0;
	SHOW(CMTimeMultiplyByRatio(noScale, 1, 2));
	noScale = one;
	noScale.timescale = -600;
	SHOW(CMTimeMultiplyByRatio(noScale, 1, 2));
	SHOW(CMTimeMultiplyByRatio(pos, 0, 1));
	SHOW(CMTimeMultiplyByRatio(pos, 1, 0));
	SHOW(CMTimeMultiplyByRatio(neg, -1, 1));
	SHOW(CMTimeMultiplyByRatio(one, 2, 4));
	SHOW(CMTimeMultiplyByRatio(one, 4, 2));
	SHOW(CMTimeMultiplyByRatio(CMTimeMake(10, 600), 3, 2));
	SHOW(CMTimeMultiplyByRatio(one, 1, 7));
	SHOW(CMTimeMultiplyByRatio(CMTimeMake(2, 600), 3, 4));
	SHOW(CMTimeMultiplyByRatio(one, 1, -7));
	SHOW(CMTimeMultiplyByRatio(CMTimeMake(1, 1000000000), 1, 3));
	SHOW(CMTimeMultiplyByRatio(CMTimeMake(1000000000, 1000000000), 1, 30));
	SHOW(CMTimeMultiplyByRatio(CMTimeMake(3000000000000000001LL, 1000000000), 1, 3));
	SHOW(CMTimeMultiplyByRatio(CMTimeMake(INT64_MAX, 600), 3, 2));
	SHOW(CMTimeMultiplyByRatio(CMTimeMakeWithEpoch(1, 600, 5), 2, 1));

	CMTimeRange from = CMTimeRangeMake(CMTimeMake(10, 1), CMTimeMake(4, 1));
	CMTimeRange to = CMTimeRangeMake(CMTimeMake(100, 1), CMTimeMake(8, 1));
	CMTimeRange empty = CMTimeRangeMake(CMTimeMake(10, 1), kCMTimeZero);
	CMTimeRange negative = CMTimeRangeMake(CMTimeMake(10, 1), CMTimeMake(-4, 1));
	CMTimeRange open = CMTimeRangeMake(CMTimeMake(10, 1), pos);
	CMTimeRange unsure = CMTimeRangeMake(CMTimeMake(10, 1), ind);
	CMTimeRange third = CMTimeRangeMake(CMTimeMake(0, 90000), CMTimeMake(90001, 90000));
	CMTimeRange big = CMTimeRangeMake(CMTimeMake(0, 1000000007), CMTimeMake(3000000019LL, 1000000007));
	CMTimeRange later = CMTimeRangeMake(CMTimeMakeWithEpoch(100, 1, 7), CMTimeMake(8, 1));
	CMTime t = CMTimeMake(13, 1);
	SHOW(CMTimeMapTimeFromRangeToRange(t, from, to));
	SHOW(CMTimeMapTimeFromRangeToRange(t, third, from));
	SHOW(CMTimeMapTimeFromRangeToRange(CMTimeMake(1, 3), from, third));
	SHOW(CMTimeMapTimeFromRangeToRange(t, third, big));
	SHOW(CMTimeMapTimeFromRangeToRange(t, negative, to));
	SHOW(CMTimeMapTimeFromRangeToRange(t, from, negative));
	SHOW(CMTimeMapTimeFromRangeToRange(t, unsure, to));
	SHOW(CMTimeMapTimeFromRangeToRange(t, open, to));
	SHOW(CMTimeMapTimeFromRangeToRange(t, from, open));
	SHOW(CMTimeMapTimeFromRangeToRange(t, kCMTimeRangeInvalid, to));
	SHOW(CMTimeMapTimeFromRangeToRange(pos, from, to));
	SHOW(CMTimeMapTimeFromRangeToRange(ind, from, to));
	SHOW(CMTimeMapTimeFromRangeToRange(t, from, later));
	SHOW(CMTimeMapDurationFromRangeToRange(t, from, to));
	SHOW(CMTimeMapDurationFromRangeToRange(t, empty, to));
	SHOW(CMTimeMapDurationFromRangeToRange(t, from, empty));
	SHOW(CMTimeMapDurationFromRangeToRange(t, negative, to));
	SHOW(CMTimeMapDurationFromRangeToRange(t, open, open));
	SHOW(CMTimeMapDurationFromRangeToRange(t, open, to));
	SHOW(CMTimeMapDurationFromRangeToRange(t, third, big));
	SHOW(CMTimeMapDurationFromRangeToRange(pos, from, to));
	CMTimeRange longFrom = CMTimeRangeMake(kCMTimeZero, CMTimeMake(10010000001LL, 1000000000));
	CMTimeRange shortTo = CMTimeRangeMake(kCMTimeZero, CMTimeMake(20, 3));
	SHOW(CMTimeMapTimeFromRangeToRange(longFrom.duration, longFrom, shortTo));
	SHOW(CMTimeMapDurationFromRangeToRange(longFrom.duration, longFrom, shortTo));
	printf("T2: end\n");
	return 0;
}
