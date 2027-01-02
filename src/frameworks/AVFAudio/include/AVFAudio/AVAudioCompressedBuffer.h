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

#ifndef AVFAUDIO_AVAUDIOCOMPRESSEDBUFFER_H
#define AVFAUDIO_AVAUDIOCOMPRESSEDBUFFER_H

#import <Foundation/Foundation.h>
#import <AVFAudio/AVAudioBuffer.h>
#import <AVFAudio/AVAudioTypes.h>

NS_ASSUME_NONNULL_BEGIN

// An audio buffer for compressed (non-PCM) formats.
@interface AVAudioCompressedBuffer : AVAudioBuffer <NSCopying>
{
@private
	AVAudioPacketCount _packetCapacity;
	AVAudioPacketCount _packetCount;
	NSInteger _maximumPacketSize;
	uint32_t _byteCapacity;
	uint32_t _byteLength;
	AudioStreamPacketDescription *_packetDescriptions;
}

- (nullable instancetype)initWithFormat:(AVAudioFormat *)format
	packetCapacity:(AVAudioPacketCount)packetCapacity
	maximumPacketSize:(NSInteger)maximumPacketSize;
- (nullable instancetype)initWithFormat:(AVAudioFormat *)format
	packetCapacity:(AVAudioPacketCount)packetCapacity;

@property (nonatomic, readonly) AVAudioPacketCount packetCapacity;
@property (nonatomic) AVAudioPacketCount packetCount;
@property (nonatomic, readonly) NSInteger maximumPacketSize;
@property (nonatomic, readonly) void *data;
@property (nonatomic, readonly) uint32_t byteCapacity;
@property (nonatomic) uint32_t byteLength;
@property (nonatomic, readonly, nullable) AudioStreamPacketDescription *packetDescriptions;

@end

NS_ASSUME_NONNULL_END

#endif
