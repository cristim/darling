// CFLAGS: -framework CoreMedia -framework CoreFoundation
// What do the block buffer calls answer where the documentation is silent?
#include <CoreMedia/CoreMedia.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, expr) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) printf("B: %s = %ld\n", what, (long)(expr)); else printf("B: %s = signal %d\n", what, s_); } while (0)

#define SENTINEL ((CMBlockBufferRef)(uintptr_t)0x1)
static const char *seen(CMBlockBufferRef b) { return b == SENTINEL ? "untouched" : b == NULL ? "NULL" : "set"; }
/* a status, and what became of the output */
#define MADE(what, call) do { CMBlockBufferRef o = SENTINEL; OSStatus st = (call); \
	printf("B: %s = %d, out %s, length %zu\n", what, (int)st, seen(o), st == 0 && o != SENTINEL && o ? CMBlockBufferGetDataLength(o) : 0); \
	if (st == 0 && o != SENTINEL && o) CFRelease(o); } while (0)

static int frees;
static void countFree(void *r, void *p, size_t n) { frees++; }
static void *noAlloc(void *r, size_t n) { return NULL; }

static CMBlockBufferRef over(char *bytes, size_t n)
{
	CMBlockBufferRef b = NULL;
	CMBlockBufferCreateWithMemoryBlock(NULL, bytes, n, kCFAllocatorNull, NULL, 0, n, 0, &b);
	return b;
}

static void shape(const char *what, CMBlockBufferRef b, size_t offset)
{
	size_t at = 99, total = 99; char *p = (char *)1;
	OSStatus st = CMBlockBufferGetDataPointer(b, offset, &at, &total, &p);
	printf("B: %s: pointer at %zu = %d, at offset %zu, total %zu, pointer %s\n", what, offset, (int)st, at, total, p == (char *)1 ? "untouched" : p ? "set" : "NULL");
}

static OSStatus eachSample(CMSampleBufferRef sample, CMItemCount index, void *refcon)
{
	CMBlockBufferRef b = CMSampleBufferGetDataBuffer(sample);
	printf("B: sample %ld: data buffer %s, length %zu, is empty %d\n", (long)index, b ? "set" : "NULL",
		b ? CMBlockBufferGetDataLength(b) : 0, b ? CMBlockBufferIsEmpty(b) : -1);
	return 0;
}

