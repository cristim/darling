/*
 * AUAudioUnit, AUAudioUnitBus and AUAudioUnitBusArray (AudioToolbox, macOS 10.11+).
 *
 * A registered subclass is found as a component, instantiated and rendered with
 * scheduled parameter changes; bus format errors; and version 2 units (generic
 * output, dynamics processor) through AUAudioUnit. Exit status is 0 when every
 * check passed. Links AudioToolbox, AVFAudio and Foundation.
 *
 * Copyright (C) 2026 Lubos Dolezel
 */
#import <AudioToolbox/AudioToolbox.h>
#import <AudioToolbox/AUAudioUnitImplementation.h>
#import <AVFAudio/AVFAudio.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>

static int failures;

#define CHECK(cond) do { \
	if (cond) printf("PASS %s\n", #cond); \
	else { printf("FAIL %d: %s\n", __LINE__, #cond); failures++; } \
} while (0)

enum { N = 64 };

// Mono effect: output = input * gain; parameter address 0 is the gain.
@interface GainUnit : AUAudioUnit {
	AUAudioUnitBusArray *_in, *_out;
	float _gain;
}
@end

@implementation GainUnit

- (instancetype)initWithComponentDescription:(AudioComponentDescription)description options:(AudioComponentInstantiationOptions)options error:(NSError **)error
{
	self = [super initWithComponentDescription:description options:options error:error];
	if (self) {
		AVAudioFormat *format = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100 channels:1] autorelease];
		AUAudioUnitBus *in = [[[AUAudioUnitBus alloc] initWithFormat:format error:NULL] autorelease];
		AUAudioUnitBus *out = [[[AUAudioUnitBus alloc] initWithFormat:format error:NULL] autorelease];

		in.maximumChannelCount = 2;
		_in = [[AUAudioUnitBusArray alloc] initWithAudioUnit:self busType:AUAudioUnitBusTypeInput busses:@[in]];
		_out = [[AUAudioUnitBusArray alloc] initWithAudioUnit:self busType:AUAudioUnitBusTypeOutput busses:@[out]];
		_gain = 1;
	}
	return self;
}

- (void)dealloc
{
	[_in release];
	[_out release];
	[super dealloc];
}

- (AUAudioUnitBusArray *)inputBusses { return _in; }
- (AUAudioUnitBusArray *)outputBusses { return _out; }

- (AUInternalRenderBlock)internalRenderBlock
{
	float *gain = &_gain;

	return [[^OSStatus(AudioUnitRenderActionFlags *flags, const AudioTimeStamp *ts, AUAudioFrameCount frames,
		NSInteger bus, AudioBufferList *data, const AURenderEvent *event, AURenderPullInputBlock pull) {
		OSStatus status = pull ? pull(flags, ts, frames, 0, data) : kAudioUnitErr_NoConnection;
		float *samples = data->mBuffers[0].mData;

		for (AUAudioFrameCount i = 0; status == noErr && i < frames; i++) {
			while (event && event->head.eventSampleTime <= (AUEventSampleTime) ts->mSampleTime + i) {
				*gain = event->parameter.value;
				event = event->head.next;
			}
			samples[i] *= *gain;
		}
		return status;
	} copy] autorelease];
}

@end

static OSStatus renderOnce(AURenderBlock render, AURenderPullInputBlock pull, double time, AUAudioFrameCount frames, float *left, float *right)
{
	struct { AudioBufferList list; AudioBuffer second; } buffers;
	AudioTimeStamp ts = { 0 };
	AudioUnitRenderActionFlags flags = 0;

	ts.mFlags = kAudioTimeStampSampleTimeValid;
	ts.mSampleTime = time;
	buffers.list.mNumberBuffers = right ? 2 : 1;
	for (int i = 0; i < 2; i++) {
		AudioBuffer *buffer = i ? &buffers.second : &buffers.list.mBuffers[0];

		buffer->mNumberChannels = 1;
		buffer->mDataByteSize = frames * sizeof(float);
		buffer->mData = i ? right : left;
	}
	return render(&flags, &ts, frames, 0, &buffers.list, pull);
}

