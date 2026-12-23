// CFLAGS: -framework CoreMedia -framework CoreFoundation -DDARLING=1
// Copyright (C) 2026 Darling developers
//
// Sample buffer copies and audio sample buffers. The expected values follow Apple's documentation and
// what macOS 26.7.3 answered (https://github.com/cristim/darling/actions/runs/51327658278); the rest is
// under DARLING. Prints PASS when everything holds; the exit code is the number of
// failed checks.
#include <CoreMedia/CoreMedia.h>
#include <stddef.h>
#include <stdint.h>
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
	// A buffer without samples takes one timing entry.
	const CMSampleTimingInfo one = { CMTimeMake(1, 30), kCMTimeZero, kCMTimeInvalid };
	EXPECT(CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, &empty) == noErr);
	EXPECT(CMSampleBufferCreateCopyWithNewTiming(NULL, empty, 1, &one, &none) == noErr);
	if (none != NULL)
		CFRelease(none);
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
#ifdef DARLING
	// Ready through its original, so it can no longer fail.
	EXPECT(CMSampleBufferSetDataFailed(second, -1) == kCMSampleBufferError_AlreadyHasDataBuffer);
#endif
	if (second != NULL)
		CFRelease(second);

	EXPECT(CMSampleBufferInvalidate(copy) == noErr && invalidations == 0 && CMSampleBufferIsValid(a));
	CFRelease(copy);
	EXPECT(CMSampleBufferInvalidate(a) == noErr && invalidations == 1);
	// An invalidated buffer can still be copied.
	EXPECT(CMSampleBufferCreateCopy(NULL, a, &copy) == noErr && copy != NULL);
#ifdef DARLING
	EXPECT(CMSampleBufferIsValid(copy));
#endif
	if (copy != NULL)
		CFRelease(copy);
	EXPECT(CMSampleBufferCreateCopy(NULL, NULL, &copy) == kCMSampleBufferError_RequiredParameterMissing);
	CFRelease(a);
	CFRelease(data);
	testSourceFailure(false);
	testSourceFailure(true);
}

#ifdef DARLING
static OSStatus takePacket(CMSampleBufferRef sample, CMItemCount index, void *refcon)
{
	char (*packets)[4] = refcon;
	CMBlockBufferRef data = CMSampleBufferGetDataBuffer(sample);
	EXPECT(CMBlockBufferGetDataLength(data) <= 3
		&& CMBlockBufferCopyDataBytes(data, 0, CMBlockBufferGetDataLength(data), packets[index]) == noErr);
	return noErr;
}

// Two packets behind two byte headers, and one packet of a variable number of frames.
static void testGapsAndFrames(CMAudioFormatDescriptionRef aacFormat)
{
	static char stream[] = "##abc##de";
	CMBlockBufferRef data = NULL;
	EXPECT(CMBlockBufferCreateWithMemoryBlock(NULL, stream, 9, kCFAllocatorNull, NULL, 0, 9, 0, &data) == noErr);
	const AudioStreamPacketDescription gapped[2] = { { 2, 0, 3 }, { 7, 0, 2 } }, one[1] = { { 0, 960, 2 } };
	CMSampleBufferRef sbuf = NULL;
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aacFormat, 2, kCMTimeZero, gapped, &sbuf)
		== noErr);
	if (sbuf != NULL) {
		char packets[2][4] = { "", "" };
		EXPECT(CMBlockBufferGetDataLength(CMSampleBufferGetDataBuffer(sbuf)) == 5);
		EXPECT(CMSampleBufferCallForEachSample(sbuf, takePacket, packets) == noErr);
		EXPECT(strcmp(packets[0], "abc") == 0 && strcmp(packets[1], "de") == 0);
		CFRelease(sbuf);
	}
	const AudioStreamBasicDescription variable = { 48000, 'opus', 0, 0, 0, 0, 2, 0, 0 };
	CMAudioFormatDescriptionRef format = NULL;
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &variable, 0, NULL, 0, NULL, NULL, &format) == noErr);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, format, 1, kCMTimeZero, one, &sbuf) == noErr);
	if (sbuf != NULL) {
		EXPECT(CMTimeCompare(CMSampleBufferGetDuration(sbuf), CMTimeMake(960, 48000)) == 0);
		CFRelease(sbuf);
	}
	CFRelease(format);
	CFRelease(data);
}
#endif

