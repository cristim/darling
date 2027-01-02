// Copyright (C) 2026 Darling developers
//
// Guest test for AVAudioNode audio taps (installTapOnBus:bufferSize:format:block: and
// removeTapOnBus:) using AVAudioEngine offline manual rendering mode:
//   guest-cc.sh -o avfaudio-node-tap tests/avfaudio-node-tap.m -framework Foundation -framework AVFAudio -framework CoreAudio
#import <AVFAudio/AVFAudio.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static AVAudioSourceNode *makeConstSource(AVAudioFormat *fmt, float leftVal, float rightVal)
{
	return [[[AVAudioSourceNode alloc] initWithFormat:fmt renderBlock:
		^OSStatus(BOOL *isSilence, const AudioTimeStamp *timestamp,
			AVAudioFrameCount frameCount, AudioBufferList *outputData) {
			(void)timestamp;
			*isSilence = NO;
			if (outputData->mNumberBuffers >= 2)
			{
				float *l = (float *)outputData->mBuffers[0].mData;
				float *r = (float *)outputData->mBuffers[1].mData;
				for (AVAudioFrameCount f = 0; f < frameCount; f++)
				{
					l[f] = leftVal;
					r[f] = rightVal;
				}
			}
			return noErr;
		}] autorelease];
}

static AVAudioEngine *makeOfflineEngine(AVAudioFormat *fmt, AVAudioFrameCount maxFrames)
{
	AVAudioEngine *engine = [[AVAudioEngine alloc] init];
	NSError *err = nil;
	BOOL ok = [engine enableManualRenderingMode:AVAudioEngineManualRenderingModeOffline
		format:fmt
		maximumFrameCount:maxFrames
		error:&err];
	CHECK(ok && err == nil);
	return engine;
}

static void testMainMixerTapDefaultFormat(void)
{
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	AVAudioEngine *engine = makeOfflineEngine(fmt, 2048);
	AVAudioSourceNode *src = makeConstSource(fmt, 0.25f, -0.5f);
	[engine attachNode:src];
	[engine connect:src to:engine.mainMixerNode format:fmt];

	__block int callbacks = 0;
	__block int badFrames = 0;
	__block int badTimes = 0;
	__block int badSamples = 0;

	[engine.mainMixerNode installTapOnBus:0 bufferSize:512 format:nil
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			if (buffer.frameLength != 512)
				badFrames++;
			if (!when.sampleTimeValid || when.sampleTime != (AVAudioFramePosition)callbacks * 512
					|| fabs(when.sampleRate - 48000.0) > 0.01)
				badTimes++;
			float *const *ch = buffer.floatChannelData;
			if (!ch || buffer.format.channelCount != 2)
			{
				badSamples++;
			}
			else
			{
				for (AVAudioFrameCount f = 0; f < buffer.frameLength; f++)
				{
					if (fabsf(ch[0][f] - 0.25f) > 1e-4f || fabsf(ch[1][f] - (-0.5f)) > 1e-4f)
					{
						badSamples++;
						break;
					}
				}
			}
			callbacks++;
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);

	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:2048] autorelease];
	AVAudioEngineManualRenderingStatus st = [engine renderOffline:2048 toBuffer:outBuf error:&err];
	CHECK(st == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 4);
	CHECK(badFrames == 0);
	CHECK(badTimes == 0);
	CHECK(badSamples == 0);

	[engine.mainMixerNode removeTapOnBus:0];
	[engine stop];
	[engine release];
}

