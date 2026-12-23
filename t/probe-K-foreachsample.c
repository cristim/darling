// When CMSampleBufferCallForEachSample refuses a buffer: timing and a sample of zero bytes, separately. Public API only.
#include <CoreMedia/CoreMedia.h>
#include <stdio.h>
#include <unistd.h>

static int calls;

static OSStatus each(CMSampleBufferRef sample, CMItemCount index, void *refcon)
{
	CMSampleTimingInfo info;
	calls++;
	OSStatus status = CMSampleBufferGetSampleTimingInfo(sample, 0, &info);
	printf("K:   sample %ld: size %zu, samples %ld, timing status %d\n", (long)index, CMSampleBufferGetTotalSampleSize(sample),
		(long)CMSampleBufferGetNumSamples(sample), (int)status);
	return noErr;
}

static void runCount(const char *name, CMItemCount samples, CMItemCount timings, CMItemCount sizeCount, const size_t *sizes)
{
	CMBlockBufferRef block = NULL;
	CMSampleBufferRef buffer = NULL;
	CMSampleTimingInfo timing[3];
	for (int i = 0; i < 3; i++) {
		timing[i].duration = CMTimeMake(1, 30);
		timing[i].presentationTimeStamp = CMTimeMake(i, 30);
		timing[i].decodeTimeStamp = kCMTimeInvalid;
	}
	CMBlockBufferCreateWithMemoryBlock(NULL, NULL, 6, NULL, NULL, 0, 6, kCMBlockBufferAssureMemoryNowFlag, &block);
	OSStatus status = CMSampleBufferCreate(NULL, block, true, NULL, NULL, NULL, samples, timings, timings ? timing : NULL, sizeCount,
		sizeCount ? sizes : NULL, &buffer);
	printf("K: %s: create %d\n", name, (int)status);
	if (buffer != NULL) {
		calls = 0;
		status = CMSampleBufferCallForEachSample(buffer, each, NULL);
		printf("K: %s: for each %d, calls %d\n", name, (int)status, calls);
		CFRelease(buffer);
	}
	CFRelease(block);
}

static void run(const char *name, CMItemCount timings, CMItemCount sizeCount, const size_t *sizes)
{
	runCount(name, 3, timings, sizeCount, sizes);
}

int main(void)
{
	static const size_t even[] = { 2, 2, 2 }, hole[] = { 2, 0, 2 }, whole[] = { 6 };
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);
	run("timing for each, sizes 2 2 2", 3, 3, even);
	run("timing for each, sizes 2 0 2", 3, 3, hole);
	run("one timing, one size", 1, 1, even);
	run("no timing, sizes 2 2 2", 0, 3, even);
	run("no timing, sizes 2 0 2", 0, 3, hole);
	run("no timing, one size", 0, 1, even);
	run("timing for each, no sizes", 3, 0, NULL);
	run("no timing, no sizes", 0, 0, NULL);
	runCount("one sample, no timing, one size", 1, 0, 1, whole);
	runCount("one sample, no timing, no sizes", 1, 0, 0, NULL);
	printf("K: end\n");
	return 0;
}
