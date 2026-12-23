// CFLAGS: -framework CoreMedia -framework CoreFoundation
// What do sample buffer copies, audio sample buffer creation and the audio buffer list calls answer
// where the documentation is silent?
#include <CoreMedia/CoreMedia.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, ...) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) { __VA_ARGS__; } else printf("X: %s = signal %d\n", what, s_); } while (0)
#define P(...) SAFE(#__VA_ARGS__, printf("X: %s = %ld\n", #__VA_ARGS__, (long)(__VA_ARGS__)))

static int made;
static OSStatus makeReady(CMSampleBufferRef s, void *refcon) { made++; return noErr; }
static void invalidated(CMSampleBufferRef s, uint64_t refcon) { printf("X: invalidate callback, refcon %llu\n", (unsigned long long)refcon); }

static CMBlockBufferRef blockOf(size_t length)
{
	CMBlockBufferRef b = NULL;
	CMBlockBufferCreateWithMemoryBlock(NULL, NULL, length, NULL, NULL, 0, length, kCMBlockBufferAssureMemoryNowFlag, &b);
	if (b != NULL)
		CMBlockBufferFillDataBytes(0, b, 0, length);
	return b;
}

// Entry counts, sizes and timing of a buffer.
static void show(const char *what, CMSampleBufferRef s)
{
	if (s == NULL) {
		printf("X: %s: no buffer\n", what);
		return;
	}
	CMItemCount timings = -7, sizes = -7;
	CMSampleTimingInfo t[8];
	size_t size[8];
	OSStatus ts = CMSampleBufferGetSampleTimingInfoArray(s, 8, t, &timings);
	OSStatus ss = CMSampleBufferGetSampleSizeArray(s, 8, size, &sizes);
	printf("X: %s: samples %ld, ready %d, timing %d/%ld, sizes %d/%ld\n", what, (long)CMSampleBufferGetNumSamples(s),
		CMSampleBufferDataIsReady(s), (int)ts, (long)timings, (int)ss, (long)sizes);
	for (CMItemCount i = 0; ts == noErr && i < timings && i < 3; i++)
		printf("X: %s: timing %ld duration %lld/%d pts %lld/%d dts flags %u\n", what, (long)i,
			(long long)t[i].duration.value, (int)t[i].duration.timescale, (long long)t[i].presentationTimeStamp.value,
			(int)t[i].presentationTimeStamp.timescale, (unsigned)t[i].decodeTimeStamp.flags);
	for (CMItemCount i = 0; ss == noErr && i < sizes && i < 3; i++)
		printf("X: %s: size %ld = %zu\n", what, (long)i, size[i]);
}

