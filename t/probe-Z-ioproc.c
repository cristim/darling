// CFLAGS: -framework CoreAudio -framework CoreFoundation
// What AudioDeviceCreateIOProcIDWithBlock does where its documentation says nothing. Public API only.
// Only silence is played: no block writes into its output.
#include <Block.h>
#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <mach/mach_time.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>

typedef __attribute__((NSObject)) CFMutableArrayRef RetainedArray;

static AudioDeviceIOProcID g_proc;
static AudioDeviceID g_device;
static volatile int g_calls, g_inside, g_maxInside, g_action, g_sleepMs;
static volatile OSStatus g_status;
static dispatch_semaphore_t g_done;
static pthread_t g_main;
static char g_key;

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

static void show(const char* what, OSStatus status)
{
	printf("%s: %d (0x%x)\n", what, (int) status, (unsigned) status);
}

static void describe(const char* side, const AudioBufferList* list, const AudioTimeStamp* time)
{
	printf("  %s list=%s", side, list ? "non-NULL" : "NULL");
	if (list)
	{
		printf(" buffers=%u", (unsigned) list->mNumberBuffers);
		if (list->mNumberBuffers)
			printf(" data=%s bytes=%u", list->mBuffers[0].mData ? "non-NULL" : "NULL", (unsigned) list->mBuffers[0].mDataByteSize);
	}
	if (time)
		printf(", time flags=0x%x\n", (unsigned) time->mFlags);
	else
		printf(", time=NULL\n");
}

// g_action: 0 nothing, 1 stop from the block, 2 destroy from the block, both on the first call
static AudioDeviceIOBlock makeBlock(void)
{
	return Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input, const AudioTimeStamp* inputTime,
		AudioBufferList* output, const AudioTimeStamp* outputTime) {
		int inside = __sync_add_and_fetch(&g_inside, 1);
		if (inside > g_maxInside)
			g_maxInside = inside;
		if (__sync_fetch_and_add(&g_calls, 1) == 0)
		{
			char name[64] = "";
			pthread_getname_np(pthread_self(), name, sizeof(name));
			printf("  first call: thread '%s', main=%d, on given queue=%d\n", name,
				pthread_equal(pthread_self(), g_main), dispatch_get_specific(&g_key) != NULL);
			describe("input", input, inputTime);
			describe("output", output, outputTime);
			if (g_action == 1)
				g_status = AudioDeviceStop(g_device, g_proc);
			else if (g_action == 2)
				g_status = AudioDeviceDestroyIOProcID(g_device, g_proc);
			if (g_action)
				dispatch_semaphore_signal(g_done);
		}
		if (g_sleepMs)
			usleep(g_sleepMs * 1000);
		__sync_sub_and_fetch(&g_inside, 1);
	});
}

static void run(const char* name, dispatch_queue_t queue, int action, int sleepMs, int runMs)
{
	printf("== %s\n", name);
	alarm(20);
	g_calls = g_inside = g_maxInside = 0;
	g_action = action;
	g_sleepMs = sleepMs;
	g_status = 12345;
	g_proc = NULL;
	AudioDeviceIOBlock block = makeBlock();
	show("  create", AudioDeviceCreateIOProcIDWithBlock(&g_proc, g_device, queue, block));
	if (!g_proc)
		return;
	show("  start", AudioDeviceStart(g_device, g_proc));
	usleep(runMs * 1000);
	if (action)
	{
		printf("  action done in time: %d\n", !dispatch_semaphore_wait(g_done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)));
		show("  stop/destroy from the block", g_status);
		int before = g_calls;
		usleep(500000);
		printf("  calls %d, then %d\n", before, g_calls);
	}
	printf("  calls=%d in %d ms (block sleeps %d ms), most at once=%d\n", g_calls, runMs, sleepMs, g_maxInside);
	// Not on an ID that the block has destroyed: such calls are left to the end.
	if (action != 2 || g_status != noErr)
	{
		uint64_t start = mach_absolute_time();
		show("  stop", AudioDeviceStop(g_device, g_proc));
		printf("  stop took %.3f s, block running after it=%d\n", seconds(start), g_inside);
		show("  destroy", AudioDeviceDestroyIOProcID(g_device, g_proc));
	}
	Block_release(block);
	usleep(sleepMs * 1000 + 100000);
}

static void stopFromQueue(dispatch_queue_t queue, int destroy)
{
	printf("== %s from the serial queue of the block\n", destroy ? "Destroy without Stop" : "Stop");
	alarm(20);
	g_calls = g_action = g_sleepMs = 0;
	g_proc = NULL;
	AudioDeviceIOBlock block = makeBlock();
	show("  create", AudioDeviceCreateIOProcIDWithBlock(&g_proc, g_device, queue, block));
	show("  start", AudioDeviceStart(g_device, g_proc));
	usleep(300000);
	dispatch_async(queue, ^{
		usleep(100000);
		uint64_t start = mach_absolute_time();
		g_status = destroy ? AudioDeviceDestroyIOProcID(g_device, g_proc) : AudioDeviceStop(g_device, g_proc);
		printf("  returned %d after %.3f s\n", (int) g_status, seconds(start));
		dispatch_semaphore_signal(g_done);
	});
	printf("  done in time: %d\n", !dispatch_semaphore_wait(g_done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)));
	int before = g_calls;
	usleep(500000);
	printf("  calls %d, then %d\n", before, g_calls);
	if (!destroy)
		show("  destroy", AudioDeviceDestroyIOProcID(g_device, g_proc));
	Block_release(block);
}

