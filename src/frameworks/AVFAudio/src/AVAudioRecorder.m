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

#import <AVFAudio/AVAudioRecorder.h>
#import <AVFAudio/AVAudioFile.h>
#import <AVFAudio/AVAudioFormat.h>
#import <AVFAudio/AVAudioPCMBuffer.h>
#import <AudioToolbox/AudioToolbox.h>
#import "AVFAudioStub.h"
#include <dispatch/dispatch.h>
#include <mach/mach_time.h>
#include <math.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stdlib.h>

enum { ARBufferCount = 3, ARBufferFrames = 1024 };
static const float ARMeterFloor = -160.0f;
typedef struct ARMeter { float livePeak, liveAvg, shownPeak, shownAvg; } ARMeter;
typedef struct ARImpl {
	pthread_mutex_t lock;
	uint64_t uid;
	NSURL *url;
	NSDictionary<NSString *, id> *settings;
	AVAudioFormat *format;
	id<AVAudioRecorderDelegate> delegate;
	NSArray *channelAssignments;
	AudioQueueRef queue;
	AVAudioFile *audioFile;
	AVAudioPCMBuffer *pcmBuffer;
	AVAudioFramePosition recordedFrames, targetFrames;
	UInt32 channels;
	BOOL prepared, recording, meteringEnabled;
	_Atomic bool stopped;
	ARMeter *meters;
} ARImpl;

static pthread_mutex_t ARRegLock = PTHREAD_MUTEX_INITIALIZER;
static NSMutableDictionary *ARReg;
static uint64_t ARNextId = 1;

static NSTimeInterval ARSeconds(void) {
	static mach_timebase_info_data_t base;
	if (base.denom == 0) mach_timebase_info(&base);
	return (NSTimeInterval)mach_absolute_time() * base.numer / base.denom / 1e9;
}
static float ARDecibels(float v) {
	if (v <= 0.0f) return ARMeterFloor;
	float db = 20.0f * log10f(v);
	return db < ARMeterFloor ? ARMeterFloor : (db > 0.0f ? 0.0f : db);
}
static void ARFail(OSStatus code, NSError **outError) {
	if (outError) *outError = [NSError errorWithDomain:NSOSStatusErrorDomain code:code userInfo:nil];
}
static void ARResetMetersLocked(ARImpl *impl) {
	for (UInt32 c = 0; c < impl->channels; c++)
		impl->meters[c] = (ARMeter){ ARMeterFloor, ARMeterFloor, ARMeterFloor, ARMeterFloor };
}