static void copies(void)
{
	CMBlockBufferRef data = blockOf(18);
	const CMSampleTimingInfo one = { CMTimeMake(1, 30), CMTimeMake(5, 30), kCMTimeInvalid };
	const size_t sizes[3] = { 5, 6, 7 };
	CMSampleBufferRef a = NULL, c = NULL, c2 = NULL, n = NULL;
	P(CMSampleBufferCreate(NULL, data, false, makeReady, NULL, NULL, 3, 1, &one, 3, sizes, &a));
	P(CMSampleBufferSetInvalidateCallback(a, invalidated, 1));
	CMSetAttachment(a, CFSTR("stays"), kCFBooleanTrue, kCMAttachmentMode_ShouldNotPropagate);
	CMSetAttachment(a, CFSTR("goes"), kCFBooleanTrue, kCMAttachmentMode_ShouldPropagate);
	CFArrayRef sa = CMSampleBufferGetSampleAttachmentsArray(a, true);
	CFDictionarySetValue((CFMutableDictionaryRef)CFArrayGetValueAtIndex(sa, 1), kCMSampleAttachmentKey_NotSync, kCFBooleanTrue);
	P(CMSampleBufferCreateCopy(NULL, a, &c));
	P(CMSampleBufferCreateCopy(NULL, a, &c2));
	show("copy", c);
	if (c != NULL) {
		P(CMSampleBufferGetDataBuffer(c) == data);
		P(CMGetAttachment(c, CFSTR("goes"), NULL) != NULL);
		P(CMGetAttachment(c, CFSTR("stays"), NULL) != NULL);
		CFArrayRef ca = CMSampleBufferGetSampleAttachmentsArray(c, false);
		P(ca != NULL);
		if (ca != NULL) {
			P(ca == sa);
			P(CFArrayGetCount(ca));
			P(CFArrayGetValueAtIndex(ca, 1) == CFArrayGetValueAtIndex(sa, 1));
			P(CFDictionaryGetCount(CFArrayGetValueAtIndex(ca, 1)));
		}
		P(CMSampleBufferMakeDataReady(c));
		P(made);
		P(CMSampleBufferDataIsReady(c));
		P(CMSampleBufferDataIsReady(a));
		P(CMSampleBufferDataIsReady(c2));
		P(CMSampleBufferInvalidate(c));
		P(CMSampleBufferIsValid(a));
	}
	P(CMSampleBufferInvalidate(a));
	if (c2 != NULL) {
		P(CMSampleBufferIsValid(c2));
		P(CMSampleBufferDataIsReady(c2));
	}
	P(CMSampleBufferCreateCopy(NULL, a, &n));
	P(CMSampleBufferCreateCopy(NULL, NULL, &n));
	P(CMSampleBufferCreateCopy(NULL, c2, NULL));

	// Readiness followed without MakeDataReady, after failure and after invalidation of the source.
	for (int kind = 0; kind < 3; kind++) {
		CMSampleBufferRef s = NULL, k = NULL;
		CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, NULL, 3, 1, &one, 3, sizes, &s);
		if (s == NULL)
			continue;
		CMSampleBufferCreateCopy(NULL, s, &k);
		if (k == NULL)
			continue;
		printf("X: readiness kind %d\n", kind);
		if (kind == 0) {
			P(CMSampleBufferSetDataReady(s));
		} else if (kind == 1) {
			P(CMSampleBufferSetDataFailed(s, -5));
		} else {
			P(CMSampleBufferInvalidate(s));
		}
		OSStatus failure = -7;
		P(CMSampleBufferDataIsReady(k));
		P(CMSampleBufferHasDataFailed(k, &failure));
		P(failure);
		P(CMSampleBufferMakeDataReady(k));
	}

	CMSampleBufferRef r = NULL;
	CMSampleBufferCreate(NULL, data, true, NULL, NULL, NULL, 3, 1, &one, 3, sizes, &r);
	const CMSampleTimingInfo two[3] = { { CMTimeMake(1, 10), CMTimeMake(1, 10), kCMTimeInvalid },
		{ CMTimeMake(1, 10), CMTimeMake(2, 10), kCMTimeInvalid }, { CMTimeMake(1, 10), CMTimeMake(3, 10), kCMTimeInvalid } };
	for (int count = -1; count <= 3; count++) {
		CMSampleBufferRef t = NULL;
		printf("X: new timing, %d entries\n", count);
		P(CMSampleBufferCreateCopyWithNewTiming(NULL, r, count, two, &t));
		show("new timing", t);
	}
	P(CMSampleBufferCreateCopyWithNewTiming(NULL, r, 1, NULL, &n));
	P(CMSampleBufferCreateCopyWithNewTiming(NULL, r, 0, NULL, &n));
	CMSampleBufferRef empty = NULL;
	P(CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, &empty));
	P(CMSampleBufferCreateCopy(NULL, empty, &n));
	P(CMSampleBufferCreateCopyWithNewTiming(NULL, empty, 1, two, &n));
}

static CMAudioFormatDescriptionRef formatOf(double rate, AudioFormatID id, AudioFormatFlags flags, UInt32 bytes,
	UInt32 frames, UInt32 channels, UInt32 bits)
{
	const AudioStreamBasicDescription d = { rate, id, flags, bytes, frames, frames == 1 ? bytes : 0, channels, bits, 0 };
	CMAudioFormatDescriptionRef f = NULL;
	CMAudioFormatDescriptionCreate(NULL, &d, 0, NULL, 0, NULL, NULL, &f);
	return f;
}

static void create(const char *what, CMBlockBufferRef data, Boolean ready, CMFormatDescriptionRef f, CMItemCount samples,
	CMTime pts, const AudioStreamPacketDescription *packets)
{
	CMSampleBufferRef s = (CMSampleBufferRef)-1;
	SAFE(what, printf("X: create %s = %d\n", what, (int)CMAudioSampleBufferCreateWithPacketDescriptions(NULL, data, ready,
		NULL, NULL, f, samples, pts, packets, &s)));
	if (s != NULL && s != (CMSampleBufferRef)-1)
		show(what, s);
}