static void testAudioCreation(void)
{
	// 16 bit stereo PCM, and packets of 1024 frames of any size.
	const AudioStreamBasicDescription pcm = { 48000, kAudioFormatLinearPCM,
		kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked, 4, 1, 4, 2, 16, 0 };
	const AudioStreamBasicDescription aac = { 48000, kAudioFormatMPEG4AAC, 0, 0, 1024, 0, 2, 0, 0 };
	CMAudioFormatDescriptionRef pcmFormat = NULL, aacFormat = NULL;
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &pcm, 0, NULL, 0, NULL, NULL, &pcmFormat) == noErr);
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &aac, 0, NULL, 0, NULL, NULL, &aacFormat) == noErr);
	static char bytes[64];
	CMBlockBufferRef data = NULL;
	EXPECT(CMBlockBufferCreateWithMemoryBlock(NULL, bytes, sizeof(bytes), kCFAllocatorNull, NULL, 0, sizeof(bytes),
		0, &data) == noErr);
	const CMTime start = CMTimeMake(96000, 48000);
	CMSampleBufferRef sbuf = NULL;
	CMSampleTimingInfo t = kCMTimingInfoInvalid;

	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, pcmFormat, 16, start, NULL, &sbuf) == noErr);
	if (sbuf != NULL) {
		EXPECT(CMSampleBufferDataIsReady(sbuf) && CMSampleBufferGetNumSamples(sbuf) == 16);
		EXPECT(CMSampleBufferGetSampleSize(sbuf, 15) == 4 && CMSampleBufferGetTotalSampleSize(sbuf) == 64);
		EXPECT(CMSampleBufferGetSampleTimingInfo(sbuf, 2, &t) == noErr
			&& CMTimeCompare(t.presentationTimeStamp, CMTimeMake(96002, 48000)) == 0);
		CFRelease(sbuf);
	}
	// A fractional sample rate is cut off to give the timescale.
	AudioStreamBasicDescription fractional = pcm;
	fractional.mSampleRate = 44100.5;
	CMAudioFormatDescriptionRef oddFormat = NULL;
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &fractional, 0, NULL, 0, NULL, NULL, &oddFormat) == noErr);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, oddFormat, 16, start, NULL, &sbuf) == noErr);
	if (sbuf != NULL) {
		EXPECT(CMSampleBufferGetSampleTimingInfo(sbuf, 0, &t) == noErr && t.duration.timescale == 44100);
		CFRelease(sbuf);
	}
	CFRelease(oddFormat);
	const AudioStreamPacketDescription packets[2] = { { 0, 0, 10 }, { 10, 0, 20 } };
	EXPECT(CMAudioSampleBufferCreateWithPacketDescriptions(NULL, data, true, NULL, NULL, aacFormat, 2, start,
		packets, &sbuf) == noErr);
	if (sbuf != NULL) {
		EXPECT(CMSampleBufferGetSampleSize(sbuf, 0) == 10 && CMSampleBufferGetSampleSize(sbuf, 1) == 20);
		EXPECT(CMSampleBufferGetSampleTimingInfo(sbuf, 1, &t) == noErr
			&& CMTimeCompare(t.presentationTimeStamp, CMTimeMake(97024, 48000)) == 0);
		CFRelease(sbuf);
	}
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, pcmFormat, 0, start, NULL, &sbuf)
		== kCMSampleBufferError_InvalidEntryCount);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, pcmFormat, 16, kCMTimeInvalid, NULL, &sbuf)
		== kCMSampleBufferError_SampleTimingInfoInvalid);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, NULL, 16, start, NULL, &sbuf)
		== kCMSampleBufferError_RequiredParameterMissing);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aacFormat, 1, start, NULL, &sbuf)
		== kCMSampleBufferError_RequiredParameterMissing);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, NULL, pcmFormat, 16, start, NULL, &sbuf)
		== kCMSampleBufferError_RequiredParameterMissing);
	// 3 frames of two channel float PCM, one channel after the other: 24 bytes and no sample sizes.
	const AudioStreamBasicDescription planar = { 48000, kAudioFormatLinearPCM,
		kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked | kAudioFormatFlagIsNonInterleaved, 4, 1, 4, 2, 32, 0 };
	CMAudioFormatDescriptionRef planarFormat = NULL;
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &planar, 0, NULL, 0, NULL, NULL, &planarFormat) == noErr);
#ifdef DARLING
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, planarFormat, 3, start, NULL, &sbuf) == noErr);
	if (sbuf != NULL) {
		EXPECT(CMSampleBufferGetSampleSize(sbuf, 0) == 0);
		CFRelease(sbuf);
	}
