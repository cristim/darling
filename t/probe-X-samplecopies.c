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
	n = NULL;
	P(CMSampleBufferCreateCopy(NULL, a, &n));
	show("copy of an invalidated buffer", n);
	if (n != NULL)
		P(CMSampleBufferIsValid(n));
	n = NULL;
	P(CMSampleBufferCreateCopyWithNewTiming(NULL, a, 1, &one, &n));
	show("new timing of an invalidated buffer", n);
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
		P(CMSampleBufferSetDataReady(k));
		P(CMSampleBufferSetDataFailed(k, -6));
		P(CMSampleBufferDataIsReady(k));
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
	n = NULL;
	P(CMSampleBufferCreateCopyWithNewTiming(NULL, empty, 1, two, &n));
	show("empty with new timing", n);
	if (n != NULL)
		P(CMSampleBufferGetPresentationTimeStamp(n).value);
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

static OSStatus showSample(CMSampleBufferRef s, CMItemCount index, void *refcon)
{
	CMBlockBufferRef data = CMSampleBufferGetDataBuffer(s);
	char bytes[16] = "";
	size_t length = data ? CMBlockBufferGetDataLength(data) : 0;
	if (length > 0 && length < sizeof(bytes))
		CMBlockBufferCopyDataBytes(data, 0, length, bytes);
	printf("X: %s: sample %ld length %zu bytes \"%s\"\n", (const char *)refcon, (long)index, length, bytes);
	return noErr;
}

static void packetData(void)
{
	static char stream[] = "##abc##de";
	CMBlockBufferRef data = NULL;
	CMBlockBufferCreateWithMemoryBlock(NULL, stream, 9, kCFAllocatorNull, NULL, 0, 9, 0, &data);
	CMAudioFormatDescriptionRef aac = formatOf(48000, kAudioFormatMPEG4AAC, 0, 0, 1024, 2, 0);
	CMAudioFormatDescriptionRef variable = formatOf(48000, 'opus', 0, 0, 0, 2, 0);
	CMAudioFormatDescriptionRef planar = formatOf(48000, kAudioFormatLinearPCM, 41, 4, 1, 2, 32);
	const AudioStreamPacketDescription gapped[2] = { { 2, 0, 3 }, { 7, 0, 2 } }, one[1] = { { 0, 960, 2 } };
	CMSampleBufferRef s = NULL;
	P(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aac, 2, kCMTimeZero, gapped, &s));
	if (s != NULL) {
		show("gapped", s);
		P(CMSampleBufferGetDataBuffer(s) == data);
		P(CMBlockBufferGetDataLength(CMSampleBufferGetDataBuffer(s)));
		P(CMSampleBufferCallForEachSample(s, showSample, "gapped"));
	}
	s = NULL;
	P(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, variable, 1, kCMTimeZero, one, &s));
	if (s != NULL)
		show("one variable packet", s);
	// Gapped packets without data to take them from.
	CMBlockBufferRef nothing = NULL;
	CMBlockBufferCreateEmpty(NULL, 0, 0, &nothing);
	CMBlockBufferRef without[2] = { NULL, nothing };
	for (int i = 0; i < 2; i++) {
		printf("X: gapped, %s data\n", i ? "empty" : "NULL");
		s = NULL;
		P(CMAudioSampleBufferCreateWithPacketDescriptions(NULL, without[i], false, NULL, NULL, aac, 2, kCMTimeZero,
			gapped, &s));
		if (s != NULL) {
			show("gapped without data", s);
			P(CMSampleBufferGetDataBuffer(s) == without[i]);
		}
	}
	const AudioStreamPacketDescription overlapping[2] = { { 2, 0, 5 }, { 4, 0, 5 } }, unordered[2] = { { 7, 0, 2 }, { 2, 0, 3 } };
	const AudioStreamPacketDescription *others[2] = { overlapping, unordered };
	const char *names[2] = { "overlapping", "out of order" };
	for (int i = 0; i < 2; i++) {
		s = NULL;
		printf("X: %s\n", names[i]);
		P(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, data, aac, 2, kCMTimeZero, others[i], &s));
		if (s != NULL) {
			show(names[i], s);
			P(CMSampleBufferGetDataBuffer(s) == data);
			P(CMBlockBufferGetDataLength(CMSampleBufferGetDataBuffer(s)));
			P(CMSampleBufferCallForEachSample(s, showSample, (void *)names[i]));
		}
	}
	CMBlockBufferRef small = blockOf(12), whole = blockOf(24);
	CMBlockBufferRef both[2] = { small, whole };
	for (int i = 0; i < 2; i++) {
		s = NULL;
		printf("X: planar, 3 frames in %d bytes\n", i ? 24 : 12);
		P(CMAudioSampleBufferCreateReadyWithPacketDescriptions(NULL, both[i], planar, 3, kCMTimeZero, NULL, &s));
		if (s != NULL) {
			show("planar", s);
			P(CMSampleBufferGetSampleSize(s, 0));
			P(CMSampleBufferGetTotalSampleSize(s));
		}
	}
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