static void ARInputCallback(void *ctx, AudioQueueRef queue, AudioQueueBufferRef buffer,
	const AudioTimeStamp *inStartTime, UInt32 inNumPackets, const AudioStreamPacketDescription *inPacketDesc) {
	ARImpl *impl = ctx;
	if (atomic_load(&impl->stopped) || !buffer || !buffer->mAudioData) return;
	const UInt32 ch = impl->channels;
	UInt32 frames = ch > 0 ? buffer->mAudioDataByteSize / (ch * sizeof(float)) : 0;
	if (frames > ARBufferFrames) frames = ARBufferFrames;

	AudioQueueRef disposeQ = NULL;
	AVAudioFile *closeFile = nil; AVAudioPCMBuffer *closeBuf = nil;
	NSError *writeErr = nil; BOOL done = NO;
	const uint64_t uid = impl->uid;
	@autoreleasepool {
		pthread_mutex_lock(&impl->lock);
		if (!impl->recording || !impl->audioFile || !impl->pcmBuffer || frames == 0) {
			pthread_mutex_unlock(&impl->lock);
			return;
		}
		if (impl->targetFrames > 0) {
			AVAudioFramePosition rem = impl->targetFrames - impl->recordedFrames;
			if (rem <= 0) { frames = 0; done = YES; }
			else if ((AVAudioFramePosition)frames > rem) frames = (UInt32)rem;
		}
		if (frames > 0) {
			const float *in = (const float *)buffer->mAudioData;
			float *const *dst = impl->pcmBuffer.floatChannelData;
			const BOOL meter = impl->meteringEnabled;
			for (UInt32 c = 0; c < ch; c++) {
				float *out = dst[c], peak = 0.0f;
				double sumSq = 0.0;
				for (UInt32 f = 0; f < frames; f++) {
					const float s = in[(size_t)f * ch + c];
					out[f] = s;
					if (meter) {
						float a = fabsf(s);
						if (a > peak) peak = a;
						sumSq += (double)s * (double)s;
					}
				}
				if (meter) {
					impl->meters[c].livePeak = ARDecibels(peak);
					impl->meters[c].liveAvg = ARDecibels((float)sqrt(sumSq / frames));
				}
			}
			impl->pcmBuffer.frameLength = frames;
			if (![impl->audioFile writeFromBuffer:impl->pcmBuffer error:&writeErr]) {
				if (!writeErr) writeErr = [NSError errorWithDomain:NSOSStatusErrorDomain code:kAudio_FileNotFoundError userInfo:nil];
				[writeErr retain];
			} else {
				impl->recordedFrames += frames;
				if (impl->targetFrames > 0 && impl->recordedFrames >= impl->targetFrames) done = YES;
			}
		}
		if (writeErr || done) {
			atomic_store(&impl->stopped, true);
			impl->recording = NO; impl->prepared = NO; impl->recordedFrames = 0; impl->targetFrames = 0;
			disposeQ = impl->queue; impl->queue = NULL;
			closeFile = impl->audioFile; impl->audioFile = nil;
			closeBuf = impl->pcmBuffer; impl->pcmBuffer = nil;
		}
		pthread_mutex_unlock(&impl->lock);
		if (closeFile) { [closeFile close]; [closeFile release]; }
		[closeBuf release];
	}

	if (writeErr || done) {
		if (disposeQ)
			dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
				AudioQueueStop(disposeQ, true);
				AudioQueueDispose(disposeQ, true);
			});
		dispatch_async(dispatch_get_main_queue(), ^{
			pthread_mutex_lock(&ARRegLock);
			AVAudioRecorder *rec = [(AVAudioRecorder *)[(NSValue *)ARReg[@(uid)] pointerValue] retain];
			pthread_mutex_unlock(&ARRegLock);
			if (rec) {
				id<AVAudioRecorderDelegate> del = rec.delegate;
				if (writeErr && [del respondsToSelector:@selector(audioRecorderEncodeErrorDidOccur:error:)])
					[del audioRecorderEncodeErrorDidOccur:rec error:writeErr];
				if ([del respondsToSelector:@selector(audioRecorderDidFinishRecording:successfully:)])
					[del audioRecorderDidFinishRecording:rec successfully:(writeErr == nil)];
				[rec release];
			}
			[writeErr release];
		});
		return;
	}
	if (!atomic_load(&impl->stopped))
		AudioQueueEnqueueBuffer(queue, buffer, 0, NULL);
}

@implementation AVAudioRecorder

- (nullable instancetype)_initWithURL:(NSURL *)url settings:(NSDictionary<NSString *, id> *)settings format:(AVAudioFormat *)format error:(NSError **)outError {
	if (!url || ![url isFileURL] || url.path.length == 0 || !settings || !format) {
		ARFail(kAudio_ParamError, outError); [self release]; return nil;
	}
	if (!(self = [super init])) return nil;
	ARImpl *impl = calloc(1, sizeof(ARImpl));
	if (!impl) { ARFail(kAudio_MemFullError, outError); [self release]; return nil; }
	pthread_mutex_init(&impl->lock, NULL);
	atomic_init(&impl->stopped, true);
	impl->url = [url copy]; impl->settings = [settings copy];
	impl->format = [format retain]; impl->channels = format.channelCount;
	impl->meters = malloc(impl->channels * sizeof(ARMeter));
	if (!impl->meters) { _impl = impl; ARFail(kAudio_MemFullError, outError); [self release]; return nil; }
	ARResetMetersLocked(impl);
	pthread_mutex_lock(&ARRegLock);
	if (!ARReg) ARReg = [[NSMutableDictionary alloc] init];
	impl->uid = ARNextId++;
	ARReg[@(impl->uid)] = [NSValue valueWithPointer:self];
	pthread_mutex_unlock(&ARRegLock);
	_impl = impl;
	return self;
}

