// CFLAGS: -framework Foundation -framework AVFAudio -framework CoreAudio
// Copyright (C) 2026 Darling developers
//
// Tests AVAudioCompressedBuffer inheritance, VBR/CBR initialization, AudioBufferList sync,
// clamping, invalid argument rejection, and NSCopying deep-copy behavior.
// Prints PASS and exits 0 on success, or FAIL lines and exits 1 on failure.
#import <AVFAudio/AVFAudio.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static AVAudioFormat *makeAACFormat(void)
{
	AudioStreamBasicDescription asbd;
	memset(&asbd, 0, sizeof(asbd));
	asbd.mSampleRate = 44100.0;
	asbd.mFormatID = kAudioFormatMPEG4AAC;
	asbd.mBytesPerPacket = 0;
	asbd.mFramesPerPacket = 1024;
	asbd.mChannelsPerFrame = 2;
	return [[[AVAudioFormat alloc] initWithStreamDescription:&asbd] autorelease];
}

static AVAudioFormat *makeCBRFormat(AudioFormatID formatID, double sampleRate, UInt32 channels, UInt32 bytesPerPacket)
{
	AudioStreamBasicDescription asbd;
	memset(&asbd, 0, sizeof(asbd));
	asbd.mSampleRate = sampleRate;
	asbd.mFormatID = formatID;
	asbd.mBytesPerPacket = bytesPerPacket;
	asbd.mFramesPerPacket = 1;
	asbd.mBytesPerFrame = bytesPerPacket;
	asbd.mChannelsPerFrame = channels;
	asbd.mBitsPerChannel = (bytesPerPacket / channels) * 8;
	return [[[AVAudioFormat alloc] initWithStreamDescription:&asbd] autorelease];
}

static void testVBRFormat(void)
{
	AVAudioFormat *aac = makeAACFormat();
	CHECK(aac != nil);

	// CBR-only convenience initializer must fail for VBR format.
	AVAudioCompressedBuffer *cbrFail = [[[AVAudioCompressedBuffer alloc] initWithFormat:aac packetCapacity:8] autorelease];
	CHECK(cbrFail == nil);

	AVAudioCompressedBuffer *buf = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:aac packetCapacity:8 maximumPacketSize:768] autorelease];
	CHECK(buf != nil);
	CHECK([buf isKindOfClass:[AVAudioBuffer class]]);
	CHECK([buf.format isEqual:aac]);
	CHECK(buf.packetCapacity == 8);
	CHECK(buf.packetCount == 0);
	CHECK(buf.maximumPacketSize == 768);
	CHECK(buf.byteCapacity == 8 * 768);
	CHECK(buf.byteLength == 0);
	CHECK(buf.data != NULL);
	CHECK(buf.packetDescriptions != NULL);

	const AudioBufferList *abl = buf.audioBufferList;
	CHECK(abl != NULL);
	CHECK(abl->mNumberBuffers == 1);
	CHECK(abl->mBuffers[0].mNumberChannels == 2);
	CHECK(abl->mBuffers[0].mData == buf.data);
	CHECK(abl->mBuffers[0].mDataByteSize == 0);

	AudioBufferList *mabl = buf.mutableAudioBufferList;
	CHECK(mabl != NULL);
	CHECK(mabl != abl);
	CHECK(mabl->mNumberBuffers == 1);
	CHECK(mabl->mBuffers[0].mData == buf.data);
	CHECK(mabl->mBuffers[0].mDataByteSize == 0);

	// Write payload bytes and packet descriptions, then update byteLength and packetCount.
	uint8_t *bytes = (uint8_t *)buf.data;
	for (uint32_t i = 0; i < 300; i++)
		bytes[i] = (uint8_t)(i & 0xFF);

	buf.packetDescriptions[0].mStartOffset = 0;
	buf.packetDescriptions[0].mVariableFramesInPacket = 0;
	buf.packetDescriptions[0].mDataByteSize = 180;
	buf.packetDescriptions[1].mStartOffset = 180;
	buf.packetDescriptions[1].mVariableFramesInPacket = 0;
	buf.packetDescriptions[1].mDataByteSize = 120;

	buf.byteLength = 300;
	buf.packetCount = 2;

	CHECK(buf.byteLength == 300);
	CHECK(buf.packetCount == 2);
	CHECK(buf.audioBufferList->mBuffers[0].mDataByteSize == 300);
	CHECK(buf.mutableAudioBufferList->mBuffers[0].mDataByteSize == 300);
	CHECK(buf.packetDescriptions[0].mDataByteSize == 180);
	CHECK(buf.packetDescriptions[1].mStartOffset == 180);
	CHECK(buf.packetDescriptions[1].mDataByteSize == 120);

	// Clamping byteLength > byteCapacity and packetCount > packetCapacity.
	buf.byteLength = buf.byteCapacity + 500;
	CHECK(buf.byteLength == buf.byteCapacity);
	CHECK(buf.audioBufferList->mBuffers[0].mDataByteSize == buf.byteCapacity);
	CHECK(buf.mutableAudioBufferList->mBuffers[0].mDataByteSize == buf.byteCapacity);

	buf.packetCount = buf.packetCapacity + 10;
	CHECK(buf.packetCount == buf.packetCapacity);
}

