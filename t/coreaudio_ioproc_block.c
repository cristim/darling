// CFLAGS: -DDARLING=1 -framework CoreAudio -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// AudioDeviceCreateIOProcIDWithBlock: the argument errors, and on the default output device (where
// there is one; only silence is played) that the block is called, directly or on its queue, with
// zeroed output buffers, and that two IDs of one block are distinct. The rows under DARLING state
// what Darling chose where the documentation says nothing; they have not been observed on a Mac.
#include <CoreAudio/CoreAudio.h>
#include <Block.h>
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

static volatile int g_calls, g_dirty, g_offQueue;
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
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&second, device, queue, block) == noErr && second != NULL);
	CHECK(first != second);
	if (first == NULL)
		return;

	g_calls = 0;
	CHECK(AudioDeviceStart(device, first) == noErr);
	CHECK(waitForCalls(3));
	CHECK(AudioDeviceStop(device, first) == noErr);
	CHECK(!g_dirty);
	CHECK(!g_offQueue);
	CHECK(AudioDeviceDestroyIOProcID(device, first) == noErr);
	if (second != NULL)
		CHECK(AudioDeviceDestroyIOProcID(device, second) == noErr);
}

#ifdef DARLING
// Not __block: the block is copied during the call that writes the ID.
static AudioDeviceIOProcID g_proc;
static volatile OSStatus g_status;
static volatile int g_destroyCalls;

// Stop and Destroy from the queue the block runs on, and from the block itself, return.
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

static void destroyFromBlock(AudioObjectID device, dispatch_queue_t queue)
{
	dispatch_semaphore_t done = dispatch_semaphore_create(0);

	g_status = -1;
	g_destroyCalls = 0;
	CHECK(AudioDeviceCreateIOProcIDWithBlock(&g_proc, device, queue,
		^(const AudioTimeStamp* now, const AudioBufferList* input, const AudioTimeStamp* inputTime,
			AudioBufferList* output, const AudioTimeStamp* outputTime) {
			if (__sync_fetch_and_add(&g_destroyCalls, 1) == 0)
			{
				g_status = AudioDeviceDestroyIOProcID(device, g_proc);
				dispatch_semaphore_signal(done);
			}
		}) == noErr);
	CHECK(AudioDeviceStart(device, g_proc) == noErr);
	CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) == 0);
	CHECK(g_status == noErr);
	usleep(1200000);
	CHECK(g_destroyCalls == 1);
	CHECK(AudioDeviceDestroyIOProcID(device, g_proc) != noErr);
	dispatch_release(done);
}
#endif

int main(void)
{
	signal(SIGALRM, onAlarm);
	alarm(60);

	AudioDeviceIOProcID proc = NULL;
	AudioDeviceIOBlock nothing = silentBlock(NULL);
	OSStatus status = AudioDeviceCreateIOProcIDWithBlock(&proc, kAudioObjectUnknown, NULL, nothing);
	CHECK(status != noErr);
#ifdef DARLING
	CHECK(status == kAudioHardwareBadObjectError);
	CHECK(proc == NULL);
#endif

	AudioDeviceID device = kAudioObjectUnknown;
	UInt32 size = sizeof(device);
	AudioObjectPropertyAddress address = { kAudioHardwarePropertyDefaultOutputDevice,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster };
	CHECK(AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &device) == noErr);

	if (device == kAudioObjectUnknown)
		printf("no output device: only the argument errors were checked\n");
	else
	{
		dispatch_queue_t queue = dispatch_queue_create("org.darlinghq.test.ioblock", NULL);
		dispatch_queue_set_specific(queue, &g_queueKey, &g_queueKey, NULL);

		runOnDevice(device, NULL);
		runOnDevice(device, queue);
#ifdef DARLING
		CHECK(AudioDeviceCreateIOProcIDWithBlock(NULL, device, NULL, nothing) == kAudioHardwareIllegalOperationError);
		CHECK(AudioDeviceCreateIOProcIDWithBlock(&proc, device, NULL, NULL) == kAudioHardwareIllegalOperationError);
		CHECK(proc == NULL);
		stopFromQueue(device, queue);
		destroyFromBlock(device, queue);
		destroyFromBlock(device, NULL);
#endif
		dispatch_release(queue);
	}

	printf(g_failures ? "FAILED\n" : "PASS\n");
	return g_failures != 0;
}
