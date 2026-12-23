/*
This file is part of Darling.

Copyright (C) 2015-2020 Lubos Dolezel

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

#include "AudioHardwareImpl.h"
#include <algorithm>
#include <typeinfo>
#include <iostream>
#include <cstring>
#include <cstddef>
#include <CoreFoundation/CFRunLoop.h>
#include <CoreAudio/HostTime.h>
#include <CarbonCore/MacErrors.h>

static const UInt32 kMinBufferFrames = 128, kMaxBufferFrames = 2048;

AudioHardwareImpl::AudioHardwareImpl(AudioObjectID myId)
: m_myId(myId)
{
	// These are the standard values macOS applications have learned to expect
	m_asbd.mChannelsPerFrame = 2;
	m_asbd.mSampleRate = 44100;
	m_asbd.mBitsPerChannel = 32;
	m_asbd.mFormatID = kAudioFormatLinearPCM;
	m_asbd.mFormatFlags = kLinearPCMFormatFlagIsFloat | kAudioFormatFlagsNativeEndian;
	m_asbd.mFramesPerPacket = 1;
	m_asbd.mBytesPerFrame = UInt32(m_asbd.mBytesPerPacket = m_asbd.mChannelsPerFrame * m_asbd.mBitsPerChannel / 8);
}


AudioHardwareImpl::~AudioHardwareImpl()
{
}
	
void AudioHardwareImpl::show()
{
	std::cout << typeid(*this).name() << std::endl;
}

OSStatus AudioHardwareImpl::createIOProcID(AudioDeviceIOProc inProc, void* inClientData,
		AudioDeviceIOProcID* outIOProcID, std::shared_ptr<void> inOwner, const void* inBlock)
{
	std::lock_guard<std::mutex> guard(m_procMutex);
	
	if (!inProc)
		return paramErr;

	// QUIRK: a block that has an ID of the device gets no second one: 'nope', and the ID is set to 0.
	// Another block does. The blocks are compared after copying, so a stack block passed twice gets
	// two IDs. Not documented. Evidence: black-box observation on macOS 26.7.3 (tier 2), with heap,
	// global and stack blocks. Test: tests/src/coreaudio_ioproc_block.c, "same block twice".
	if (inBlock)
	{
		for (const auto& entry : m_proc)
		{
			if (entry.second.block != inBlock)
				continue;
			if (outIOProcID)
				*outIOProcID = nullptr;
			return kAudioHardwareIllegalOperationError;
		}
	}
	
	AudioDeviceIOProcID procId;
	if (outIOProcID)
		*outIOProcID = procId = reinterpret_cast<AudioDeviceIOProcID>(m_nextProcId++);
	else
		procId = inProc;

	m_proc[procId] = { inProc, inClientData, std::move(inOwner), inBlock };
	
	return noErr;
}

OSStatus AudioHardwareImpl::destroyIOProcID(AudioDeviceIOProcID inIOProcID)
{
	// Released when this returns: the block outlives stop() and is not freed under the lock, as what
	// it captured may call the HAL then.
	std::shared_ptr<void> owner;
	{
		std::lock_guard<std::mutex> guard(m_procMutex);
		auto it = m_proc.find(inIOProcID);
		if (it == m_proc.end())
			return wasIssued(inIOProcID) ? noErr : paramErr;
		// The ID goes first, so that no Start can bring the stream back after stop().
		owner = std::move(it->second.owner);
		m_proc.erase(it);
	}
	// A block is not called after its ID is gone. macOS waits for a running one to return; here the
	// wait ends when the IO thread gives up on it.
	// Not under the lock, stop() may wait for the IO thread.
	if (owner)
		stop(inIOProcID);
	return noErr;
}

OSStatus AudioHardwareImpl::start(AudioDeviceIOProcID inProcID,
		AudioTimeStamp* ioRequestedStartTime, UInt32 inFlags)
{
	AudioHardwareStream* stream;
	std::lock_guard<std::mutex> guard(m_procMutex);
	
	auto it = m_proc.find(inProcID);

	// QUIRK: a destroyed ID is 'nope' to Start, while Stop and Destroy report success for it (see
	// AudioDeviceStop()). Not documented. Evidence: black-box observation on macOS 26.7.3 (tier 2),
	// plain and block IOProcs. Test: tests/src/coreaudio_stale_ioproc.c, "start after destroy".
	if (it == m_proc.end() && wasIssued(inProcID))
		return kAudioHardwareIllegalOperationError;
	if (it == m_proc.end() || m_streams.count(inProcID))
		return paramErr;
	
	stream = createStream(it->second.proc, it->second.clientData);
	if (!stream)
		return kAudioHardwareBadStreamError;
	// The stream is deleted after its last callback has returned, which keeps a block alive until then.
	stream->clientOwner = it->second.owner;
	m_streams.emplace(std::make_pair(inProcID, std::unique_ptr<AudioHardwareStream>(stream)));
	
	// TODO: time
	
	return noErr;
}

OSStatus AudioHardwareImpl::stop(AudioDeviceIOProcID inProcID)
{
	auto it = m_streams.find(inProcID);
	if (it == m_streams.end())
		return kAudioHardwareNotRunningError;
	
	AudioHardwareStream* stream = it->second.release();
	stream->stop();
	m_streams.erase(it);
	releaseClock(stream, m_streams.empty());

	delete stream;
	return noErr;
}

bool AudioHardwareImpl::hasProperty(const AudioObjectPropertyAddress* address)
{
	UInt32 ds;
	OSStatus status = getPropertyDataSize(address, 0, nullptr, &ds);
	return status != kAudioHardwareUnknownPropertyError;
}

OSStatus AudioHardwareImpl::getPropertyDataSize(const AudioObjectPropertyAddress* inAddress, UInt32 inQualifierDataSize,
		const void* inQualifierData, UInt32* outDataSize)
{
	return getPropertyData(inAddress, inQualifierDataSize, inQualifierData, outDataSize, nullptr);
}

OSStatus AudioHardwareImpl::isPropertySettable(const AudioObjectPropertyAddress* inAddress, Boolean* outIsSettable)
{
	switch (inAddress->mSelector)
	{
		case kAudioHardwarePropertyRunLoop:
			if (m_myId != kAudioObjectSystemObject)
				break;
			*outIsSettable = true;
			return kAudioHardwareNoError;
		case kAudioDevicePropertyBufferFrameSize:
		case kAudioDevicePropertyBufferSize:
			*outIsSettable = true;
			return kAudioHardwareNoError;
		case kAudioDevicePropertyVolumeScalar:
		case kAudioDevicePropertyVolumeDecibels:
		case kAudioDevicePropertyMute:
			*outIsSettable = true;
			return kAudioHardwareNoError;
		case kAudioHardwarePropertyDefaultOutputDevice:
		case kAudioHardwarePropertyDefaultInputDevice:
			if (m_myId != kAudioObjectSystemObject)
				break;
			*outIsSettable = true;
			return kAudioHardwareNoError;
	}

	// A property that exists and cannot be changed is not an error.
	*outIsSettable = false;
	return hasProperty(inAddress) ? kAudioHardwareNoError : kAudioHardwareUnknownPropertyError;
}

// Examples:
// https://gist.github.com/robotconscience/490ee50d8ad75b47ea1f
// https://gist.github.com/hpux735/2913436

OSStatus AudioHardwareImpl::getPropertyData(const AudioObjectPropertyAddress* inAddress, UInt32 inQualifierDataSize,
	const void* inQualifierData, UInt32* ioDataSize, void* outData)
{
	switch (inAddress->mSelector)
	{
		case kAudioHardwarePropertyRunLoop:
		{
			if (m_myId != kAudioObjectSystemObject)
				return kAudioHardwareUnknownPropertyError;
			if (outData && *ioDataSize < sizeof(CFRunLoopRef))
				return kAudioHardwareBadPropertySizeError;
			if (outData)
				*static_cast<CFRunLoopRef*>(outData) = nullptr;
			*ioDataSize = sizeof(CFRunLoopRef);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyStreamFormat: // returns AudioStreamBasicDescription
		{
			if (AudioStreamBasicDescription* asbd = static_cast<AudioStreamBasicDescription*>(outData); asbd && *ioDataSize >= sizeof(AudioStreamBasicDescription))
			{
				memcpy(asbd, &m_asbd, sizeof(m_asbd));
			}
			*ioDataSize = sizeof(AudioStreamBasicDescription);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyBufferFrameSize:
		{
			if (!m_asbd.mBytesPerFrame)
				return kAudioHardwareBadStreamError;
			if (outData && *ioDataSize < sizeof(UInt32))
				return kAudioHardwareBadPropertySizeError;
			if (outData)
				*static_cast<UInt32*>(outData) = m_bufferSize / m_asbd.mBytesPerFrame;
			*ioDataSize = sizeof(UInt32);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyBufferSize: // the same in bytes
		{
			if (!m_asbd.mBytesPerFrame)
				return kAudioHardwareBadStreamError;
			if (outData && *ioDataSize < sizeof(UInt32))
				return kAudioHardwareBadPropertySizeError;
			if (outData)
				*static_cast<UInt32*>(outData) = m_bufferSize;
			*ioDataSize = sizeof(UInt32);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyBufferSizeRange:
		{
			if (!m_asbd.mBytesPerFrame)
				return kAudioHardwareBadStreamError;
			if (outData && *ioDataSize < sizeof(AudioValueRange))
				return kAudioHardwareBadPropertySizeError;
			if (AudioValueRange* range = static_cast<AudioValueRange*>(outData))
			{
				range->mMinimum = Float64(kMinBufferFrames) * m_asbd.mBytesPerFrame;
				range->mMaximum = Float64(kMaxBufferFrames) * m_asbd.mBytesPerFrame;
			}
			*ioDataSize = sizeof(AudioValueRange);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyBufferFrameSizeRange:
		{
			if (outData && *ioDataSize < sizeof(AudioValueRange))
				return kAudioHardwareBadPropertySizeError;
			if (AudioValueRange* range = static_cast<AudioValueRange*>(outData))
			{
				range->mMinimum = kMinBufferFrames;
				range->mMaximum = kMaxBufferFrames;
			}
			*ioDataSize = sizeof(AudioValueRange);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyLatency:
		case kAudioDevicePropertySafetyOffset:
		{
			if (outData && *ioDataSize < sizeof(UInt32))
				return kAudioHardwareBadPropertySizeError;
			if (outData)
				*static_cast<UInt32*>(outData) = 0;
			*ioDataSize = sizeof(UInt32);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyDeviceManufacturer:
			return getPropertyString(m_manufacturer, ioDataSize, outData);
		case kAudioDevicePropertyDeviceManufacturerCFString:
			return getPropertyCFString(m_manufacturer, ioDataSize, outData);
		// NOTE: This is related to [NSSound setPlaybackDeviceIdentifier]
		case kAudioDevicePropertyDeviceUID: // returns CFStringRef
			return getPropertyCFString(m_uid, ioDataSize, outData);
		case kAudioDevicePropertyModelUID:
		return getPropertyCFString(m_modelUid, ioDataSize, outData);
		case kAudioDevicePropertyDeviceNameCFString:
			return getPropertyCFString(m_name, ioDataSize, outData);
		case kAudioDevicePropertyDeviceName: // return char[]
			return getPropertyString(m_name, ioDataSize, outData);
		case kAudioDevicePropertyNominalSampleRate: // Float64
		case kAudioDevicePropertyActualSampleRate:
		{
			if (outData && *ioDataSize < sizeof(Float64))
				return kAudioHardwareBadPropertySizeError;
			if (outData)
				*static_cast<Float64*>(outData) = nominalSampleRate();
			*ioDataSize = sizeof(Float64);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyAvailableNominalSampleRates: // AudioValueRange[]
		{
			const std::vector<Float64> rates = availableSampleRates();
			const UInt32 size = UInt32(rates.size() * sizeof(AudioValueRange));
			if (AudioValueRange* ranges = static_cast<AudioValueRange*>(outData))
			{
				// Fewer ranges than there are is not an error, the caller gets what fits.
				const UInt32 fit = std::min<UInt32>(UInt32(rates.size()), *ioDataSize / sizeof(AudioValueRange));
				for (UInt32 i = 0; i < fit; i++)
					ranges[i].mMinimum = ranges[i].mMaximum = rates[i];
				*ioDataSize = fit * sizeof(AudioValueRange);
				return kAudioHardwareNoError;
			}
			*ioDataSize = size;
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyDeviceIsAlive: // int
		case kAudioDevicePropertyDeviceIsRunning:
		{
			if (int* b = static_cast<int*>(outData); outData && *ioDataSize >= sizeof(int))
				*b = 1;
			*ioDataSize = sizeof(int);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyIsHidden:
		{
			if (int* b = static_cast<int*>(outData); outData && *ioDataSize >= sizeof(int))
				*b = 0;
			*ioDataSize = sizeof(int);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyPreferredChannelLayout:
		{
			// A tag-only layout has no trailing channel descriptions.
			const UInt32 size = offsetof(AudioChannelLayout, mChannelDescriptions);
			if (outData && *ioDataSize < size)
				return kAudioHardwareBadPropertySizeError;
			if (m_asbd.mChannelsPerFrame != 1 && m_asbd.mChannelsPerFrame != 2)
				return kAudioHardwareUnsupportedOperationError;
			if (AudioChannelLayout* layout = static_cast<AudioChannelLayout*>(outData))
			{
				memset(layout, 0, size);
				layout->mChannelLayoutTag = m_asbd.mChannelsPerFrame == 2 ? kAudioChannelLayoutTag_Stereo : kAudioChannelLayoutTag_Mono;
			}
			*ioDataSize = size;
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyPreferredChannelsForStereo:
		{
			if (UInt32* b = static_cast<UInt32*>(outData); outData && *ioDataSize >= sizeof(UInt32)*2)
			{
				b[0] = 1;
				b[1] = 2;
			}
			*ioDataSize = sizeof(UInt32)*2;
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyVolumeScalar:
		{
			if (Float32* v = static_cast<Float32*>(outData); outData && *ioDataSize >= sizeof(Float32))
				*v = 1.0f; // TODO: Ask for real volume from PulseAudio
			*ioDataSize = sizeof(Float32);
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyVolumeDecibels:
		{
			return kAudioHardwareNoError;
		}
	}
	return kAudioHardwareUnknownPropertyError;
}

OSStatus AudioHardwareImpl::getPropertyCFString(CFStringRef str, UInt32* ioDataSize, void* outData)
{
	if (CFStringRef* ref = static_cast<CFStringRef*>(outData); ref && *ioDataSize >= sizeof(CFStringRef))
	{
		*ref = (CFStringRef) CFRetain(str);
	}
	*ioDataSize = sizeof(CFStringRef);
	return noErr;
}

OSStatus AudioHardwareImpl::getPropertyString(CFStringRef str, UInt32* ioDataSize, void* outData)
{
	// CFStringGetCStringPtr() may return NULL for any string, so convert into the caller's buffer
	// (the property is a NUL-terminated C string) and report the size including the terminator.
	CFIndex needed = CFStringGetMaximumSizeForEncoding(CFStringGetLength(str), kCFStringEncodingUTF8) + 1;
	if (char* target = static_cast<char*>(outData); target && *ioDataSize > 0)
	{
		if (!CFStringGetCString(str, target, *ioDataSize, kCFStringEncodingUTF8))
		{
			target[0] = 0;
			return kAudioHardwareBadPropertySizeError;
		}
		*ioDataSize = strlen(target) + 1;
		return noErr;
	}
	*ioDataSize = needed;
	return noErr;
}

OSStatus AudioHardwareImpl::setPropertyData(const AudioObjectPropertyAddress* inAddress, UInt32 inQualifierDataSize,
	const void* inQualifierData, UInt32 inDataSize, const void* inData)
{
	switch (inAddress->mSelector)
	{
		case kAudioDevicePropertyBufferSize:
		{
			return setBufferSize(*static_cast<const uint32_t*>(inData));
		}
		case kAudioHardwarePropertyRunLoop:
		{
			if (m_myId != kAudioObjectSystemObject)
				break;
			if (!inData || inDataSize != sizeof(CFRunLoopRef))
				return kAudioHardwareBadPropertySizeError;
			// NULL selects HAL-owned threads, which is the only mode the PulseAudio backend has.
			return *static_cast<const CFRunLoopRef*>(inData) ? kAudioHardwareUnsupportedOperationError : kAudioHardwareNoError;
		}
		case kAudioDevicePropertyBufferFrameSize:
		{
			if (!inData || inDataSize != sizeof(UInt32))
				return kAudioHardwareBadPropertySizeError;
			const UInt32 frames = *static_cast<const UInt32*>(inData);
			if (frames < kMinBufferFrames || frames > kMaxBufferFrames || !m_asbd.mBytesPerFrame)
				return paramErr;
			return setBufferSize(frames * m_asbd.mBytesPerFrame);
		}
		case kAudioDevicePropertyVolumeScalar:
		{
			// TODO: Implement setting the volume
			// Note: qualifier contains the channel ID (from kAudioDevicePropertyPreferredChannelsForStereo)
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyVolumeDecibels:
		{
			return kAudioHardwareNoError;
		}
		case kAudioDevicePropertyStreamFormat:
		{
			if (inDataSize != sizeof(m_asbd))
				return kAudioHardwareBadPropertySizeError;

			const AudioStreamBasicDescription* setting = static_cast<const AudioStreamBasicDescription*>(inData);
			if (setting->mFormatID != kAudioFormatLinearPCM)
				return kAudioDeviceUnsupportedFormatError;
			if (!validateFormat(setting))
				return kAudioDeviceUnsupportedFormatError;

			memcpy(&m_asbd, setting, sizeof(m_asbd));

			m_asbd.mFramesPerPacket = 1;
			m_asbd.mBytesPerFrame = UInt32(m_asbd.mBytesPerPacket =
				((m_asbd.mFormatFlags & kAudioFormatFlagIsNonInterleaved) ? 1 : m_asbd.mChannelsPerFrame)
				* m_asbd.mBitsPerChannel / 8);

			return kAudioHardwareNoError;
		}
		// These make sense only for ALSA, but I find it ridiculous that these properties can be set...
		case kAudioHardwarePropertyDefaultOutputDevice:
			return kAudioHardwareNoError;
		case kAudioHardwarePropertyDefaultInputDevice:
			return kAudioHardwareNoError;
	}
	return kAudioHardwareUnknownPropertyError;
}

OSStatus AudioHardwareImpl::addPropertyListener(const AudioObjectPropertyAddress* inAddress,
	AudioObjectPropertyListenerProc inListener, void* inClientData)
{
	m_listeners.add(inAddress->mSelector, inAddress->mScope, inAddress->mElement, (void*)inListener, inClientData);
	return kAudioHardwareNoError;
}

OSStatus AudioHardwareImpl::removePropertyListener(const AudioObjectPropertyAddress* inAddress,
	AudioObjectPropertyListenerProc inListener, void* inClientData)
{
	m_listeners.remove(inAddress->mSelector, inAddress->mScope, inAddress->mElement, (void*)inListener, inClientData);
	return kAudioHardwareNoError;
}

void AudioHardwareImpl::notifyPropertyChanged(AudioObjectPropertySelector selector)
{
	notifyPropertyChanged(selector, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMaster);
}

void AudioHardwareImpl::notifyPropertyChanged(AudioObjectPropertySelector selector, AudioObjectPropertyScope scope, AudioObjectPropertyElement element)
{
	AudioObjectPropertyAddress addr = { selector, scope, element };
	m_listeners.fire(selector, scope, element, [&](void* proc, void* ctx) {
		reinterpret_cast<AudioObjectPropertyListenerProc>(proc)(m_myId, 1, &addr, ctx);
	});
}

OSStatus AudioHardwareImpl::setBufferSize(uint32_t bufferSize)
{
	m_bufferSize = bufferSize;
	return noErr;
}

OSStatus AudioHardwareImpl::getCurrentTime(AudioTimeStamp* outTime)
{
	if (!outTime)
		return kAudioHardwareBadPropertySizeError;

	std::lock_guard<std::mutex> guard(m_timeMutex);
	// Documented: kAudioHardwareNotRunningError while the device does not run. GUESS: it runs from its first IO
	// cycle on.
	if (!m_deviceRunning)
		return kAudioHardwareNotRunningError;

	// From the last IO cycle on the time advances with the host clock, for half a second at most, so that a
	// stalled stream does not count on. It does not go back while one stream supplies it, although a new
	// latency estimate can put a cycle before the time that was last returned.
	const UInt64 now = AudioGetCurrentHostTime();
	Float64 sampleTime = m_clockSampleTime;
	if (now > m_clockHostTime)
		sampleTime += std::min(AudioConvertHostTimeToNanos(now - m_clockHostTime) / 1e9, 0.5) * m_clockRate;
	m_returnedSampleTime = sampleTime = std::max(sampleTime, m_returnedSampleTime);

	std::memset(outTime, 0, sizeof(*outTime));
	outTime->mSampleTime = sampleTime;
	outTime->mHostTime = now;
	outTime->mRateScalar = 1.0; // as in the time stamps of the IOProc
	outTime->mFlags = AudioTimeStampFlags(kAudioTimeStampSampleTimeValid | kAudioTimeStampHostTimeValid
		| kAudioTimeStampRateScalarValid);
	return noErr;
}

void AudioHardwareImpl::reportTime(const AudioHardwareStream* stream, const AudioTimeStamp& now, Float64 sampleRate)
{
	std::lock_guard<std::mutex> guard(m_timeMutex);
	if (!m_clockStream)
	{
		m_clockStream = stream;
		m_returnedSampleTime = 0;
	}
	if (m_clockStream != stream)
		return;
	m_clockSampleTime = now.mSampleTime;
	m_clockHostTime = now.mHostTime;
	m_clockRate = sampleRate;
	m_deviceRunning = true;
}

void AudioHardwareImpl::releaseClock(const AudioHardwareStream* stream, bool noneLeft)
{
	std::lock_guard<std::mutex> guard(m_timeMutex);
	// The last time stays until another stream reports, as the device keeps running.
	if (m_clockStream == stream)
		m_clockStream = nullptr;
	if (noneLeft)
	{
		m_clockStream = nullptr;
		m_deviceRunning = false;
	}
}
	
OSStatus AudioHardwareImpl::translateTime(const AudioTimeStamp* inTime, AudioTimeStamp* outTime)
{
	*outTime = *inTime;
	return noErr;
}

OSStatus AudioHardwareImpl::getNearestStartTime(AudioTimeStamp* ioRequestedStartTime, UInt32 inFlags)
{
	std::memset(ioRequestedStartTime, 0, sizeof(*ioRequestedStartTime));
	return noErr;
}