static OSStatus fillsNothing(CMSampleBufferRef s, void *refcon)
{
	printf("X: make ready callback, has data %d\n", CMSampleBufferGetDataBuffer(s) != NULL);
	return noErr;
}

static void interleaved(void)
{
	// Flags 9: float, packed. Two channels in one buffer.
	CMAudioFormatDescriptionRef f = formatOf(44100, kAudioFormatLinearPCM, 9, 8, 1, 2, 32);
	const CMSampleTimingInfo one = { CMTimeMake(1, 44100), kCMTimeZero, kCMTimeInvalid };
	float in[6] = { 1, 5, 2, 6, 3, 7 }, out[6] = { 0 };
	AudioBufferList from = { 1, { { 2, sizeof(in), in } } }, to = { 1, { { 2, sizeof(out), out } } };
	CMSampleBufferRef s = NULL;
	CMSampleBufferCreate(NULL, NULL, false, fillsNothing, NULL, f, 3, 1, &one, 0, NULL, &s);
	P(CMSampleBufferSetDataBufferFromAudioBufferList(s, NULL, NULL, 0, &from));
	P(CMSampleBufferDataIsReady(s));
	P(CMSampleBufferMakeDataReady(s));
	P(CMSampleBufferDataIsReady(s));
	P(CMSampleBufferSetDataReady(s));
	Lists list;
	CMBlockBufferRef block = NULL;
	OSStatus st = -1;
	SAFE("interleaved list", st = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &list.list, 24,
		NULL, NULL, 0, &block));
	printf("X: interleaved list = %d\n", (int)st);
	if (st == noErr)
		showList("interleaved", &list, s, block);
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 1, 2, &to));
	P(out[0] * 1000 + out[1] * 100 + out[2] * 10 + out[3]);
	P(to.mBuffers[0].mDataByteSize);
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
		SAFE("list", st = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &out.list, 40, NULL,
			NULL, flags, &block));
		printf("X: list, flags %u = %d\n", (unsigned)flags, (int)st);
		if (st == noErr) {
			showList("planar list", &out, s, block);
			if (block != NULL)
				CFRelease(block);
		}
	}

	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &out.list, 40, NULL, NULL, 0, NULL));
	block = (CMBlockBufferRef)-1;
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &out.list, 39, NULL, NULL, 0, &block));
	P(block == (CMBlockBufferRef)-1);
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &out.list, 41, NULL, NULL, 0, &block));
	float exact[2] = { 0 }, other[2] = { 0 }, third[2] = { 0 };
	Lists copy;
	copy.list.mNumberBuffers = 1;
	copy.list.mBuffers[0] = (AudioBuffer){ 1, 8, exact };
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 1, 2, &copy.list));
	P(exact[0] * 10 + exact[1]);
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, -1, 2, &copy.list));
	copy.list.mNumberBuffers = 3;
	copy.list.mBuffers[1] = (AudioBuffer){ 1, 8, other };
	copy.list.mBuffers[2] = (AudioBuffer){ 1, 8, third };
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 0, 2, &copy.list));
	copy.list.mNumberBuffers = 0;
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(s, 0, 2, &copy.list));
	CMSampleBufferRef compressed = NULL;
	CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, aac, 1, 1, &one, 0, NULL, &compressed);
	Lists single = in;
	single.list.mNumberBuffers = 1;
	P(CMSampleBufferSetDataBufferFromAudioBufferList(compressed, NULL, NULL, 0, &single.list));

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
	SAFE("aac list", st = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(c, &needed, &out.list, 24, NULL,
		NULL, 0, &block));
	printf("X: aac list = %d, needed %zu\n", (int)st, needed);
	if (st == noErr)
		showList("aac list", &out, c, block);
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(c, 0, 1, &to.list));
	CMSampleBufferRef nothing = NULL;
	CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, planar, 3, 1, &one, 0, NULL, &nothing);
	P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(nothing, NULL, &out.list, 40, NULL, NULL, 0, &block));
	P(CMSampleBufferCopyPCMDataIntoAudioBufferList(nothing, 0, 1, &to.list));

	// Is the block variable left alone by failures other than the size?
	CMSampleBufferRef unready = NULL, noFormat = NULL;
	CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, planar, 3, 1, &one, 0, NULL, &unready);
	CMSampleBufferCreate(NULL, NULL, true, NULL, NULL, NULL, 3, 1, &one, 0, NULL, &noFormat);
	CMSampleBufferRef failing[3] = { unready, noFormat, nothing };
	for (int i = 0; i < 3; i++) {
		block = (CMBlockBufferRef)-1;
		printf("X: failing list %d (not ready, no format, no data)\n", i);
		P(CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(failing[i], NULL, &out.list, 40, NULL, NULL, 0, &block));
		P(block == (CMBlockBufferRef)-1);
	}
	// Setting data on a failed buffer, on copies of a failed and of an invalidated one, and without samples.
	for (int kind = 0; kind < 4; kind++) {
		CMSampleBufferRef original = NULL, target = NULL;
		CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, planar, kind == 3 ? 0 : 3, kind == 3 ? 0 : 1,
			kind == 3 ? NULL : &one, 0, NULL, &original);
		if (kind == 1 || kind == 2)
			CMSampleBufferCreateCopy(NULL, original, &target);
		else
			target = original;
		if (kind < 2)
			CMSampleBufferSetDataFailed(original, -5);
		if (kind == 2)
			CMSampleBufferInvalidate(original);
		printf("X: set data kind %d (failed, copy of failed, copy of invalidated, no samples)\n", kind);
		P(CMSampleBufferSetDataBufferFromAudioBufferList(target, NULL, NULL, 0, &in.list));
		P(CMSampleBufferDataIsReady(target));
	}
}

