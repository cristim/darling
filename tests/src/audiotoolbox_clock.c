// CFLAGS: -DDARLING=1 -framework AudioToolbox -framework CoreAudio -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// Core Audio clocks (CoreAudioClock.h). What runs without DARLING is what Apple's reference page
// "CoreAudioClock.h" says: the default tempo is 120 bpm, a new time is taken only when stopped, the
// start time is where playback will start or has started, the SMPTE offset applies to SMPTE times,
// and listeners learn of changes, possibly on another thread. Drop-frame labels are those of
// SMPTE ST 12-1. What the page leaves open (error codes, frame rates, sample times, initial values)
// is what a hosted Mac with macOS 26.7.3 answered. The rows under DARLING pin what was not measured
// or what Darling does differently. No audio device is needed.
#include <AudioToolbox/AudioToolbox.h>
#include <CoreAudio/HostTime.h>
#include <math.h>
#include <stdatomic.h>
#include <stdio.h>
#include <unistd.h>

static int g_failures;
#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static atomic_int g_started, g_stopped, g_timeSet, g_armed, g_disarmed;

static void listener(void *userData, CAClockMessage message, const void *param)
{
	(void) param;
	CHECK(userData == &g_started);
	if (message == kCAClockMessage_Started)
		g_started++;
	else if (message == kCAClockMessage_Stopped)
		g_stopped++;
	else if (message == kCAClockMessage_StartTimeSet)
		g_timeSet++;
	else if (message == kCAClockMessage_Armed)
		g_armed++;
	else if (message == kCAClockMessage_Disarmed)
		g_disarmed++;
}

static int arrives(atomic_int *count)
{
	for (int i = 0; i < 200 && !*count; i++)
		usleep(10000);
	return *count > 0;
}

static OSStatus setSeconds(CAClockRef clock, double seconds)
{
	CAClockTime time = { 0 };
	time.format = kCAClockTimeFormat_Seconds;
	time.time.seconds = seconds;
	return CAClockSetCurrentTime(clock, &time);
}

static double current(CAClockRef clock, CAClockTimeFormat format)
{
	CAClockTime time = { 0 };
	CHECK(CAClockGetCurrentTime(clock, format, &time) == noErr);
	return time.time.seconds;
}

static double start(CAClockRef clock, CAClockTimeFormat format)
{
	CAClockTime time = { 0 };
	CHECK(CAClockGetStartTime(clock, format, &time) == noErr);
	return time.time.seconds;
}

static OSStatus set32(CAClockRef clock, CAClockPropertyID property, UInt32 value)
{
	return CAClockSetProperty(clock, property, sizeof(value), &value);
}

static void checkRunning(CAClockRef clock)
{
	CHECK(setSeconds(clock, 10) == noErr);
	CHECK(fabs(start(clock, kCAClockTimeFormat_Seconds) - 10) < 1e-6);
	CHECK(fabs(start(clock, kCAClockTimeFormat_Beats) - 20) < 1e-6);
	CHECK(CAClockStart(clock) == noErr);
	usleep(200000);
	const double later = current(clock, kCAClockTimeFormat_Seconds);
	CHECK(later > 10.1 && later < 20);
	CHECK(fabs(start(clock, kCAClockTimeFormat_Seconds) - 10) < 0.05);
	CHECK(setSeconds(clock, 0) == -66805);
	CHECK(CAClockStop(clock) == noErr);
}

