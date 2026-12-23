// CFLAGS: -framework CoreMedia -framework CoreFoundation -DDARLING=1
// Copyright (C) 2026 Darling developers
//
// Sample buffer copies and audio sample buffers. The expected values follow Apple's documentation and
// what macOS 26.7.3 answered (https://github.com/cristim/darling/actions/runs/51327658278); the rest is
// under DARLING. Prints PASS when everything holds; the exit code is the number of
// failed checks.
#include <CoreMedia/CoreMedia.h>
#include <stdio.h>
#include <string.h>

static int failures;

static void expect(int ok, const char *what, int line)
{
	if (!ok) {
		printf("FAIL line %d: %s\n", line, what);
		failures++;
	}
}
#define EXPECT(c) expect((c) != 0, #c, __LINE__)

static OSStatus makeReady(CMSampleBufferRef sbuf, void *refcon)
{
	(*(int *)refcon)++;
	return noErr;
}

static void invalidated(CMSampleBufferRef sbuf, uint64_t refcon)
{
	(*(int *)(uintptr_t)refcon)++;
}

// A copy of a buffer that is not ready sees what becomes of the original.
static void testSourceFailure(Boolean invalidate)
{
	CMSampleBufferRef original = NULL, copy = NULL, empty = NULL, none = NULL;
	EXPECT(CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, &original) == noErr);
	EXPECT(CMSampleBufferCreateCopy(NULL, original, &copy) == noErr && copy != NULL);
	if (copy == NULL)
		return;
	const OSStatus expected = invalidate ? kCMSampleBufferError_DataCanceled : -5;
	if (invalidate)
		EXPECT(CMSampleBufferInvalidate(original) == noErr);
	else
		EXPECT(CMSampleBufferSetDataFailed(original, -5) == noErr);
	OSStatus status = noErr;
	EXPECT(CMSampleBufferIsValid(copy) && !CMSampleBufferDataIsReady(copy));
	EXPECT(CMSampleBufferHasDataFailed(copy, &status) && status == expected);
	EXPECT(CMSampleBufferMakeDataReady(copy) == expected);
	EXPECT(CMSampleBufferSetDataReady(copy) == expected);
	EXPECT(CMSampleBufferSetDataFailed(copy, -6) == kCMSampleBufferError_DataFailed);
	// A buffer without samples takes one timing entry and keeps it.
	const CMSampleTimingInfo one = { CMTimeMake(1, 30), CMTimeMake(1, 30), kCMTimeInvalid };
	EXPECT(CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, &empty) == noErr);
	EXPECT(CMSampleBufferCreateCopyWithNewTiming(NULL, empty, 1, &one, &none) == noErr);
	if (none != NULL) {
		EXPECT(CMSampleBufferGetNumSamples(none) == 0 && CMSampleBufferGetPresentationTimeStamp(none).value == 1);
		CFRelease(none);
	}
	if (empty != NULL)
		CFRelease(empty);
	CFRelease(copy);
	CFRelease(original);
}

