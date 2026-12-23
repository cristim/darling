// CFLAGS: -framework CoreMedia -framework CoreFoundation -DDARLING=1
// Copyright (C) 2026 Darling developers
//
// Sample buffer sizes, timing, invalidation and data readiness. The expected values follow Apple's
// documentation and what macOS 26.7.3 answered
// (https://github.com/cristim/darling/actions/runs/51299916754); the rest is under DARLING. Prints PASS when everything holds; the exit
// code is the number of failed checks.
#include <CoreMedia/CoreMedia.h>
#include <stdio.h>

static int failures, invalidations;

static void expect(int ok, const char *what, int line)
{
	if (!ok) {
		printf("FAIL line %d: %s\n", line, what);
		failures++;
	}
}
#define EXPECT(c) expect((c) != 0, #c, __LINE__)

static void invalidated(CMSampleBufferRef sbuf, uint64_t refcon)
{
	EXPECT(refcon == 42);
	invalidations++;
	EXPECT(CMSampleBufferIsValid(sbuf));
#ifdef DARLING
	// macOS runs the callback again here.
	EXPECT(CMSampleBufferInvalidate(sbuf) == noErr);
#endif
}

#ifdef DARLING
static OSStatus failsData(CMSampleBufferRef sbuf, void *refcon)
{
	CMSampleBufferSetDataFailed(sbuf, -5);
	return noErr;
}

static OSStatus invalidatesBuffer(CMSampleBufferRef sbuf, void *refcon)
{
	CMSampleBufferInvalidate(sbuf);
	return noErr;
}

// The first sample keeps the timescale given at creation.
static OSStatus firstSample(CMSampleBufferRef sample, CMItemCount index, void *refcon)
{
	CMSampleTimingInfo t = kCMTimingInfoInvalid;
	OSStatus status = CMSampleBufferGetSampleTimingInfo(sample, 0, &t);
	if (index == 0)
		EXPECT(status == noErr && t.presentationTimeStamp.timescale == 600 && t.presentationTimeStamp.value == 100);
	return noErr;
}
#endif

static OSStatus ignoreSample(CMSampleBufferRef sample, CMItemCount index, void *refcon)
{
	return noErr;
}

static CMSampleBufferRef create(CMItemCount samples, CMItemCount timings, const CMSampleTimingInfo *timing,
	CMItemCount sizeCount, const size_t *sizes)
{
	CMSampleBufferRef sbuf = NULL;
	EXPECT(CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, NULL, samples, timings, timing, sizeCount,
		sizes, &sbuf) == noErr);
	return sbuf;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);

	const CMSampleTimingInfo one = { CMTimeMake(10, 600), CMTimeMake(100, 600), kCMTimeInvalid };
	const size_t sizes[3] = { 5, 6, 7 }, same = 4;
	CMSampleBufferRef a = create(3, 1, &one, 3, sizes), b = create(3, 0, NULL, 1, &same);
	CMSampleBufferRef bare = create(3, 0, NULL, 0, NULL);
	if (a == NULL || b == NULL || bare == NULL)
		return failures;

	CMSampleTimingInfo timing[3];
	CMItemCount needed = -1;
	EXPECT(CMSampleBufferGetSampleTimingInfo(a, 2, timing) == noErr);
	EXPECT(CMTimeCompare(timing[0].presentationTimeStamp, CMTimeMake(120, 600)) == 0);
	EXPECT(CMTimeCompare(timing[0].duration, one.duration) == 0);
	EXPECT(CMTIME_IS_INVALID(timing[0].decodeTimeStamp));
	EXPECT(CMSampleBufferGetSampleTimingInfo(a, 3, timing) == kCMSampleBufferError_SampleIndexOutOfRange);
	EXPECT(CMSampleBufferGetSampleTimingInfo(b, 0, timing) == kCMSampleBufferError_BufferHasNoSampleTimingInfo);
	EXPECT(CMSampleBufferGetSampleTimingInfoArray(a, 0, NULL, &needed) == noErr && needed == 1);
	EXPECT(CMSampleBufferGetSampleTimingInfoArray(a, 1, timing, &needed) == noErr && needed == 1);
	needed = -1;
	EXPECT(CMSampleBufferGetSampleTimingInfoArray(b, 3, timing, &needed)
		== kCMSampleBufferError_BufferHasNoSampleTimingInfo && needed == 0);
	EXPECT(CMSampleBufferGetSampleTimingInfo(b, 3, timing) == kCMSampleBufferError_BufferHasNoSampleTimingInfo);
