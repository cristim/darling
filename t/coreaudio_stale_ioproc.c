// CFLAGS: -DDARLING=1 -framework CoreAudio -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// Stop and Destroy of an IOProc ID that is not running or no longer exists, plain and block IOProcs,
// on the default output device (where there is one; only silence is played). Both succeed and Start
// of a destroyed ID fails with 'nope', as observed on macOS 26.7.3. The rows under DARLING have not
// been observed on a Mac, or differ there on purpose.
#include <CoreAudio/CoreAudio.h>
#include <CoreFoundation/CoreFoundation.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int g_failures;
#define CHECK(cond) do { if (!(cond)) { printf("FAIL line %d (%s): %s\n", __LINE__, g_kind, #cond); g_failures++; } } while (0)
static const char* g_kind = "unknown device";

static void onAlarm(int sig)
{
	(void) sig;
	static const char message[] = "FAIL: timed out\n";
	write(1, message, sizeof(message) - 1);
	_exit(2);
}

static int g_calls, g_newerCalls;

static int callsSoFar(int* counter)
{
	return __sync_fetch_and_add(counter, 0);
}

// Waits up to five seconds for the counter to reach this.
static int waitForCalls(int* counter, int calls)
{
	for (int i = 0; i < 500 && callsSoFar(counter) < calls; i++)
		usleep(10000);
	return callsSoFar(counter) >= calls;
}

// Play silence, whatever the buffer holds.
static void silence(AudioBufferList* output)
{
	for (UInt32 i = 0; output != NULL && i < output->mNumberBuffers; i++)
	{
		if (output->mBuffers[i].mData != NULL)
			memset(output->mBuffers[i].mData, 0, output->mBuffers[i].mDataByteSize);
	}
}

static OSStatus ioProc(AudioObjectID device, const AudioTimeStamp* now, const AudioBufferList* input,
	const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime, void* context)
{
	silence(output);
	__sync_fetch_and_add((int*) context, 1);
	return noErr;
}

// A block captures the counter, so that each one is a block of its own.
static AudioDeviceIOProcID create(AudioObjectID device, int isBlock, int* counter)
{
	AudioDeviceIOProcID procID = NULL;
	if (!isBlock)
		CHECK(AudioDeviceCreateIOProcID(device, ioProc, counter, &procID) == noErr);
	else
		CHECK(AudioDeviceCreateIOProcIDWithBlock(&procID, device, NULL, ^(const AudioTimeStamp* now,
			const AudioBufferList* input, const AudioTimeStamp* inputTime, AudioBufferList* output,
			const AudioTimeStamp* outputTime) {
				silence(output);
				__sync_fetch_and_add(counter, 1);
			}) == noErr);
	CHECK(procID != NULL);
	return procID;
}

static void run(AudioObjectID device, int isBlock)
{
	g_kind = isBlock ? "block" : "plain";

	// Stop without a running IOProc
	AudioDeviceIOProcID procID = create(device, isBlock, &g_calls);
	// Observed for a plain IOProc only
#ifndef DARLING
	if (!isBlock)
#endif
		CHECK(AudioDeviceStop(device, procID) == noErr);
	g_calls = 0;
	CHECK(AudioDeviceStart(device, procID) == noErr);
	CHECK(waitForCalls(&g_calls, 3));
	CHECK(AudioDeviceStop(device, procID) == noErr);
	// A second Stop was observed for a plain IOProc, and for a block only after it had stopped itself.
#ifndef DARLING
	if (!isBlock)
#endif
		CHECK(AudioDeviceStop(device, procID) == noErr);

	// Destroy after Destroy, Stop and Start after Destroy
	CHECK(AudioDeviceDestroyIOProcID(device, procID) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, procID) == noErr);
	CHECK(AudioDeviceStop(device, procID) == noErr);
	CHECK(AudioDeviceStart(device, procID) == kAudioHardwareIllegalOperationError);
	int after = callsSoFar(&g_calls);
	usleep(300000);
	CHECK(callsSoFar(&g_calls) == after);

#ifdef DARLING
	// A destroyed ID does not reach an IOProc made after it.
	AudioDeviceIOProcID newer = create(device, isBlock, &g_newerCalls);
	CHECK(newer != procID);
	g_newerCalls = 0;
	CHECK(AudioDeviceStart(device, newer) == noErr);
	CHECK(waitForCalls(&g_newerCalls, 3));
	CHECK(AudioDeviceStop(device, procID) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, procID) == noErr);
	CHECK(waitForCalls(&g_newerCalls, callsSoFar(&g_newerCalls) + 3));
	CHECK(AudioDeviceStop(device, newer) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, newer) == noErr);

	// Destroying a running IOProc ends its calls.
	procID = create(device, isBlock, &g_calls);
	g_calls = 0;
	CHECK(AudioDeviceStart(device, procID) == noErr);
	CHECK(waitForCalls(&g_calls, 3));
	CHECK(AudioDeviceDestroyIOProcID(device, procID) == noErr);
	usleep(100000);
	after = callsSoFar(&g_calls);
	usleep(300000);
	CHECK(callsSoFar(&g_calls) == after);

	// Not measured: a NULL ID and one that was never handed out are errors, as before.
	CHECK(AudioDeviceStop(device, NULL) == kAudioHardwareNotRunningError);
	CHECK(AudioDeviceDestroyIOProcID(device, NULL) == kAudio_ParamError);
	CHECK(AudioDeviceStart(device, NULL) == kAudio_ParamError);
	CHECK(AudioDeviceDestroyIOProcID(device, (AudioDeviceIOProcID) 0x7fffffff) == kAudio_ParamError);
#endif
}

int main(void)
{
	signal(SIGALRM, onAlarm);
	alarm(60);

	AudioDeviceIOProcID never = (AudioDeviceIOProcID) 1;
#ifdef DARLING
	// Not measured: the unknown device is still an error.
	CHECK(AudioDeviceStop(kAudioObjectUnknown, never) == kAudioHardwareBadObjectError);
	CHECK(AudioDeviceDestroyIOProcID(kAudioObjectUnknown, never) == kAudioHardwareBadObjectError);
#endif

	AudioDeviceID device = kAudioObjectUnknown;
	UInt32 size = sizeof(device);
	AudioObjectPropertyAddress address = { kAudioHardwarePropertyDefaultOutputDevice,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster };
	CHECK(AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &device) == noErr);

	if (device == kAudioObjectUnknown)
		printf("no output device: nothing to check\n");
	else
	{
		run(device, 0);
		run(device, 1);
	}

	printf(g_failures ? "FAILED\n" : "PASS\n");
	return g_failures != 0;
}
