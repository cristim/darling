// CFLAGS: -framework CoreMedia -framework CoreFoundation
// What do the sample buffer size, timing, invalidation and readiness calls answer where the
// documentation is silent?
#include <CoreMedia/CoreMedia.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, expr) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) printf("S2: %s = %ld\n", what, (long)(expr)); else printf("S2: %s = signal %d\n", what, s_); } while (0)
#define P(expr) printf("S2: %s = %ld\n", #expr, (long)(expr))

static CMBlockBufferRef block;

static CMSampleBufferRef create(const char *what, Boolean ready, CMItemCount samples, CMItemCount timings,
	const CMSampleTimingInfo *timing, CMItemCount sizeCount, const size_t *sizes)
{
	CMSampleBufferRef s = NULL;
	OSStatus st = CMSampleBufferCreate(NULL, block, ready, NULL, NULL, NULL, samples, timings, timing, sizeCount, sizes, &s);
	printf("S2: create %s = %d\n", what, (int)st);
	return s;
}

static void showTiming(const char *what, OSStatus st, const CMSampleTimingInfo *t)
{
	printf("S2: %s = %d, pts %lld/%d flags %u, dts %lld/%d flags %u, duration %lld/%d\n", what, (int)st,
		(long long)t->presentationTimeStamp.value, (int)t->presentationTimeStamp.timescale, (unsigned)t->presentationTimeStamp.flags,
		(long long)t->decodeTimeStamp.value, (int)t->decodeTimeStamp.timescale, (unsigned)t->decodeTimeStamp.flags,
		(long long)t->duration.value, (int)t->duration.timescale);
}

static OSStatus eachSample(CMSampleBufferRef s, CMItemCount i, void *refcon)
{
	CMSampleTimingInfo t = kCMTimingInfoInvalid;
	OSStatus st = CMSampleBufferGetSampleTimingInfo(s, 0, &t);
	printf("S2: each sample %ld\n", (long)i);
	showTiming("its timing", st, &t);
	return 0;
}

static void arrays(const char *what, CMSampleBufferRef s, CMItemCount capacity, Boolean withArray)
{
	CMSampleTimingInfo t[4];
	size_t sizes[4];
	CMItemCount needed = -7;
	memset(t, 0x5a, sizeof(t));
	memset(sizes, 0x5a, sizeof(sizes));
	OSStatus st = CMSampleBufferGetSampleTimingInfoArray(s, capacity, withArray ? t : NULL, &needed);
	printf("S2: %s: timing array(capacity %ld) = %d, needed %ld, first byte %02x\n", what, (long)capacity, (int)st,
		(long)needed, *(unsigned char *)t);
	needed = -7;
	st = CMSampleBufferGetSampleSizeArray(s, capacity, withArray ? sizes : NULL, &needed);
	printf("S2: %s: size array(capacity %ld) = %d, needed %ld, first %lx\n", what, (long)capacity, (int)st,
		(long)needed, (unsigned long)sizes[0]);
}

static OSStatus failsData(CMSampleBufferRef s, void *refcon)
{
	printf("S2: in make ready: SetDataFailed = %d\n", (int)CMSampleBufferSetDataFailed(s, -5));
	return 0;
}

static OSStatus invalidatesBuffer(CMSampleBufferRef s, void *refcon)
{
	printf("S2: in make ready: Invalidate = %d\n", (int)CMSampleBufferInvalidate(s));
	return 0;
}

static int calls;
static void onInvalidate(CMSampleBufferRef s, uint64_t refcon)
{
	calls++;
	printf("S2: in callback %d (refcon %llu): valid %d, samples %ld, data buffer %s, block retain count %ld\n",
		calls, (unsigned long long)refcon, CMSampleBufferIsValid(s), (long)CMSampleBufferGetNumSamples(s),
		CMSampleBufferGetDataBuffer(s) ? "set" : "NULL", (long)CFGetRetainCount(block));
	if (calls == 1) {
		P(CMSampleBufferInvalidate(s));
		P(CMSampleBufferSetInvalidateCallback(s, onInvalidate, 2));
	}
}