- (nullable instancetype)initWithURL:(NSURL *)url settings:(NSDictionary<NSString *, id> *)settings error:(NSError **)outError {
	if (!settings || ![settings isKindOfClass:[NSDictionary class]] || settings.count == 0) {
		ARFail(kAudio_ParamError, outError); [self release]; return nil;
	}
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initWithSettings:settings] autorelease];
	if (!fmt) { ARFail(kAudioFileUnsupportedDataFormatError, outError); [self release]; return nil; }
	return [self _initWithURL:url settings:settings format:fmt error:outError];
}
- (nullable instancetype)initWithURL:(NSURL *)url format:(AVAudioFormat *)format error:(NSError **)outError {
	if (!format || format.sampleRate <= 0.0 || format.channelCount == 0) {
		ARFail(kAudio_ParamError, outError); [self release]; return nil;
	}
	return [self _initWithURL:url settings:format.settings format:format error:outError];
}
- (void)_stopAndNotify:(BOOL)notify {
	ARImpl *impl = _impl;
	if (!impl) return;
	atomic_store(&impl->stopped, true);
	pthread_mutex_lock(&impl->lock);
	AudioQueueRef queue = impl->queue; impl->queue = NULL;
	const BOOL had = impl->recording || impl->prepared || impl->audioFile != nil;
	impl->recording = NO; impl->prepared = NO; impl->recordedFrames = 0; impl->targetFrames = 0;
	pthread_mutex_unlock(&impl->lock);
	if (queue) { AudioQueueStop(queue, true); AudioQueueDispose(queue, true); }

	pthread_mutex_lock(&impl->lock);
	AVAudioFile *file = impl->audioFile; impl->audioFile = nil;
	AVAudioPCMBuffer *pcm = impl->pcmBuffer; impl->pcmBuffer = nil;
	id<AVAudioRecorderDelegate> del = impl->delegate;
	pthread_mutex_unlock(&impl->lock);
	if (file) { [file close]; [file release]; }
	[pcm release];
	if (notify && had && [del respondsToSelector:@selector(audioRecorderDidFinishRecording:successfully:)])
		[del audioRecorderDidFinishRecording:self successfully:YES];
}
- (void)dealloc {
	ARImpl *impl = _impl;
	if (impl) {
		pthread_mutex_lock(&ARRegLock); [ARReg removeObjectForKey:@(impl->uid)]; pthread_mutex_unlock(&ARRegLock);
		[self _stopAndNotify:NO];
		[impl->url release]; [impl->settings release]; [impl->format release]; [impl->channelAssignments release];
		free(impl->meters); pthread_mutex_destroy(&impl->lock); free(impl); _impl = NULL;
	}
	[super dealloc];
}
- (BOOL)prepareToRecord {
	ARImpl *impl = _impl;
	if (!impl) return NO;
	pthread_mutex_lock(&impl->lock);
	if (impl->prepared && impl->queue && impl->audioFile) { pthread_mutex_unlock(&impl->lock); return YES; }
	NSURL *url = [impl->url retain]; NSDictionary *settings = [impl->settings retain];
	const double sr = impl->format.sampleRate; const UInt32 ch = impl->channels;
	pthread_mutex_unlock(&impl->lock);

	AudioStreamBasicDescription aqFmt = { .mSampleRate = sr, .mFormatID = kAudioFormatLinearPCM,
		.mFormatFlags = kAudioFormatFlagsNativeFloatPacked, .mChannelsPerFrame = ch, .mBitsPerChannel = 32,
		.mFramesPerPacket = 1, .mBytesPerFrame = ch * sizeof(float), .mBytesPerPacket = ch * sizeof(float) };
	AudioQueueRef queue = NULL;
	OSStatus status = AudioQueueNewInput(&aqFmt, ARInputCallback, impl, NULL, NULL, 0, &queue);
	for (int i = 0; i < ARBufferCount && status == noErr; i++) {
		AudioQueueBufferRef buf = NULL;
		if ((status = AudioQueueAllocateBuffer(queue, ARBufferFrames * aqFmt.mBytesPerFrame, &buf)) == noErr)
			status = AudioQueueEnqueueBuffer(queue, buf, 0, NULL);
	}
	if (status != noErr) { if (queue) AudioQueueDispose(queue, true); [url release]; [settings release]; return NO; }

	AVAudioFile *file = [[AVAudioFile alloc] initForWriting:url settings:settings commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:NULL];
	[url release]; [settings release];
	AVAudioPCMBuffer *pcm = file ? [[AVAudioPCMBuffer alloc] initWithPCMFormat:file.processingFormat frameCapacity:ARBufferFrames] : nil;
	if (!file || !pcm) { [file close]; [file release]; [pcm release]; AudioQueueDispose(queue, true); return NO; }

	pthread_mutex_lock(&impl->lock);
	if (impl->prepared && impl->queue && impl->audioFile) {
		pthread_mutex_unlock(&impl->lock);
		[file close]; [file release]; [pcm release]; AudioQueueDispose(queue, true); return YES;
	}
	impl->queue = queue; impl->audioFile = file; impl->pcmBuffer = pcm;
	impl->recordedFrames = 0; impl->targetFrames = 0; impl->prepared = YES;
	ARResetMetersLocked(impl);
	pthread_mutex_unlock(&impl->lock);
	return YES;
}