#ifdef DARLING
	// b has no data either; macOS answers another error for that.
	EXPECT(CMSampleBufferCallForEachSample(b, ignoreSample, NULL)
		== kCMSampleBufferError_BufferHasNoSampleTimingInfo);
#endif
	CMSampleBufferRef none = NULL;
	EXPECT(CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, NULL, 0, 1, &one, 1, &same, &none)
		== kCMSampleBufferError_InvalidEntryCount);

	size_t got[3] = { 0, 0, 0 };
	EXPECT(CMSampleBufferGetSampleSize(a, 1) == 6 && CMSampleBufferGetSampleSize(b, 2) == 4);
	EXPECT(CMSampleBufferGetSampleSize(a, 3) == 0 && CMSampleBufferGetSampleSize(a, -1) == 0);
	EXPECT(CMSampleBufferGetSampleSize(bare, 0) == 0 && CMSampleBufferGetTotalSampleSize(bare) == 0);
	EXPECT(CMSampleBufferGetTotalSampleSize(a) == 18 && CMSampleBufferGetTotalSampleSize(b) == 12);
	EXPECT(CMSampleBufferGetSampleSizeArray(a, 0, NULL, &needed) == noErr && needed == 3);
	needed = -1;
	EXPECT(CMSampleBufferGetSampleSizeArray(a, 2, got, &needed) == kCMSampleBufferError_ArrayTooSmall && needed == 3);
	EXPECT(CMSampleBufferGetSampleSizeArray(a, 3, got, NULL) == noErr && got[0] == 5 && got[2] == 7);
	EXPECT(CMSampleBufferGetSampleSizeArray(b, 1, got, &needed) == noErr && needed == 1 && got[0] == 4);
	needed = -1;
	EXPECT(CMSampleBufferGetSampleSizeArray(bare, 3, got, &needed)
		== kCMSampleBufferError_BufferHasNoSampleSizes && needed == 0);

	EXPECT(CMSampleBufferCallForEachSample(bare, ignoreSample, NULL) == kCMSampleBufferError_CannotSubdivide);

	OSStatus status = -1;
	EXPECT(!CMSampleBufferDataIsReady(a) && !CMSampleBufferHasDataFailed(a, NULL));
	EXPECT(CMSampleBufferSetDataReady(a) == noErr && CMSampleBufferDataIsReady(a));
	// Readiness cannot be undone.
	EXPECT(CMSampleBufferSetDataFailed(a, -1) == kCMSampleBufferError_AlreadyHasDataBuffer);
	EXPECT(CMSampleBufferDataIsReady(a));
#ifdef DARLING
	EXPECT(CMSampleBufferSetDataReady(a) == noErr && CMSampleBufferMakeDataReady(a) == noErr);
