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
// clock runs. GUESS: that is also so for the audio device and output unit timebases, whether or
// not the device runs. The clock does not follow a device's sample clock, so a stopped device or unit
// does not stop it; the device only gives the sample rate for kCAClockTimeFormat_Samples.
//
// The documentation names error codes (kCAClock_...) without their values, so bad arguments are
// answered with kAudio_ParamError and what is not supported with kAudio_UnimplementedError.

#include <AudioToolbox/CoreAudioClock.h>
#include <AudioToolbox/AudioUnit.h>
#include <CoreAudio/AudioHardware.h>
#include <CoreAudio/HostTime.h>
#include <cmath>
#include <cstring>
#include <mutex>
#include <new>

struct OpaqueCAClock
{
	std::mutex lock;

	UInt32 timebase = kCAClockTimebase_HostTime; // GUESS: the initial timebase
	AudioDeviceID device = kAudioObjectUnknown;
	AudioUnit unit = nullptr;
	CFStringRef name = nullptr;

	bool running = false;
	CAClockSeconds position = 0;      // while running, the position at anchorHostTime
	CAClockSeconds startPosition = 0; // where the running clock started
	UInt64 anchorHostTime = 0;
	UInt64 startHostTime = 0;

	// The position at a host time. The lock is held.
	CAClockSeconds positionAt(UInt64 hostTime) const
	{
		if (!running)
			return position;
		return position + AudioConvertHostTimeToNanos(hostTime - anchorHostTime) / 1e9;
	}
};

namespace
{

// GUESS: a new clock has the default tempo map of the documentation, a constant 120 bpm.
const Float64 kBeatsPerSecond = 2.0;

// The sample rate of the device of the timebase, or 0 when there is none.
Float64 sampleRate(UInt32 timebase, AudioDeviceID device, AudioUnit unit)
{
	UInt32 size = sizeof(device);
	if (timebase == kCAClockTimebase_AudioOutputUnit
		&& (!unit || AudioUnitGetProperty(unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0,
			&device, &size) != noErr))
		return 0;

	const AudioObjectPropertyAddress address = { kAudioDevicePropertyNominalSampleRate,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster };
	Float64 rate = 0;
	size = sizeof(rate);
	if (timebase == kCAClockTimebase_HostTime || device == kAudioObjectUnknown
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
	// A stopped clock starts where it is: GUESS that stopping keeps the position.
	const CAClockSeconds seconds = start && clock->running ? clock->startPosition : clock->positionAt(now);
	const UInt64 hostTime = start ? clock->startHostTime : now;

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
			// GUESS: a stopped clock has no start on the host clock yet.
			if (start && !clock->running)
				return kAudio_ParamError;
			time.time.hostTime = hostTime;
			break;
		case kCAClockTimeFormat_Samples:
		{
			// The documentation calls these arbitrary sample numbers at the rate of the device.
			if (start && !clock->running)
				return kAudio_ParamError;
			const UInt32 timebase = clock->timebase;
			const AudioDeviceID device = clock->device;
			const AudioUnit unit = clock->unit;
			// The audio unit and the device have locks of their own.
			guard.unlock();
			const Float64 rate = sampleRate(timebase, device, unit);
			if (rate <= 0)
				return kAudio_ParamError;
			time.time.samples = AudioConvertHostTimeToNanos(hostTime) / 1e9 * rate;
			break;
		}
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
		default:
			return 0;
	}
}

// The error for a property that propertySize() gives no size for.
OSStatus propertyError(CAClockPropertyID property)
{
	switch (property)
	{
		case kCAClockProperty_SyncSource:
		case kCAClockProperty_SMPTEFormat:
		case kCAClockProperty_SMPTEOffset:
		case kCAClockProperty_MIDIClockDestinations:
		case kCAClockProperty_MTCDestinations:
		case kCAClockProperty_MTCFreewheelTime:
		case kCAClockProperty_TempoMap:
		case kCAClockProperty_MeterTrack:
			return kAudio_UnimplementedError;
		default:
			return kAudio_ParamError;
	}
}

} // namespace

OSStatus CAClockNew(UInt32 inReservedFlags, CAClockRef* outCAClock)
{
	if (inReservedFlags != 0 || !outCAClock)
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
	else if (inPropertyID == kCAClockProperty_TimebaseSource)
		value = inCAClock->timebase == kCAClockTimebase_AudioOutputUnit
			? static_cast<const void*>(&inCAClock->unit) : static_cast<const void*>(&inCAClock->device);

	std::memcpy(outPropertyData, value, size);
	*ioPropertyDataSize = size;
	return noErr;
}

OSStatus CAClockSetProperty(CAClockRef inCAClock, CAClockPropertyID inPropertyID, UInt32 inPropertyDataSize,
	const void* inPropertyData)
{
	if (!inCAClock || !inPropertyData)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	const UInt32 size = propertySize(inCAClock, inPropertyID);
	if (!size)
		return propertyError(inPropertyID);
	if (inPropertyDataSize != size)
		return kAudio_ParamError;

	if (inPropertyID == kCAClockProperty_InternalTimebase)
	{
		UInt32 timebase;
		std::memcpy(&timebase, inPropertyData, size);
		if (timebase != kCAClockTimebase_HostTime && timebase != kCAClockTimebase_AudioDevice
			&& timebase != kCAClockTimebase_AudioOutputUnit)
			return kAudio_ParamError;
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
		if (mode == kCAClockSyncMode_MIDIClockTransport || mode == kCAClockSyncMode_MTCTransport)
			return kAudio_UnimplementedError;
		if (mode != kCAClockSyncMode_Internal)
			return kAudio_ParamError;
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
	return noErr;
}

OSStatus CAClockStart(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	if (inCAClock->running)
		return noErr; // GUESS: starting a running clock changes nothing
	inCAClock->anchorHostTime = inCAClock->startHostTime = AudioGetCurrentHostTime();
	inCAClock->startPosition = inCAClock->position;
	inCAClock->running = true;
	return noErr;
}

OSStatus CAClockStop(CAClockRef inCAClock)
{
	if (!inCAClock)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	if (inCAClock->running)
	{
		inCAClock->position = inCAClock->positionAt(AudioGetCurrentHostTime());
		inCAClock->running = false;
	}
	return noErr;
}

OSStatus CAClockSetCurrentTime(CAClockRef inCAClock, const CAClockTime* inTime)
{
	if (!inCAClock || !inTime)
		return kAudio_ParamError;

	// The documentation takes a position on the timeline, not a host or a sample time.
	CAClockSeconds seconds;
	if (inTime->format == kCAClockTimeFormat_Seconds)
		seconds = inTime->time.seconds;
	else if (inTime->format == kCAClockTimeFormat_Beats)
		seconds = inTime->time.beats / kBeatsPerSecond;
	else
		return kAudio_ParamError;
	if (!std::isfinite(seconds))
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(inCAClock->lock);
	// Documented: only a stopped clock takes a new time.
	if (inCAClock->running)
		return kAudio_ParamError;
	inCAClock->position = seconds;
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
