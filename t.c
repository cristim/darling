// latprobe: default output device, one click per second at several buffer sizes.
// Prints when a click was written (wall clock) and how far ahead the device says it will be heard.
#include <CoreAudio/CoreAudio.h>
#include <stdio.h>
#include <string.h>
#include <sys/time.h>
#include <unistd.h>

static double rate;
static UInt32 channels;
static struct { double wall, ahead; } clicks[16];
static volatile int nclicks;
static UInt64 frames, next;
static UInt32 calls, minFrames, maxFrames;
static double aheadSum, lastCall, maxGap;

static double wall(void) { struct timeval t; gettimeofday(&t, NULL); return t.tv_sec + t.tv_usec / 1e6; }

static OSStatus io(AudioObjectID d, const AudioTimeStamp* now, const AudioBufferList* in, const AudioTimeStamp* inTime,
	AudioBufferList* out, const AudioTimeStamp* outTime, void* ctx)
{
	double w = wall();
	double ahead = ((double) AudioConvertHostTimeToNanos(outTime->mHostTime) - (double) AudioConvertHostTimeToNanos(AudioGetCurrentHostTime())) / 1e6;
	UInt32 n = out->mBuffers[0].mDataByteSize / (4 * out->mBuffers[0].mNumberChannels);
	for (UInt32 b = 0; b < out->mNumberBuffers; b++) memset(out->mBuffers[b].mData, 0, out->mBuffers[b].mDataByteSize);
	if (frames >= next && nclicks < 16)
	{
		float* p = out->mBuffers[0].mData;
		for (UInt32 i = 0; i < (n < 48 ? n : 48) * out->mBuffers[0].mNumberChannels; i++) p[i] = 0.5f;
		clicks[nclicks].wall = w; clicks[nclicks].ahead = ahead; nclicks++;
		next += (UInt64) rate;
	}
	if (calls && w - lastCall > maxGap) maxGap = w - lastCall;
	lastCall = w; aheadSum += ahead; calls++; frames += n;
	if (n < minFrames) minFrames = n;
	if (n > maxFrames) maxFrames = n;
	return 0;
}

static UInt32 get(AudioObjectID d, UInt32 sel, UInt32 scope)
{
	AudioObjectPropertyAddress a = { sel, scope, 0 }; UInt32 v = 0, s = 4;
	OSStatus e = AudioObjectGetPropertyData(d, &a, 0, NULL, &s, &v);
	return e ? 0xffffffff : v;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	AudioObjectID d = get(kAudioObjectSystemObject, kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal);
	if (d == 0 || d == 0xffffffff) { printf("no output device\n"); return 2; }
	const UInt32 O = kAudioObjectPropertyScopeOutput;
	AudioStreamBasicDescription f = {0}; UInt32 s = sizeof f; AudioObjectPropertyAddress a = { kAudioDevicePropertyStreamFormat, O, 0 };
	if (AudioObjectGetPropertyData(d, &a, 0, NULL, &s, &f)) { printf("no format\n"); return 2; }
	rate = f.mSampleRate; channels = f.mChannelsPerFrame;
	AudioValueRange r = {0}; s = sizeof r; a.mSelector = kAudioDevicePropertyBufferFrameSizeRange; AudioObjectGetPropertyData(d, &a, 0, NULL, &s, &r);
	printf("DEVICE rate %.0f channels %u buffer %u range %.0f-%.0f latency %u safety %u\n", rate, channels,
		get(d, kAudioDevicePropertyBufferFrameSize, O), r.mMinimum, r.mMaximum, get(d, kAudioDevicePropertyLatency, O), get(d, kAudioDevicePropertySafetyOffset, O));
	const UInt32 sizes[] = { 0, 1024, 512, 256, 128, 64 };
	for (int k = 0; k < 6; k++)
	{
		OSStatus e = 0; UInt32 want = sizes[k]; a.mSelector = kAudioDevicePropertyBufferFrameSize;
		if (want) e = AudioObjectSetPropertyData(d, &a, 0, NULL, 4, &want);
		nclicks = 0; frames = calls = maxFrames = 0; minFrames = 0xffffffff; aheadSum = maxGap = 0; next = (UInt64) rate / 2;
		AudioDeviceIOProcID id = NULL; OSStatus c = AudioDeviceCreateIOProcID(d, io, NULL, &id), st = c ? c : AudioDeviceStart(d, id);
		double t = wall(); usleep(5000000); UInt32 lat = get(d, kAudioDevicePropertyLatency, O); double ran = wall() - t;
		AudioDeviceStop(d, id); AudioDeviceDestroyIOProcID(d, id);
		printf("SIZE %u set %d start %d now %u calls %u frames %u-%u ahead %.1f ms latency %u longest wait %.1f ms played %.2f of %.2f s\n",
			want, (int) e, (int) st, get(d, kAudioDevicePropertyBufferFrameSize, O), calls, minFrames, maxFrames, calls ? aheadSum / calls : 0, lat, maxGap * 1e3, frames / rate, ran);
		for (int i = 0; i < nclicks; i++) printf("CLICK %u %.6f %.1f\n", want, clicks[i].wall, clicks[i].ahead);
		usleep(500000);
	}
	return 0;
}