int main(void)
{
	static char data[64], alternate[65536];
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);
	CMBlockBufferCreateWithMemoryBlock(NULL, data, sizeof(data), kCFAllocatorNull, NULL, 0, sizeof(data), 0, &block);
	const CMSampleTimingInfo one = { CMTimeMake(1, 1000), CMTimeMake(100, 600), CMTimeMake(100, 600) };
	const size_t sizes[3] = { 5, 6, 7 }, same = 4;
	CMSampleBufferRef a = create("timing 1, sizes 3", false, 3, 1, &one, 3, sizes);
	CMSampleBufferRef bare = create("no timing, no sizes", false, 3, 0, NULL, 0, NULL);
	CMSampleBufferRef none = create("no samples", true, 0, 0, NULL, 0, NULL);
	CMSampleBufferRef single = create("no samples, one size and timing", true, 0, 1, &one, 1, &same);
	if (!a || !bare)
		return 1;

	CMSampleTimingInfo t;
	for (CMItemIndex i = 0; i < 3; i++) {
		t = kCMTimingInfoInvalid;
		OSStatus st = CMSampleBufferGetSampleTimingInfo(a, i, &t);
		showTiming("timing of sample", st, &t);
	}
	t = kCMTimingInfoInvalid;
	showTiming("timing index 3", CMSampleBufferGetSampleTimingInfo(a, 3, &t), &t);
	showTiming("timing index -1", CMSampleBufferGetSampleTimingInfo(a, -1, &t), &t);
	showTiming("timing index 3, no timing", CMSampleBufferGetSampleTimingInfo(bare, 3, &t), &t);
	P(CMSampleBufferCallForEachSample(a, eachSample, NULL));
	arrays("sizes 3", a, 2, true);
	arrays("sizes 3, negative", a, -1, true);
	arrays("sizes 3, NULL array", a, 2, false);
	arrays("bare", bare, 4, true);
	arrays("bare, NULL array", bare, 0, false);
	if (none)
		arrays("no samples", none, 4, true);
	if (single) {
		arrays("no samples, one entry", single, 4, true);
		P(CMSampleBufferGetTotalSampleSize(single));
		P(CMSampleBufferGetSampleSize(single, 0));
	}
	P(CMSampleBufferGetSampleTimingInfoArray(a, 0, NULL, NULL));
	P(CMSampleBufferGetSampleSize(a, 3));
	P(CMSampleBufferGetSampleSize(a, -1));

	OSStatus status = -7;
	P(CMSampleBufferHasDataFailed(bare, &status));
	P(status);
	P(CMSampleBufferSetDataFailed(bare, 0));
	P(CMSampleBufferHasDataFailed(bare, NULL));
	P(CMSampleBufferSetDataFailed(bare, -12345));
	P(CMSampleBufferHasDataFailed(bare, &status));
	P(status);
	P(CMSampleBufferDataIsReady(bare));
	P(CMSampleBufferMakeDataReady(bare));
	P(CMSampleBufferSetDataReady(bare));
	P(CMSampleBufferDataIsReady(bare));
	P(CMSampleBufferHasDataFailed(bare, NULL));
	P(CMSampleBufferSetDataFailed(bare, -222));
	CMSampleBufferHasDataFailed(bare, &status);
	P(status);
	P(CMSampleBufferSetDataFailed(bare, 0));
	P(CMSampleBufferHasDataFailed(bare, NULL));
	P(CMSampleBufferSetDataReady(a));
	P(CMSampleBufferSetDataFailed(a, -12345));
	P(CMSampleBufferDataIsReady(a));
	P(CMSampleBufferMakeDataReady(a));
	P(CMSampleBufferSetDataReady(a));
	CMSampleBufferMakeDataReadyCallback callbacks[2] = { failsData, invalidatesBuffer };
	for (int i = 0; i < 2; i++) {
		CMSampleBufferRef d = NULL;
		if (CMSampleBufferCreate(NULL, block, false, callbacks[i], NULL, NULL, 1, 0, NULL, 0, NULL, &d) != 0 || !d)
			continue;
		P(CMSampleBufferMakeDataReady(d));
		P(CMSampleBufferDataIsReady(d));
		CFRelease(d);
	}
	CMSampleBufferRef untimed = create("no timing, one size", true, 3, 0, NULL, 1, &same);
	if (untimed)
		P(CMSampleBufferCallForEachSample(untimed, eachSample, NULL));
	P(CMSampleBufferCallForEachSample(bare, eachSample, NULL));

	P(CFGetRetainCount(block));
	P(CFGetRetainCount(a));
	P(CMSampleBufferSetInvalidateCallback(a, onInvalidate, 1));
	P(CMSampleBufferSetInvalidateCallback(a, onInvalidate, 3));
	P(CMSampleBufferSetInvalidateHandler(a, ^(CMSampleBufferRef s) { printf("S2: second handler ran\n"); }));
	P(CMSampleBufferInvalidate(a));
	P(calls);
	P(CFGetRetainCount(block));
	P(CFGetRetainCount(a));
	P(CMSampleBufferInvalidate(a));
	P(calls);
	P(CMSampleBufferIsValid(a));
	P(CMSampleBufferGetNumSamples(a));
	P(CMSampleBufferGetDataBuffer(a) != NULL);
	P(CMSampleBufferGetSampleSize(a, 0));
	P(CMSampleBufferGetTotalSampleSize(a));
	P(CMSampleBufferGetPresentationTimeStamp(a).flags);
	P(CMSampleBufferGetDuration(a).flags);
	P(CMSampleBufferGetSampleAttachmentsArray(a, true) != NULL);
	P(CMSampleBufferDataIsReady(a));
	P(CMSampleBufferMakeDataReady(a));
	P(CMSampleBufferSetDataReady(a));
	P(CMSampleBufferSetDataFailed(a, -1));
	status = -7;
	P(CMSampleBufferHasDataFailed(a, &status));
	P(status);
	arrays("invalidated", a, 4, true);
	t = kCMTimingInfoInvalid;
	showTiming("invalidated timing", CMSampleBufferGetSampleTimingInfo(a, 0, &t), &t);
	P(CMSampleBufferCallForEachSample(a, eachSample, NULL));
	P(CMSampleBufferSetInvalidateCallback(a, onInvalidate, 4));
	CFRelease(a);
	P(calls);

	__block CMSampleBufferRef owned = create("to be released by its handler", true, 1, 1, &one, 1, &same);
	P(CMSampleBufferSetInvalidateHandler(owned, ^(CMSampleBufferRef s) {
		printf("S2: in handler: valid %d, block retain count %ld\n", CMSampleBufferIsValid(s), (long)CFGetRetainCount(block));
		CFRelease(owned);
		printf("S2: handler released the buffer, valid %d\n", CMSampleBufferIsValid(s));
	}));
	P(CMSampleBufferSetInvalidateCallback(owned, onInvalidate, 5));
	P(CMSampleBufferInvalidate(owned));
	P(CFGetRetainCount(block));

	/* risky from here on */
	stack_t stack = { .ss_sp = alternate, .ss_size = sizeof(alternate) };
	sigaltstack(&stack, NULL);
	struct sigaction action = { .sa_handler = fault, .sa_flags = SA_ONSTACK };
	sigaction(SIGSEGV, &action, NULL); sigaction(SIGBUS, &action, NULL); sigaction(SIGABRT, &action, NULL);
	sigaction(SIGTRAP, &action, NULL); sigaction(SIGILL, &action, NULL);
	CMItemCount needed = -7;
	SAFE("IsValid(NULL)", CMSampleBufferIsValid(NULL));
	SAFE("Invalidate(NULL)", CMSampleBufferInvalidate(NULL));
	SAFE("SetDataReady(NULL)", CMSampleBufferSetDataReady(NULL));
	SAFE("SetDataFailed(NULL)", CMSampleBufferSetDataFailed(NULL, -1));
	status = -7;
	SAFE("HasDataFailed(NULL)", CMSampleBufferHasDataFailed(NULL, &status));
	SAFE("its status", status);
	SAFE("GetSampleSize(NULL)", CMSampleBufferGetSampleSize(NULL, 0));
	SAFE("GetTotalSampleSize(NULL)", CMSampleBufferGetTotalSampleSize(NULL));
	SAFE("timing info NULL buffer", CMSampleBufferGetSampleTimingInfo(NULL, 0, &t));
	SAFE("timing info NULL out", CMSampleBufferGetSampleTimingInfo(bare, 0, NULL));
	SAFE("timing array NULL buffer", CMSampleBufferGetSampleTimingInfoArray(NULL, 0, NULL, &needed));
	SAFE("its needed", needed);
	needed = -7;
	SAFE("size array NULL buffer", CMSampleBufferGetSampleSizeArray(NULL, 0, NULL, &needed));
	SAFE("its needed", needed);
	SAFE("set callback NULL", CMSampleBufferSetInvalidateCallback(bare, NULL, 0));
	SAFE("set handler NULL", CMSampleBufferSetInvalidateHandler(bare, NULL));
	SAFE("set callback on NULL", CMSampleBufferSetInvalidateCallback(NULL, onInvalidate, 0));
	printf("S2: end\n");
	return 0;
}