static void audioCreation(void)
{
	CMAudioFormatDescriptionRef pcm = formatOf(48000, kAudioFormatLinearPCM, 12, 4, 1, 2, 16);
	CMAudioFormatDescriptionRef odd = formatOf(44100.5, kAudioFormatLinearPCM, 12, 4, 1, 2, 16);
	CMAudioFormatDescriptionRef aac = formatOf(48000, kAudioFormatMPEG4AAC, 0, 0, 1024, 2, 0);
	CMAudioFormatDescriptionRef variable = formatOf(48000, 'opus', 0, 0, 0, 2, 0);
	CMVideoFormatDescriptionRef video = NULL;
	CMVideoFormatDescriptionCreate(NULL, kCMVideoCodecType_H264, 16, 16, NULL, &video);
	CMBlockBufferRef data = blockOf(64);
	const CMTime start = CMTimeMake(96000, 48000);
	const AudioStreamPacketDescription packets[2] = { { 0, 0, 10 }, { 10, 0, 20 } }, equal[2] = { { 0, 0, 10 }, { 10, 0, 10 } };
	const AudioStreamPacketDescription frames[2] = { { 0, 100, 10 }, { 10, 200, 20 } };
	const AudioStreamPacketDescription outside[1] = { { 0, 0, 65 } }, gap[1] = { { 2, 0, 10 } }, negative[1] = { { -1, 0, 10 } };
	const AudioStreamPacketDescription swapped[2] = { { 10, 0, 20 }, { 0, 0, 10 } };
	create("pcm", data, true, pcm, 16, start, NULL);
	create("pcm, rate 44100.5", data, true, odd, 16, start, NULL);
	create("pcm, past the data", data, true, pcm, 17, start, NULL);
	create("pcm, fewer than the data", data, true, pcm, 8, start, NULL);
	create("aac packets", data, true, aac, 2, start, packets);
	create("aac equal packets", data, true, aac, 2, start, equal);
	create("aac without descriptions", data, true, aac, 1, start, NULL);
	create("variable frames", data, true, variable, 2, start, frames);
	create("variable frames without descriptions", data, true, variable, 2, start, NULL);
	create("packet outside", data, true, aac, 1, start, outside);
	create("packet after a gap", data, true, aac, 1, start, gap);
	create("packet before the data", data, true, aac, 1, start, negative);
	create("packets out of order", data, true, aac, 2, start, swapped);
	create("no data, not ready", NULL, false, aac, 2, start, packets);
	create("no data, ready", NULL, true, aac, 2, start, packets);
	create("no samples", data, true, pcm, 0, start, NULL);
	create("invalid time", data, true, pcm, 16, kCMTimeInvalid, NULL);
	create("no format", data, true, NULL, 16, start, NULL);
	create("video format", data, true, video, 16, start, NULL);
	CMSampleBufferRef s = NULL;
	P(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, NULL, pcm, 16, start, NULL, &s));
}

typedef union {
	AudioBufferList list;
	char room[sizeof(AudioBufferList) + 3 * sizeof(AudioBuffer)];
} Lists;

static void showList(const char *what, const Lists *l, CMSampleBufferRef s, CMBlockBufferRef block)
{
	char *start = NULL;
	CMBlockBufferRef data = CMSampleBufferGetDataBuffer(s);
	if (data != NULL)
		CMBlockBufferGetDataPointer(data, 0, NULL, NULL, &start);
	printf("X: %s: buffers %u, block is the data buffer %d, block length %zu\n", what, (unsigned)l->list.mNumberBuffers,
		block == data, block ? CMBlockBufferGetDataLength(block) : 0);
	for (UInt32 i = 0; i < l->list.mNumberBuffers && i < 3; i++) {
		const AudioBuffer *b = &l->list.mBuffers[i];
		printf("X: %s: buffer %u channels %u bytes %u address mod 16 %u offset in data %ld\n", what, (unsigned)i,
			(unsigned)b->mNumberChannels, (unsigned)b->mDataByteSize, (unsigned)((uintptr_t)b->mData & 15),
			start ? (long)((char *)b->mData - start) : -1L);
	}
}

