// CFLAGS: -DDARLING=1 -framework CoreAudio -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// AudioDeviceCreateIOProcIDWithBlock: the error for an unknown device, and on the default output
// device (where there is one; only silence is played) that the block is called, directly or on its
// queue, with zeroed output buffers and never twice at once, that a block gets one ID at a time, that
// Stop and Destroy work from the block and that Destroy releases it. What the documentation does not
// say was observed on macOS 26.7.3. The rows under DARLING have not been observed on a Mac, or
// differ there on purpose (macOS does not return from a Stop on the block's serial queue).
#include <CoreAudio/CoreAudio.h>
#include <Block.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int g_failures;
#define CHECK(cond) do { if (!(cond)) { printf("FAIL line %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static void onAlarm(int sig)
{
	(void) sig;
	static const char message[] = "FAIL: timed out\n";
	write(1, message, sizeof(message) - 1);
	_exit(2);
}

// A block that captures a variable of this type retains the array.
typedef __attribute__((NSObject)) CFMutableArrayRef RetainedArray;

static volatile int g_calls, g_dirty, g_offQueue, g_inside, g_maxInside;
static char g_queueKey;

// Waits up to five seconds for the block to have been called this often.
static int waitForCalls(int calls)
{
	for (int i = 0; i < 500 && g_calls < calls; i++)
		usleep(10000);
	return g_calls >= calls;
}

// Counts its calls, and notes output that is not zero and a call that is not on the expected queue.
static AudioDeviceIOBlock silentBlock(dispatch_queue_t expected)
{
	return Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input, const AudioTimeStamp* inputTime,
		AudioBufferList* output, const AudioTimeStamp* outputTime) {
		for (UInt32 i = 0; output != NULL && i < output->mNumberBuffers; i++)
		{
			const char* bytes = (const char*) output->mBuffers[i].mData;
			for (UInt32 j = 0; bytes != NULL && j < output->mBuffers[i].mDataByteSize; j++)
			{
				if (bytes[j] != 0)
					g_dirty = 1;
			}
		}
		if (expected != NULL && dispatch_get_specific(&g_queueKey) == NULL)
			g_offQueue = 1;
		__sync_fetch_and_add(&g_calls, 1);
	});
}

static void runOnDevice(AudioObjectID device, dispatch_queue_t queue)
{
	AudioDeviceIOProcID first = NULL, second = NULL;
	AudioDeviceIOBlock block = silentBlock(queue);

	CHECK(AudioDeviceCreateIOProcIDWithBlock(&first, device, queue, block) == noErr && first != NULL);
	// Same block twice. The error and the cleared ID were observed without a queue.
	second = (AudioDeviceIOProcID) 0x5a5a;
	OSStatus again = AudioDeviceCreateIOProcIDWithBlock(&second, device, queue, block);
	CHECK(again != noErr);
	if (queue == NULL)
		CHECK(again == kAudioHardwareIllegalOperationError && second == NULL);
	if (first == NULL)
		return;

	g_calls = 0;
	CHECK(AudioDeviceStart(device, first) == noErr);
	CHECK(waitForCalls(3));
	CHECK(AudioDeviceStop(device, first) == noErr);
	CHECK(!g_dirty);
	CHECK(!g_offQueue);
	CHECK(AudioDeviceDestroyIOProcID(device, first) == noErr);
}

// Without a queue, as observed: a block can have an ID again after Destroy, another block gets one
// beside it, and a stack block passed twice is two blocks, as each call copies it.
static void distinctBlocks(AudioObjectID device)
{
	AudioDeviceIOProcID first = NULL, second = NULL;
	AudioDeviceIOBlock block = silentBlock(NULL), other = silentBlock(NULL);

	CHECK(AudioDeviceCreateIOProcIDWithBlock(&first, device, NULL, block) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, first) == noErr);
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&first, device, NULL, block) == noErr);
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&second, device, NULL, other) == noErr);
	CHECK(first != second);
	CHECK(AudioDeviceDestroyIOProcID(device, first) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, second) == noErr);

	int captured = 0;
	AudioDeviceIOBlock stack = ^(const AudioTimeStamp* now, const AudioBufferList* input,
		const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime) {
			(void) captured;
		};
	first = second = NULL;
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&first, device, NULL, stack) == noErr);
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&second, device, NULL, stack) == noErr);
	CHECK(first != second);
	CHECK(AudioDeviceDestroyIOProcID(device, first) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, second) == noErr);
}