static void testCustomTapFormat(void)
{
	AVAudioFormat *renderFmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	AVAudioFormat *monoInt16 = [[[AVAudioFormat alloc] initWithCommonFormat:AVAudioPCMFormatInt16
		sampleRate:48000.0 channels:1 interleaved:YES] autorelease];
	AVAudioEngine *engine = makeOfflineEngine(renderFmt, 1024);
	AVAudioSourceNode *src = makeConstSource(renderFmt, 0.25f, -0.5f);
	[engine attachNode:src];
	[engine connect:src to:engine.mainMixerNode format:renderFmt];

	__block int callbacks = 0;
	__block int formatOk = 0;
	__block int nonZero = 0;

	[engine.mainMixerNode installTapOnBus:0 bufferSize:512 format:monoInt16
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			(void)when;
			callbacks++;
			if (buffer.format.commonFormat == AVAudioPCMFormatInt16
					&& buffer.format.channelCount == 1
					&& buffer.format.interleaved
					&& buffer.frameLength > 0)
			{
				formatOk++;
				int16_t *const *ch = buffer.int16ChannelData;
				if (ch && ch[0])
				{
					for (AVAudioFrameCount f = 0; f < buffer.frameLength; f++)
					{
						if (ch[0][f] != 0)
						{
							nonZero++;
							break;
						}
					}
				}
			}
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);

	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:renderFmt frameCapacity:1024] autorelease];
	AVAudioEngineManualRenderingStatus st = [engine renderOffline:1024 toBuffer:outBuf error:&err];
	CHECK(st == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 2);
	CHECK(formatOk == 2);
	CHECK(nonZero == 2);

	[engine.mainMixerNode removeTapOnBus:0];

	// Also verify sample-rate conversion (48000 Hz -> 22050 Hz Float32).
	AVAudioFormat *lowRate = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:22050.0 channels:2] autorelease];
	__block int rateCallbacks = 0;
	__block int rateFormatOk = 0;
	__block int rateNonZero = 0;

	[engine.mainMixerNode installTapOnBus:0 bufferSize:512 format:lowRate
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			rateCallbacks++;
			if (buffer.format.commonFormat == AVAudioPCMFormatFloat32
					&& fabs(buffer.format.sampleRate - 22050.0) < 0.01
					&& fabs(when.sampleRate - 22050.0) < 0.01
					&& buffer.frameLength > 0)
			{
				rateFormatOk++;
				float *const *ch = buffer.floatChannelData;
				if (ch && ch[0])
				{
					for (AVAudioFrameCount f = 0; f < buffer.frameLength; f++)
					{
						if (fabsf(ch[0][f]) > 0.05f)
						{
							rateNonZero++;
							break;
						}
					}
				}
			}
		}];

	st = [engine renderOffline:1024 toBuffer:outBuf error:&err];
	CHECK(st == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(rateCallbacks == 2);
	CHECK(rateFormatOk == 2);
	CHECK(rateNonZero == 2);

	[engine.mainMixerNode removeTapOnBus:0];
	[engine stop];
	[engine release];
}

static void testSourceNodeTap(void)
{
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	AVAudioEngine *engine = makeOfflineEngine(fmt, 1024);
	AVAudioSourceNode *srcA = makeConstSource(fmt, 0.25f, -0.25f);
	AVAudioSourceNode *srcB = makeConstSource(fmt, 0.5f, 0.5f);
	[engine attachNode:srcA];
	[engine attachNode:srcB];
	[engine connect:srcA to:engine.mainMixerNode format:fmt];
	[engine connect:srcB to:engine.mainMixerNode format:fmt];

	__block int callbacks = 0;
	__block int badSamples = 0;

	[srcA installTapOnBus:0 bufferSize:512 format:nil
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			(void)when;
			callbacks++;
			float *const *ch = buffer.floatChannelData;
			if (!ch || buffer.frameLength != 512)
			{
				badSamples++;
				return;
			}
			for (AVAudioFrameCount f = 0; f < buffer.frameLength; f++)
			{
				if (fabsf(ch[0][f] - 0.25f) > 1e-4f || fabsf(ch[1][f] - (-0.25f)) > 1e-4f)
				{
					badSamples++;
					break;
				}
			}
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);

	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:1024] autorelease];
	AVAudioEngineManualRenderingStatus st = [engine renderOffline:1024 toBuffer:outBuf error:&err];
	CHECK(st == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 2);
	CHECK(badSamples == 0);

	[srcA removeTapOnBus:0];
	[engine stop];
	[engine release];
}

static void testRemoveTapFromInsideCallback(void)
{
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	AVAudioEngine *engine = makeOfflineEngine(fmt, 1024);
	AVAudioSourceNode *src = makeConstSource(fmt, 0.1f, -0.1f);
	[engine attachNode:src];
	[engine connect:src to:engine.mainMixerNode format:fmt];

	__block AVAudioMixerNode *mixer = engine.mainMixerNode;
	__block int callbacks = 0;

	[mixer installTapOnBus:0 bufferSize:512 format:nil
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			(void)buffer;
			(void)when;
			callbacks++;
			[mixer removeTapOnBus:0];
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);

	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:1024] autorelease];
	// 1024 frames would normally fire 2 callbacks; removing inside the first must stop the second.
	AVAudioEngineManualRenderingStatus st = [engine renderOffline:1024 toBuffer:outBuf error:&err];
	CHECK(st == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 1);

	// Subsequent renders must produce no further callbacks.
	st = [engine renderOffline:1024 toBuffer:outBuf error:&err];
	CHECK(st == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 1);

	[engine stop];
	[engine release];
}

