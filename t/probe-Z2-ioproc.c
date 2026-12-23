// CFLAGS: -framework CoreAudio -framework CoreFoundation
// Follow-up on AudioDeviceCreateIOProcIDWithBlock: what the first probe did not isolate or reach.
// Public API only, no NULL where the API wants a value. Only silence is played.
#include <Block.h>
#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <mach/mach_time.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

#define SENTINEL ((AudioDeviceIOProcID) 0x5a5a)

typedef __attribute__((NSObject)) CFMutableArrayRef RetainedArray;

static volatile int g_calls, g_inside, g_sleepMs;
static int g_number;

static void onAlarm(int sig)
{
	(void) sig;
	static const char message[] = "TIMEOUT: the case above hung\n";
	write(1, message, sizeof(message) - 1);
	_exit(2);
}

static double seconds(uint64_t from)
{
	mach_timebase_info_data_t base;
	mach_timebase_info(&base);
	return (double) (mach_absolute_time() - from) * base.numer / base.denom / 1e9;
}

static void create(const char* what, AudioDeviceID device, dispatch_queue_t queue, AudioDeviceIOBlock block,
	AudioDeviceIOProcID* id)
{
	*id = SENTINEL;
	OSStatus status = AudioDeviceCreateIOProcIDWithBlock(id, device, queue, block);
	printf("  %s: %d (0x%x), ID %p (was 0x5a5a)\n", what, (int) status, (unsigned) status, (void*) *id);
}

static void destroy(AudioDeviceID device, AudioDeviceIOProcID id)
{
	if (id != SENTINEL && id != NULL)
		AudioDeviceDestroyIOProcID(device, id);
}

// It captures its arguments, so each call gives a heap block of its own.
static AudioDeviceIOBlock counting(int number, volatile int* calls)
{
	return Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input, const AudioTimeStamp* inputTime,
		AudioBufferList* output, const AudioTimeStamp* outputTime) {
		(void) number;
		__sync_add_and_fetch(&g_inside, 1);
		__sync_fetch_and_add(calls, 1);
		if (g_sleepMs)
			usleep(g_sleepMs * 1000);
		__sync_sub_and_fetch(&g_inside, 1);
	});
}

static void compare(AudioDeviceIOBlock x, AudioDeviceIOBlock y)
{
	AudioDeviceIOBlock copyX = Block_copy(x), copyY = Block_copy(y);
	printf("  blocks %p %p equal=%d, copies %p %p equal=%d\n", (void*) x, (void*) y, x == y,
		(void*) copyX, (void*) copyY, copyX == copyY);
	Block_release(copyX);
	Block_release(copyY);
}

static OSStatus plainProc(AudioObjectID device, const AudioTimeStamp* now, const AudioBufferList* input,
	const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime, void* data)
{
	return noErr;
}

static void createPlain(AudioDeviceID device, AudioDeviceIOProcID* id)
{
	*id = SENTINEL;
	OSStatus status = AudioDeviceCreateIOProcID(device, plainProc, NULL, id);
	printf("  plain IOProc: %d (0x%x), ID %p\n", (int) status, (unsigned) status, (void*) *id);
}

// One row: two blocks for two devices (which may be one), and all IDs destroyed afterwards.
static void pair(const char* name, AudioDeviceID first, AudioDeviceIOBlock x, AudioDeviceID second,
	AudioDeviceIOBlock y)
{
	AudioDeviceIOProcID a, b;
	printf("== %s\n", name);
	alarm(20);
	compare(x, y);
	create("first", first, NULL, x, &a);
	create("second", second, NULL, y, &b);
	destroy(first, a);
	destroy(second, b);
}

static int streams(AudioDeviceID device, AudioObjectPropertyScope scope)
{
	AudioObjectPropertyAddress address = { kAudioDevicePropertyStreams, scope, kAudioObjectPropertyElementMain };
	UInt32 size = 0;
	if (AudioObjectGetPropertyDataSize(device, &address, 0, NULL, &size) != noErr)
		return 0;
	return size / sizeof(AudioStreamID);
}

static void lists(AudioDeviceID device)
{
	AudioDeviceIOProcID id;
	__block int seen = 0;
	printf("== buffer lists of device %u (%d input, %d output streams)\n", (unsigned) device,
		streams(device, kAudioObjectPropertyScopeInput), streams(device, kAudioObjectPropertyScopeOutput));
	alarm(20);
	create("create", device, NULL, ^(const AudioTimeStamp* now, const AudioBufferList* input,
		const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime) {
		if (__sync_fetch_and_add(&seen, 1) != 0)
			return;
		printf("  input list %p buffers %d, time flags %d\n", (const void*) input,
			input ? (int) input->mNumberBuffers : -1, inputTime ? (int) inputTime->mFlags : -1);
		printf("  output list %p buffers %d, time flags %d\n", (const void*) output,
			output ? (int) output->mNumberBuffers : -1, outputTime ? (int) outputTime->mFlags : -1);
	}, &id);
	if (id == SENTINEL || id == NULL)
		return;
	printf("  start: %d\n", (int) AudioDeviceStart(device, id));
	usleep(300000);
	AudioDeviceStop(device, id);
	destroy(device, id);
}

// Stop or Destroy from this thread while a block of 2 s runs: is it waited for?
static void endWhileRunning(AudioDeviceID device, int useDestroy)
{
	AudioDeviceIOProcID id;
	AudioDeviceIOBlock block = counting(3, &g_calls);
	printf("== %s while the block runs\n", useDestroy ? "Destroy" : "Stop");
	alarm(20);
	g_calls = g_inside = 0;
	g_sleepMs = 2000;
	create("create", device, NULL, block, &id);
	if (id == SENTINEL || id == NULL)
		return;
	AudioDeviceStart(device, id);
	for (int i = 0; i < 300 && !g_inside; i++)
		usleep(10000);
	uint64_t start = mach_absolute_time();
	OSStatus status = useDestroy ? AudioDeviceDestroyIOProcID(device, id) : AudioDeviceStop(device, id);
	printf("  returned %d after %.3f s, block still running=%d, calls=%d\n", (int) status, seconds(start), g_inside, g_calls);
	if (!useDestroy)
		destroy(device, id);
	usleep(2500000);
	Block_release(block);
	g_sleepMs = 0;
}