// On a concurrent queue too, a call starts only after the one before it has returned.
static void noOverlap(AudioObjectID device)
{
	dispatch_queue_t queue = dispatch_queue_create("org.darlinghq.test.ioblock.concurrent", DISPATCH_QUEUE_CONCURRENT);
	AudioDeviceIOProcID proc = NULL;

	g_calls = 0;
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&proc, device, queue,
		^(const AudioTimeStamp* now, const AudioBufferList* input, const AudioTimeStamp* inputTime,
			AudioBufferList* output, const AudioTimeStamp* outputTime) {
			const int inside = __sync_add_and_fetch(&g_inside, 1);
			if (inside > g_maxInside)
				g_maxInside = inside;
			usleep(100000);
			__sync_fetch_and_add(&g_calls, 1);
			__sync_sub_and_fetch(&g_inside, 1);
		}) == noErr);
	CHECK(AudioDeviceStart(device, proc) == noErr);
	CHECK(waitForCalls(4));
	CHECK(AudioDeviceStop(device, proc) == noErr);
	CHECK(g_maxInside == 1);
	CHECK(AudioDeviceDestroyIOProcID(device, proc) == noErr);
	dispatch_release(queue);
}

static void releasedByDestroy(AudioObjectID device)
{
	CFMutableArrayRef array = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
	RetainedArray held = array;
	AudioDeviceIOProcID proc = NULL;
	AudioDeviceIOBlock block = Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input,
		const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime) {
			(void) CFArrayGetCount(held);
		});

	CHECK(AudioDeviceCreateIOProcIDWithBlock(&proc, device, NULL, block) == noErr);
	Block_release(block);
	CHECK(CFGetRetainCount(array) == 2);
	CHECK(AudioDeviceStart(device, proc) == noErr);
	usleep(200000);
	CHECK(AudioDeviceStop(device, proc) == noErr);
	// Stop keeps the block, Destroy releases it.
	CHECK(CFGetRetainCount(array) == 2);
	CHECK(AudioDeviceDestroyIOProcID(device, proc) == noErr);
	for (int i = 0; i < 100 && CFGetRetainCount(array) != 1; i++)
		usleep(10000);
	CHECK(CFGetRetainCount(array) == 1);
	CFRelease(array);
}

#ifdef DARLING
static AudioDeviceIOProcID g_other;
static volatile OSStatus g_freedStatus;
static volatile int g_freed;

static OSStatus idleProc(AudioObjectID device, const AudioTimeStamp* now, const AudioBufferList* input,
	const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime, void* data)
{
	return noErr;
}

// Runs when the array the block captured is freed.
static void destroyOther(CFAllocatorRef allocator, const void* value)
{
	g_freedStatus = AudioDeviceDestroyIOProcID(kAudioObjectSystemObject, g_other);
	g_freed = 1;
}

// What a block captured can call the HAL when Destroy releases the block. The IDs are of the system
// object and nothing is started, so this needs no device.
static void halCallFromRelease(void)
{
	CFArrayCallBacks callbacks = { 0, NULL, destroyOther, NULL, NULL };
	CFMutableArrayRef array = CFArrayCreateMutable(NULL, 0, &callbacks);
	CFArrayAppendValue(array, "one element, so that the release callback runs");
	RetainedArray held = array;
	__block OSStatus status = -1;
	dispatch_semaphore_t done = dispatch_semaphore_create(0);
	AudioDeviceIOProcID created = NULL;

	CHECK(AudioDeviceCreateIOProcID(kAudioObjectSystemObject, idleProc, NULL, &g_other) == noErr);
	AudioDeviceIOBlock block = Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input,
		const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime) {
			(void) CFArrayGetCount(held);
		});
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&created, kAudioObjectSystemObject, NULL, block) == noErr);
	Block_release(block);
	CFRelease(array);
	CHECK(!g_freed);
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		status = AudioDeviceDestroyIOProcID(kAudioObjectSystemObject, created);
		dispatch_semaphore_signal(done);
	});
	if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) != 0)
	{
		printf("FAIL: Destroy did not return while the block's captures called the HAL\nFAILED\n");
		fflush(stdout);
		_exit(1);
	}
	CHECK(status == noErr);
	CHECK(g_freed && g_freedStatus == noErr);
	dispatch_release(done);
}
#endif

