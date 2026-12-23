// cc -o probe-CK2 probe-CK2-smptetime.c -framework AudioToolbox -framework CoreFoundation
// Core Audio clock: what a read in kCAClockTimeFormat_SMPTETime wants preset, the text of the
// initial name, samples at play rate 2 and a second start of a running clock. Exported API only. Ends itself after 30 seconds.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static void listener(void *userData, CAClockMessage message, const void *param)
{
	(void) userData;
	(void) param;
	printf("  message 0x%x\n", (unsigned) message);
}

// One field of the caller's CAClockTime differs from zero in each row but the first and the last.
static void readSMPTE(CAClockRef clock, const char *preset, UInt32 format, SInt16 divisor, UInt32 type, UInt32 flags)
{
	for (int isStart = 0; isStart < 2; isStart++)
	{
		CAClockTime time;
		memset(&time, 0, sizeof(time));
		time.format = format;
		time.time.smpte.mSubframeDivisor = divisor;
		time.time.smpte.mType = type;
		time.time.smpte.mFlags = flags;
		OSStatus status = isStart ? CAClockGetStartTime(clock, kCAClockTimeFormat_SMPTETime, &time)
			: CAClockGetCurrentTime(clock, kCAClockTimeFormat_SMPTETime, &time);
		printf("preset %s, %s: %d, format 0x%x, %d:%d:%d:%d.%d/%d type %u flags %u\n", preset,
			isStart ? "start" : "current", (int) status, (unsigned) time.format, time.time.smpte.mHours,
			time.time.smpte.mMinutes, time.time.smpte.mSeconds, time.time.smpte.mFrames,
			time.time.smpte.mSubframes, time.time.smpte.mSubframeDivisor, (unsigned) time.time.smpte.mType,
			(unsigned) time.time.smpte.mFlags);
	}
}

static void readAll(CAClockRef clock, const char *when)
{
	CAClockTime time;
	memset(&time, 0, sizeof(time));
	// The control: the same clock answers another format.
	OSStatus status = CAClockGetCurrentTime(clock, kCAClockTimeFormat_Seconds, &time);
	printf("[%s] seconds: %d %f\n", when, (int) status, time.time.seconds);
	readSMPTE(clock, "nothing", 0, 0, 0, 0);
	readSMPTE(clock, "format smpt", kCAClockTimeFormat_SMPTETime, 0, 0, 0);
	readSMPTE(clock, "divisor 80", 0, 80, 0, 0);
	readSMPTE(clock, "divisor 1", 0, 1, 0, 0);
	readSMPTE(clock, "type 3", 0, 0, 3, 0);
	readSMPTE(clock, "flags 1", 0, 0, 0, 1);
	readSMPTE(clock, "all four", kCAClockTimeFormat_SMPTETime, 80, 3, 1);
}

// Seconds, samples and host time, current and at the start.
static void showStart(CAClockRef clock, const char *when)
{
	static const UInt32 formats[] = { kCAClockTimeFormat_Seconds, kCAClockTimeFormat_Samples,
		kCAClockTimeFormat_HostTime };
	for (int i = 0; i < 3; i++)
	{
		CAClockTime now, begin;
		memset(&now, 0, sizeof(now));
		memset(&begin, 0, sizeof(begin));
		OSStatus current = CAClockGetCurrentTime(clock, formats[i], &now);
		OSStatus start = CAClockGetStartTime(clock, formats[i], &begin);
		if (formats[i] == kCAClockTimeFormat_HostTime)
			printf("[%s] host: current %d %llu, start %d %llu\n", when, (int) current, now.time.hostTime,
				(int) start, begin.time.hostTime);
		else
			printf("[%s] %s: current %d %f, start %d %f\n", when, i ? "samples" : "seconds", (int) current,
				now.time.seconds, (int) start, begin.time.seconds);
	}
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	CAClockRef clock = NULL;
	printf("new: %d\n", (int) CAClockNew(0, &clock));

	CFStringRef name = NULL;
	UInt32 size = sizeof(name);
	OSStatus status = CAClockGetProperty(clock, kCAClockProperty_Name, &size, &name);
	printf("name: %d\n", (int) status);
	if (status == noErr && name)
		CFShow(name);

	CAClockTime time;
	memset(&time, 0, sizeof(time));
	time.format = kCAClockTimeFormat_Seconds;
	time.time.seconds = 3661.5;
	printf("set: %d\n", (int) CAClockSetCurrentTime(clock, &time));
	readAll(clock, "stopped");
	printf("start: %d\n", (int) CAClockStart(clock));
	usleep(200000);
	readAll(clock, "running");
	// A second start, 0.3 s after the first one, with nothing else changed.
	printf("stop: %d\n", (int) CAClockStop(clock));
	printf("add listener: %d\n", (int) CAClockAddListener(clock, listener, NULL));
	showStart(clock, "stopped before");
	printf("start: %d\n", (int) CAClockStart(clock));
	usleep(300000);
	showStart(clock, "0.3 s after the start");
	printf("second start: %d\n", (int) CAClockStart(clock));
	showStart(clock, "after the second start");

	// Samples at play rate 2, on the host timebase.
	printf("stop: %d\n", (int) CAClockStop(clock));
	printf("play rate 2: %d\n", (int) CAClockSetPlayRate(clock, 2));
	showStart(clock, "stopped, rate 2");
	printf("start: %d\n", (int) CAClockStart(clock));
	usleep(300000);
	showStart(clock, "0.3 s at rate 2");

	printf("dispose: %d\n", (int) CAClockDispose(clock));
	return 0;
}