static void retained(AudioDeviceID device)
{
	printf("== when the block is released\n");
	alarm(20);
	CFMutableArrayRef array = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
	RetainedArray held = array;
	AudioDeviceIOProcID id;
	AudioDeviceIOBlock block = Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input,
		const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime) {
		(void) CFArrayGetCount(held);
	});
	create("create", device, NULL, block, &id);
	Block_release(block);
	if (id == SENTINEL || id == NULL)
		return;
	AudioDeviceStart(device, id);
	usleep(200000);
	AudioDeviceStop(device, id);
	usleep(500000);
	printf("  before destroy: %ld\n", (long) CFGetRetainCount(array));
	destroy(device, id);
	printf("  right after destroy: %ld\n", (long) CFGetRetainCount(array));
	sleep(1);
	printf("  1 s after destroy: %ld\n", (long) CFGetRetainCount(array));
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGALRM, onAlarm);
	alarm(20);

	AudioDeviceID devices[32];
	UInt32 size = sizeof(devices);
	AudioObjectPropertyAddress address = { kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal,
		kAudioObjectPropertyElementMain };
	if (AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, devices) != noErr)
		size = 0;
	const int count = size / sizeof(devices[0]);
	AudioDeviceID output = kAudioObjectUnknown;
	size = sizeof(output);
	address.mSelector = kAudioHardwarePropertyDefaultOutputDevice;
	AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &output);
	printf("devices=%d, default output=%u\n", count, (unsigned) output);

	AudioDeviceIOBlock one = counting(1, &g_calls), two = counting(2, &g_calls);
	AudioDeviceIOProcID a, b;

	printf("== unused device ID\n");
	create("create", 0x7fffff00, NULL, one, &a);

	if (output != kAudioObjectUnknown)
	{
		AudioDeviceIOBlock global = ^(const AudioTimeStamp* now, const AudioBufferList* input,
			const AudioTimeStamp* inputTime, AudioBufferList* out, const AudioTimeStamp* outputTime) {};
		int number = g_number;
		AudioDeviceIOBlock stack = ^(const AudioTimeStamp* now, const AudioBufferList* input,
			const AudioTimeStamp* inputTime, AudioBufferList* out, const AudioTimeStamp* outputTime) {
			(void) number;
		};

		pair("two different heap blocks", output, one, output, two);
		pair("the same heap block twice", output, one, output, one);
		pair("the same global block twice", output, global, output, global);
		pair("the same stack block twice", output, stack, output, stack);

		printf("== a plain IOProc, then a block\n");
		alarm(20);
		createPlain(output, &a);
		create("block", output, NULL, one, &b);
		destroy(output, a);
		destroy(output, b);

		printf("== a block, then a plain IOProc\n");
		alarm(20);
		create("block", output, NULL, one, &a);
		createPlain(output, &b);
		destroy(output, a);
		destroy(output, b);

		printf("== a heap block again after Destroy\n");
		alarm(20);
		create("first", output, NULL, one, &a);
		destroy(output, a);
		create("after destroy", output, NULL, one, &a);
		destroy(output, a);

		for (int i = 0; i < count; i++)
		{
			if (devices[i] == output)
				continue;
			pair("two different blocks on two devices", output, one, devices[i], two);
			pair("one block on two devices", output, one, devices[i], one);
			break;
		}

		retained(output);
		endWhileRunning(output, 0);
		endWhileRunning(output, 1);
	}

	// A device with one direction only, if the Mac has one. May ask for the permission to record.
	for (int i = 0; i < count; i++)
	{
		if (!streams(devices[i], kAudioObjectPropertyScopeInput) != !streams(devices[i], kAudioObjectPropertyScopeOutput))
			lists(devices[i]);
	}

	// Risky calls last.
	if (output != kAudioObjectUnknown)
	{
		printf("== calls on a destroyed ID\n");
		alarm(20);
		create("create", output, NULL, one, &a);
		if (a != SENTINEL && a != NULL)
		{
			printf("  destroy: %d\n", (int) AudioDeviceDestroyIOProcID(output, a));
			printf("  destroy again: %d\n", (int) AudioDeviceDestroyIOProcID(output, a));
			printf("  stop: %d\n", (int) AudioDeviceStop(output, a));
			printf("  start: %d\n", (int) AudioDeviceStart(output, a));
			printf("  stop again: %d\n", (int) AudioDeviceStop(output, a));
		}

		printf("== Destroy without Stop from the serial queue of the block (may hang)\n");
		alarm(20);
		dispatch_queue_t serial = dispatch_queue_create("probe.serial", NULL);
		dispatch_semaphore_t done = dispatch_semaphore_create(0);
		static AudioDeviceIOProcID queued;
		create("create", output, serial, two, &queued);
		if (queued != SENTINEL && queued != NULL)
		{
			printf("  start: %d\n", (int) AudioDeviceStart(output, queued));
			usleep(300000);
			dispatch_async(serial, ^{
				usleep(100000);
				printf("  returned %d\n", (int) AudioDeviceDestroyIOProcID(output, queued));
				dispatch_semaphore_signal(done);
			});
			printf("  done within 5 s: %d\n", !dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)));
		}
	}
	printf("end\n");
	_exit(0);
}