// Not __block: the block is copied during the call that writes the ID.
static AudioDeviceIOProcID g_proc;
static volatile OSStatus g_status;
static volatile int g_ownCalls;

#ifdef DARLING
// Stop from the serial queue the block runs on returns.
static void stopFromQueue(AudioObjectID device, dispatch_queue_t queue)
{
	dispatch_semaphore_t done = dispatch_semaphore_create(0);

	g_status = -1;
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&g_proc, device, queue, silentBlock(queue)) == noErr);
	g_calls = 0;
	CHECK(AudioDeviceStart(device, g_proc) == noErr);
	CHECK(waitForCalls(1));
	dispatch_async(queue, ^{
		// Long enough for the IO thread to be waiting for the queue.
		usleep(100000);
		g_status = AudioDeviceStop(device, g_proc);
		dispatch_semaphore_signal(done);
	});
	CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) == 0);
	CHECK(g_status == noErr);
	const int calls = g_calls;
	usleep(200000);
	CHECK(g_calls == calls);
	CHECK(AudioDeviceDestroyIOProcID(device, g_proc) == noErr);
	dispatch_release(done);
}
#endif

// Stop or Destroy from the block returns, and the block is not called again.
static void endFromBlock(AudioObjectID device, dispatch_queue_t queue, int destroy)
{
	dispatch_semaphore_t done = dispatch_semaphore_create(0);

	g_status = -1;
	g_ownCalls = 0;
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&g_proc, device, queue,
		^(const AudioTimeStamp* now, const AudioBufferList* input, const AudioTimeStamp* inputTime,
			AudioBufferList* output, const AudioTimeStamp* outputTime) {
			if (__sync_fetch_and_add(&g_ownCalls, 1) == 0)
			{
				g_status = destroy ? AudioDeviceDestroyIOProcID(device, g_proc) : AudioDeviceStop(device, g_proc);
				dispatch_semaphore_signal(done);
			}
		}) == noErr);
	CHECK(AudioDeviceStart(device, g_proc) == noErr);
	CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) == 0);
	CHECK(g_status == noErr);
	usleep(1200000);
	CHECK(g_ownCalls == 1);
	if (!destroy)
		CHECK(AudioDeviceDestroyIOProcID(device, g_proc) == noErr);
	dispatch_release(done);
}

int main(void)
{
	signal(SIGALRM, onAlarm);
	alarm(60);

	// Unknown device
	AudioDeviceIOProcID proc = (AudioDeviceIOProcID) 0x5a5a;
	AudioDeviceIOBlock nothing = silentBlock(NULL);
	OSStatus status = AudioDeviceCreateIOProcIDWithBlock(&proc, kAudioObjectUnknown, NULL, nothing);
	CHECK(status == kAudioHardwareBadDeviceError);
	CHECK(proc == NULL);
#ifdef DARLING
	halCallFromRelease();
#endif

	AudioDeviceID device = kAudioObjectUnknown;
	UInt32 size = sizeof(device);
	AudioObjectPropertyAddress address = { kAudioHardwarePropertyDefaultOutputDevice,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster };
	CHECK(AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &device) == noErr);

	if (device == kAudioObjectUnknown)
		printf("no output device: only the unknown device was checked\n");
	else
	{
		dispatch_queue_t queue = dispatch_queue_create("org.darlinghq.test.ioblock", NULL);
		dispatch_queue_set_specific(queue, &g_queueKey, &g_queueKey, NULL);

		runOnDevice(device, NULL);
		runOnDevice(device, queue);
		distinctBlocks(device);
		noOverlap(device);
		releasedByDestroy(device);
		endFromBlock(device, NULL, 0);
		endFromBlock(device, queue, 0);
		endFromBlock(device, NULL, 1);
		endFromBlock(device, queue, 1);
#ifdef DARLING
		CHECK(AudioDeviceCreateIOProcIDWithBlock(NULL, device, NULL, nothing) == kAudioHardwareIllegalOperationError);
		CHECK(AudioDeviceCreateIOProcIDWithBlock(&proc, device, NULL, NULL) == kAudioHardwareIllegalOperationError);
		CHECK(proc == NULL);
		stopFromQueue(device, queue);
#endif
		dispatch_release(queue);
	}

	printf(g_failures ? "FAILED\n" : "PASS\n");
	return g_failures != 0;
}