static void testCBRFormat(void)
{
	AVAudioFormat *ulaw = makeCBRFormat(kAudioFormatULaw, 44100.0, 2, 2);
	CHECK(ulaw != nil);

	AVAudioCompressedBuffer *buf = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:ulaw packetCapacity:64] autorelease];
	CHECK(buf != nil);
	CHECK([buf isKindOfClass:[AVAudioBuffer class]]);
	CHECK(buf.packetDescriptions == NULL);
	CHECK(buf.packetCapacity == 64);
	CHECK(buf.maximumPacketSize == 2);
	CHECK(buf.byteCapacity == 128);
	CHECK(buf.byteLength == 0);
	CHECK(buf.packetCount == 0);
	CHECK(buf.data != NULL);
	CHECK(buf.audioBufferList->mNumberBuffers == 1);
	CHECK(buf.audioBufferList->mBuffers[0].mNumberChannels == 2);
	CHECK(buf.audioBufferList->mBuffers[0].mDataByteSize == 0);

	// Setting packetCount updates byteLength and AudioBufferList sizes for CBR.
	buf.packetCount = 25;
	CHECK(buf.packetCount == 25);
	CHECK(buf.byteLength == 50);
	CHECK(buf.audioBufferList->mBuffers[0].mDataByteSize == 50);
	CHECK(buf.mutableAudioBufferList->mBuffers[0].mDataByteSize == 50);

	// Clamping packetCount also clamps byteLength to byteCapacity.
	buf.packetCount = 100;
	CHECK(buf.packetCount == 64);
	CHECK(buf.byteLength == 128);
	CHECK(buf.audioBufferList->mBuffers[0].mDataByteSize == 128);
	CHECK(buf.mutableAudioBufferList->mBuffers[0].mDataByteSize == 128);

	// Setting byteLength updates packetCount and AudioBufferList sizes for CBR.
	buf.byteLength = 30;
	CHECK(buf.byteLength == 30);
	CHECK(buf.packetCount == 15);
	CHECK(buf.audioBufferList->mBuffers[0].mDataByteSize == 30);
	CHECK(buf.mutableAudioBufferList->mBuffers[0].mDataByteSize == 30);

	buf.byteLength = 0;
	CHECK(buf.byteLength == 0);
	CHECK(buf.packetCount == 0);

	// CBR buffer with maximumPacketSize > mBytesPerPacket clamps packetCount on setByteLength:.
	AVAudioCompressedBuffer *wideCbr = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:ulaw packetCapacity:10 maximumPacketSize:4] autorelease];
	CHECK(wideCbr != nil);
	CHECK(wideCbr.packetDescriptions == NULL);
	CHECK(wideCbr.byteCapacity == 40);
	wideCbr.byteLength = 40;
	CHECK(wideCbr.byteLength == 40);
	CHECK(wideCbr.packetCount == 10);

	AVAudioFormat *alaw = makeCBRFormat(kAudioFormatALaw, 8000.0, 2, 2);
	AVAudioCompressedBuffer *alawBuf = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:alaw packetCapacity:16] autorelease];
	CHECK(alawBuf != nil);
	CHECK(alawBuf.packetDescriptions == NULL);
	CHECK(alawBuf.maximumPacketSize == 2);
	CHECK(alawBuf.byteCapacity == 32);
}

