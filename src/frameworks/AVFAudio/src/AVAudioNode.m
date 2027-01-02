/*
 This file is part of Darling.

 Copyright (C) 2025-2026 Darling Developers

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

#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioChannelLayout.h>
#import <AVFAudio/AVAudioPCMBuffer.h>
#import <AVFAudio/AVAudioTime.h>
#import "AVAudioNodeInternal.h"
#import "AVFAudioStub.h"
#include <Block.h>
#include <stdlib.h>
#include <string.h>

enum {
	AVAudioTapDefaultBufferSize = 1024,
	AVAudioTapMaxBufferSize = 262144,
};

typedef struct AVAudioTapConvCtx {
	const float *data;
	uint32_t frames;
	uint32_t offset;
} AVAudioTapConvCtx;

static OSStatus AVAudioTapConvInput(AudioConverterRef converter, UInt32 *ioNumberDataPackets,
	AudioBufferList *ioData, AudioStreamPacketDescription **outDataPacketDescription, void *userData)
{
	(void)converter;
	(void)outDataPacketDescription;
	AVAudioTapConvCtx *ctx = userData;
	const uint32_t rem = ctx->frames - ctx->offset;
	if (rem == 0)
	{
		*ioNumberDataPackets = 0;
		ioData->mBuffers[0].mData = NULL;
		ioData->mBuffers[0].mDataByteSize = 0;
		return noErr;
	}
	const uint32_t give = *ioNumberDataPackets < rem ? *ioNumberDataPackets : rem;
	ioData->mBuffers[0].mNumberChannels = 2;
	ioData->mBuffers[0].mData = (void *)(ctx->data + (size_t)ctx->offset * 2);
	ioData->mBuffers[0].mDataByteSize = give * 2 * sizeof(float);
	ctx->offset += give;
	*ioNumberDataPackets = give;
	return noErr;
}

static AVAudioPCMBuffer *AVAudioTapMakeBuffer(const float *interleavedStereo, uint32_t frames,
	double sampleRate, AVAudioFormat *outFormat)
{
	if (!outFormat || frames == 0)
		return nil;

	if (outFormat.commonFormat == AVAudioPCMFormatFloat32 && outFormat.channelCount == 2
			&& outFormat.sampleRate == sampleRate)
	{
		AVAudioPCMBuffer *buf = [[AVAudioPCMBuffer alloc] initWithPCMFormat:outFormat frameCapacity:frames];
		if (!buf)
			return nil;
		buf.frameLength = frames;
		if (outFormat.interleaved)
		{
			memcpy(buf.mutableAudioBufferList->mBuffers[0].mData, interleavedStereo,
				(size_t)frames * 2 * sizeof(float));
		}
		else
		{
			float *const *ch = buf.floatChannelData;
			for (uint32_t f = 0; f < frames; f++)
			{
				ch[0][f] = interleavedStereo[f * 2 + 0];
				ch[1][f] = interleavedStereo[f * 2 + 1];
			}
		}
		return buf;
	}

	AudioStreamBasicDescription inAsbd = {0};
	inAsbd.mSampleRate = sampleRate;
	inAsbd.mFormatID = kAudioFormatLinearPCM;
	inAsbd.mFormatFlags = kAudioFormatFlagsNativeFloatPacked;
	inAsbd.mChannelsPerFrame = 2;
	inAsbd.mBitsPerChannel = 32;
	inAsbd.mFramesPerPacket = 1;
	inAsbd.mBytesPerFrame = 8;
	inAsbd.mBytesPerPacket = 8;

	AudioConverterRef converter = NULL;
	if (AudioConverterNew(&inAsbd, outFormat.streamDescription, &converter) != noErr || !converter)
		return nil;

	const double outRate = outFormat.sampleRate > 0.0 ? outFormat.sampleRate : sampleRate;
	AVAudioFrameCount outCap = (AVAudioFrameCount)((double)frames * (outRate / sampleRate) + 16.0);
	if (outCap < frames)
		outCap = frames;

	AVAudioPCMBuffer *buf = [[AVAudioPCMBuffer alloc] initWithPCMFormat:outFormat frameCapacity:outCap];
	if (!buf)
	{
		AudioConverterDispose(converter);
		return nil;
	}
	buf.frameLength = outCap;

	AVAudioTapConvCtx ctx = { .data = interleavedStereo, .frames = frames, .offset = 0 };
	UInt32 outPackets = outCap;
	OSStatus err = AudioConverterFillComplexBuffer(converter, AVAudioTapConvInput, &ctx,
		&outPackets, buf.mutableAudioBufferList, NULL);
	AudioConverterDispose(converter);
	if (err != noErr || outPackets == 0)
	{
		[buf release];
		return nil;
	}
	buf.frameLength = outPackets;
	return buf;
}

void AVAudioNodeDeliverTap(AVAudioNode *node, const float *interleavedStereo, uint32_t frames,
	double sampleRate, int64_t sampleTime)
{
	if (!node || !interleavedStereo || frames == 0 || sampleRate <= 0.0)
		return;
	AVAudioNodeImpl *impl = AVAudioNodeGetImpl(node);
	if (!impl || !atomic_load_explicit(&impl->hasTap, memory_order_acquire))
		return;

	pthread_mutex_lock(&impl->lock);
	if (!impl->tapBlock || impl->tapBus != 0)
	{
		pthread_mutex_unlock(&impl->lock);
		return;
	}

	if (impl->tapAccumRate != sampleRate)
	{
		impl->tapAccumFrames = 0;
		impl->tapSampleTimeValid = false;
		impl->tapAccumRate = sampleRate;
	}
	if (!impl->tapSampleTimeValid || impl->tapAccumFrames == 0)
	{
		impl->tapSampleTime = sampleTime;
		impl->tapSampleTimeValid = true;
	}

	const uint32_t needed = impl->tapAccumFrames + frames;
	if (needed > impl->tapAccumCap)
	{
		uint32_t newCap = impl->tapAccumCap ? impl->tapAccumCap : AVAudioTapDefaultBufferSize;
		while (newCap < needed)
			newCap *= 2;
		float *grown = realloc(impl->tapAccum, (size_t)newCap * 2 * sizeof(float));
		if (!grown)
		{
			pthread_mutex_unlock(&impl->lock);
			return;
		}
		impl->tapAccum = grown;
		impl->tapAccumCap = newCap;
	}
	memcpy(impl->tapAccum + (size_t)impl->tapAccumFrames * 2, interleavedStereo,
		(size_t)frames * 2 * sizeof(float));
	impl->tapAccumFrames += frames;

	const uint64_t gen = impl->tapGeneration;
	while (impl->tapBlock && impl->tapBus == 0 && impl->tapGeneration == gen
			&& impl->tapAccumFrames >= impl->tapBufferSize)
	{
		const AVAudioFrameCount chunkFrames = impl->tapBufferSize;
		float *chunkData = malloc((size_t)chunkFrames * 2 * sizeof(float));
		if (!chunkData)
			break;
		memcpy(chunkData, impl->tapAccum, (size_t)chunkFrames * 2 * sizeof(float));
		const uint32_t rem = impl->tapAccumFrames - chunkFrames;
		if (rem > 0)
			memmove(impl->tapAccum, impl->tapAccum + (size_t)chunkFrames * 2,
				(size_t)rem * 2 * sizeof(float));
		impl->tapAccumFrames = rem;

		const int64_t chunkStart = impl->tapSampleTime;
		impl->tapSampleTime += chunkFrames;

		AVAudioNodeTapBlock block = Block_copy(impl->tapBlock);
		AVAudioFormat *outFormat = [impl->tapFormat retain];
		if (!outFormat)
			outFormat = [[impl->outputFormats objectForKey:@(0)] retain];
		pthread_mutex_unlock(&impl->lock);

		@autoreleasepool
		{
			AVAudioFormat *fmt = outFormat ? outFormat : AVAudioDefaultStereoFormat(sampleRate);
			AVAudioPCMBuffer *pcmBuffer = AVAudioTapMakeBuffer(chunkData, chunkFrames, sampleRate, fmt);
			if (pcmBuffer)
			{
				const double outRate = fmt.sampleRate > 0.0 ? fmt.sampleRate : sampleRate;
				const AVAudioFramePosition outTime = (outRate == sampleRate)
					? chunkStart
					: (AVAudioFramePosition)((double)chunkStart * outRate / sampleRate);
				AVAudioTime *when = [AVAudioTime timeWithSampleTime:outTime atRate:outRate];
				block(pcmBuffer, when);
				[pcmBuffer release];
			}
		}

		[outFormat release];
		Block_release(block);
		free(chunkData);

		pthread_mutex_lock(&impl->lock);
	}
	pthread_mutex_unlock(&impl->lock);
}

AVAudioNodeImpl *AVAudioNodeGetImpl(AVAudioNode *node)
{
	return node ? (AVAudioNodeImpl *)[node _nodeImpl] : NULL;
}

AVAudioFormat *AVAudioDefaultStereoFormat(double sampleRate)
{
	AVAudioChannelLayout *layout = [AVAudioChannelLayout layoutWithLayoutTag:kAudioChannelLayoutTag_Stereo];
	return [[[AVAudioFormat alloc] initWithCommonFormat:AVAudioPCMFormatFloat32
		sampleRate:(sampleRate > 0 ? sampleRate : 48000.0)
		interleaved:NO
		channelLayout:layout] autorelease];
}

void AVAudioNodeSetFormat(AVAudioNode *node, BOOL isInput, AVAudioNodeBus bus, AVAudioFormat *format)
{
	AVAudioNodeImpl *impl = AVAudioNodeGetImpl(node);
	if (!impl)
		return;
	pthread_mutex_lock(&impl->lock);
	NSMutableDictionary *dict = isInput ? impl->inputFormats : impl->outputFormats;
	if (format)
		[dict setObject:format forKey:@(bus)];
	else
		[dict removeObjectForKey:@(bus)];
	pthread_mutex_unlock(&impl->lock);
}

@implementation AVAudioNode

- (instancetype)init
{
	if (!(self = [super init]))
		return nil;
	AVAudioNodeImpl *impl = calloc(1, sizeof(AVAudioNodeImpl));
	if (!impl)
	{
		[self release];
		return nil;
	}
	pthread_mutex_init(&impl->lock, NULL);
	atomic_init(&impl->volume, 1.0f);
	atomic_init(&impl->pan, 0.0f);
	atomic_init(&impl->hasTap, false);
	impl->inputFormats = [[NSMutableDictionary alloc] init];
	impl->outputFormats = [[NSMutableDictionary alloc] init];
	_impl = impl;
	return self;
}

- (void *)_nodeImpl
{
	return _impl;
}

- (void)dealloc
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	_impl = NULL;
	if (impl)
	{
		if (impl->audioUnit)
		{
			AudioUnitUninitialize(impl->audioUnit);
			AudioComponentInstanceDispose(impl->audioUnit);
			impl->audioUnit = NULL;
		}
		if (impl->renderBlock)
		{
			Block_release(impl->renderBlock);
			impl->renderBlock = nil;
		}
		if (impl->receiverBlock)
			Block_release(impl->receiverBlock);
		if (impl->tapBlock)
			Block_release(impl->tapBlock);
		[impl->tapFormat release];
		free(impl->tapAccum);
		[impl->blockFormat release];
		[impl->inputFormats release];
		[impl->outputFormats release];
		objc_destroyWeak(&impl->weakEngine);
		pthread_mutex_destroy(&impl->lock);
		free(impl);
	}
	[super dealloc];
}

- (AVAudioEngine *)engine
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return nil;
	pthread_mutex_lock(&impl->lock);
	AVAudioEngine *engine = impl->engine;
	pthread_mutex_unlock(&impl->lock);
	return engine;
}

- (NSUInteger)numberOfInputs
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return 0;
	pthread_mutex_lock(&impl->lock);
	NSUInteger count = [impl->inputFormats count];
	pthread_mutex_unlock(&impl->lock);
	return count;
}

- (NSUInteger)numberOfOutputs
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return 0;
	pthread_mutex_lock(&impl->lock);
	NSUInteger count = [impl->outputFormats count];
	pthread_mutex_unlock(&impl->lock);
	return count;
}

- (float)volume
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	return impl ? atomic_load_explicit(&impl->volume, memory_order_relaxed) : 0.0f;
}

- (void)setVolume:(float)volume
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (impl)
	{
		float clamped = !(volume >= 0.0f) ? 0.0f : volume;
		atomic_store_explicit(&impl->volume, clamped, memory_order_relaxed);
	}
}

- (float)pan
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	return impl ? atomic_load_explicit(&impl->pan, memory_order_relaxed) : 0.0f;
}

- (void)setPan:(float)pan
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (impl)
	{
		float clamped = pan < -1.0f ? -1.0f : (pan > 1.0f ? 1.0f : pan);
		atomic_store_explicit(&impl->pan, clamped, memory_order_relaxed);
	}
}

- (AVAudioFormat *)outputFormatForBus:(AVAudioNodeBus)bus
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return AVAudioDefaultStereoFormat(44100.0);
	pthread_mutex_lock(&impl->lock);
	AVAudioFormat *fmt = [[impl->outputFormats objectForKey:@(bus)] retain];
	pthread_mutex_unlock(&impl->lock);
	return fmt ? [fmt autorelease] : AVAudioDefaultStereoFormat(44100.0);
}

- (AVAudioFormat *)inputFormatForBus:(AVAudioNodeBus)bus
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return AVAudioDefaultStereoFormat(44100.0);
	pthread_mutex_lock(&impl->lock);
	AVAudioFormat *fmt = [[impl->inputFormats objectForKey:@(bus)] retain];
	pthread_mutex_unlock(&impl->lock);
	return fmt ? [fmt autorelease] : AVAudioDefaultStereoFormat(44100.0);
}

- (void)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat *)format block:(AVAudioNodeTapBlock)tapBlock
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl || !tapBlock)
		return;
	if (bufferSize == 0)
		bufferSize = AVAudioTapDefaultBufferSize;
	else if (bufferSize > AVAudioTapMaxBufferSize)
		bufferSize = AVAudioTapMaxBufferSize;

	AVAudioNodeTapBlock copiedBlock = Block_copy(tapBlock);
	AVAudioFormat *retainedFormat = [format retain];

	pthread_mutex_lock(&impl->lock);
	AVAudioNodeTapBlock oldBlock = impl->tapBlock;
	AVAudioFormat *oldFormat = impl->tapFormat;
	impl->tapBlock = copiedBlock;
	impl->tapBus = bus;
	impl->tapBufferSize = bufferSize;
	impl->tapFormat = retainedFormat;
	impl->tapAccumFrames = 0;
	impl->tapAccumRate = 0.0;
	impl->tapSampleTime = 0;
	impl->tapSampleTimeValid = false;
	impl->tapGeneration++;
	atomic_store_explicit(&impl->hasTap, true, memory_order_release);
	pthread_mutex_unlock(&impl->lock);

	if (oldBlock)
		Block_release(oldBlock);
	[oldFormat release];
}

- (void)removeTapOnBus:(AVAudioNodeBus)bus
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return;

	AVAudioNodeTapBlock oldBlock = nil;
	AVAudioFormat *oldFormat = nil;
	pthread_mutex_lock(&impl->lock);
	if (impl->tapBlock && impl->tapBus == bus)
	{
		atomic_store_explicit(&impl->hasTap, false, memory_order_release);
		oldBlock = impl->tapBlock;
		oldFormat = impl->tapFormat;
		impl->tapBlock = nil;
		impl->tapFormat = nil;
		impl->tapAccumFrames = 0;
		impl->tapSampleTime = 0;
		impl->tapSampleTimeValid = false;
		impl->tapGeneration++;
	}
	pthread_mutex_unlock(&impl->lock);

	if (oldBlock)
		Block_release(oldBlock);
	[oldFormat release];
}

- (void)reset
{
	AVAudioNodeImpl *impl = (AVAudioNodeImpl *)_impl;
	if (!impl)
		return;
	pthread_mutex_lock(&impl->lock);
	impl->sampleTime = 0;
	impl->tapAccumFrames = 0;
	impl->tapSampleTime = 0;
	impl->tapSampleTimeValid = false;
	impl->tapGeneration++;
	pthread_mutex_unlock(&impl->lock);
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
	return AVAudioStubSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
	NSLog(@"Stub called: %@ in %@", NSStringFromSelector([anInvocation selector]), [self class]);
}

@end
