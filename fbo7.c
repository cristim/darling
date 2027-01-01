// FBO-7: what an output IOProc sees when the IO buffer size changes while it runs. Public HAL API only. Plays silence.
#include <CoreAudio/CoreAudio.h>
#include <mach/mach_time.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

enum { kMax = 8192 };
struct call { uint64_t now; double sample; UInt32 frames; int valid; };
static struct call g_calls[kMax];
static volatile int g_count, g_overloads;

static OSStatus proc(AudioObjectID dev, const AudioTimeStamp* now, const AudioBufferList* in, const AudioTimeStamp* inTime,
	AudioBufferList* out, const AudioTimeStamp* outTime, void* ctx)
{
	(void) dev; (void) now; (void) in; (void) inTime; (void) ctx;
	for (UInt32 b = 0; b < out->mNumberBuffers; b++)
		memset(out->mBuffers[b].mData, 0, out->mBuffers[b].mDataByteSize);
	if (g_count < kMax && out->mNumberBuffers && out->mBuffers[0].mNumberChannels) {
		struct call* c = &g_calls[g_count];
		c->now = mach_absolute_time();
		c->sample = outTime->mSampleTime;
		c->valid = (outTime->mFlags & kAudioTimeStampSampleTimeValid) != 0;
		c->frames = out->mBuffers[0].mDataByteSize / (sizeof(float) * out->mBuffers[0].mNumberChannels);
		g_count++;
	}
	return noErr;
}

static OSStatus overload(AudioObjectID o, UInt32 n, const AudioObjectPropertyAddress* a, void* ctx)
{
	(void) o; (void) n; (void) a; (void) ctx;
	g_overloads++;
	return noErr;
}

static AudioObjectPropertyAddress address(AudioObjectPropertySelector s, AudioObjectPropertyScope scope)
{
	AudioObjectPropertyAddress a = { s, scope, 0 };
	return a;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	mach_timebase_info_data_t tb;
	mach_timebase_info(&tb);
	AudioObjectPropertyAddress da = address(kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal);
	AudioObjectID dev = kAudioObjectUnknown;
	UInt32 size = sizeof dev;
	OSStatus st = AudioObjectGetPropertyData(kAudioObjectSystemObject, &da, 0, NULL, &size, &dev);
	if (st || dev == kAudioObjectUnknown) {
		printf("device=none status=%d\n", (int) st);
		return 3;
	}
	AudioObjectPropertyAddress ra = address(kAudioDevicePropertyNominalSampleRate, kAudioObjectPropertyScopeGlobal);
	Float64 rate = 0;
	size = sizeof rate;
	AudioObjectGetPropertyData(dev, &ra, 0, NULL, &size, &rate);
	AudioObjectPropertyAddress rr = address(kAudioDevicePropertyBufferFrameSizeRange, kAudioObjectPropertyScopeGlobal);
	AudioValueRange range = { 0, 0 };
	size = sizeof range;
	AudioObjectGetPropertyData(dev, &rr, 0, NULL, &size, &range);
	AudioObjectPropertyAddress fa = address(kAudioDevicePropertyBufferFrameSize, kAudioObjectPropertyScopeGlobal);
	AudioObjectPropertyAddress oa = address(kAudioDeviceProcessorOverload, kAudioObjectPropertyScopeGlobal);
	UInt32 original = 0;
	size = sizeof original;
	AudioObjectGetPropertyData(dev, &fa, 0, NULL, &size, &original);
	printf("device=present rate=%.0f range=%.0f-%.0f default_frames=%u\n", rate, range.mMinimum, range.mMaximum, original);
	AudioDeviceIOProcID id = NULL;
	AudioObjectAddPropertyListener(dev, &oa, overload, NULL);
	st = AudioDeviceCreateIOProcID(dev, proc, NULL, &id);
	if (!st)
		st = AudioDeviceStart(dev, id);
	if (st) {
		printf("start status=%d\n", (int) st);
		return 4;
	}
	// Two slow rounds, then twenty changes 30 ms apart and back.
	const UInt32 slow[] = { 1024, 256, 1024, 256, 1024, 512, 128, 1024 };
	const int nslow = sizeof slow / sizeof slow[0], steps = nslow + 40 + 2;
	for (int i = 0; i < steps; i++) {
		int quick = i >= nslow && i < nslow + 40;
		UInt32 want = i < nslow ? slow[i] : quick ? ((i - nslow) % 2 ? 256 : 1024) : i == nslow + 40 ? 256 : 1024;
		int first = g_count, over = g_overloads;
		UInt32 got = 0;
		st = AudioObjectSetPropertyData(dev, &fa, 0, NULL, sizeof want, &want);
		usleep(quick ? 30000 : 1500000);
		size = sizeof got;
		AudioObjectGetPropertyData(dev, &fa, 0, NULL, &size, &got);
		// Each call is compared with the one before it, the first of the step with the last of the step before.
		int last = g_count, jumps = 0, late = 0, invalid = 0, other = 0;
		double jump_frames = 0, worst_ms = 0;
		for (int k = first; k < last; k++) {
			if (g_calls[k].frames != got) other++;
			if (!g_calls[k].valid) invalid++;
			if (k == 0) continue;
			double delta = g_calls[k].sample - g_calls[k - 1].sample - g_calls[k - 1].frames;
			if (delta > 0.5 || delta < -0.5) {
				jumps++;
				jump_frames += delta;
				printf("step=%d call=%d sample_jump=%.0f frames_before=%u frames=%u\n", i, k - first, delta,
					g_calls[k - 1].frames, g_calls[k].frames);
			}
			double ms = (double) (g_calls[k].now - g_calls[k - 1].now) * tb.numer / tb.denom / 1e6;
			double period = 1000.0 * g_calls[k - 1].frames / rate;
			if (ms > worst_ms) worst_ms = ms;
			if (ms > 1.5 * period + 2) late++;
		}
		printf("step=%d want=%u got=%u status=%d calls=%d other_size=%d sample_jumps=%d jump_frames=%.0f late=%d worst_ms=%.1f invalid=%d overloads=%d\n",
			i, want, got, (int) st, last - first, other, jumps, jump_frames, late, worst_ms, invalid, g_overloads - over);
	}
	AudioDeviceStop(dev, id);
	AudioDeviceDestroyIOProcID(dev, id);
	AudioObjectSetPropertyData(dev, &fa, 0, NULL, sizeof original, &original);
	printf("total_calls=%d overloads=%d\n", g_count, g_overloads);
	return 0;
}