static void testInvalidInputs(void)
{
	AVAudioFormat *aac = makeAACFormat();
	AVAudioFormat *ulaw = makeCBRFormat(kAudioFormatULaw, 44100.0, 2, 2);
	AVAudioFormat *pcm = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100.0 channels:2] autorelease];
	CHECK(pcm != nil);

	// nil format
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:(AVAudioFormat *)nil packetCapacity:8 maximumPacketSize:64] autorelease] == nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:(AVAudioFormat *)nil packetCapacity:8] autorelease] == nil);

	// Linear PCM format rejected
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:pcm packetCapacity:8 maximumPacketSize:64] autorelease] == nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:pcm packetCapacity:8] autorelease] == nil);

	// Zero or negative maximumPacketSize
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:aac packetCapacity:8 maximumPacketSize:0] autorelease] == nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:aac packetCapacity:8 maximumPacketSize:-16] autorelease] == nil);

	// Zero packetCapacity
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:aac packetCapacity:0 maximumPacketSize:64] autorelease] == nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:ulaw packetCapacity:0] autorelease] == nil);

	// Format with mFormatID == 0 rejected
	AudioStreamBasicDescription zeroFmt;
	memset(&zeroFmt, 0, sizeof(zeroFmt));
	zeroFmt.mSampleRate = 44100.0;
	zeroFmt.mChannelsPerFrame = 2;
	zeroFmt.mBytesPerPacket = 2;
	zeroFmt.mFramesPerPacket = 1;
	AVAudioFormat *zeroIdFormat = [[[AVAudioFormat alloc] initWithStreamDescription:&zeroFmt] autorelease];
	CHECK(zeroIdFormat != nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:zeroIdFormat packetCapacity:8 maximumPacketSize:64] autorelease] == nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:zeroIdFormat packetCapacity:8] autorelease] == nil);

	// CBR with maximumPacketSize < mBytesPerPacket rejected
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:ulaw packetCapacity:8 maximumPacketSize:1] autorelease] == nil);

	// Overflow packetCapacity * maximumPacketSize > UINT32_MAX (both 32-bit and 64-bit)
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:aac packetCapacity:0x400000 maximumPacketSize:1024] autorelease] == nil);
	CHECK([[[AVAudioCompressedBuffer alloc] initWithFormat:aac packetCapacity:3 maximumPacketSize:NSIntegerMax] autorelease] == nil);
}