// The block holds the only other reference to an array; its retain count tells whether a copy of the block is alive.
static void release(void)
{
	printf("== release of the block\n");
	alarm(20);
	CFMutableArrayRef array = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
	RetainedArray held = array;
	AudioDeviceIOProcID proc = NULL;
	AudioDeviceIOBlock block = Block_copy(^(const AudioTimeStamp* now, const AudioBufferList* input,
		const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime) {
		(void) CFArrayGetCount(held);
	});
	printf("  retain count with our copy: %ld\n", (long) CFGetRetainCount(array));
	show("  create", AudioDeviceCreateIOProcIDWithBlock(&proc, g_device, NULL, block));
	Block_release(block);
	printf("  after create and our release: %ld\n", (long) CFGetRetainCount(array));
	show("  start", AudioDeviceStart(g_device, proc));
	usleep(200000);
	show("  stop", AudioDeviceStop(g_device, proc));
	show("  destroy", AudioDeviceDestroyIOProcID(g_device, proc));
	printf("  right after destroy: %ld\n", (long) CFGetRetainCount(array));
	usleep(500000);
	printf("  half a second later: %ld\n", (long) CFGetRetainCount(array));
}

static AudioDeviceID defaultDevice(AudioObjectPropertySelector selector)
{
	AudioDeviceID device = kAudioObjectUnknown;
	UInt32 size = sizeof(device);
	AudioObjectPropertyAddress address = { selector, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMain };
	AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &device);
	return device;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGALRM, onAlarm);
	alarm(20);
	g_main = pthread_self();
	g_done = dispatch_semaphore_create(0);
	AudioDeviceID output = defaultDevice(kAudioHardwarePropertyDefaultOutputDevice);
	AudioDeviceID input = defaultDevice(kAudioHardwarePropertyDefaultInputDevice);
	printf("default output=%u input=%u\n", (unsigned) output, (unsigned) input);

	AudioDeviceIOBlock block = makeBlock();
	AudioDeviceIOProcID bad = (AudioDeviceIOProcID) 0x5a5a;
	show("unknown device", AudioDeviceCreateIOProcIDWithBlock(&bad, kAudioObjectUnknown, NULL, block));
	printf("  ID after it: %p (was 0x5a5a)\n", (void*) bad);

	if (output != kAudioObjectUnknown)
	{
		g_device = output;
		AudioDeviceIOProcID a = NULL, b = NULL, c = NULL;
		show("same block, first", AudioDeviceCreateIOProcIDWithBlock(&a, output, NULL, block));
		show("same block, second", AudioDeviceCreateIOProcIDWithBlock(&b, output, NULL, block));
		if (input != kAudioObjectUnknown && input != output)
			show("same block, input device", AudioDeviceCreateIOProcIDWithBlock(&c, input, NULL, block));
		printf("  IDs %p %p %p, block %p\n", (void*) a, (void*) b, (void*) c, (void*) block);
		if (a)
			AudioDeviceDestroyIOProcID(output, a);
		if (b)
			AudioDeviceDestroyIOProcID(output, b);
		if (c)
			AudioDeviceDestroyIOProcID(input, c);

		dispatch_queue_t serial = dispatch_queue_create("probe.serial", NULL);
		dispatch_queue_t concurrent = dispatch_queue_create("probe.concurrent", DISPATCH_QUEUE_CONCURRENT);
		dispatch_queue_set_specific(serial, &g_key, &g_key, NULL);
		dispatch_queue_set_specific(concurrent, &g_key, &g_key, NULL);

		run("NULL queue", NULL, 0, 0, 500);
		run("serial queue", serial, 0, 0, 500);
		run("serial queue, slow block", serial, 0, 100, 1000);
		run("concurrent queue, slow block (more than one at once = not waited for)", concurrent, 0, 100, 1000);
		run("concurrent queue, block of 2 s", concurrent, 0, 2000, 3000);
		release();
		run("Stop from the block, NULL queue", NULL, 1, 0, 300);
		run("Stop from the block, serial queue", serial, 1, 0, 300);
		run("Destroy from the block, NULL queue", NULL, 2, 0, 300);
		run("Destroy from the block, serial queue", serial, 2, 0, 300);
		stopFromQueue(serial, 0);
		stopFromQueue(serial, 1);
	}
	if (input != kAudioObjectUnknown)
	{
		// May ask for the permission to record.
		g_device = input;
		run("input device, NULL queue", NULL, 0, 0, 500);
	}

	// Calls that may crash, one line before each.
	alarm(20);
	AudioDeviceID device = output != kAudioObjectUnknown ? output : input;
	AudioDeviceIOProcID proc = (AudioDeviceIOProcID) 0x5a5a;
	printf("NULL block, unknown device:\n");
	show("  result", AudioDeviceCreateIOProcIDWithBlock(&proc, kAudioObjectUnknown, NULL, NULL));
	if (device != kAudioObjectUnknown)
	{
		printf("NULL block:\n");
		show("  result", AudioDeviceCreateIOProcIDWithBlock(&proc, device, NULL, NULL));
		printf("  ID after it: %p (was 0x5a5a)\n", (void*) proc);
		printf("calls on a destroyed ID:\n");
		alarm(20);
		proc = NULL;
		show("  create", AudioDeviceCreateIOProcIDWithBlock(&proc, device, NULL, block));
		if (proc)
		{
			show("  destroy", AudioDeviceDestroyIOProcID(device, proc));
			show("  destroy again", AudioDeviceDestroyIOProcID(device, proc));
			show("  stop after destroy", AudioDeviceStop(device, proc));
			show("  start after destroy", AudioDeviceStart(device, proc));
			show("  stop again", AudioDeviceStop(device, proc));
		}

		printf("NULL outIOProcID:\n");
		show("  result", AudioDeviceCreateIOProcIDWithBlock(NULL, device, NULL, block));
	}
	printf("end\n");
	return 0;
}