static void testSubclass(AURenderPullInputBlock pull)
{
	AudioComponentDescription d = { kAudioUnitType_Effect, 'gain', 'Drlg', 0, 0 };
	[AUAudioUnit registerSubclass:[GainUnit class] asComponentDescription:d name:@"Darling: Test Gain" version:7];

	AudioComponent component = AudioComponentFindNext(NULL, &d);
	CHECK(component != NULL);
	AudioComponentInstance instance = NULL;
	CHECK(AudioComponentInstanceNew(component, &instance) != noErr && instance == NULL);

	NSError *error = nil;
	AUAudioUnit *unit = [[[AUAudioUnit alloc] initWithComponentDescription:d options:0 error:&error] autorelease];
	CHECK([unit isKindOfClass:[GainUnit class]] && error == nil);
	CHECK([unit.audioUnitName isEqualToString:@"Test Gain"] && [unit.manufacturerName isEqualToString:@"Darling"]);
	CHECK(unit.componentVersion == 7);

	__block AUAudioUnit *async = nil;
	dispatch_semaphore_t done = dispatch_semaphore_create(0);
	[AUAudioUnit instantiateWithComponentDescription:d options:0 completionHandler:^(AUAudioUnit *u, NSError *e) {
		async = [u retain];
		dispatch_semaphore_signal(done);
	}];
	CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0);
	CHECK([async isKindOfClass:[GainUnit class]]);
	[async release];
	dispatch_release(done);

	AUAudioUnitBus *in = unit.inputBusses[0];
	CHECK(unit.inputBusses.count == 1 && in.ownerAudioUnit == unit && in.busType == AUAudioUnitBusTypeInput);
	CHECK(![unit.inputBusses setBusCount:2 error:&error] && error.code == kAudioUnitErr_PropertyNotWritable);
	AVAudioFormat *wide = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100 channels:4] autorelease];
	CHECK(![in setFormat:wide error:&error] && error.code == kAudioUnitErr_FormatNotSupported);

	float samples[N];
	AURenderBlock render = unit.renderBlock;
	CHECK(renderOnce(render, pull, 0, N, samples, NULL) == kAudioUnitErr_Uninitialized);
	unit.maximumFramesToRender = N;
	CHECK([unit allocateRenderResourcesAndReturnError:&error] && unit.renderResourcesAllocated);
	CHECK(![in setFormat:in.format error:&error] && error.code == kAudioUnitErr_Initialized);
	CHECK(renderOnce(render, pull, 0, N + 1, samples, NULL) == kAudioUnitErr_TooManyFramesToProcess);

	__block int before = 0, after = 0;
	NSInteger token = [unit tokenByAddingRenderObserver:^(AudioUnitRenderActionFlags flags, const AudioTimeStamp *ts, AUAudioFrameCount frames, NSInteger bus) {
		if (flags & kAudioUnitRenderAction_PreRender) before++;
		if (flags & kAudioUnitRenderAction_PostRender) after++;
	}];

	// One change at frame 8 of the second cycle and one now, scheduled out of order.
	unit.scheduleParameterBlock(N + 8, 0, 0, 3);
	unit.scheduleParameterBlock(AUEventSampleTimeImmediate, 0, 0, 2);
	CHECK(renderOnce(render, pull, 0, N, samples, NULL) == noErr);
	CHECK(samples[0] == 2 && samples[N - 1] == 2);
	CHECK(renderOnce(render, pull, N, N, samples, NULL) == noErr);
	CHECK(samples[7] == 2 && samples[8] == 3);
	CHECK(before == 2 && after == 2);
	[unit removeRenderObserver:token];
	CHECK(renderOnce(render, pull, 2 * N, N, samples, NULL) == noErr && before == 2);

	[unit deallocateRenderResources];
	CHECK(renderOnce(render, pull, 0, N, samples, NULL) == kAudioUnitErr_Uninitialized);
}

static void testVersion2(AURenderPullInputBlock pull)
{
	NSError *error = nil;
	AudioComponentDescription output = { kAudioUnitType_Output, kAudioUnitSubType_GenericOutput, kAudioUnitManufacturer_Apple, 0, 0 };
	AUAudioUnit *unit = [[[AUAudioUnit alloc] initWithComponentDescription:output error:&error] autorelease];
	CHECK(unit != nil);
	CHECK(unit.inputBusses.count == 1 && unit.outputBusses.count == 1);
	CHECK(unit.outputBusses[0].format.channelCount == 2);
	CHECK([unit allocateRenderResourcesAndReturnError:&error]);

	float left[N], right[N];
	CHECK(renderOnce(unit.renderBlock, pull, 0, N, left, right) == noErr);
	CHECK(left[5] == 1 && right[N - 1] == 1);
	CHECK(renderOnce(unit.renderBlock, nil, N, N, left, right) == kAudioUnitErr_NoConnection);
	[unit deallocateRenderResources];

	AudioComponentDescription dynamics = { kAudioUnitType_Effect, kAudioUnitSubType_DynamicsProcessor, kAudioUnitManufacturer_Apple, 0, 0 };
	unit = [[[AUAudioUnit alloc] initWithComponentDescription:dynamics error:&error] autorelease];
	CHECK(unit.parameterTree.allParameters.count == 7);
	AUParameter *threshold = [unit.parameterTree parameterWithAddress:kDynamicsProcessorParam_Threshold];
	CHECK(threshold.value == -15 && threshold.minValue == -100 && threshold.maxValue == 20);
	threshold.value = -20;
	NSDictionary *state = unit.fullState;
	CHECK(state != nil);
	threshold.value = 0;
	unit.fullState = state;
	CHECK(threshold.value == -20);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);
	@autoreleasepool {
		// Every input sample is 1.
		AURenderPullInputBlock pull = ^OSStatus(AudioUnitRenderActionFlags *flags, const AudioTimeStamp *ts,
			AUAudioFrameCount frames, NSInteger bus, AudioBufferList *data) {
			for (UInt32 b = 0; b < data->mNumberBuffers; b++)
				for (AUAudioFrameCount i = 0; i < frames; i++)
					((float *) data->mBuffers[b].mData)[i] = 1;
			return noErr;
		};

		testSubclass(pull);
		testVersion2(pull);
	}
	printf("%s\n", failures ? "FAILED" : "ALL PASSED");
	return failures != 0;
}