#endif
	CFRelease(planarFormat);
#ifdef DARLING
	// 16 frames of the planar format would need 128 of the 64 bytes.
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &planar, 0, NULL, 0, NULL, NULL, &planarFormat) == noErr);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, planarFormat, 16, start, NULL, &sbuf)
		== kCMSampleBufferError_InvalidSampleData);
	CFRelease(planarFormat);
	testGapsAndFrames(aacFormat);
	const AudioStreamPacketDescription outside[1] = { { 0, 0, 65 } }, beyond[1] = { { 60, 0, 5 } };
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aacFormat, 1, start, outside, &sbuf)
		== kCMSampleBufferError_InvalidSampleData);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aacFormat, 1, start, beyond, &sbuf)
		== kCMSampleBufferError_InvalidSampleData);
	EXPECT(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, pcmFormat, 17, start, NULL, &sbuf)
		== kCMSampleBufferError_InvalidSampleData);
#endif
	CFRelease(data);
	CFRelease(pcmFormat);
	CFRelease(aacFormat);
}

static void testBufferLists(void)
{
	// Two channels of float PCM, one buffer each. 3 frames make planes of 12 bytes.
	const AudioStreamBasicDescription planar = { 44100, kAudioFormatLinearPCM,
		kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked | kAudioFormatFlagIsNonInterleaved, 4, 1, 4, 2, 32, 0 };
	CMAudioFormatDescriptionRef format = NULL;
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &planar, 0, NULL, 0, NULL, NULL, &format) == noErr);
	const CMSampleTimingInfo one = { CMTimeMake(1, 44100), kCMTimeZero, kCMTimeInvalid };
	CMSampleBufferRef sbuf = NULL;
	EXPECT(CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, format, 3, 1, &one, 0, NULL, &sbuf) == noErr);
	if (sbuf == NULL)
		return;
	float left[3] = { 1, 2, 3 }, right[3] = { 4, 5, 6 };
	union {
		AudioBufferList list;
		char room[sizeof(AudioBufferList) + sizeof(AudioBuffer)];
	} in, out;
	in.list.mNumberBuffers = 2;
	in.list.mBuffers[0] = (AudioBuffer){ 1, sizeof(left), left };
	in.list.mBuffers[1] = (AudioBuffer){ 1, sizeof(right), right };
	EXPECT(CMSampleBufferSetDataBufferFromAudioBufferList(sbuf, NULL, NULL, 0, &in.list) == noErr);
	EXPECT(CMSampleBufferSetDataBufferFromAudioBufferList(sbuf, NULL, NULL, 0, &in.list)
		== kCMSampleBufferError_AlreadyHasDataBuffer);
	EXPECT(CMSampleBufferDataIsReady(sbuf) && CMSampleBufferGetSampleSize(sbuf, 0) == 0);
	left[0] = 9;

	size_t needed = 0;
	CMBlockBufferRef block = NULL;
	EXPECT(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(sbuf, &needed, NULL, 0, NULL, NULL, 0, NULL) == noErr);
	EXPECT(needed == offsetof(AudioBufferList, mBuffers) + 2 * sizeof(AudioBuffer));
