/*
This file is part of Darling.

Copyright (C) 2026 Lubos Dolezel

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// Clocks (CoreAudioClock.h) with internal synchronization.
//
// A clock is a position on a timeline, in seconds, that advances with the host clock while the
// clock runs. An output unit clock does so although the unit is not started. GUESS: the same holds
// for the audio device timebase. The clock does not follow a device's sample clock, the device only
// gives the sample rate for kCAClockTimeFormat_Samples.
//
// "Measured" in a QUIRK comment means: public calls on a hosted Mac with macOS 26.7.3, the default
// output device of a virtual machine where a device is involved. tests/src/audiotoolbox_clock.c
// checks the measured answers.

#include <AudioToolbox/CoreAudioClock.h>
#include <AudioToolbox/AudioUnit.h>
#include <CoreAudio/AudioHardware.h>
#include <CoreAudio/HostTime.h>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <mutex>
#include <new>
#include <utility>
#include <vector>

struct OpaqueCAClock
{
	std::mutex lock;

	// QUIRK: the initial values are macOS's (measured; audiotoolbox_clock.c): host time, position 0,
	// play rate 1, SMPTE format 30 fps, offset 0, and a name that is not NULL.
	UInt32 timebase = kCAClockTimebase_HostTime;
	AudioDeviceID device = kAudioObjectUnknown;
	AudioUnit unit = nullptr;
	CFStringRef name = CFSTR(""); // GUESS: the text of the initial name

	bool running = false;
	CAClockSeconds position = 0;      // where a stopped clock is
	CAClockSeconds startPosition = 0; // where the running clock started
	// The position anchorPosition belongs to the host time anchorHostTime.
	CAClockSeconds anchorPosition = 0;
	// QUIRK: before its first start, macOS gives a clock a host time with the top bit set, near the
	// time of its creation (measured; no test row, what it means is unknown).
	UInt64 anchorHostTime = AudioGetCurrentHostTime() | (UInt64(1) << 63);
	UInt64 startHostTime = 0;
	Float64 rate = 1.0;

	CAClockSMPTEFormat smpteFormat = kSMPTETimeType30;
	CAClockSeconds smpteOffset = 0;

	std::vector<std::pair<CAClockListenerProc, void*>> listeners;

	// The position at a host time. The lock is held.
	CAClockSeconds positionAt(UInt64 hostTime) const
	{
		if (!running)
			return position;
		return anchorPosition + AudioConvertHostTimeToNanos(hostTime - anchorHostTime) / 1e9 * rate;
	}

	// The host time of a position. The lock is held.
	UInt64 hostTimeAt(CAClockSeconds seconds) const
	{
		// The limit keeps the conversion to an integer defined.
		const Float64 nanos = std::fmax(-1e18, std::fmin(1e18, (seconds - anchorPosition) / rate * 1e9));
		const UInt64 ticks = AudioConvertNanosToHostTime(UInt64(std::fabs(nanos)));
		return nanos < 0 ? anchorHostTime - ticks : anchorHostTime + ticks;
	}
};

namespace
{

// QUIRK: a new clock has a tempo of 120 bpm, as documented and measured (audiotoolbox_clock.c).
const Float64 kBeatsPerSecond = 2.0;

// QUIRK: the codes macOS answers with (measured; audiotoolbox_clock.c). The documentation names
// kCAClock_... errors without values, and which name has which code was not measured.
const OSStatus kSetTimeWhileRunning = -66805;
const OSStatus kBadPlayRate = -66806;
const OSStatus kBadSMPTEFormat = -66809;
const OSStatus kNoTimebaseSource = -66810;
const OSStatus kBadTimebase = -66811;
const OSStatus kBadSyncMode = -66813; // also for the sync source of a clock with internal sync
const OSStatus kUnknownProperty = -66816;
const OSStatus kNoSuchListener = -1;

// The sample rate of the host timebase. QUIRK: its samples are nanoseconds of the timeline
// (measured at play rate 1; audiotoolbox_clock.c).
const Float64 kHostSampleRate = 1e9;

// Calls the listeners on the calling thread. The lock is not held, so a listener may use the clock.
void notify(CAClockRef clock, CAClockMessage message)
{
	std::vector<std::pair<CAClockListenerProc, void*>> listeners;
	{
		std::lock_guard<std::mutex> guard(clock->lock);
		listeners = clock->listeners;
	}
	for (const auto& listener : listeners)
		listener.first(listener.second, message, nullptr);
}

struct SMPTERate
{
	UInt32 count; // frames in a second
	UInt32 drop;  // frame numbers left out each minute, but not each tenth one (SMPTE 12M)
};

// QUIRK: every format counts its whole nominal number of frames in a second, so 29.97 and 59.94 do
// not run slower than 30 and 60, and formats 8 and up are refused (measured: the label of 3600 s;
// audiotoolbox_clock.c).
bool smpteRate(CAClockSMPTEFormat format, SMPTERate& rate)
{
	switch (format)
	{
		case kSMPTETimeType24: rate = { 24, 0 }; return true;
		case kSMPTETimeType25: rate = { 25, 0 }; return true;
		case kSMPTETimeType30Drop:
		case kSMPTETimeType2997Drop: rate = { 30, 2 }; return true;
		case kSMPTETimeType30:
		case kSMPTETimeType2997: rate = { 30, 0 }; return true;
		case kSMPTETimeType60:
		case kSMPTETimeType5994: rate = { 60, 0 }; return true;
		default: return false;
	}
}

// False for a negative time and for one whose hours do not fit.
bool toSMPTE(Float64 seconds, CAClockSMPTEFormat format, UInt16 divisor, SMPTETime& out)
{
	SMPTERate rate;
	if (!smpteRate(format, rate) || !(seconds >= 0 && seconds < 32000 * 3600.0) || divisor > INT16_MAX)
		return false;

	const UInt64 perFrame = divisor ? divisor : 1;
	// The added fraction keeps a time on a frame boundary from rounding down into the frame before.
	const UInt64 units = UInt64(seconds * rate.count * perFrame + 1e-6);
	UInt64 frame = units / perFrame;
	if (rate.drop)
	{
		const UInt64 perTenMinutes = rate.count * 600 - rate.drop * 9;
		const UInt64 tens = frame / perTenMinutes, rest = frame % perTenMinutes;
		frame += rate.drop * 9 * tens;
		if (rest >= rate.drop)
			frame += rate.drop * ((rest - rate.drop) / (rate.count * 60 - rate.drop));
	}

	std::memset(&out, 0, sizeof(out));
	out.mSubframes = SInt16(divisor ? units % perFrame : 0);
	out.mSubframeDivisor = SInt16(divisor);
	out.mType = format;
	out.mFlags = kSMPTETimeValid;
	out.mFrames = SInt16(frame % rate.count);
	out.mSeconds = SInt16(frame / rate.count % 60);
	out.mMinutes = SInt16(frame / (rate.count * 60) % 60);
	out.mHours = SInt16(frame / (rate.count * 3600));
	return true;
}

// The format is the clock's, whatever the SMPTETime says its own is.
bool fromSMPTE(const SMPTETime& time, CAClockSMPTEFormat format, Float64& seconds)
{
	SMPTERate rate;
	if (!smpteRate(format, rate) || time.mHours < 0 || time.mMinutes < 0 || time.mSeconds < 0 || time.mFrames < 0
		|| time.mSubframes < 0)
		return false;

	const SInt64 minutes = SInt64(time.mHours) * 60 + time.mMinutes;
	const SInt64 frame = (minutes * 60 + time.mSeconds) * rate.count + time.mFrames
		- SInt64(rate.drop) * (minutes - minutes / 10);
	const Float64 part = time.mSubframeDivisor > 0 ? Float64(time.mSubframes) / time.mSubframeDivisor : 0;
	seconds = (frame + part) / rate.count;
	return true;
}

// The sample rate of the timebase, or 0 when it has no device.
// GUESS: a device gives its nominal rate. macOS's output unit samples were about 44100 times the
// position, on a device whose nominal rate was not read.
Float64 sampleRate(UInt32 timebase, AudioDeviceID device, AudioUnit unit)
{
	if (timebase == kCAClockTimebase_HostTime)
		return kHostSampleRate;

	UInt32 size = sizeof(device);
	if (timebase == kCAClockTimebase_AudioOutputUnit
		&& (!unit || AudioUnitGetProperty(unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0,
			&device, &size) != noErr))
		return 0;

	const AudioObjectPropertyAddress address = { kAudioDevicePropertyNominalSampleRate,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster };
	Float64 rate = 0;
	size = sizeof(rate);
	if (device == kAudioObjectUnknown
		|| AudioObjectGetPropertyData(device, &address, 0, nullptr, &size, &rate) != noErr)
		return 0;
	return rate;
}

// The current position of the clock, or the position it starts or started at.
OSStatus getTime(CAClockRef clock, bool start, CAClockTimeFormat format, CAClockTime* outTime)
{
	if (!clock || !outTime)
		return kAudio_ParamError;

	std::unique_lock<std::mutex> guard(clock->lock);
	const UInt64 now = AudioGetCurrentHostTime();
	// QUIRK: a stopped clock starts where it is, and that position has a host and a sample time too
	// (measured; audiotoolbox_clock.c).
	const CAClockSeconds seconds = start && clock->running ? clock->startPosition : clock->positionAt(now);
	UInt64 hostTime = start ? clock->startHostTime : now;
	if (!clock->running)
		hostTime = clock->hostTimeAt(clock->position);

	CAClockTime time;
	std::memset(&time, 0, sizeof(time));
	time.format = format;

	switch (format)
	{
		case kCAClockTimeFormat_Seconds:
			time.time.seconds = seconds;
			break;
		case kCAClockTimeFormat_Beats:
			time.time.beats = seconds * kBeatsPerSecond;
			break;
		case kCAClockTimeFormat_HostTime:
			time.time.hostTime = hostTime;
			break;
		case kCAClockTimeFormat_Samples:
		{
			// QUIRK: the position times the sample rate, not a count that runs on while the clock is
			// stopped (measured at play rate 1; audiotoolbox_clock.c).
			const UInt32 timebase = clock->timebase;
			const AudioDeviceID device = clock->device;
			const AudioUnit unit = clock->unit;
			// The audio unit and the device have locks of their own.
			guard.unlock();
			const Float64 rate = sampleRate(timebase, device, unit);
			if (rate <= 0)
				return kAudio_ParamError;
			time.time.samples = seconds * rate;
			break;
		}
		case kCAClockTimeFormat_SMPTESeconds:
			time.time.seconds = seconds + clock->smpteOffset;
			break;
		case kCAClockTimeFormat_SMPTETime:
			// GUESS: macOS answered -66814 to every read in this format, always with a SMPTETime of
			// zeroes. It is not known what it wants, so the time is given, with 80 subframes.
			if (!toSMPTE(seconds + clock->smpteOffset, clock->smpteFormat, 80, time.time.smpte))
				return kAudio_ParamError;
			break;
		default:
			return kAudio_ParamError;
	}

	*outTime = time;
	return noErr;
}

// The size of a supported property, 0 for any other.
UInt32 propertySize(CAClockRef clock, CAClockPropertyID property)
{
	switch (property)
	{
		case kCAClockProperty_InternalTimebase:
		case kCAClockProperty_SyncMode:
			return sizeof(UInt32);
		case kCAClockProperty_TimebaseSource:
			if (clock->timebase == kCAClockTimebase_AudioOutputUnit)
				return sizeof(AudioUnit);
			return clock->timebase == kCAClockTimebase_AudioDevice ? sizeof(AudioDeviceID) : 0;
		case kCAClockProperty_Name:
			return sizeof(CFStringRef);
		case kCAClockProperty_SMPTEFormat:
			return sizeof(CAClockSMPTEFormat);
		case kCAClockProperty_SMPTEOffset:
			return sizeof(CAClockSeconds);
		default:
			return 0;
	}
}

// The error for a property that propertySize() gives no size for.
OSStatus propertyError(CAClockPropertyID property)
{
	switch (property)
	{
		case kCAClockProperty_TimebaseSource:
			return kNoTimebaseSource;
		case kCAClockProperty_SyncSource:
			return kBadSyncMode;
		// QUIRK: macOS answers these five (measured; no test row), Darling does not have them.
		case kCAClockProperty_MIDIClockDestinations:
		case kCAClockProperty_MTCDestinations:
		case kCAClockProperty_MTCFreewheelTime:
		case kCAClockProperty_TempoMap:
		case kCAClockProperty_MeterTrack:
			return kAudio_UnimplementedError;
		default:
			return kUnknownProperty;
	}
}

} // namespace

OSStatus CAClockNew(UInt32, CAClockRef* outCAClock)
{
	// QUIRK: macOS accepts flags although they are reserved, and answers -50 to a NULL result
	// pointer (measured; audiotoolbox_clock.c).
	if (!outCAClock)
		return kAudio_ParamError;
	*outCAClock = new (std::nothrow) OpaqueCAClock;
	return *outCAClock ? noErr : kAudio_MemFullError;
}

OSStatus CAClockDispose(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;
	if (inCAClock->name)
		CFRelease(inCAClock->name);
	delete inCAClock;
	return noErr;
}

OSStatus CAClockGetPropertyInfo(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32* outSize,
	Boolean* outWritable)
{
	if (!inCAClock)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	const UInt32 size = propertySize(inCAClock, inPropertyID);
	if (!size)
		return propertyError(inPropertyID);
	if (outSize)
		*outSize = size;
	if (outWritable)
		*outWritable = true;
	return noErr;
}

OSStatus CAClockGetProperty(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32* ioPropertyDataSize,
	void* outPropertyData)
{
	if (!inCAClock || !ioPropertyDataSize || !outPropertyData)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	const UInt32 size = propertySize(inCAClock, inPropertyID);
	if (!size)
		return propertyError(inPropertyID);
	if (*ioPropertyDataSize < size)
		return kAudio_ParamError;

	const UInt32 internal = kCAClockSyncMode_Internal;
	const void* value = &internal; // kCAClockProperty_SyncMode
	if (inPropertyID == kCAClockProperty_InternalTimebase)
		value = &inCAClock->timebase;
	else if (inPropertyID == kCAClockProperty_Name)
		value = &inCAClock->name; // not retained for the caller
	else if (inPropertyID == kCAClockProperty_SMPTEFormat)
		value = &inCAClock->smpteFormat;
	else if (inPropertyID == kCAClockProperty_SMPTEOffset)
		value = &inCAClock->smpteOffset;
	else if (inPropertyID == kCAClockProperty_TimebaseSource)
		value = inCAClock->timebase == kCAClockTimebase_AudioOutputUnit
			? static_cast<const void*>(&inCAClock->unit) : static_cast<const void*>(&inCAClock->device);

	std::memcpy(outPropertyData, value, size);
	// QUIRK: macOS left a size of 256 as it was for the properties of a fixed size (measured). The
	// size written is given here, as documented.
	*ioPropertyDataSize = size;
	return noErr;
}

OSStatus CAClockSetProperty(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32 inPropertyDataSize,
	const void* inPropertyData)
{
	if (!inCAClock || !inPropertyData)
		return kAudio_ParamError;

	std::unique_lock<std::mutex> guard(inCAClock->lock);
	const UInt32 size = propertySize(inCAClock, inPropertyID);
	if (!size)
		return propertyError(inPropertyID);
	// QUIRK: macOS took a sync mode with a size of 2 (measured). Reading past the caller's buffer
	// is not copied, so a wrong size is refused.
	if (inPropertyDataSize != size)
		return kAudio_ParamError;

	if (inPropertyID == kCAClockProperty_InternalTimebase)
	{
		UInt32 timebase;
		std::memcpy(&timebase, inPropertyData, size);
		if (timebase != kCAClockTimebase_HostTime && timebase != kCAClockTimebase_AudioDevice
			&& timebase != kCAClockTimebase_AudioOutputUnit)
			return kBadTimebase;
		// A source belongs to the timebase it was set for.
		inCAClock->timebase = timebase;
		inCAClock->device = kAudioObjectUnknown;
		inCAClock->unit = nullptr;
	}
	else if (inPropertyID == kCAClockProperty_TimebaseSource)
	{
		if (inCAClock->timebase == kCAClockTimebase_AudioOutputUnit)
			std::memcpy(&inCAClock->unit, inPropertyData, size);
		else
			std::memcpy(&inCAClock->device, inPropertyData, size);
	}
	else if (inPropertyID == kCAClockProperty_SyncMode)
	{
		UInt32 mode;
		std::memcpy(&mode, inPropertyData, size);
		// QUIRK: macOS takes MIDI clock sync (measured; no test row). Darling cannot follow it, and
		// says so instead of leaving the clock unsynchronized.
		if (mode == kCAClockSyncMode_MIDIClockTransport || mode == kCAClockSyncMode_MTCTransport)
			return kAudio_UnimplementedError;
		if (mode != kCAClockSyncMode_Internal)
			return kBadSyncMode;
	}
	else if (inPropertyID == kCAClockProperty_SMPTEFormat)
	{
		CAClockSMPTEFormat format;
		std::memcpy(&format, inPropertyData, size);
		SMPTERate rate;
		if (!smpteRate(format, rate))
			return kBadSMPTEFormat;
		inCAClock->smpteFormat = format;
	}
	else if (inPropertyID == kCAClockProperty_SMPTEOffset)
	{
		CAClockSeconds offset;
		std::memcpy(&offset, inPropertyData, size);
		if (!std::isfinite(offset))
			return kAudio_ParamError;
		inCAClock->smpteOffset = offset;
	}
	else
	{
		CFStringRef name;
		std::memcpy(&name, inPropertyData, size);
		if (name)
			CFRetain(name);
		if (inCAClock->name)
			CFRelease(inCAClock->name);
		inCAClock->name = name;
	}
	guard.unlock();
	notify(inCAClock, kCAClockMessage_PropertyChanged);
	return noErr;
}

OSStatus CAClockStart(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;

	{
		std::lock_guard<std::mutex> guard(inCAClock->lock);
		// QUIRK: starting a running clock puts it back at its start position, with a new start host
		// time and another message (measured on macOS 26.7.3; audiotoolbox_clock.c).
		if (!inCAClock->running)
			inCAClock->startPosition = inCAClock->position;
		inCAClock->anchorPosition = inCAClock->startPosition;
		inCAClock->anchorHostTime = inCAClock->startHostTime = AudioGetCurrentHostTime();
		inCAClock->running = true;
	}
	notify(inCAClock, kCAClockMessage_Started);
	return noErr;
}

OSStatus CAClockStop(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;

	{
		std::lock_guard<std::mutex> guard(inCAClock->lock);
		if (!inCAClock->running)
			return noErr;
		const UInt64 now = AudioGetCurrentHostTime();
		inCAClock->position = inCAClock->anchorPosition = inCAClock->positionAt(now);
		inCAClock->anchorHostTime = now;
		inCAClock->running = false;
	}
	notify(inCAClock, kCAClockMessage_Stopped);
	return noErr;
}

OSStatus CAClockSetCurrentTime(CAClockRef inCAClock, const CAClockTime* inTime)
{
	if (!inCAClock || !inTime)
		return kAudio_ParamError;

	std::unique_lock<std::mutex> guard(inCAClock->lock);
	// The documentation takes a position on the timeline, not a host or a sample time.
	CAClockSeconds seconds;
	switch (inTime->format)
	{
		case kCAClockTimeFormat_Seconds:
			seconds = inTime->time.seconds;
			break;
		case kCAClockTimeFormat_Beats:
			seconds = inTime->time.beats / kBeatsPerSecond;
			break;
		case kCAClockTimeFormat_SMPTESeconds:
			seconds = inTime->time.seconds - inCAClock->smpteOffset;
			break;
		case kCAClockTimeFormat_SMPTETime:
			if (!fromSMPTE(inTime->time.smpte, inCAClock->smpteFormat, seconds))
				return kAudio_ParamError;
			seconds -= inCAClock->smpteOffset;
			break;
		default:
			return kAudio_ParamError;
	}
	// Documented: only a stopped clock takes a new time. QUIRK: a negative one is taken too
	// (measured; audiotoolbox_clock.c).
	if (inCAClock->running)
		return kSetTimeWhileRunning;
	if (!std::isfinite(seconds))
		return kAudio_ParamError;
	inCAClock->position = seconds;
	guard.unlock();
	notify(inCAClock, kCAClockMessage_StartTimeSet);
	return noErr;
}

OSStatus CAClockGetCurrentTime(CAClockRef inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime* outTime)
{
	return getTime(inCAClock, false, inTimeFormat, outTime);
}

OSStatus CAClockGetStartTime(CAClockRef inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime* outTime)
{
	return getTime(inCAClock, true, inTimeFormat, outTime);
}

OSStatus CAClockAddListener(CAClockRef inCAClock, CAClockListenerProc inListenerProc, void* inUserData)
{
	if (!inCAClock || !inListenerProc)
		return kAudio_ParamError;

	// QUIRK: a listener added twice is called twice (measured; audiotoolbox_clock.c).
	std::lock_guard<std::mutex> guard(inCAClock->lock);
	try
	{
		inCAClock->listeners.emplace_back(inListenerProc, inUserData);
	}
	catch (const std::bad_alloc&)
	{
		return kAudio_MemFullError;
	}
	return noErr;
}

OSStatus CAClockRemoveListener(CAClockRef inCAClock, CAClockListenerProc inListenerProc, void* inUserData)
{
	if (!inCAClock)
		return kAudio_ParamError;

	// Documented: the procedure and the user data together name a listener.
	std::lock_guard<std::mutex> guard(inCAClock->lock);
	auto& listeners = inCAClock->listeners;
	for (auto it = listeners.begin(); it != listeners.end(); ++it)
	{
		if (it->first == inListenerProc && it->second == inUserData)
		{
			listeners.erase(it);
			return noErr;
		}
	}
	return kNoSuchListener;
}

// Arming lets an external transport start the clock. With internal synchronization only the
// listeners learn of it. QUIRK: it succeeds on such a clock (measured; audiotoolbox_clock.c).
OSStatus CAClockArm(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;
	notify(inCAClock, kCAClockMessage_Armed);
	return noErr;
}

OSStatus CAClockDisarm(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;
	notify(inCAClock, kCAClockMessage_Disarmed);
	return noErr;
}

// The messages would drive a clock that follows MIDI clock or MTC, which is not supported.
// QUIRK: macOS answers noErr after MIDI clock sync is set (measured; no test row).
OSStatus CAClockParseMIDI(CAClockRef inCAClock, const MIDIPacketList* inMIDIPacketList)
{
	if (!inCAClock || !inMIDIPacketList)
		return kAudio_ParamError;
	return kAudio_UnimplementedError;
}

OSStatus CAClockSetPlayRate(CAClockRef inCAClock, Float64 inPlayRate)
{
	if (!inCAClock)
		return kAudio_ParamError;
	// QUIRK: 0 and negative rates are refused (measured; audiotoolbox_clock.c).
	if (!(inPlayRate > 0) || !std::isfinite(inPlayRate))
		return kBadPlayRate;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	// The new rate applies from here on.
	if (inCAClock->running)
	{
		const UInt64 now = AudioGetCurrentHostTime();
		inCAClock->anchorPosition = inCAClock->positionAt(now);
		inCAClock->anchorHostTime = now;
	}
	inCAClock->rate = inPlayRate;
	return noErr;
}

OSStatus CAClockGetPlayRate(CAClockRef inCAClock, Float64* outPlayRate)
{
	if (!inCAClock || !outPlayRate)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	*outPlayRate = inCAClock->rate;
	return noErr;
}

OSStatus CAClockGetCurrentTempo(CAClockRef inCAClock, CAClockTempo* outTempo, CAClockTime* outTimestamp)
{
	if (!inCAClock || !outTempo)
		return kAudio_ParamError;

	// The tempo of the timeline, without the play rate, as documented. It last changed at beat 0.
	*outTempo = kBeatsPerSecond * 60;
	if (outTimestamp)
	{
		std::memset(outTimestamp, 0, sizeof(*outTimestamp));
		outTimestamp->format = kCAClockTimeFormat_Beats;
	}
	return noErr;
}

OSStatus CAClockSecondsToSMPTETime(CAClockRef inCAClock, CAClockSeconds inSeconds, UInt16 inSubframeDivisor,
	SMPTETime* outSMPTETime)
{
	if (!inCAClock || !outSMPTETime)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	return toSMPTE(inSeconds + inCAClock->smpteOffset, inCAClock->smpteFormat, inSubframeDivisor, *outSMPTETime)
		? noErr : kAudio_ParamError;
}

OSStatus CAClockSMPTETimeToSeconds(CAClockRef inCAClock, const SMPTETime* inSMPTETime, CAClockSeconds* outSeconds)
{
	if (!inCAClock || !inSMPTETime || !outSeconds)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	CAClockSeconds seconds;
	if (!fromSMPTE(*inSMPTETime, inCAClock->smpteFormat, seconds))
		return kAudio_ParamError;
	*outSeconds = seconds - inCAClock->smpteOffset;
	return noErr;
}