static void checkSMPTE(CAClockRef clock)
{
	SMPTETime smpte;
	double seconds = 0;
	const CAClockSeconds none = 0;

	CHECK(CAClockSetProperty(clock, kCAClockProperty_SMPTEOffset, sizeof(none), &none) == noErr);
	CHECK(set32(clock, kCAClockProperty_SMPTEFormat, kSMPTETimeType30) == noErr);
	CHECK(CAClockSecondsToSMPTETime(clock, 3661.5, 80, &smpte) == noErr);
	CHECK(smpte.mHours == 1 && smpte.mMinutes == 1 && smpte.mSeconds == 1 && smpte.mFrames == 15);
	CHECK(smpte.mSubframeDivisor == 80 && smpte.mType == kSMPTETimeType30);
	CHECK(CAClockSMPTETimeToSeconds(clock, &smpte, &seconds) == noErr && fabs(seconds - 3661.5) < 1e-6);

	// Every format counts its whole nominal rate: 29.97 is not slower than 30.
	CHECK(set32(clock, kCAClockProperty_SMPTEFormat, kSMPTETimeType2997) == noErr);
	CHECK(CAClockSecondsToSMPTETime(clock, 3600, 80, &smpte) == noErr);
	CHECK(smpte.mHours == 1 && smpte.mMinutes == 0 && smpte.mSeconds == 0 && smpte.mFrames == 0);
	CHECK(set32(clock, kCAClockProperty_SMPTEFormat, kSMPTETimeType2997Drop) == noErr);
	CHECK(CAClockSecondsToSMPTETime(clock, 1800.5 / 30, 80, &smpte) == noErr);
	CHECK(smpte.mMinutes == 1 && smpte.mSeconds == 0 && smpte.mFrames == 2);
	CHECK(CAClockSecondsToSMPTETime(clock, 3600, 80, &smpte) == noErr);
	CHECK(smpte.mHours == 1 && smpte.mMinutes == 0 && smpte.mSeconds == 3 && smpte.mFrames == 18);
	smpte.mSubframes = 0;
	CHECK(CAClockSMPTETimeToSeconds(clock, &smpte, &seconds) == noErr && fabs(seconds - 3600) < 1e-6);
	CHECK(set32(clock, kCAClockProperty_SMPTEFormat, 8) == -66809);

	const CAClockSeconds offset = 3600;
	CHECK(set32(clock, kCAClockProperty_SMPTEFormat, kSMPTETimeType30) == noErr);
	CHECK(CAClockSetProperty(clock, kCAClockProperty_SMPTEOffset, sizeof(offset), &offset) == noErr);
	CHECK(setSeconds(clock, 2) == noErr);
	CHECK(fabs(start(clock, kCAClockTimeFormat_SMPTESeconds) - 3602) < 1e-6);
#ifdef DARLING
	// macOS answered -66814 to this call with a time of zeroes; what it wants is not known.
	CAClockTime time = { 0 };
	CHECK(CAClockGetStartTime(clock, kCAClockTimeFormat_SMPTETime, &time) == noErr);
	CHECK(time.time.smpte.mHours == 1 && time.time.smpte.mSeconds == 2);
#endif
}

// A clock on the default output unit, as a player sets one up. Skipped where there is no unit.
static void checkOutputUnit(void)
{
	AudioComponentDescription description = { kAudioUnitType_Output, kAudioUnitSubType_DefaultOutput,
		kAudioUnitManufacturer_Apple, 0, 0 };
	AudioComponent component = AudioComponentFindNext(NULL, &description);
	AudioUnit unit = NULL;
	if (!component || AudioComponentInstanceNew(component, &unit) != noErr)
	{
		printf("no default output unit: output unit timebase not checked\n");
		return;
	}

	CAClockRef clock = NULL;
	CHECK(CAClockNew(0, &clock) == noErr);
	CHECK(set32(clock, kCAClockProperty_InternalTimebase, kCAClockTimebase_AudioOutputUnit) == noErr);
	CHECK(CAClockSetProperty(clock, kCAClockProperty_TimebaseSource, sizeof(unit), &unit) == noErr);
	CHECK(set32(clock, kCAClockProperty_SyncMode, kCAClockSyncMode_Internal) == noErr);

	UInt32 size = sizeof(AudioUnit);
	AudioUnit source = NULL;
	CHECK(CAClockGetProperty(clock, kCAClockProperty_TimebaseSource, &size, &source) == noErr);
	CHECK(source == unit && size == sizeof(AudioUnit));
	// The unit is not started: the clock advances all the same.
	checkRunning(clock);
	CHECK(CAClockDispose(clock) == noErr);
	AudioComponentInstanceDispose(unit);
}

