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

// IOBlocks (AudioDeviceCreateIOProcIDWithBlock). Without a queue the block is called on the IO
// thread. With a queue it is dispatched and the IO thread waits for it, as its output has to be
// there when the cycle ends.
//
// Unlike macOS, the wait is bounded. A queue can be busy with a call that itself waits for the IO
// thread (AudioDeviceStop or AudioDeviceDestroyIOProcID on that queue, or in the block), which would
// never end otherwise; on macOS 26.7.3 a Stop or Destroy on the block's serial queue does not
// return. The queued block therefore works on copies of the buffers: a cycle that is given up on
// leaves nothing behind that it could still touch.

#include "AudioHardwareIOBlock.h"
#include <dispatch/dispatch.h>
#include <Block.h>
#include <algorithm>
#include <cstddef>
#include <cstring>
#include <vector>

namespace
{

const int64_t kQueueWaitNanoseconds = 500 * NSEC_PER_MSEC;

class BufferListCopy
{
public:
	explicit BufferListCopy(const AudioBufferList* source)
	: m_list(offsetof(AudioBufferList, mBuffers) + source->mNumberBuffers * sizeof(AudioBuffer))
	, m_data(source->mNumberBuffers)
	{
		memcpy(m_list.data(), source, m_list.size());
		for (UInt32 i = 0; i < source->mNumberBuffers; i++)
		{
			const AudioBuffer& buffer = source->mBuffers[i];
			if (!buffer.mData)
				continue;
			const char* bytes = static_cast<const char*>(buffer.mData);
			m_data[i].assign(bytes, bytes + buffer.mDataByteSize);
			list()->mBuffers[i].mData = m_data[i].data();
		}
	}

	AudioBufferList* list() { return reinterpret_cast<AudioBufferList*>(m_list.data()); }

	// Hands back what was written: the samples and the sizes, which may have been made smaller.
	void copyTo(AudioBufferList* target)
	{
		for (UInt32 i = 0; i < target->mNumberBuffers; i++)
		{
			AudioBuffer& buffer = target->mBuffers[i];
			buffer.mDataByteSize = std::min(buffer.mDataByteSize, list()->mBuffers[i].mDataByteSize);
			if (buffer.mData)
				memcpy(buffer.mData, m_data[i].data(), buffer.mDataByteSize);
		}
	}
private:
	std::vector<char> m_list;
	std::vector<std::vector<char>> m_data;
};

// One cycle on its way through the queue.
struct IOCycle
{
	IOCycle(const AudioTimeStamp* inNow, const AudioBufferList* inInputData, const AudioTimeStamp* inInputTime,
		const AudioBufferList* outOutputData, const AudioTimeStamp* inOutputTime)
	: now(*inNow), inputTime(*inInputTime), outputTime(*inOutputTime)
	, input(inInputData), output(outOutputData), done(dispatch_semaphore_create(0))
	{
	}
	~IOCycle() { dispatch_release(done); }

	AudioTimeStamp now, inputTime, outputTime;
	BufferListCopy input, output;
	dispatch_semaphore_t done;
	// Taken by whoever comes first: the queue to run the block, or the IO thread to give up.
	std::atomic<bool> claimed{false};
};

}

AudioHardwareIOBlock::AudioHardwareIOBlock(dispatch_queue_t queue, AudioDeviceIOBlock block)
: m_queue(queue), m_block(Block_copy(block))
{
	if (m_queue)
		dispatch_retain(m_queue);
}

AudioHardwareIOBlock::~AudioHardwareIOBlock()
{
	Block_release(m_block);
	if (m_queue)
		dispatch_release(m_queue);
}

OSStatus AudioHardwareIOBlock::ioProc(AudioObjectID, const AudioTimeStamp* inNow,
	const AudioBufferList* inInputData, const AudioTimeStamp* inInputTime,
	AudioBufferList* outOutputData, const AudioTimeStamp* inOutputTime, void* inClientData)
{
	static_cast<AudioHardwareIOBlock*>(inClientData)->run(inNow, inInputData, inInputTime, outOutputData, inOutputTime);
	return kAudioHardwareNoError;
}

void AudioHardwareIOBlock::run(const AudioTimeStamp* inNow, const AudioBufferList* inInputData,
	const AudioTimeStamp* inInputTime, AudioBufferList* outOutputData, const AudioTimeStamp* inOutputTime)
{
	// A stream of one direction has nothing for the other: a zeroed time stamp, as documented,
	// and (GUESS) an empty buffer list in its place.
	static const AudioTimeStamp noTime = {};
	AudioBufferList noBuffers = {};
	if (!inInputData)
		inInputData = &noBuffers;
	if (!inInputTime)
		inInputTime = &noTime;
	if (!outOutputData)
		outOutputData = &noBuffers;
	if (!inOutputTime)
		inOutputTime = &noTime;

	// An IOBlock gets zeroed output buffers.
	for (UInt32 i = 0; i < outOutputData->mNumberBuffers; i++)
	{
		if (outOutputData->mBuffers[i].mData)
			memset(outOutputData->mBuffers[i].mData, 0, outOutputData->mBuffers[i].mDataByteSize);
	}

	if (!m_queue)
	{
		m_block(inNow, inInputData, inInputTime, outOutputData, inOutputTime);
		return;
	}
	// One cycle at a time: while one is still on the queue, don't add to it or wait again. This
	// cycle stays silent and its input is dropped.
	if (m_busy.exchange(true))
		return;

	auto cycle = std::make_shared<IOCycle>(inNow, inInputData, inInputTime, outOutputData, inOutputTime);
	auto self = shared_from_this();
	dispatch_async(m_queue, ^{
		if (cycle->claimed.exchange(true))
		{
			self->m_busy = false;
			return;
		}
		self->m_block(&cycle->now, cycle->input.list(), &cycle->inputTime, cycle->output.list(), &cycle->outputTime);
		// Before the signal, so that the next cycle does not find it still set.
		self->m_busy = false;
		dispatch_semaphore_signal(cycle->done);
	});

	if (dispatch_semaphore_wait(cycle->done, dispatch_time(DISPATCH_TIME_NOW, kQueueWaitNanoseconds)) == 0)
	{
		cycle->output.copyTo(outOutputData);
		return;
	}
	// Given up: if the block has not started, it is not to be called later.
	cycle->claimed.exchange(true);
}
