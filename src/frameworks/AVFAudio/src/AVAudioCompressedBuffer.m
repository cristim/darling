/*
 This file is part of Darling.

 Copyright (C) 2025 Darling Developers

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

#import <AVFAudio/AVAudioCompressedBuffer.h>
#import "AVFAudioStub.h"
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static BOOL formatUsesPacketDescriptions(const AudioStreamBasicDescription *asbd)
{
	return asbd->mBytesPerPacket == 0 || asbd->mFramesPerPacket == 0;
}

@implementation AVAudioCompressedBuffer

- (instancetype)initWithFormat:(AVAudioFormat *)format
	packetCapacity:(AVAudioPacketCount)packetCapacity
	maximumPacketSize:(NSInteger)maximumPacketSize
{
	const AudioStreamBasicDescription *asbd = format.streamDescription;

	if (!asbd || asbd->mFormatID == 0 || asbd->mFormatID == kAudioFormatLinearPCM ||
		asbd->mChannelsPerFrame == 0 || packetCapacity == 0 || maximumPacketSize <= 0 ||
		(uint64_t)packetCapacity > UINT32_MAX / (uint64_t)maximumPacketSize)
	{
		[self release];
		return nil;
	}

	const BOOL needsDescriptions = formatUsesPacketDescriptions(asbd);
	if (!needsDescriptions && (uint64_t)maximumPacketSize < asbd->mBytesPerPacket)
	{
		[self release];
		return nil;
	}
	if (needsDescriptions && (size_t)packetCapacity > SIZE_MAX / sizeof(AudioStreamPacketDescription))
	{
		[self release];
		return nil;
	}

	const uint32_t byteCapacity = (uint32_t)((uint64_t)packetCapacity * (uint64_t)maximumPacketSize);
	const size_t listSize = offsetof(AudioBufferList, mBuffers) + sizeof(AudioBuffer);
	AudioBufferList *list = calloc(1, listSize);
	void *data = calloc(1, byteCapacity);
	AudioStreamPacketDescription *descriptions = needsDescriptions
		? calloc(packetCapacity, sizeof(AudioStreamPacketDescription))
		: NULL;

	const BOOL allocated = list != NULL && data != NULL && (!needsDescriptions || descriptions != NULL);
	if (allocated && (self = [super init]))
	{
		list->mNumberBuffers = 1;
		list->mBuffers[0].mNumberChannels = asbd->mChannelsPerFrame;
		list->mBuffers[0].mData = data;
		list->mBuffers[0].mDataByteSize = 0;

		_format = [format retain];
		_audioBufferList = list;
		_packetCapacity = packetCapacity;
		_packetCount = 0;
		_maximumPacketSize = maximumPacketSize;
		_byteCapacity = byteCapacity;
		_byteLength = 0;
		_packetDescriptions = descriptions;
		return self;
	}

	free(descriptions);
	free(data);
	free(list);
	[self release];
	return nil;
}

- (instancetype)initWithFormat:(AVAudioFormat *)format
	packetCapacity:(AVAudioPacketCount)packetCapacity
{
	const AudioStreamBasicDescription *asbd = format.streamDescription;

	if (!asbd || asbd->mFormatID == 0 || asbd->mFormatID == kAudioFormatLinearPCM ||
		asbd->mChannelsPerFrame == 0 || formatUsesPacketDescriptions(asbd))
	{
		[self release];
		return nil;
	}

	return [self initWithFormat:format
		packetCapacity:packetCapacity
		maximumPacketSize:(NSInteger)asbd->mBytesPerPacket];
}

- (void)dealloc
{
	free(_packetDescriptions);
	if (_audioBufferList)
	{
		if (_audioBufferList->mNumberBuffers > 0)
			free(_audioBufferList->mBuffers[0].mData);
		free(_audioBufferList);
	}
	[super dealloc];
}

- (AVAudioPacketCount)packetCapacity
{
	return _packetCapacity;
}

- (AVAudioPacketCount)packetCount
{
	return _packetCount;
}

- (void)setPacketCount:(AVAudioPacketCount)packetCount
{
	if (packetCount > _packetCapacity)
		packetCount = _packetCapacity;
	_packetCount = packetCount;

	const AudioStreamBasicDescription *asbd = _format.streamDescription;
	if (asbd && !formatUsesPacketDescriptions(asbd))
	{
		uint64_t bytes = (uint64_t)packetCount * (uint64_t)asbd->mBytesPerPacket;
		if (bytes > _byteCapacity)
			bytes = _byteCapacity;
		[self setByteLength:(uint32_t)bytes];
	}
}

- (NSInteger)maximumPacketSize
{
	return _maximumPacketSize;
}

- (void *)data
{
	if (!_audioBufferList || _audioBufferList->mNumberBuffers == 0)
		return NULL;
	return _audioBufferList->mBuffers[0].mData;
}

- (uint32_t)byteCapacity
{
	return _byteCapacity;
}

- (uint32_t)byteLength
{
	return _byteLength;
}

- (void)setByteLength:(uint32_t)byteLength
{
	if (byteLength > _byteCapacity)
		byteLength = _byteCapacity;
	_byteLength = byteLength;

	if (_audioBufferList && _audioBufferList->mNumberBuffers > 0)
		_audioBufferList->mBuffers[0].mDataByteSize = _byteLength;
	if (_mutableAudioBufferList && _mutableAudioBufferList->mNumberBuffers > 0)
		_mutableAudioBufferList->mBuffers[0].mDataByteSize = _byteLength;

	const AudioStreamBasicDescription *asbd = _format.streamDescription;
	if (asbd && !formatUsesPacketDescriptions(asbd))
	{
		AVAudioPacketCount count = _byteLength / asbd->mBytesPerPacket;
		if (count > _packetCapacity)
			count = _packetCapacity;
		_packetCount = count;
	}
}

- (AudioStreamPacketDescription *)packetDescriptions
{
	return _packetDescriptions;
}

- (id)copyWithZone:(NSZone *)zone
{
	AVAudioCompressedBuffer *copy = [[[self class] allocWithZone:zone]
		initWithFormat:_format
		packetCapacity:_packetCapacity
		maximumPacketSize:_maximumPacketSize];
	if (!copy)
		return nil;

	if (_byteLength > 0 && self.data && copy.data)
		memcpy(copy.data, self.data, _byteLength);
	copy.byteLength = _byteLength;
	copy->_packetCount = _packetCount;
	if (_packetDescriptions && copy->_packetDescriptions)
	{
		memcpy(copy->_packetDescriptions, _packetDescriptions,
			(size_t)_packetCapacity * sizeof(AudioStreamPacketDescription));
	}
	return copy;
}

// Methods of the real class that are not implemented yet still have to be accepted.
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
	return AVAudioStubSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
	NSLog(@"Stub called: %@ in %@", NSStringFromSelector([anInvocation selector]), [self class]);
}

@end