#endif
	EXPECT(CMSampleBufferSetDataFailed(b, -12345) == noErr);
	EXPECT(CMSampleBufferHasDataFailed(b, &status) && status == -12345);
	EXPECT(!CMSampleBufferDataIsReady(b));
	// The first failure stays; noErr is recorded as a failure too.
	CMSampleBufferSetDataFailed(b, -222);
	status = -1;
	EXPECT(CMSampleBufferHasDataFailed(b, &status) && status == -12345);
	status = -1;
	EXPECT(!CMSampleBufferHasDataFailed(bare, &status) && status == -1);
	EXPECT(CMSampleBufferSetDataFailed(bare, noErr) == noErr);
	EXPECT(CMSampleBufferHasDataFailed(bare, &status) && status == kCMSampleBufferError_DataFailed);
	EXPECT(CMSampleBufferSetInvalidateCallback(bare, NULL, 0) == noErr);

	EXPECT(CMSampleBufferIsValid(a) && !CMSampleBufferIsValid(NULL));
	EXPECT(CMSampleBufferSetInvalidateCallback(a, invalidated, 42) == noErr);
	EXPECT(CMSampleBufferSetInvalidateCallback(a, invalidated, 42) == kCMSampleBufferError_RequiredParameterMissing);
	EXPECT(CMSampleBufferSetInvalidateHandler(a, ^(CMSampleBufferRef s) { invalidations += 100; })
		== kCMSampleBufferError_RequiredParameterMissing);
	EXPECT(CMSampleBufferInvalidate(a) == noErr && invalidations == 1);
	EXPECT(!CMSampleBufferIsValid(a));
	EXPECT(CMSampleBufferGetSampleTimingInfo(a, 0, timing) == kCMSampleBufferError_Invalidated);
	EXPECT(CMSampleBufferGetSampleSizeArray(a, 3, got, NULL) == kCMSampleBufferError_Invalidated);
	CFRelease(a);
	EXPECT(invalidations == 1);

#ifdef DARLING
	// A handler may give up its owner's reference.
	__block CMSampleBufferRef owned = create(1, 1, &one, 1, &same);
	EXPECT(CMSampleBufferSetInvalidateHandler(owned, ^(CMSampleBufferRef s) {
		invalidations += 100;
		CFRelease(owned);
		owned = NULL;
	}) == noErr);
	EXPECT(CMSampleBufferInvalidate(owned) == noErr && invalidations == 101 && owned == NULL);

	EXPECT(CMSampleBufferSetDataReady(b) == -12345);
	EXPECT(CMSampleBufferMakeDataReady(b) == -12345);
	CMSampleBufferRef c = create(1, 1, &one, 1, &same);
	EXPECT(CMSampleBufferInvalidate(c) == noErr);
	EXPECT(CMSampleBufferInvalidate(c) == kCMSampleBufferError_Invalidated);
	EXPECT(CMSampleBufferGetNumSamples(c) == 0 && CMSampleBufferGetTotalSampleSize(c) == 0);
	EXPECT(CMSampleBufferSetDataReady(c) == kCMSampleBufferError_Invalidated);
	CFRelease(c);

	CMSampleBufferMakeDataReadyCallback callbacks[2] = { failsData, invalidatesBuffer };
	const OSStatus answers[2] = { -5, kCMSampleBufferError_Invalidated };
	for (int i = 0; i < 2; i++) {
		CMSampleBufferRef d = NULL;
		EXPECT(CMSampleBufferCreate(NULL, NULL, false, callbacks[i], NULL, NULL, 1, 0, NULL, 0, NULL, &d) == noErr);
		EXPECT(CMSampleBufferMakeDataReady(d) == answers[i] && !CMSampleBufferDataIsReady(d));
		CFRelease(d);
	}

	// A duration in another timescale than the timestamp, which adding to it would change.
	const CMSampleTimingInfo mixed = { CMTimeMake(1, 1000), CMTimeMake(100, 600), kCMTimeInvalid };
	CMSampleBufferRef timed = create(2, 1, &mixed, 1, &same), untimed = create(2, 0, NULL, 1, &same);
	EXPECT(CMSampleBufferCallForEachSample(timed, firstSample, NULL) == noErr);
	EXPECT(CMSampleBufferCallForEachSample(untimed, firstSample, NULL)
		== kCMSampleBufferError_BufferHasNoSampleTimingInfo);
	CFRelease(timed);
	CFRelease(untimed);
#endif
	CFRelease(b);
	CFRelease(bare);

	if (failures == 0)
		printf("PASS\n");
	return failures;
}
