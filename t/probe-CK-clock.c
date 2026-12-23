// cc -o probe-CK probe-CK-clock.c -framework AudioToolbox -framework CoreAudio -framework CoreFoundation
// Core Audio clock: constants and what CoreAudioClock.h's page leaves open. Exported API only.
// Ends itself after 30 seconds. NULL arguments come last, as they may crash.
#include <AudioToolbox/AudioToolbox.h>
#include <CoreAudio/HostTime.h>
#include <stdio.h>
#include <unistd.h>

#define S(expr) printf("%s -> %d\n", #expr, (int)(expr))
#define V(name) printf("%s = %u 0x%08x\n", #name, (unsigned) name, (unsigned) name)

static void listener(void *userData, CAClockMessage message, const void *param)
{
	printf("  message %.4s param %p hostTime %llu\n",
		(char[]){ message >> 24, message >> 16, message >> 8, message }, param, AudioGetCurrentHostTime());
}

static void show(CAClockRef clock, const char *when)
{
	static const CAClockTimeFormat formats[] = { kCAClockTimeFormat_HostTime, kCAClockTimeFormat_Samples,
		kCAClockTimeFormat_Beats, kCAClockTimeFormat_Seconds, kCAClockTimeFormat_SMPTESeconds,
		kCAClockTimeFormat_SMPTETime };
	printf("[%s] host now %llu\n", when, AudioGetCurrentHostTime());
	for (int i = 0; i < 6; i++)
	{
		for (int isStart = 0; isStart < 2; isStart++)
		{
			CAClockTime time = { 0 };
			OSStatus status = isStart ? CAClockGetStartTime(clock, formats[i], &time)
				: CAClockGetCurrentTime(clock, formats[i], &time);
			printf("  %s format %d: %d", isStart ? "start" : "current", i, (int) status);
			if (i == 0)
				printf(" %llu\n", time.time.hostTime);
			else if (i == 5)
				printf(" %d:%d:%d:%d.%d/%d type %u flags %u\n", time.time.smpte.mHours, time.time.smpte.mMinutes,
					time.time.smpte.mSeconds, time.time.smpte.mFrames, time.time.smpte.mSubframes,
					time.time.smpte.mSubframeDivisor, (unsigned) time.time.smpte.mType,
					(unsigned) time.time.smpte.mFlags);
			else
				printf(" %.6f\n", time.time.seconds);
		}
	}
}

static OSStatus set(CAClockRef clock, double seconds)
{
	CAClockTime time = { 0 };
	time.format = kCAClockTimeFormat_Seconds;
	time.time.seconds = seconds;
	return CAClockSetCurrentTime(clock, &time);
}

