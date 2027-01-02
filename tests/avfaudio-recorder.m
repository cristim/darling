// Copyright (C) 2026 Darling Developers
//
// Guest test for AVAudioRecorder (backed by AudioQueue + AVAudioFile).
// Uses avfaudio-fake-devices.c so no microphone or audio server is needed:
//   guest-cc.sh -o libavfaudio-fake-devices.dylib tests/avfaudio-fake-devices.c -dynamiclib -framework AudioToolbox -framework CoreAudio -framework CoreFoundation
//   guest-cc.sh -o avfaudio-recorder tests/avfaudio-recorder.m -framework Foundation -framework AVFAudio -framework CoreAudio
//   DYLD_INSERT_LIBRARIES=.../libavfaudio-fake-devices.dylib avfaudio-recorder

#import <AVFAudio/AVFAudio.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

@interface RecorderWatcher : NSObject <AVAudioRecorderDelegate> {
@public
	int finishedCount;
	BOOL lastSuccess;
	int errorCount;
}
@end

@implementation RecorderWatcher
- (void)audioRecorderDidFinishRecording:(AVAudioRecorder *)recorder successfully:(BOOL)flag {
	finishedCount++;
	lastSuccess = flag;
}
- (void)audioRecorderEncodeErrorDidOccur:(AVAudioRecorder *)recorder error:(NSError *)error {
	errorCount++;
}
@end

static NSURL *tempWavURL(const char *tag) {
	NSString *path = [NSString stringWithFormat:@"/tmp/avfaudio-recorder-%d-%s.wav", (int)getpid(), tag];
	[[NSFileManager defaultManager] removeItemAtPath:path error:nil];
	return [NSURL fileURLWithPath:path];
}

static void pumpRunLoopUntil(BOOL (^pred)(void), NSTimeInterval timeout) {
	NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow:timeout];
	while (!pred() && [deadline timeIntervalSinceNow] > 0)
		[[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
}

static void testInitAndProperties(void) {
	NSError *err = nil;
	NSDictionary *validSettings = @{
		AVFormatIDKey: @(kAudioFormatLinearPCM),
		AVSampleRateKey: @(44100.0),
		AVNumberOfChannelsKey: @(2),
		AVLinearPCMBitDepthKey: @(16),
		AVLinearPCMIsFloatKey: @NO,
		AVLinearPCMIsBigEndianKey: @NO,
	};
	NSURL *url = tempWavURL("init");

	// Invalid arguments
	CHECK([[AVAudioRecorder alloc] initWithURL:(NSURL * _Nonnull)nil settings:validSettings error:&err] == nil);
	CHECK(err != nil && [err.domain isEqualToString:NSOSStatusErrorDomain]);

	err = nil;
	NSURL *httpURL = [NSURL URLWithString:@"https://example.com/test.wav"];
	CHECK([[AVAudioRecorder alloc] initWithURL:httpURL settings:validSettings error:&err] == nil);
	CHECK(err != nil);

	err = nil;
	CHECK([[AVAudioRecorder alloc] initWithURL:url settings:@{} error:&err] == nil);
	CHECK(err != nil);

	err = nil;
	CHECK([[AVAudioRecorder alloc] initWithURL:url format:(AVAudioFormat * _Nonnull)nil error:&err] == nil);
	CHECK(err != nil);

	err = nil;
	NSDictionary *tooManyCh = @{ AVFormatIDKey: @(kAudioFormatLinearPCM), AVSampleRateKey: @(44100.0), AVNumberOfChannelsKey: @(128) };
	CHECK([[AVAudioRecorder alloc] initWithURL:url settings:tooManyCh error:&err] == nil);
	CHECK(err != nil);

	// Valid settings init
	err = nil;
	AVAudioRecorder *rec = [[AVAudioRecorder alloc] initWithURL:url settings:validSettings error:&err];
	CHECK(rec != nil && err == nil);
	CHECK([rec.url isEqual:url]);
	CHECK([rec.settings[AVSampleRateKey] doubleValue] == 44100.0);
	CHECK(rec.format != nil && rec.format.sampleRate == 44100.0 && rec.format.channelCount == 2);
	CHECK(rec.isRecording == NO);
	CHECK(rec.currentTime == 0.0);
	CHECK(rec.deviceCurrentTime > 0.0);
	CHECK(rec.isMeteringEnabled == NO);
	CHECK([rec peakPowerForChannel:0] == -160.0f);
	CHECK([rec averagePowerForChannel:0] == -160.0f);
	CHECK([rec peakPowerForChannel:5] == -160.0f);

	rec.meteringEnabled = YES;
	CHECK(rec.isMeteringEnabled == YES);
	rec.meteringEnabled = NO;
	CHECK(rec.isMeteringEnabled == NO);

	rec.channelAssignments = @[];
	CHECK(rec.channelAssignments != nil && rec.channelAssignments.count == 0);
	[rec release];

	// Valid format init
	err = nil;
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:1] autorelease];
	AVAudioRecorder *rec2 = [[AVAudioRecorder alloc] initWithURL:url format:fmt error:&err];
	CHECK(rec2 != nil && err == nil);
	CHECK(rec2.format.sampleRate == 48000.0 && rec2.format.channelCount == 1);
	[rec2 release];
}

