/*
This file is part of Darling.

Copyright (C) 2015-2016 Lubos Dolezel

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

#ifndef AUDIOHARDWAREIMPL_H
#define AUDIOHARDWAREIMPL_H
#include <CoreAudio/AudioHardware.h>
#include <CoreFoundation/CFString.h>
#include <atomic>
#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <vector>
#include "AudioHardwareStream.h"
#include "AudioHardwareListenerRegistry.h"

class AudioHardwareImpl
{
public:
	AudioHardwareImpl(AudioObjectID myId);
	virtual ~AudioHardwareImpl();
	
	virtual void show();
	virtual bool hasProperty(const AudioObjectPropertyAddress* address);
	virtual OSStatus getPropertyDataSize(const AudioObjectPropertyAddress* inAddress, UInt32 inQualifierDataSize,
		const void* inQualifierData, UInt32* outDataSize);
	
	virtual OSStatus isPropertySettable(const AudioObjectPropertyAddress* inAddress, Boolean* outIsSettable);
	
	virtual OSStatus getPropertyData(const AudioObjectPropertyAddress* inAddress, UInt32 inQualifierDataSize,
		const void* inQualifierData, UInt32* ioDataSize, void* outData);
	
	virtual OSStatus setPropertyData(const AudioObjectPropertyAddress* inAddress, UInt32 inQualifierDataSize,
		const void* inQualifierData, UInt32 inDataSize, const void* inData);
	
	virtual OSStatus addPropertyListener(const AudioObjectPropertyAddress* inAddress,
		AudioObjectPropertyListenerProc inListener, void* inClientData);
	
	virtual OSStatus removePropertyListener(const AudioObjectPropertyAddress* inAddress,
		AudioObjectPropertyListenerProc inListener, void* inClientData);
	
	// For an IOBlock: inOwner is what inClientData lives in, and inBlock the block, which can
	// have only one ID of a device at a time.
	OSStatus createIOProcID(AudioDeviceIOProc inProc, void* inClientData,
		AudioDeviceIOProcID* outIOProcID, std::shared_ptr<void> inOwner = nullptr,
		const void* inBlock = nullptr);
	OSStatus destroyIOProcID(AudioDeviceIOProcID inIOProcID);
	// Whether createIOProcID has handed out this ID, destroyed since or not. The IDs are numbers that
	// are not used a second time, so a destroyed one can never mean a newer IOProc.
	bool wasIssued(AudioDeviceIOProcID inIOProcID) const
	{
		const uintptr_t number = reinterpret_cast<uintptr_t>(inIOProcID);
		return number > 0 && number < uintptr_t(m_nextProcId.load());
	}
	
	virtual OSStatus start(AudioDeviceIOProcID inProcID,
		AudioTimeStamp* ioRequestedStartTime, UInt32 inFlags);
	virtual OSStatus stop(AudioDeviceIOProcID inProcID);
	
	virtual OSStatus getCurrentTime(AudioTimeStamp* outTime);

	// The time line of the device is that of one of its running streams. A stream reports the time of each IO
	// cycle before it calls its IOProc, and is released when it stops, with noneLeft when the device has no
	// other stream: only then does the device stop running. The lock these take is never held across a call,
	// so they can be used on any thread, also in an IOProc or while a stream is being joined.
	void reportTime(const AudioHardwareStream* stream, const AudioTimeStamp& now, Float64 sampleRate);
	void releaseClock(const AudioHardwareStream* stream, bool noneLeft);
	
	virtual OSStatus translateTime(const AudioTimeStamp* inTime,
		AudioTimeStamp* outTime);
	
	virtual OSStatus getNearestStartTime(AudioTimeStamp* ioRequestedStartTime,
		UInt32 inFlags);
	virtual OSStatus setBufferSize(uint32_t bufferSize);
	uint32_t bufferSize() const { return m_bufferSize; }

	AudioObjectID id() const { return m_myId; }
	virtual bool isInputDevice() const { return false; }
	const AudioStreamBasicDescription& asbd() const { return m_asbd; }

	// Fires every listener registered (via addPropertyListener) on `selector`
	// for this object, with a single-element address array matching real
	// AudioObjectPropertyListenerProc semantics.
	void notifyPropertyChanged(AudioObjectPropertySelector selector);
	// The same for a property of one scope and element: only listeners on that address (or on a wildcard) are told.
	void notifyPropertyChanged(AudioObjectPropertySelector selector, AudioObjectPropertyScope scope, AudioObjectPropertyElement element);
	// Brings the stream format up to date with the device behind the object. Called before the format is read
	// or a stream is made.
	virtual void refreshFormat() {}
	// The sample rates a stream of the device can be asked for, in ascending order.
	virtual std::vector<Float64> availableSampleRates() { return { m_asbd.mSampleRate }; }
	// The rate of the device clock (kAudioDevicePropertyNominalSampleRate).
	virtual Float64 nominalSampleRate() { return m_asbd.mSampleRate; }
private:
	static OSStatus getPropertyCFString(CFStringRef str, UInt32* ioDataSize, void* outData);
	static OSStatus getPropertyString(CFStringRef str, UInt32* ioDataSize, void* outData);
protected:
	virtual AudioHardwareStream* createStream(AudioDeviceIOProc callback, void* clientData) = 0;
	virtual bool validateFormat(const AudioStreamBasicDescription* absd) const { return true; }
protected:
	AudioObjectID m_myId;
	struct IOProcEntry
	{
		AudioDeviceIOProc proc;
		void* clientData;
		std::shared_ptr<void> owner;
		const void* block;
	};
	std::mutex m_procMutex;
	std::map<AudioDeviceIOProcID, IOProcEntry> m_proc;
	std::atomic<int> m_nextProcId{1};
	
	std::map<AudioDeviceIOProcID, std::unique_ptr<AudioHardwareStream>> m_streams;
	uint32_t m_bufferSize = 8192;

	CFStringRef m_name = CFSTR("unknown"), m_uid = CFSTR("unknown"), m_manufacturer = CFSTR("unknown"), m_modelUid = CFSTR("unknown");
	AudioStreamBasicDescription m_asbd = {};
	AudioHardwareListenerRegistry m_listeners;
private:
	std::mutex m_timeMutex;
	const AudioHardwareStream* m_clockStream = nullptr; // the next one to report takes over from none
	bool m_deviceRunning = false; // from the first reported cycle until no stream is left
	Float64 m_clockSampleTime = 0, m_clockRate = 0, m_returnedSampleTime = 0;
	UInt64 m_clockHostTime = 0;
};

#endif /* AUDIOHARDWAREIMPL_H */

