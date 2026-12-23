#ifndef _CORE_AUDIO_CLOCK_H
#define _CORE_AUDIO_CLOCK_H

// Clocks for audio and MIDI synchronization, and conversion between their time units.
// https://developer.apple.com/documentation/audiotoolbox
// Constants and semantics: Apple's "CoreAudioClock.h" reference page, archived at
// https://web.archive.org/web/20090308105345/http://developer.apple.com/DOCUMENTATION/MusicAudio/Reference/CAAudioTooboxRef/CoreAudioClock/CompositePage.html

#include <CoreFoundation/CoreFoundation.h>
#include <CoreAudio/CoreAudioTypes.h>
#include <CoreMIDI/MIDIServices.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct OpaqueCAClock *CAClockRef;

typedef Float64 CAClockBeats;
typedef Float64 CAClockTempo;
typedef Float64 CAClockSamples;
typedef Float64 CAClockSeconds;
typedef SMPTETimeType CAClockSMPTEFormat;

typedef CF_ENUM(UInt32, CAClockPropertyID) {
	kCAClockProperty_InternalTimebase = 'intb',
	kCAClockProperty_TimebaseSource = 'itbs',
	kCAClockProperty_SyncMode = 'synm',
	kCAClockProperty_SyncSource = 'syns',
	kCAClockProperty_SMPTEFormat = 'smpf',
	kCAClockProperty_SMPTEOffset = 'smpo',
	kCAClockProperty_MIDIClockDestinations = 'mbcd',
	kCAClockProperty_MTCDestinations = 'mtcd',
	kCAClockProperty_MTCFreewheelTime = 'mtfw',
	kCAClockProperty_TempoMap = 'tmpo',
	kCAClockProperty_MeterTrack = 'metr',
	kCAClockProperty_Name = 'name'
};

typedef CF_ENUM(UInt32, CAClockTimebase) {
	kCAClockTimebase_HostTime = 'host',
	kCAClockTimebase_AudioDevice = 'audi',
	kCAClockTimebase_AudioOutputUnit = 'auou'
};

typedef CF_ENUM(UInt32, CAClockSyncMode) {
	kCAClockSyncMode_Internal = 'intr',
	kCAClockSyncMode_MIDIClockTransport = 'mclk',
	kCAClockSyncMode_MTCTransport = 'mmtc'
};

typedef CF_ENUM(UInt32, CAClockTimeFormat) {
	kCAClockTimeFormat_HostTime = 'host',
	kCAClockTimeFormat_Samples = 'samp',
	kCAClockTimeFormat_Beats = 'beat',
	kCAClockTimeFormat_Seconds = 'secs',
	kCAClockTimeFormat_SMPTESeconds = 'smps',
	kCAClockTimeFormat_SMPTETime = 'smpt'
};

typedef CF_ENUM(UInt32, CAClockMessage) {
	kCAClockMessage_StartTimeSet = 'stim',
	kCAClockMessage_Started = 'strt',
	kCAClockMessage_Stopped = 'stop',
	kCAClockMessage_Armed = 'armd',
	kCAClockMessage_Disarmed = 'darm',
	kCAClockMessage_PropertyChanged = 'pchg',
	kCAClockMessage_WrongSMPTEFormat = '?smp'
};

typedef struct CAClockTime
{
	CAClockTimeFormat format;
	UInt32 reserved;
	union
	{
		UInt64 hostTime;
		CAClockSamples samples;
		CAClockBeats beats;
		CAClockSeconds seconds;
		SMPTETime smpte;
	} time;
} CAClockTime;

// May be called on a thread of the clock's choosing; no message has a parameter.
typedef void (*CAClockListenerProc)(void *userData, CAClockMessage message, const void *param);

extern OSStatus CAClockNew(UInt32 inReservedFlags, CAClockRef *outCAClock);
extern OSStatus CAClockDispose(CAClockRef inCAClock);

extern OSStatus CAClockGetPropertyInfo(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32 *outSize,
	Boolean *outWritable);
extern OSStatus CAClockGetProperty(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32 *ioPropertyDataSize,
	void *outPropertyData);
extern OSStatus CAClockSetProperty(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32 inPropertyDataSize,
	const void *inPropertyData);

extern OSStatus CAClockStart(CAClockRef inCAClock);
extern OSStatus CAClockStop(CAClockRef inCAClock);
extern OSStatus CAClockSetCurrentTime(CAClockRef inCAClock, const CAClockTime *inTime);
extern OSStatus CAClockGetCurrentTime(CAClockRef inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime *outTime);
extern OSStatus CAClockGetStartTime(CAClockRef inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime *outTime);

extern OSStatus CAClockAddListener(CAClockRef inCAClock, CAClockListenerProc inListenerProc, void *inUserData);
extern OSStatus CAClockRemoveListener(CAClockRef inCAClock, CAClockListenerProc inListenerProc, void *inUserData);
extern OSStatus CAClockArm(CAClockRef inCAClock);
extern OSStatus CAClockDisarm(CAClockRef inCAClock);
extern OSStatus CAClockParseMIDI(CAClockRef inCAClock, const MIDIPacketList *inMIDIPacketList);

extern OSStatus CAClockSetPlayRate(CAClockRef inCAClock, Float64 inPlayRate);
extern OSStatus CAClockGetPlayRate(CAClockRef inCAClock, Float64 *outPlayRate);
extern OSStatus CAClockGetCurrentTempo(CAClockRef inCAClock, CAClockTempo *outTempo, CAClockTime *outTimestamp);

extern OSStatus CAClockSecondsToSMPTETime(CAClockRef inCAClock, CAClockSeconds inSeconds, UInt16 inSubframeDivisor,
	SMPTETime *outSMPTETime);
extern OSStatus CAClockSMPTETimeToSeconds(CAClockRef inCAClock, const SMPTETime *inSMPTETime,
	CAClockSeconds *outSeconds);

#ifdef __cplusplus
}
#endif

#endif