static void properties(CAClockRef clock)
{
	static const CAClockPropertyID ids[] = { kCAClockProperty_InternalTimebase, kCAClockProperty_TimebaseSource,
		kCAClockProperty_SyncMode, kCAClockProperty_SyncSource, kCAClockProperty_SMPTEFormat,
		kCAClockProperty_SMPTEOffset, kCAClockProperty_MIDIClockDestinations, kCAClockProperty_MTCDestinations,
		kCAClockProperty_MTCFreewheelTime, kCAClockProperty_TempoMap, kCAClockProperty_MeterTrack,
		kCAClockProperty_Name, 0 };
	for (int i = 0; i < 13; i++)
	{
		UInt32 size = 0;
		Boolean writable = 0;
		unsigned char data[256] = { 0 };
		OSStatus info = CAClockGetPropertyInfo(clock, ids[i], &size, &writable);
		printf("property %d: info %d size %u writable %d", i, (int) info, (unsigned) size, writable);
		size = sizeof(data);
		OSStatus status = CAClockGetProperty(clock, ids[i], &size, data);
		printf(", get %d size %u:", (int) status, (unsigned) size);
		for (UInt32 b = 0; status == 0 && b < size && b < 16; b++)
			printf(" %02x", data[b]);
		printf("\n");
	}
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	V(kCAClockProperty_InternalTimebase); V(kCAClockProperty_TimebaseSource); V(kCAClockProperty_SyncMode);
	V(kCAClockProperty_SMPTEFormat); V(kCAClockProperty_SMPTEOffset); V(kCAClockProperty_Name);
	V(kCAClockTimebase_HostTime); V(kCAClockTimebase_AudioDevice); V(kCAClockTimebase_AudioOutputUnit);
	V(kCAClockSyncMode_Internal); V(kCAClockTimeFormat_HostTime); V(kCAClockTimeFormat_Samples);
	V(kCAClockTimeFormat_Beats); V(kCAClockTimeFormat_Seconds); V(kCAClockTimeFormat_SMPTESeconds);
	V(kCAClockTimeFormat_SMPTETime); V(kCAClockMessage_Started); V(kCAClockMessage_WrongSMPTEFormat);
#ifdef __APPLE_CC__
	V(sizeof(CAClockTime));
#endif

	CAClockRef clock = NULL;
	S(CAClockNew(0, &clock));
	properties(clock);
	show(clock, "new");
	Float64 rate = -1;
	CAClockTempo tempo = -1;
	CAClockTime stamp = { 0 };
	S(CAClockGetPlayRate(clock, &rate));
	S(CAClockGetCurrentTempo(clock, &tempo, &stamp));
	printf("rate %f tempo %f stamp format %.4s %f\n", rate, tempo, (char *) &stamp.format, stamp.time.beats);

	S(CAClockAddListener(clock, listener, NULL));
	S(CAClockAddListener(clock, listener, NULL));
	S(set(clock, 10));
	S(CAClockStop(clock));
	S(CAClockStart(clock));
	S(CAClockStart(clock));
	usleep(500000);
	show(clock, "running after 0.5 s");
	S(set(clock, 20));
	S(CAClockStop(clock));
	S(CAClockStop(clock));
	usleep(200000);
	show(clock, "stopped");
	S(CAClockStart(clock));
	show(clock, "just restarted");
	S(CAClockStop(clock));
	S(set(clock, -1));
	show(clock, "set to -1");
	S(CAClockArm(clock));
	S(CAClockDisarm(clock));
	S(CAClockRemoveListener(clock, listener, NULL));
	S(CAClockArm(clock));
	S(CAClockRemoveListener(clock, listener, NULL));
	S(CAClockRemoveListener(clock, listener, NULL));

	S(CAClockSetPlayRate(clock, 2));
	S(CAClockSetPlayRate(clock, 0));
	S(CAClockSetPlayRate(clock, -1));

	// Frame rates of the SMPTE formats: the label of 3600 s.
	for (UInt32 format = 0; format < 13; format++)
	{
		SMPTETime smpte = { 0 };
		OSStatus status = CAClockSetProperty(clock, kCAClockProperty_SMPTEFormat, sizeof(format), &format);
		OSStatus converted = CAClockSecondsToSMPTETime(clock, 3600, 80, &smpte);
		printf("format %u: set %d, convert %d -> %d:%d:%d:%d.%d\n", (unsigned) format, (int) status, (int) converted,
			smpte.mHours, smpte.mMinutes, smpte.mSeconds, smpte.mFrames, smpte.mSubframes);
	}

	const UInt32 bad = 'zzzz', mclk = kCAClockSyncMode_MIDIClockTransport;
	S(CAClockSetProperty(clock, kCAClockProperty_InternalTimebase, 4, &bad));
	S(CAClockSetProperty(clock, kCAClockProperty_SyncMode, 4, &bad));
	S(CAClockSetProperty(clock, kCAClockProperty_SyncMode, 2, &mclk));
	S(CAClockSetProperty(clock, 'zzzz', 4, &bad));
	S(CAClockSetProperty(clock, kCAClockProperty_SyncMode, 4, &mclk));
	MIDIPacketList packets = { 0 };
	S(CAClockParseMIDI(clock, &packets));
	CAClockRef other = NULL;
	S(CAClockNew(1, &other));

	// Output unit timebase, unit not started: does the clock advance?
	AudioComponentDescription description = { kAudioUnitType_Output, kAudioUnitSubType_DefaultOutput,
		kAudioUnitManufacturer_Apple, 0, 0 };
	AudioComponent component = AudioComponentFindNext(NULL, &description);
	AudioUnit unit = NULL;
	CAClockRef onUnit = NULL;
	if (component && AudioComponentInstanceNew(component, &unit) == noErr && CAClockNew(0, &onUnit) == noErr)
	{
		UInt32 timebase = kCAClockTimebase_AudioOutputUnit;
		S(CAClockSetProperty(onUnit, kCAClockProperty_InternalTimebase, 4, &timebase));
		properties(onUnit);
		S(CAClockSetProperty(onUnit, kCAClockProperty_TimebaseSource, sizeof(unit), &unit));
		S(CAClockStart(onUnit));
		usleep(500000);
		show(onUnit, "output unit, not started");
		S(AudioUnitInitialize(unit));
		S(AudioOutputUnitStart(unit));
		usleep(500000);
		show(onUnit, "output unit started, silent");
		S(AudioOutputUnitStop(unit));
		S(CAClockDispose(onUnit));
	}
	else
		printf("no default output unit\n");

	// Dispose while running, then the calls that may crash.
	S(CAClockStart(clock));
	S(CAClockDispose(clock));
	S(CAClockNew(0, NULL));
	S(CAClockStart(NULL));
	S(CAClockDispose(NULL));
	return 0;
}
