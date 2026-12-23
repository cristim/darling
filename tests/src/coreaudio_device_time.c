// CFLAGS: -DDARLING=1 -framework CoreAudio -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// AudioDeviceGetCurrentTime on the default output device, playing silence. Apple's reference page
// "AudioHardware.h" says it needs a running device and returns kAudioHardwareNotRunningError
// otherwise. The sample time is in frames, advances with the device, and is on the scale of the time
// stamps of the IOProc. The device keeps running while one of two IOProcs is left. Without an output
// device the test is skipped. Under DARLING: that the time never goes back while one IOProc runs, and
// that a restarted device counts from the start again.
#include <CoreAudio/CoreAudio.h>
#include <CoreAudio/HostTime.h>
#include <math.h>
#include <stdatomic.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int g_failures;
#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static _Atomic double g_cycleSampleTime;
static atomic_int g_cycles, g_statusInIOProc;

static OSStatus silence(AudioObjectID device, const AudioTimeStamp *now, const AudioBufferList *input,
	const AudioTimeStamp *inputTime, AudioBufferList *output, const AudioTimeStamp *outputTime, void *context)
{
	for (UInt32 i = 0; output && i < output->mNumberBuffers; i++)
		memset(output->mBuffers[i].mData, 0, output->mBuffers[i].mDataByteSize);
	AudioTimeStamp time = { 0 };
	g_statusInIOProc = AudioDeviceGetCurrentTime(device, &time);
	g_cycleSampleTime = now->mSampleTime;
	g_cycles++;
	return noErr;
}

static UInt32 get32(AudioObjectID object, AudioObjectPropertySelector selector)
{
	const AudioObjectPropertyAddress address = { selector, kAudioObjectPropertyScopeGlobal,
		kAudioObjectPropertyElementMaster };
	UInt32 value = 0, size = sizeof(value);
	return AudioObjectGetPropertyData(object, &address, 0, NULL, &size, &value) == noErr ? value : 0;
}

// The first time the device gives after a start, or after at most five seconds.
static OSStatus waitForTime(AudioDeviceID device, AudioTimeStamp *time)
{
	OSStatus status = kAudioHardwareNotRunningError;
	for (int i = 0; i < 500; i++)
	{
		memset(time, 0, sizeof(*time));
		status = AudioDeviceGetCurrentTime(device, time);
		if (status == noErr && g_cycles > 0)
			break;
		usleep(10000);
	}
	return status;
}

int main(void)
{
	const AudioDeviceID device = get32(kAudioObjectSystemObject, kAudioHardwarePropertyDefaultOutputDevice);
	const AudioObjectPropertyAddress rateAddress = { kAudioDevicePropertyNominalSampleRate,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster };
	Float64 rate = 0;
	UInt32 size = sizeof(rate);
	AudioDeviceIOProcID proc = NULL;
	if (device == kAudioObjectUnknown
		|| AudioObjectGetPropertyData(device, &rateAddress, 0, NULL, &size, &rate) != noErr || rate <= 0
		|| AudioDeviceCreateIOProcID(device, silence, NULL, &proc) != noErr)
	{
		printf("SKIPPED: no output device\n");
		return 0;
	}

	AudioTimeStamp first = { 0 }, later = { 0 };
	const int idle = !get32(device, kAudioDevicePropertyDeviceIsRunningSomewhere);
	if (idle)
		CHECK(AudioDeviceGetCurrentTime(device, &first) == kAudioHardwareNotRunningError);

	if (AudioDeviceStart(device, proc) != noErr)
	{
		AudioDeviceDestroyIOProcID(device, proc);
		printf("SKIPPED: the output device does not start\n");
		return g_failures ? 1 : 0;
	}

	CHECK(waitForTime(device, &first) == noErr);
	CHECK((first.mFlags & kAudioTimeStampSampleHostTimeValid) == kAudioTimeStampSampleHostTimeValid);
	sleep(3);
	CHECK(AudioDeviceGetCurrentTime(device, &later) == noErr);
	const double seconds = AudioConvertHostTimeToNanos(later.mHostTime - first.mHostTime) / 1e9;
	const double frames = later.mSampleTime - first.mSampleTime;
	CHECK(seconds > 2.9 && later.mHostTime <= AudioGetCurrentHostTime());
	// Frames, not seconds: wide bounds, as a server may take audio in large pieces.
	CHECK(frames > rate && frames < rate * (seconds + 2));
	// The same scale as the time stamps of the IOProc.
	CHECK(fabs(later.mSampleTime - g_cycleSampleTime) < rate * 2);
	CHECK(g_statusInIOProc == noErr);

#ifdef DARLING
	const double slack = 0;
#else
	const double slack = 16; // frames
#endif
	double previous = later.mSampleTime;
	for (int i = 0; i < 200; i++)
	{
		AudioTimeStamp time = { 0 };
		CHECK(AudioDeviceGetCurrentTime(device, &time) == noErr && time.mSampleTime >= previous - slack);
		previous = time.mSampleTime;
		usleep(1000);
	}

	// Stopping the first of two IOProcs leaves the device running.
	AudioDeviceIOProcID second = NULL;
	CHECK(AudioDeviceCreateIOProcID(device, silence, &g_cycles, &second) == noErr);
	CHECK(AudioDeviceStart(device, second) == noErr);
	usleep(500000);
	CHECK(AudioDeviceStop(device, proc) == noErr);
	CHECK(AudioDeviceGetCurrentTime(device, &later) == noErr);
	CHECK(AudioDeviceStop(device, second) == noErr);
	CHECK(AudioDeviceDestroyIOProcID(device, second) == noErr);
	if (idle)
	{
		OSStatus status = noErr;
		for (int i = 0; i < 200 && status == noErr; i++)
		{
			usleep(10000);
			status = AudioDeviceGetCurrentTime(device, &later);
		}
		CHECK(status == kAudioHardwareNotRunningError);
	}
#ifdef DARLING
	g_cycles = 0;
	CHECK(AudioDeviceStart(device, proc) == noErr);
	CHECK(waitForTime(device, &later) == noErr && later.mSampleTime < previous);
	CHECK(AudioDeviceStop(device, proc) == noErr);
#endif
	CHECK(AudioDeviceDestroyIOProcID(device, proc) == noErr);

	printf("%s: %d failures\n", g_failures ? "FAILED" : "PASSED", g_failures);
	return g_failures ? 1 : 0;
}