// A clock of its own, so that the initial values are seen.
static void checkNewClock(void)
{
	CAClockRef clock = NULL;
	CAClockTime time = { 0 };
	CHECK(CAClockNew(1, &clock) == noErr && clock); // reserved flags are accepted
	if (!clock)
		return;

	CFStringRef name = NULL;
	UInt32 size = sizeof(name), format = 0;
	CHECK(CAClockGetProperty(clock, kCAClockProperty_Name, &size, &name) == noErr && name);
	size = sizeof(format);
	CHECK(CAClockGetProperty(clock, kCAClockProperty_SMPTEFormat, &size, &format) == noErr
		&& format == kSMPTETimeType30);
	CHECK(CAClockGetPropertyInfo(clock, kCAClockProperty_TimebaseSource, &size, NULL) == -66810);
	CHECK(CAClockGetPropertyInfo(clock, kCAClockProperty_SyncSource, &size, NULL) == -66813);
	CHECK(set32(clock, 'zzzz', 0) == -66816);
	CHECK(set32(clock, kCAClockProperty_InternalTimebase, 'zzzz') == -66811);
	CHECK(set32(clock, kCAClockProperty_SyncMode, 'zzzz') == -66813);
	CHECK(CAClockSetPlayRate(clock, 0) == -66806 && CAClockSetPlayRate(clock, -1) == -66806);
	CHECK(CAClockRemoveListener(clock, listener, &g_started) == -1);

	// A listener added twice is called twice.
	CHECK(CAClockAddListener(clock, listener, &g_started) == noErr);
	CHECK(CAClockAddListener(clock, listener, &g_started) == noErr);
	const int armed = g_armed, disarmed = g_disarmed;
	CHECK(CAClockArm(clock) == noErr && CAClockDisarm(clock) == noErr);
	usleep(100000);
	CHECK(g_armed == armed + 2 && g_disarmed == disarmed + 2);

	// Samples are the position times the sample rate, also while stopped: nanoseconds here.
	CHECK(setSeconds(clock, 10) == noErr);
	CHECK(CAClockGetStartTime(clock, kCAClockTimeFormat_Samples, &time) == noErr
		&& fabs(time.time.samples - 1e10) < 1);
	CHECK(setSeconds(clock, -1) == noErr);
	CHECK(CAClockGetCurrentTime(clock, kCAClockTimeFormat_Samples, &time) == noErr
		&& fabs(time.time.samples + 1e9) < 1);

	// A stopped clock has one host time, that of its position.
	CHECK(CAClockStart(clock) == noErr && CAClockStop(clock) == noErr);
	CHECK(CAClockGetCurrentTime(clock, kCAClockTimeFormat_HostTime, &time) == noErr);
	const UInt64 hostTime = time.time.hostTime;
	usleep(50000);
	CHECK(CAClockGetStartTime(clock, kCAClockTimeFormat_HostTime, &time) == noErr
		&& time.time.hostTime == hostTime);

	// Starting a running clock starts it again, from where it started the first time.
	CHECK(setSeconds(clock, 10) == noErr);
	const int started = g_started;
	CHECK(CAClockStart(clock) == noErr);
	usleep(500000);
	CHECK(CAClockStart(clock) == noErr);
	const double restarted = current(clock, kCAClockTimeFormat_Seconds);
	CHECK(restarted >= 10 && restarted < 10.3);
	CHECK(fabs(start(clock, kCAClockTimeFormat_Seconds) - 10) < 1e-6);
	usleep(100000);
	CHECK(g_started == started + 4); // two calls, two listeners
	CHECK(CAClockStop(clock) == noErr);

	CHECK(CAClockNew(0, NULL) == -50);
	CHECK(CAClockStart(NULL) == -50);
	CHECK(CAClockDispose(NULL) == -50);
	CHECK(CAClockDispose(clock) == noErr);
}