- (BOOL)_startAtTime:(const AudioTimeStamp *)startTime {
	ARImpl *impl = _impl;
	if (!impl) return NO;
	pthread_mutex_lock(&impl->lock);
	if (impl->recording) { pthread_mutex_unlock(&impl->lock); return YES; }
	const BOOL need = !impl->prepared || !impl->queue || !impl->audioFile;
	pthread_mutex_unlock(&impl->lock);
	if (need && ![self prepareToRecord]) return NO;

	pthread_mutex_lock(&impl->lock);
	AudioQueueRef queue = impl->queue;
	if (!queue) { pthread_mutex_unlock(&impl->lock); return NO; }
	impl->recording = YES; atomic_store(&impl->stopped, false);
	pthread_mutex_unlock(&impl->lock);
	if (AudioQueueStart(queue, startTime) != noErr) {
		pthread_mutex_lock(&impl->lock); impl->recording = NO; atomic_store(&impl->stopped, true); pthread_mutex_unlock(&impl->lock);
		return NO;
	}
	return YES;
}

- (BOOL)record { return [self _startAtTime:NULL]; }
- (BOOL)recordForDuration:(NSTimeInterval)duration { return [self recordAtTime:0.0 forDuration:duration]; }
- (BOOL)recordAtTime:(NSTimeInterval)time {
	if (time <= ARSeconds()) return [self _startAtTime:NULL];
	static mach_timebase_info_data_t base;
	if (base.denom == 0) mach_timebase_info(&base);
	AudioTimeStamp ts = { .mHostTime = (UInt64)(time * 1e9 * base.denom / base.numer), .mFlags = kAudioTimeStampHostTimeValid };
	return [self _startAtTime:&ts];
}
- (BOOL)recordAtTime:(NSTimeInterval)time forDuration:(NSTimeInterval)duration {
	ARImpl *impl = _impl;
	if (!impl || duration <= 0.0 || ![self prepareToRecord]) return NO;
	pthread_mutex_lock(&impl->lock);
	AVAudioFramePosition add = (AVAudioFramePosition)llround(duration * impl->format.sampleRate);
	impl->targetFrames = impl->recordedFrames + (add < 1 ? 1 : add);
	pthread_mutex_unlock(&impl->lock);
	return [self recordAtTime:time];
}
- (void)pause {
	ARImpl *impl = _impl;
	if (!impl) return;
	pthread_mutex_lock(&impl->lock);
	AudioQueueRef queue = impl->recording ? impl->queue : NULL;
	if (queue) { impl->recording = NO; atomic_store(&impl->stopped, true); }
	pthread_mutex_unlock(&impl->lock);
	if (queue) AudioQueuePause(queue);
}
- (void)stop { [self _stopAndNotify:YES]; }
- (BOOL)deleteRecording {
	ARImpl *impl = _impl;
	if (!impl) return NO;
	pthread_mutex_lock(&impl->lock);
	if (impl->recording) { pthread_mutex_unlock(&impl->lock); return NO; }
	const BOOL prepared = impl->prepared || impl->audioFile != nil || impl->queue != NULL;
	NSURL *url = [impl->url retain];
	pthread_mutex_unlock(&impl->lock);
	if (prepared) [self _stopAndNotify:NO];
	const BOOL ok = [[NSFileManager defaultManager] removeItemAtURL:url error:NULL];
	[url release];
	return ok;
}
- (void)updateMeters {
	ARImpl *impl = _impl;
	if (!impl) return;
	pthread_mutex_lock(&impl->lock);
	for (UInt32 c = 0; c < impl->channels; c++) {
		impl->meters[c].shownPeak = impl->meteringEnabled ? impl->meters[c].livePeak : ARMeterFloor;
		impl->meters[c].shownAvg = impl->meteringEnabled ? impl->meters[c].liveAvg : ARMeterFloor;
	}
	pthread_mutex_unlock(&impl->lock);
}