static void testRecordPauseResumeAndMeters(unsigned (*fakeRecord)(int64_t), int *fakeAlive) {
	NSURL *url = tempWavURL("rec");
	NSDictionary *settings = @{
		AVFormatIDKey: @(kAudioFormatLinearPCM),
		AVSampleRateKey: @(44100.0),
		AVNumberOfChannelsKey: @(2),
		AVLinearPCMBitDepthKey: @(16),
		AVLinearPCMIsFloatKey: @NO,
		AVLinearPCMIsBigEndianKey: @NO,
	};
	NSError *err = nil;
	AVAudioRecorder *rec = [[AVAudioRecorder alloc] initWithURL:url settings:settings error:&err];
	RecorderWatcher *watcher = [[RecorderWatcher alloc] init];
	rec.delegate = watcher;
	CHECK(rec != nil && err == nil);

	CHECK([rec prepareToRecord]);
	CHECK([[NSFileManager defaultManager] fileExistsAtPath:url.path]);
	CHECK(*fakeAlive == 1);

	rec.meteringEnabled = YES;
	CHECK([rec record]);
	CHECK(rec.isRecording == YES);
	CHECK([rec deleteRecording] == NO);

	CHECK(fakeRecord(0) == 1024);
	CHECK(fakeRecord(1024) == 1024);
	CHECK(fabs(rec.currentTime - (2048.0 / 44100.0)) < 1e-4);

	[rec updateMeters];
	float peak0 = [rec peakPowerForChannel:0];
	float avg0 = [rec averagePowerForChannel:0];
	CHECK(peak0 > -160.0f && peak0 <= 0.0f);
	CHECK(avg0 > -160.0f && avg0 <= peak0 + 0.01f);
	CHECK([rec peakPowerForChannel:2] == -160.0f);
	CHECK([rec averagePowerForChannel:2] == -160.0f);

	// Pause stops capture without closing the file; record resumes appending without losing buffers.
	[rec pause];
	CHECK(rec.isRecording == NO);
	CHECK(fakeRecord(2048) == 0);
	CHECK(fabs(rec.currentTime - (2048.0 / 44100.0)) < 1e-4);

	CHECK([rec record]);
	CHECK(rec.isRecording == YES);
	// Record 5 buffers (> ARBufferCount = 3) after resume to prove buffers are re-enqueued.
	for (int i = 0; i < 5; i++)
		CHECK(fakeRecord(2048 + i * 1024) == 1024);
	CHECK(fabs(rec.currentTime - (7168.0 / 44100.0)) < 1e-4);

	[rec stop];
	CHECK(rec.isRecording == NO);
	CHECK(*fakeAlive == 0);
	CHECK(watcher->finishedCount == 1 && watcher->lastSuccess == YES && watcher->errorCount == 0);

	// Verify WAV file via AVAudioFile
	AVAudioFile *file = [[AVAudioFile alloc] initForReading:url error:&err];
	CHECK(file != nil && err == nil);
	CHECK(file.fileFormat.sampleRate == 44100.0);
	CHECK(file.fileFormat.channelCount == 2);
	CHECK(file.length == 7168);

	AVAudioPCMBuffer *pcm = [[AVAudioPCMBuffer alloc] initWithPCMFormat:file.processingFormat frameCapacity:7168];
	CHECK([file readIntoBuffer:pcm error:&err] && pcm.frameLength == 7168);
	float maxAbs = 0.0f;
	for (AVAudioFrameCount f = 0; f < pcm.frameLength; f++) {
		float v = fabsf(pcm.floatChannelData[0][f]);
		if (v > maxAbs) maxAbs = v;
	}
	CHECK(maxAbs > 0.01f);
	[pcm release];
	[file close];
	[file release];

	// Delete recording succeeds after stop
	CHECK([rec deleteRecording] == YES);
	CHECK(![[NSFileManager defaultManager] fileExistsAtPath:url.path]);

	rec.delegate = nil;
	[watcher release];
	[rec release];
}