static void testCopies(void)
{
	static char bytes[18];
	CMBlockBufferRef data = NULL;
	EXPECT(CMBlockBufferCreateWithMemoryBlock(NULL, bytes, sizeof(bytes), kCFAllocatorNull, NULL, 0, sizeof(bytes),
		0, &data) == noErr);
	const CMSampleTimingInfo one = { CMTimeMake(1, 30), CMTimeMake(5, 30), kCMTimeInvalid };
	const size_t sizes[3] = { 5, 6, 7 };
	int made = 0, invalidations = 0;
	CMSampleBufferRef a = NULL, copy = NULL, retimed = NULL;
	EXPECT(CMSampleBufferCreate(NULL, data, false, makeReady, &made, NULL, 3, 1, &one, 3, sizes, &a) == noErr);
	if (a == NULL)
		return;
	EXPECT(CMSampleBufferSetInvalidateCallback(a, invalidated, (uintptr_t)&invalidations) == noErr);
	CMSetAttachment(a, CFSTR("stays"), kCFBooleanTrue, kCMAttachmentMode_ShouldNotPropagate);
	CMSetAttachment(a, CFSTR("goes"), kCFBooleanTrue, kCMAttachmentMode_ShouldPropagate);

	EXPECT(CMSampleBufferCreateCopy(NULL, a, &copy) == noErr && copy != NULL && copy != a);
	if (copy == NULL)
		return;
	EXPECT(CMSampleBufferGetDataBuffer(copy) == data);
	EXPECT(CMSampleBufferGetNumSamples(copy) == 3);
	EXPECT(CMSampleBufferGetSampleSize(copy, 2) == 7);
	EXPECT(CMSampleBufferGetPresentationTimeStamp(copy).value == 5);
	CMAttachmentMode mode = 0;
	EXPECT(CMGetAttachment(copy, CFSTR("goes"), &mode) == kCFBooleanTrue && mode == kCMAttachmentMode_ShouldPropagate);
	EXPECT(CMGetAttachment(copy, CFSTR("stays"), NULL) == NULL);
	EXPECT(!CMSampleBufferDataIsReady(copy));

	const CMSampleTimingInfo two[3] = { { CMTimeMake(1, 10), CMTimeMake(1, 10), kCMTimeInvalid },
		{ CMTimeMake(1, 10), CMTimeMake(2, 10), kCMTimeInvalid }, { CMTimeMake(1, 10), CMTimeMake(3, 10), kCMTimeInvalid } };
	CMSampleTimingInfo t = kCMTimingInfoInvalid;
	EXPECT(CMSampleBufferCreateCopyWithNewTiming(NULL, a, 3, two, &retimed) == noErr);
	if (retimed != NULL) {
		EXPECT(CMSampleBufferGetSampleTimingInfo(retimed, 2, &t) == noErr && t.presentationTimeStamp.value == 3);
		EXPECT(CMSampleBufferGetSampleSize(retimed, 1) == 6);
		CFRelease(retimed);
		retimed = NULL;
	}
	EXPECT(CMSampleBufferGetPresentationTimeStamp(a).value == 5);
	for (int count = -1; count <= 2; count += 3)
		EXPECT(CMSampleBufferCreateCopyWithNewTiming(NULL, a, count, two, &retimed)
			== kCMSampleBufferError_InvalidEntryCount);
	EXPECT(CMSampleBufferCreateCopyWithNewTiming(NULL, a, 1, NULL, &retimed)
		== kCMSampleBufferError_RequiredParameterMissing);
	EXPECT(CMSampleBufferCreateCopyWithNewTiming(NULL, a, 0, NULL, &retimed) == noErr);
	if (retimed != NULL) {
		EXPECT(CMSampleBufferGetSampleTimingInfo(retimed, 0, &t)
			== kCMSampleBufferError_BufferHasNoSampleTimingInfo);
		CFRelease(retimed);
	}

	CFArrayRef attachments = CMSampleBufferGetSampleAttachmentsArray(a, true);
	CFDictionarySetValue((CFMutableDictionaryRef)CFArrayGetValueAtIndex(attachments, 1),
		kCMSampleAttachmentKey_NotSync, kCFBooleanTrue);
	CMSampleBufferRef second = NULL;
	EXPECT(CMSampleBufferCreateCopy(NULL, a, &second) == noErr);
	CFArrayRef copied = second ? CMSampleBufferGetSampleAttachmentsArray(second, false) : NULL;
	EXPECT(copied != NULL && copied != attachments && CFArrayGetCount(copied) == 3);
	if (copied != NULL)
		EXPECT(CFDictionaryGetValue(CFArrayGetValueAtIndex(copied, 1), kCMSampleAttachmentKey_NotSync) == kCFBooleanTrue
			&& CFArrayGetValueAtIndex(copied, 1) != CFArrayGetValueAtIndex(attachments, 1));
	// The copy asks the original for its data.
	EXPECT(CMSampleBufferMakeDataReady(copy) == noErr && made == 1);
	EXPECT(CMSampleBufferDataIsReady(a) && second != NULL && CMSampleBufferDataIsReady(second));
	// Ready through its original, so it can no longer fail.
	EXPECT(CMSampleBufferSetDataFailed(second, -1) == kCMSampleBufferError_AlreadyHasDataBuffer);
	if (second != NULL)
		CFRelease(second);

	EXPECT(CMSampleBufferInvalidate(copy) == noErr && invalidations == 0 && CMSampleBufferIsValid(a));
	CFRelease(copy);
	EXPECT(CMSampleBufferInvalidate(a) == noErr && invalidations == 1);
	// An invalidated buffer can still be copied.
	EXPECT(CMSampleBufferCreateCopy(NULL, a, &copy) == noErr && copy != NULL);
	EXPECT(CMSampleBufferIsValid(copy));
	if (copy != NULL)
		CFRelease(copy);
	EXPECT(CMSampleBufferCreateCopy(NULL, NULL, &copy) == kCMSampleBufferError_RequiredParameterMissing);
	CFRelease(a);
	CFRelease(data);
	testSourceFailure(false);
	testSourceFailure(true);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	testCopies();
	if (failures == 0)
		printf("PASS\n");
	return failures;
}