#ifdef DARLING
	// The size must be exact, and a failure leaves the block buffer variable alone.
	for (size_t size = needed - 1; size <= needed + 1; size += 2)
		EXPECT(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(sbuf, NULL, &out.list, size, NULL, NULL, 0,
			&block) == kCMSampleBufferError_ArrayTooSmall && block == NULL);
#endif
	EXPECT(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(sbuf, NULL, &out.list, needed, NULL, NULL,
		kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment, &block) == noErr);
	EXPECT(kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment == 1);
	if (block != NULL) {
		EXPECT(out.list.mNumberBuffers == 2 && out.list.mBuffers[1].mNumberChannels == 1);
		EXPECT(out.list.mBuffers[1].mDataByteSize == 12 && ((float *)out.list.mBuffers[1].mData)[2] == 6);
		EXPECT(((float *)out.list.mBuffers[0].mData)[0] == 1);
#ifdef DARLING
		EXPECT(((uintptr_t)out.list.mBuffers[0].mData & 15) == 0 && ((uintptr_t)out.list.mBuffers[1].mData & 15) == 0);
#endif
		CFRelease(block);
	}

	float a[2] = { 0 }, b[2] = { 0 };
	out.list.mNumberBuffers = 2;
	out.list.mBuffers[0] = (AudioBuffer){ 1, sizeof(a), a };
	out.list.mBuffers[1] = (AudioBuffer){ 1, sizeof(b), b };
	EXPECT(CMSampleBufferCopyPCMDataIntoAudioBufferList(sbuf, 1, 2, &out.list) == noErr);
	EXPECT(a[0] == 2 && a[1] == 3 && b[0] == 5 && b[1] == 6);
	EXPECT(CMSampleBufferCopyPCMDataIntoAudioBufferList(sbuf, 2, 2, &out.list)
		== kCMSampleBufferError_SampleIndexOutOfRange);
	// The buffers are too small for 3 frames and too large for 1.
	EXPECT(CMSampleBufferCopyPCMDataIntoAudioBufferList(sbuf, 0, 3, &out.list)
		== kCMSampleBufferError_RequiredParameterMissing);
	EXPECT(CMSampleBufferCopyPCMDataIntoAudioBufferList(sbuf, 0, 1, &out.list)
		== kCMSampleBufferError_RequiredParameterMissing);
	// One buffer for the two channels is accepted.
	out.list.mNumberBuffers = 1;
	EXPECT(CMSampleBufferCopyPCMDataIntoAudioBufferList(sbuf, 0, 2, &out.list) == noErr);
#ifdef DARLING
	EXPECT(a[0] == 1 && a[1] == 2);
#endif
	CMSampleBufferRef nothing = NULL;
	EXPECT(CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, format, 3, 1, &one, 0, NULL, &nothing) == noErr);
	EXPECT(CMSampleBufferCopyPCMDataIntoAudioBufferList(nothing, 0, 2, &out.list)
		== kCMSampleBufferError_BufferNotReady);
	if (nothing != NULL)
		CFRelease(nothing);
#ifdef DARLING
	// A copy of a failed buffer takes no data either.
	CMSampleBufferRef failed = NULL, copy = NULL;
	EXPECT(CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, format, 3, 1, &one, 0, NULL, &failed) == noErr);
	EXPECT(CMSampleBufferCreateCopy(NULL, failed, &copy) == noErr);
	EXPECT(CMSampleBufferSetDataFailed(failed, -5) == noErr);
	EXPECT(CMSampleBufferSetDataBufferFromAudioBufferList(copy, NULL, NULL, 0, &in.list) == -5);
	EXPECT(!CMSampleBufferDataIsReady(copy) && CMSampleBufferGetDataBuffer(copy) == NULL);
	if (copy != NULL)
		CFRelease(copy);
	if (failed != NULL)
		CFRelease(failed);
#endif
	CFRelease(sbuf);
	CFRelease(format);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	testCopies();
	testAudioCreation();
	testBufferLists();
	if (failures == 0)
		printf("PASS\n");
	return failures;
}