static void testRecordForDuration(unsigned (*fakeRecord)(int64_t), int *fakeAlive) {
	NSURL *url = tempWavURL("dur");
	AVAudioFormat *fmt = [[[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100.0 channels:1] autorelease];
	NSError *err = nil;
	AVAudioRecorder *rec = [[AVAudioRecorder alloc] initWithURL:url format:fmt error:&err];
	RecorderWatcher *watcher = [[RecorderWatcher alloc] init];
	rec.delegate = watcher;
	CHECK(rec != nil && err == nil);

	CHECK([rec recordForDuration:(1500.0 / 44100.0)]);
	CHECK(rec.isRecording == YES);
	CHECK(fakeRecord(0) == 1024);
	CHECK(rec.isRecording == YES);
	CHECK(fakeRecord(1024) == 1024);
	CHECK(rec.isRecording == NO);

	pumpRunLoopUntil(^BOOL {
		return watcher->finishedCount >= 1 && __atomic_load_n(fakeAlive, __ATOMIC_SEQ_CST) == 0;
	}, 2.0);
	CHECK(watcher->finishedCount == 1 && watcher->lastSuccess == YES && watcher->errorCount == 0);
	CHECK(__atomic_load_n(fakeAlive, __ATOMIC_SEQ_CST) == 0);

	AVAudioFile *file = [[AVAudioFile alloc] initForReading:url error:&err];
	CHECK(file != nil && err == nil);
	CHECK(file.fileFormat.sampleRate == 44100.0);
	CHECK(file.fileFormat.channelCount == 1);
	CHECK(file.length == 1500);
	[file close];
	[file release];

	CHECK([rec deleteRecording] == YES);
	rec.delegate = nil;
	[watcher release];
	[rec release];

	// NaN / negative / zero duration and NaN time must fail cleanly.
	NSURL *url2 = tempWavURL("nan");
	AVAudioRecorder *rec2 = [[AVAudioRecorder alloc] initWithURL:url2 format:fmt error:&err];
	CHECK(rec2 != nil);
	CHECK([rec2 recordForDuration:NAN] == NO);
	CHECK([rec2 recordForDuration:-1.0] == NO);
	CHECK([rec2 recordForDuration:0.0] == NO);
	CHECK([rec2 recordAtTime:NAN] == NO);
	CHECK([rec2 recordAtTime:NAN forDuration:0.1] == NO);
	CHECK(rec2.isRecording == NO);
	[rec2 release];

	// Releasing a recorder right after recordForDuration: finishes (before draining main queue) must not UAF or leak.
	NSURL *url3 = tempWavURL("dealloc");
	AVAudioRecorder *rec3 = [[AVAudioRecorder alloc] initWithURL:url3 format:fmt error:&err];
	RecorderWatcher *watcher3 = [[RecorderWatcher alloc] init];
	rec3.delegate = watcher3;
	CHECK([rec3 recordForDuration:(512.0 / 44100.0)]);
	CHECK(fakeRecord(0) == 1024);
	CHECK(rec3.isRecording == NO);
	[rec3 release];
	pumpRunLoopUntil(^BOOL {
		return __atomic_load_n(fakeAlive, __ATOMIC_SEQ_CST) == 0;
	}, 2.0);
	CHECK(__atomic_load_n(fakeAlive, __ATOMIC_SEQ_CST) == 0);
	CHECK(watcher3->finishedCount == 0);
	[watcher3 release];
	[[NSFileManager defaultManager] removeItemAtURL:url3 error:nil];
}

int main(void) {
	alarm(30);
	@autoreleasepool {
		testInitAndProperties();

		unsigned (*fakeRecord)(int64_t) = dlsym(RTLD_DEFAULT, "fakeInputRecord");
		int *fakeAlive = dlsym(RTLD_DEFAULT, "fakeInputsAlive");
		if (!fakeRecord || !fakeAlive) {
			printf("FAIL: libavfaudio-fake-devices.dylib not loaded\n");
			return 1;
		}
		testRecordPauseResumeAndMeters(fakeRecord, fakeAlive);
		testRecordForDuration(fakeRecord, fakeAlive);
	}
	if (g_failures == 0)
		printf("PASS\n");
	return g_failures ? 1 : 0;
}