- (float)peakPowerForChannel:(NSUInteger)ch { ARImpl *i = _impl; if (!i) return ARMeterFloor; pthread_mutex_lock(&i->lock); float v = (i->meteringEnabled && ch < i->channels) ? i->meters[ch].shownPeak : ARMeterFloor; pthread_mutex_unlock(&i->lock); return v; }
- (float)averagePowerForChannel:(NSUInteger)ch { ARImpl *i = _impl; if (!i) return ARMeterFloor; pthread_mutex_lock(&i->lock); float v = (i->meteringEnabled && ch < i->channels) ? i->meters[ch].shownAvg : ARMeterFloor; pthread_mutex_unlock(&i->lock); return v; }
- (BOOL)isRecording { ARImpl *i = _impl; if (!i) return NO; pthread_mutex_lock(&i->lock); BOOL r = i->recording; pthread_mutex_unlock(&i->lock); return r; }
- (NSURL *)url { return _impl ? ((ARImpl *)_impl)->url : nil; }
- (NSDictionary<NSString *, id> *)settings { return _impl ? ((ARImpl *)_impl)->settings : nil; }
- (AVAudioFormat *)format { return _impl ? ((ARImpl *)_impl)->format : nil; }
- (id<AVAudioRecorderDelegate>)delegate { ARImpl *i = _impl; if (!i) return nil; pthread_mutex_lock(&i->lock); id d = i->delegate; pthread_mutex_unlock(&i->lock); return d; }
- (void)setDelegate:(id<AVAudioRecorderDelegate>)d { ARImpl *i = _impl; if (!i) return; pthread_mutex_lock(&i->lock); i->delegate = d; pthread_mutex_unlock(&i->lock); }
- (NSTimeInterval)currentTime { ARImpl *i = _impl; if (!i) return 0.0; pthread_mutex_lock(&i->lock); double sr = i->format.sampleRate; NSTimeInterval t = sr > 0.0 ? (NSTimeInterval)i->recordedFrames / sr : 0.0; pthread_mutex_unlock(&i->lock); return t; }
- (NSTimeInterval)deviceCurrentTime { return ARSeconds(); }
- (BOOL)isMeteringEnabled { ARImpl *i = _impl; if (!i) return NO; pthread_mutex_lock(&i->lock); BOOL m = i->meteringEnabled; pthread_mutex_unlock(&i->lock); return m; }
- (void)setMeteringEnabled:(BOOL)e { ARImpl *i = _impl; if (!i) return; pthread_mutex_lock(&i->lock); i->meteringEnabled = e; if (!e) ARResetMetersLocked(i); pthread_mutex_unlock(&i->lock); }
- (NSArray *)channelAssignments { ARImpl *i = _impl; if (!i) return nil; pthread_mutex_lock(&i->lock); NSArray *c = [[i->channelAssignments copy] autorelease]; pthread_mutex_unlock(&i->lock); return c; }
- (void)setChannelAssignments:(NSArray *)a { ARImpl *i = _impl; if (!i) return; NSArray *c = [a copy]; pthread_mutex_lock(&i->lock); NSArray *o = i->channelAssignments; i->channelAssignments = c; pthread_mutex_unlock(&i->lock); [o release]; }
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector { return AVAudioStubSignature(aSelector); }
- (void)forwardInvocation:(NSInvocation *)anInvocation { NSLog(@"Stub called: %@ in %@", NSStringFromSelector([anInvocation selector]), [self class]); }

@end
