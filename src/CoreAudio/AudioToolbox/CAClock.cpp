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
// clock runs.
//
// The documentation names error codes (kCAClock_...) without their values, so bad arguments are
// answered with kAudio_ParamError and what is not supported with kAudio_UnimplementedError.

#include <AudioToolbox/CoreAudioClock.h>
#include <CoreAudio/HostTime.h>
#include <cmath>
#include <cstring>
#include <mutex>
#include <new>

struct OpaqueCAClock
{
	std::mutex lock;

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

// The current position of the clock, or the position it starts or started at.
OSStatus getTime(CAClockRef clock, bool start, CAClockTimeFormat format, CAClockTime* outTime)
{
	if (!clock || !outTime)
		return kAudio_ParamError;

	std::lock_guard<std::mutex> guard(clock->lock);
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
		default:
			return kAudio_ParamError;
	}

	*outTime = time;
	return noErr;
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
	delete inCAClock;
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