int main(void)
{
	static char data[] = "abcdefgh", temporary[64];
	static char alternate[65536];
	alarm(50);
	stack_t stack = { .ss_sp = alternate, .ss_size = sizeof(alternate) };
	struct sigaction action = { .sa_handler = fault, .sa_flags = SA_ONSTACK };
	setvbuf(stdout, NULL, _IONBF, 0);
	CMBlockBufferRef source = over(data, 8), empty = NULL, frame = NULL;
	CMBlockBufferCreateEmpty(NULL, 0, 0, &empty);
	printf("B: empty: is empty %d, contiguous(0,0) %d\n", CMBlockBufferIsEmpty(empty), CMBlockBufferIsRangeContiguous(empty, 0, 0));
	shape("empty", empty, 0);
	printf("B: assure empty = %d\n", (int)CMBlockBufferAssureBlockMemory(empty));
	printf("B: copy 0 bytes from empty = %d\n", (int)CMBlockBufferCopyDataBytes(empty, 0, 0, temporary));
	printf("B: copy 0 bytes from source = %d\n", (int)CMBlockBufferCopyDataBytes(source, 0, 0, temporary));
	printf("B: replace 0 bytes in empty = %d\n", (int)CMBlockBufferReplaceDataBytes("x", empty, 0, 0));
	printf("B: source: contiguous(8,0) %d, contiguous(0,0) %d\n", CMBlockBufferIsRangeContiguous(source, 8, 0), CMBlockBufferIsRangeContiguous(source, 0, 0));

	CMBlockBufferCreateEmpty(NULL, 0, 0, &frame);
	CMBlockBufferAppendMemoryBlock(frame, data, 4, kCFAllocatorNull, NULL, 0, 4, 0);
	printf("B: append adjacent memory = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, data + 4, 4, kCFAllocatorNull, NULL, 0, 4, 0));
	printf("B: adjacent blocks contiguous(0,8) = %d\n", CMBlockBufferIsRangeContiguous(frame, 0, 8));
	shape("adjacent blocks", frame, 0);
	printf("B: append data length 0 = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, data, 4, kCFAllocatorNull, NULL, 0, 0, 0));
	printf("B: append block length 0 = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, data, 0, kCFAllocatorNull, NULL, 0, 0, 0));
	printf("B: append block length 0, no memory = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, NULL, 0, NULL, NULL, 0, 0, 0));
	printf("B: append offset past block = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, data, 4, kCFAllocatorNull, NULL, 5, 0, 0));
	printf("B: append data past block = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, data, 4, kCFAllocatorNull, NULL, 0, 5, 0));
	MADE("create with block length 0 and memory", CMBlockBufferCreateWithMemoryBlock(NULL, data, 0, kCFAllocatorNull, NULL, 0, 0, 0, &o));

	CMBlockBufferCustomBlockSource custom = { 0, noAlloc, countFree, NULL }, wrong = { 7, noAlloc, countFree, NULL }, none = { 0, NULL, countFree, NULL };
	size_t before = CMBlockBufferGetDataLength(frame);
	printf("B: append, allocation fails = %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, NULL, 4, NULL, &custom, 0, 4, kCMBlockBufferAssureMemoryNowFlag));
	printf("B: after it: length grew %zu, frees %d\n", CMBlockBufferGetDataLength(frame) - before, frees);
	printf("B: append, bad source version = %d, frees %d\n", (int)CMBlockBufferAppendMemoryBlock(frame, data, 4, NULL, &wrong, 0, 4, 0), frees);
	MADE("create without AllocateBlock", CMBlockBufferCreateWithMemoryBlock(NULL, NULL, 4, NULL, &none, 0, 4, 0, &o));

	printf("B: append reference to empty = %d\n", (int)CMBlockBufferAppendBufferReference(frame, empty, 0, 0, 0));
	printf("B: append reference offset at end, length 0 = %d\n", (int)CMBlockBufferAppendBufferReference(frame, source, 8, 0, 0));
	printf("B: append reference offset past end = %d\n", (int)CMBlockBufferAppendBufferReference(frame, source, 9, 1, 0));
	printf("B: append reference length past end = %d\n", (int)CMBlockBufferAppendBufferReference(frame, source, 4, 8, 0));
	MADE("create reference, length 0 at offset 2", CMBlockBufferCreateWithBufferReference(NULL, source, 2, 0, 0, &o));
	MADE("create reference to empty", CMBlockBufferCreateWithBufferReference(NULL, empty, 0, 0, 0, &o));
	MADE("create reference to empty, permitted, length 0", CMBlockBufferCreateWithBufferReference(NULL, empty, 0, 0, kCMBlockBufferPermitEmptyReferenceFlag, &o));
	MADE("create reference past end", CMBlockBufferCreateWithBufferReference(NULL, source, 4, 8, 0, &o));

	CMBlockBufferRef zero = NULL, ahead = NULL;
	if (CMBlockBufferCreateWithBufferReference(NULL, empty, 0, 0, kCMBlockBufferPermitEmptyReferenceFlag, &zero) == 0 && zero)
		printf("B: reference of length 0: is empty %d\n", CMBlockBufferIsEmpty(zero));
	if (CMBlockBufferCreateWithBufferReference(NULL, empty, 0, 4, kCMBlockBufferPermitEmptyReferenceFlag, &ahead) == 0 && ahead) {
		printf("B: reference ahead of data: length %zu, is empty %d, copy %d, assure %d\n", CMBlockBufferGetDataLength(ahead), CMBlockBufferIsEmpty(ahead),
			(int)CMBlockBufferCopyDataBytes(ahead, 0, 4, temporary), (int)CMBlockBufferAssureBlockMemory(ahead));
		shape("reference ahead of data", ahead, 0);
		printf("B: replace ahead of data = %d\n", (int)CMBlockBufferReplaceDataBytes("1234", ahead, 0, 4));
	}

	printf("B: append 4 bytes to the empty target = %d\n", (int)CMBlockBufferAppendMemoryBlock(empty, data, 4, kCFAllocatorNull, NULL, 0, 4, 0));
	if (zero)
		printf("B: reference of length 0 after it: length %zu, is empty %d, copy %d\n", CMBlockBufferGetDataLength(zero), CMBlockBufferIsEmpty(zero),
			(int)CMBlockBufferCopyDataBytes(zero, 0, 4, temporary));
	if (ahead)
		printf("B: reference ahead of data after it: length %zu, is empty %d, copy %d\n", CMBlockBufferGetDataLength(ahead), CMBlockBufferIsEmpty(ahead),
			(int)CMBlockBufferCopyDataBytes(ahead, 0, 4, temporary));
	CMBlockBufferRef nothing = NULL;
	CMBlockBufferCreateEmpty(NULL, 0, 0, &nothing);
	/* the sources below must stay empty */
	empty = nothing;

	size_t sizes[3] = { 2, 0, 2 };
	CMSampleBufferRef samples = NULL;
	OSStatus made = CMSampleBufferCreate(NULL, source, true, NULL, NULL, NULL, 3, 0, NULL, 3, sizes, &samples);
	printf("B: sample buffer with sizes 2,0,2 = %d\n", (int)made);
	if (made == 0)
		printf("B: for each sample = %d\n", (int)CMSampleBufferCallForEachSample(samples, eachSample, NULL));

	MADE("contiguous from empty", CMBlockBufferCreateContiguous(NULL, empty, NULL, NULL, 0, 0, 0, &o));
	MADE("contiguous offset at end", CMBlockBufferCreateContiguous(NULL, source, NULL, NULL, 8, 0, 0, &o));
	MADE("contiguous length past end", CMBlockBufferCreateContiguous(NULL, source, NULL, NULL, 4, 8, 0, &o));
	MADE("contiguous bad source version, not needed", CMBlockBufferCreateContiguous(NULL, source, NULL, &wrong, 0, 8, 0, &o));
	MADE("contiguous copy, allocation fails", CMBlockBufferCreateContiguous(NULL, source, NULL, &custom, 0, 8, kCMBlockBufferAlwaysCopyDataFlag, &o));
	CMBlockBufferRef late = NULL;
	CMBlockBufferCreateWithMemoryBlock(NULL, NULL, 8, NULL, NULL, 0, 8, 0, &late);
	MADE("contiguous of unallocated", CMBlockBufferCreateContiguous(NULL, late, NULL, NULL, 0, 8, 0, &o));

	char *p = (char *)1;
	OSStatus st = CMBlockBufferAccessDataBytes(source, 0, 0, temporary, &p);
	printf("B: access length 0 = %d, pointer %s\n", (int)st, p == (char *)1 ? "untouched" : p ? "set" : "NULL");
	p = (char *)1; st = CMBlockBufferAccessDataBytes(source, 6, 4, temporary, &p);
	printf("B: access past end = %d, pointer %s\n", (int)st, p == (char *)1 ? "untouched" : p ? "set" : "NULL");
	p = (char *)1; st = CMBlockBufferAccessDataBytes(late, 0, 4, temporary, &p);
	printf("B: access unallocated = %d, pointer %s\n", (int)st, p == (char *)1 ? "untouched" : p ? "set" : "NULL");
	printf("B: fill past end = %d, replace past end = %d\n", (int)CMBlockBufferFillDataBytes(0, source, 6, 4), (int)CMBlockBufferReplaceDataBytes("1234", source, 6, 4));
	printf("B: is empty(NULL) = %d, contiguous(NULL) = %d, length(NULL) = %zu\n", CMBlockBufferIsEmpty(NULL), CMBlockBufferIsRangeContiguous(NULL, 0, 0), CMBlockBufferGetDataLength(NULL));

	/* risky from here on */
	sigaltstack(&stack, NULL);
	sigaction(SIGSEGV, &action, NULL); sigaction(SIGBUS, &action, NULL); sigaction(SIGABRT, &action, NULL);
	sigaction(SIGTRAP, &action, NULL); sigaction(SIGILL, &action, NULL);
	p = NULL;
	SAFE("access contiguous without temporary block", CMBlockBufferAccessDataBytes(source, 0, 4, NULL, &p));
	SAFE("access without pointer out", CMBlockBufferAccessDataBytes(source, 0, 4, temporary, NULL));
	CMBlockBufferRef self = over(data, 8), a = over(data, 8), b = NULL;
	SAFE("append buffer to itself", CMBlockBufferAppendBufferReference(self, self, 0, 4, 0));
	SAFE("length after it", CMBlockBufferGetDataLength(self));
	SAFE("copy after it", CMBlockBufferCopyDataBytes(self, 0, CMBlockBufferGetDataLength(self), temporary));
	CMBlockBufferCreateWithBufferReference(NULL, a, 0, 8, kCMBlockBufferDontOptimizeDepthFlag, &b);
	SAFE("append a buffer that refers back", CMBlockBufferAppendBufferReference(a, b, 0, 4, kCMBlockBufferDontOptimizeDepthFlag));
	SAFE("append reference NULL target", CMBlockBufferAppendBufferReference(source, NULL, 0, 0, 0));
	SAFE("append reference NULL buffer", CMBlockBufferAppendBufferReference(NULL, source, 0, 0, 0));
	SAFE("append memory NULL buffer", CMBlockBufferAppendMemoryBlock(NULL, data, 4, kCFAllocatorNull, NULL, 0, 4, 0));
	SAFE("create empty NULL out", CMBlockBufferCreateEmpty(NULL, 0, 0, NULL));
	SAFE("create reference NULL out", CMBlockBufferCreateWithBufferReference(NULL, source, 0, 0, 0, NULL));
	SAFE("create reference NULL target", CMBlockBufferCreateWithBufferReference(NULL, NULL, 0, 0, 0, &b));
	SAFE("contiguous NULL source", CMBlockBufferCreateContiguous(NULL, NULL, NULL, NULL, 0, 0, 0, &b));
	SAFE("contiguous NULL out", CMBlockBufferCreateContiguous(NULL, source, NULL, NULL, 0, 0, 0, NULL));
	SAFE("replace NULL bytes", CMBlockBufferReplaceDataBytes(NULL, source, 0, 4));
	SAFE("replace NULL buffer", CMBlockBufferReplaceDataBytes("1", NULL, 0, 1));
	printf("B: end\n");
	return 0;
}