#ifdef DARLING
static void checkDarling(CAClockRef clock)
{
	CAClockTime time = { 0 };
	Float64 rate = 0;

	// A stopped clock keeps its position and starts there.
	CHECK(setSeconds(clock, 5) == noErr && CAClockStart(clock) == noErr);
	CHECK(CAClockStart(clock) == noErr);
	CHECK(CAClockGetCurrentTime(clock, kCAClockTimeFormat_HostTime, &time) == noErr);
	CHECK(time.time.hostTime <= AudioGetCurrentHostTime());
	usleep(100000);
	CHECK(CAClockStop(clock) == noErr && CAClockStop(clock) == noErr);
	const double stopped = current(clock, kCAClockTimeFormat_Seconds);
	usleep(50000);
	CHECK(stopped > 5.05 && current(clock, kCAClockTimeFormat_Seconds) == stopped);
	CHECK(start(clock, kCAClockTimeFormat_Seconds) == stopped);
	CHECK(CAClockSetPlayRate(clock, 0) != noErr);
	CHECK(CAClockGetPlayRate(clock, &rate) == noErr && rate == 2.0);

	CHECK(set32(clock, kCAClockProperty_SyncMode, kCAClockSyncMode_MTCTransport) == kAudio_UnimplementedError);
	CHECK(set32(clock, kCAClockProperty_SyncMode, kCAClockSyncMode_MIDIClockTransport) == kAudio_UnimplementedError);
	CHECK(set32(clock, kCAClockProperty_MTCDestinations, 0) == kAudio_UnimplementedError);
	UInt8 small = 0;
	CHECK(CAClockSetProperty(clock, kCAClockProperty_SyncMode, 1, &small) == kAudio_ParamError);
	MIDIPacketList packets = { 0 };
	CHECK(CAClockParseMIDI(clock, &packets) == kAudio_UnimplementedError);

	CHECK(CAClockGetCurrentTime(clock, kCAClockTimeFormat_Seconds, NULL) == kAudio_ParamError);
	CHECK(CAClockSetCurrentTime(clock, NULL) == kAudio_ParamError);
}
#endif

int main(void)
{
	CAClockRef clock = NULL;
	CHECK(CAClockNew(0, &clock) == noErr && clock);
	if (!clock)
		return 1;

	CHECK(set32(clock, kCAClockProperty_InternalTimebase, kCAClockTimebase_HostTime) == noErr);
	CHECK(set32(clock, kCAClockProperty_SyncMode, kCAClockSyncMode_Internal) == noErr);
	CHECK(CAClockAddListener(clock, listener, &g_started) == noErr);

	CAClockTempo tempo = 0;
	CHECK(CAClockGetCurrentTempo(clock, &tempo, NULL) == noErr && tempo == 120);

	checkRunning(clock);
	CHECK(arrives(&g_timeSet) && arrives(&g_started) && arrives(&g_stopped));
	// Arming succeeds although nothing external can start this clock.
	CHECK(CAClockArm(clock) == noErr && arrives(&g_armed));
	CHECK(CAClockDisarm(clock) == noErr && arrives(&g_disarmed));
	CHECK(CAClockRemoveListener(clock, listener, &g_started) == noErr);
	const int started = g_started;
	CHECK(CAClockStart(clock) == noErr);
	usleep(100000);
	CHECK(g_started == started);
	CHECK(CAClockStop(clock) == noErr);

	// At twice the rate the timeline moves twice as far.
	Float64 rate = 0;
	CHECK(CAClockSetPlayRate(clock, 2.0) == noErr);
	CHECK(CAClockGetPlayRate(clock, &rate) == noErr && rate == 2.0);
	CHECK(setSeconds(clock, 0) == noErr && CAClockStart(clock) == noErr);
	usleep(200000);
	CHECK(current(clock, kCAClockTimeFormat_Seconds) > 0.3);
	CHECK(CAClockStop(clock) == noErr);

	CFStringRef name = CFSTR("clock"), got = NULL;
	UInt32 size = sizeof(got);
	CHECK(CAClockSetProperty(clock, kCAClockProperty_Name, sizeof(name), &name) == noErr);
	CHECK(CAClockGetProperty(clock, kCAClockProperty_Name, &size, &got) == noErr && got && CFEqual(got, name));

	checkSMPTE(clock);
#ifdef DARLING
	checkDarling(clock);
#endif
	CHECK(CAClockStart(clock) == noErr);
	CHECK(CAClockDispose(clock) == noErr);
	checkOutputUnit();
	checkNewClock();

	printf("%s: %d failures\n", g_failures ? "FAILED" : "PASSED", g_failures);
	return g_failures ? 1 : 0;
}