static void testCopying(void)
{
	// VBR copy
	AVAudioFormat *aac = makeAACFormat();
	AVAudioCompressedBuffer *orig = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:aac packetCapacity:4 maximumPacketSize:256] autorelease];
	CHECK(orig != nil);

	uint8_t *origBytes = (uint8_t *)orig.data;
	for (uint32_t i = 0; i < 64; i++)
		origBytes[i] = (uint8_t)(0xA0 + i);
	orig.byteLength = 64;
	orig.packetCount = 2;
	orig.packetDescriptions[0].mStartOffset = 0;
	orig.packetDescriptions[0].mDataByteSize = 32;
	orig.packetDescriptions[1].mStartOffset = 32;
	orig.packetDescriptions[1].mDataByteSize = 32;

	AVAudioCompressedBuffer *copy = [[orig copy] autorelease];
	CHECK(copy != nil);
	CHECK(copy != orig);
	CHECK([copy isKindOfClass:[AVAudioCompressedBuffer class]]);
	CHECK([copy.format isEqual:orig.format]);
	CHECK(copy.packetCapacity == orig.packetCapacity);
	CHECK(copy.maximumPacketSize == orig.maximumPacketSize);
	CHECK(copy.byteCapacity == orig.byteCapacity);
	CHECK(copy.byteLength == 64);
	CHECK(copy.packetCount == 2);
	CHECK(copy.audioBufferList->mBuffers[0].mDataByteSize == 64);
	CHECK(copy.data != orig.data);
	CHECK(copy.packetDescriptions != NULL && copy.packetDescriptions != orig.packetDescriptions);
	CHECK(memcmp(copy.data, orig.data, 64) == 0);
	CHECK(copy.packetDescriptions[0].mDataByteSize == 32);
	CHECK(copy.packetDescriptions[1].mStartOffset == 32);
	CHECK(copy.packetDescriptions[1].mDataByteSize == 32);

	// Mutate original and ensure copy is independent.
	origBytes[0] = 0x00;
	orig.packetDescriptions[0].mDataByteSize = 999;
	orig.byteLength = 10;
	orig.packetCount = 1;
	CHECK(((uint8_t *)copy.data)[0] == 0xA0);
	CHECK(copy.packetDescriptions[0].mDataByteSize == 32);
	CHECK(copy.byteLength == 64);
	CHECK(copy.packetCount == 2);

	// CBR copy
	AVAudioFormat *ulaw = makeCBRFormat(kAudioFormatULaw, 44100.0, 2, 2);
	AVAudioCompressedBuffer *cbr = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:ulaw packetCapacity:16] autorelease];
	CHECK(cbr != nil);
	memset(cbr.data, 0x5A, 20);
	cbr.packetCount = 10;

	AVAudioCompressedBuffer *cbrCopy = [[cbr copy] autorelease];
	CHECK(cbrCopy != nil);
	CHECK(cbrCopy != cbr);
	CHECK(cbrCopy.packetDescriptions == NULL);
	CHECK(cbrCopy.packetCount == 10);
	CHECK(cbrCopy.byteLength == 20);
	CHECK(cbrCopy.data != cbr.data);
	CHECK(memcmp(cbrCopy.data, cbr.data, 20) == 0);

	((uint8_t *)cbr.data)[0] = 0x11;
	CHECK(((uint8_t *)cbrCopy.data)[0] == 0x5A);

	// Empty-buffer copy (byteLength == 0, packetCount == 0)
	AVAudioCompressedBuffer *emptyVbr = [[[AVAudioCompressedBuffer alloc]
		initWithFormat:aac packetCapacity:4 maximumPacketSize:128] autorelease];
	CHECK(emptyVbr != nil);
	AVAudioCompressedBuffer *emptyVbrCopy = [[emptyVbr copy] autorelease];
	CHECK(emptyVbrCopy != nil && emptyVbrCopy != emptyVbr);
	CHECK(emptyVbrCopy.byteLength == 0 && emptyVbrCopy.packetCount == 0);
	CHECK(emptyVbrCopy.audioBufferList->mBuffers[0].mDataByteSize == 0);
	CHECK(emptyVbrCopy.data != NULL && emptyVbrCopy.data != emptyVbr.data);
	CHECK(emptyVbrCopy.packetDescriptions != NULL && emptyVbrCopy.packetDescriptions != emptyVbr.packetDescriptions);
}

int main(void)
{
	@autoreleasepool {
		testVBRFormat();
		testCBRFormat();
		testInvalidInputs();
		testCopying();
	}
	if (g_failures == 0)
		printf("PASS\n");
	return g_failures ? 1 : 0;
}