static void lists(void)
{
	P(kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment);
	// Flags 41: float, packed, not interleaved.
	CMAudioFormatDescriptionRef planar = formatOf(44100, kAudioFormatLinearPCM, 41, 4, 1, 2, 32);
	CMAudioFormatDescriptionRef aac = formatOf(48000, kAudioFormatMPEG4AAC, 0, 0, 1024, 2, 0);
	const CMSampleTimingInfo one = { CMTimeMake(1, 44100), kCMTimeZero, kCMTimeInvalid };
	float left[4] = { 1, 2, 3, 4 }, right[4] = { 5, 6, 7, 8 };
	Lists in, out;
	in.list.mNumberBuffers = 2;
	in.list.mBuffers[0] = (AudioBuffer){ 1, 12, left };
	in.list.mBuffers[1] = (AudioBuffer){ 1, 12, right };
	CMSampleBufferRef s = NULL, bad = NULL;
	CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, planar, 3, 1, &one, 0, NULL, &s);
	CMBlockBufferRef block = (CMBlockBufferRef)-1;
	size_t needed = 0;
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, &needed, &out.list, sizeof(out), NULL, NULL, 0, &block));
	P(block == (CMBlockBufferRef)-1);
	P(needed);
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 0, 3, &in.list));
	P(CMSampleBufferSetDataBufferFromAudioBufferList(s, NULL, NULL, 0, &in.list));
	P(CMSampleBufferDataIsReady(s));
	show("after set", s);
	P(CMSampleBufferGetDataBuffer(s) ? CMBlockBufferGetDataLength(CMSampleBufferGetDataBuffer(s)) : 0);
	P(CMSampleBufferSetDataBufferFromAudioBufferList(s, NULL, NULL, 0, &in.list));
	// Refused buffer lists, each on a fresh buffer.
	const CMItemCount wantedSamples[4] = { 3, 3, 2, 4 };
	for (int kind = 0; kind < 4; kind++) {
		CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, planar, wantedSamples[kind], 1, &one, 0, NULL, &bad);
		Lists odd = in;
		if (kind == 0)
			odd.list.mNumberBuffers = 1;
		if (kind == 1)
			odd.list.mBuffers[1].mDataByteSize = 8;
		printf("X: set kind %d (one buffer, short buffer, longer buffers, shorter than samples)\n", kind);
		P(CMSampleBufferSetDataBufferFromAudioBufferList(bad, NULL, NULL, 0, &odd.list));
		P(CMSampleBufferGetDataBuffer(bad) ? CMBlockBufferGetDataLength(CMSampleBufferGetDataBuffer(bad)) : 0);
		P(CMSampleBufferDataIsReady(bad));
	}
	CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, aac, 1, 1, &one, 0, NULL, &bad);
	P(CMSampleBufferSetDataBufferFromAudioBufferList(bad, NULL, NULL, 0, &in.list));

	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, &needed, NULL, 0, NULL, NULL, 0, NULL));
	P(needed);
	block = NULL;
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &out.list, sizeof(out), NULL, NULL, 0, NULL));
	block = (CMBlockBufferRef)-1;
	needed = 0;
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, &needed, &out.list, 8, NULL, NULL, 0, &block));
	P(block == (CMBlockBufferRef)-1);
	P(needed);
	for (uint32_t flags = 0; flags <= 1; flags++) {
		block = NULL;
		OSStatus st = -1;
		SAFE("list", st = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &out.list, sizeof(out), NULL,
			NULL, flags, &block));
		printf("X: list, flags %u = %d\n", (unsigned)flags, (int)st);
		if (st == noErr) {
			showList("planar list", &out, s, block);
			if (block != NULL)
				CFRelease(block);
		}
	}

	float a[3] = { 0 }, b[3] = { 0 };
	Lists to;
	to.list.mNumberBuffers = 2;
	to.list.mBuffers[0] = (AudioBuffer){ 1, 12, a };
	to.list.mBuffers[1] = (AudioBuffer){ 1, 12, b };
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 1, 2, &to.list));
	P(to.list.mBuffers[0].mDataByteSize);
	P(a[0] * 10 + b[0]);
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 0, 0, &to.list));
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 2, 2, &to.list));
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, -1, 1, &to.list));
	to.list.mNumberBuffers = 1;
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 0, 3, &to.list));
	to.list.mNumberBuffers = 2;
	to.list.mBuffers[1].mDataByteSize = 4;
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 0, 3, &to.list));

	CMBlockBufferRef data = blockOf(30);
	const AudioStreamPacketDescription packets[2] = { { 0, 0, 10 }, { 10, 0, 20 } };
	CMSampleBufferRef c = NULL;
	CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aac, 2, kCMTimeZero, packets, &c);
	block = NULL;
	OSStatus st = -1;
	SAFE("aac list", st = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(c, &needed, &out.list, sizeof(out), NULL,
		NULL, 0, &block));
	printf("X: aac list = %d, needed %zu\n", (int)st, needed);
	if (st == noErr)
		showList("aac list", &out, c, block);
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(c, 0, 1, &to.list));
	CMSampleBufferRef nothing = NULL;
	CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, planar, 3, 1, &one, 0, NULL, &nothing);
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(nothing, NULL, &out.list, sizeof(out), NULL, NULL, 0, &block));
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(nothing, 0, 1, &to.list));
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGSEGV, fault);
	signal(SIGBUS, fault);
	signal(SIGTRAP, fault);
	signal(SIGABRT, fault);
	signal(SIGILL, fault);
	alarm(50);
	SAFE("copies", copies());
	SAFE("audio creation", audioCreation());
	SAFE("lists", lists());
	printf("X: end\n");
	return 0;
}
