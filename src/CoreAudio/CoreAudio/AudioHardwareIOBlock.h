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

#ifndef AUDIOHARDWAREIOBLOCK_H
#define AUDIOHARDWAREIOBLOCK_H
#include <CoreAudio/AudioHardware.h>

#ifdef __BLOCKS__
#include <atomic>
#include <memory>

// The IOProc that stands behind an ID made from a block. It owns a copy of the block and a
// reference to the queue, and lives as long as the ID or a running stream of it.
class AudioHardwareIOBlock : public std::enable_shared_from_this<AudioHardwareIOBlock>
{
public:
	AudioHardwareIOBlock(dispatch_queue_t queue, AudioDeviceIOBlock block);
	~AudioHardwareIOBlock();

	// The copy that is called: the same pointer for two copies of one heap or global block.
	const void* block() const { return m_block; }

	// An AudioDeviceIOProc whose client data is the AudioHardwareIOBlock.
	static OSStatus ioProc(AudioObjectID inObjectID, const AudioTimeStamp* inNow,
		const AudioBufferList* inInputData, const AudioTimeStamp* inInputTime,
		AudioBufferList* outOutputData, const AudioTimeStamp* inOutputTime, void* inClientData);
private:
	void run(const AudioTimeStamp* inNow, const AudioBufferList* inInputData, const AudioTimeStamp* inInputTime,
		AudioBufferList* outOutputData, const AudioTimeStamp* inOutputTime);

	dispatch_queue_t m_queue;
	AudioDeviceIOBlock m_block;
	// Set while a cycle is on the queue, waiting there or running.
	std::atomic<bool> m_busy{false};
};
#endif

#endif /* AUDIOHARDWAREIOBLOCK_H */