static void testIntermediateMixerTap(void)
{
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	AVAudioEngine *engine = makeOfflineEngine(fmt, 1024);
	AVAudioSourceNode *srcA = makeConstSource(fmt, 0.2f, -0.4f);
	AVAudioSourceNode *srcB = makeConstSource(fmt, 0.4f, 0.2f);
	AVAudioMixerNode *subMixer = [[[AVAudioMixerNode alloc] init] autorelease];
	subMixer.volume = 0.5f;
	[engine attachNode:srcA];
	[engine attachNode:srcB];
	[engine attachNode:subMixer];
	[engine connect:srcA to:subMixer format:fmt];
	[engine connect:srcB to:subMixer format:fmt];
	[engine connect:subMixer to:engine.mainMixerNode format:fmt];

	__block int callbacks = 0, badTimes = 0, badSamples = 0;
	[subMixer installTapOnBus:0 bufferSize:512 format:nil
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			if (!when.sampleTimeValid || when.sampleTime != (AVAudioFramePosition)callbacks * 512)
				badTimes++;
			float *const *ch = buffer.floatChannelData;
			if (!ch || buffer.frameLength != 512)
				badSamples++;
			else
				for (AVAudioFrameCount f = 0; f < buffer.frameLength; f++)
					if (fabsf(ch[0][f] - 0.3f) > 1e-4f || fabsf(ch[1][f] - (-0.1f)) > 1e-4f)
					{ badSamples++; break; }
			callbacks++;
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);
	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:1024] autorelease];
	CHECK([engine renderOffline:1024 toBuffer:outBuf error:&err] == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 2 && badTimes == 0 && badSamples == 0);
	[subMixer removeTapOnBus:0];
	[engine stop];
	[engine release];
}

static void testStopEngineFromInsideCallback(void)
{
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	__block AVAudioEngine *engine = makeOfflineEngine(fmt, 1024);
	AVAudioSourceNode *src = makeConstSource(fmt, 0.25f, -0.25f);
	[engine attachNode:src];
	[engine connect:src to:engine.mainMixerNode format:fmt];

	__block int callbacks = 0;
	[engine.mainMixerNode installTapOnBus:0 bufferSize:256 format:nil
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			(void)buffer; (void)when;
			callbacks++;
			[engine stop];
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);
	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:1024] autorelease];
	CHECK([engine renderOffline:1024 toBuffer:outBuf error:&err] == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 1 && !engine.isRunning);
	[engine.mainMixerNode removeTapOnBus:0];
	[engine release];
}

static void testResampledTapContiguousTime(void)
{
	AVAudioFormat *renderFmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2] autorelease];
	AVAudioFormat *lowRate = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:22050.0 channels:2] autorelease];
	AVAudioEngine *engine = makeOfflineEngine(renderFmt, 1024);
	AVAudioSourceNode *src = makeConstSource(renderFmt, 0.25f, -0.5f);
	[engine attachNode:src];
	[engine connect:src to:engine.mainMixerNode format:renderFmt];

	__block int callbacks = 0, badTimes = 0, badFrames = 0;
	__block AVAudioFramePosition expectedTime = 0;
	[engine.mainMixerNode installTapOnBus:0 bufferSize:512 format:lowRate
		block:^(AVAudioPCMBuffer *buffer, AVAudioTime *when) {
			if (buffer.frameLength == 0)
				badFrames++;
			if (!when.sampleTimeValid || fabs(when.sampleRate - 22050.0) > 0.01 || when.sampleTime != expectedTime)
				badTimes++;
			expectedTime = when.sampleTime + (AVAudioFramePosition)buffer.frameLength;
			callbacks++;
		}];

	NSError *err = nil;
	CHECK([engine startAndReturnError:&err] && err == nil);
	AVAudioPCMBuffer *outBuf = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:renderFmt frameCapacity:1024] autorelease];
	for (int i = 0; i < 3; i++)
		CHECK([engine renderOffline:1024 toBuffer:outBuf error:&err] == AVAudioEngineManualRenderingStatusSuccess && err == nil);
	CHECK(callbacks == 6 && badFrames == 0 && badTimes == 0);
	[engine.mainMixerNode removeTapOnBus:0];
	[engine stop];
	[engine release];
}

int main(void)
{
	alarm(30);
	@autoreleasepool
	{
		testMainMixerTapDefaultFormat();
		testCustomTapFormat();
		testSourceNodeTap();
		testRemoveTapFromInsideCallback();
		testIntermediateMixerTap();
		testStopEngineFromInsideCallback();
		testResampledTapContiguousTime();
	}
	if (g_failures == 0)
		printf("PASS\n");
	return g_failures ? 1 : 0;
}