static void alignment(void)
{
	CMAudioFormatDescriptionRef f = formatOf(44100, kAudioFormatLinearPCM, 9, 8, 1, 2, 32);
	const CMSampleTimingInfo one = { CMTimeMake(1, 44100), kCMTimeZero, kCMTimeInvalid };
	static char memory[64] __attribute__((aligned(16)));
	for (int offset = 0; offset <= 4; offset += 4) {
		CMBlockBufferRef data = NULL, block = NULL;
		CMBlockBufferCreateWithMemoryBlock(NULL, memory, 64, kCFAllocatorNull, NULL, offset, 24, 0, &data);
		CMSampleBufferRef s = NULL;
		CMSampleBufferCreate(NULL, data, true, NULL, NULL, f, 3, 1, &one, 0, NULL, &s);
		for (uint32_t flags = 0; flags <= 1; flags++) {
			Lists list;
			OSStatus st = -1;
			block = NULL;
			SAFE("alignment list", st = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(s, NULL, &list.list, 24,
				NULL, NULL, flags, &block));
			printf("X: data at offset %d, flags %u = %d\n", offset, (unsigned)flags, (int)st);
			if (st == noErr)
				showList("alignment", &list, s, block);
		}
	}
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
	SAFE("packet data", packetData());
	SAFE("interleaved", interleaved());
	SAFE("alignment", alignment());
	printf("X: end\n");
	return 0;
}
