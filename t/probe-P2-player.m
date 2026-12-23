// CFLAGS: -framework Foundation -framework AVFAudio
// How does AVAudioPlayerNode start, survive an engine stop, drop buffers and treat empty ones? Offline rendering, no device.
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
#include <unistd.h>

static AVAudioFormat *fmt;
static AVAudioPCMBuffer *ramp(AVAudioFrameCount n, int first)
{
	AVAudioPCMBuffer *b = [[AVAudioPCMBuffer alloc] initWithPCMFormat: fmt frameCapacity: n ? n : 1];
	b.frameLength = n;
	for (AVAudioFrameCount f = 0; f < n; f++) { b.floatChannelData[0][f] = (first + (int)f) / 4096.0f; b.floatChannelData[1][f] = -b.floatChannelData[0][f]; }
	return b;
}
static AVAudioEngine *engineFor(AVAudioPlayerNode *p)
{
	AVAudioEngine *e = [[AVAudioEngine alloc] init]; NSError *err = nil;
	if (![e enableManualRenderingMode: AVAudioEngineManualRenderingModeOffline format: fmt maximumFrameCount: 4096 error: &err]) printf("P: no manual mode\n");
	[e attachNode: p]; [e connect: p to: e.mainMixerNode format: fmt];
	return e;
}
static void start(AVAudioEngine *e, const char *w) { NSError *err = nil; BOOL ok = [e startAndReturnError: &err]; printf("P: %s: engine start = %d, error %ld\n", w, ok, (long)[err code]); }
static void render(AVAudioEngine *e, AVAudioFrameCount n, const char *w)
{
	AVAudioPCMBuffer *b = [[AVAudioPCMBuffer alloc] initWithPCMFormat: fmt frameCapacity: n]; NSError *err = nil;
	NSInteger s = [e renderOffline: n toBuffer: b error: &err];
	int first = -1, last = -1; for (AVAudioFrameCount f = 0; s == 0 && f < b.frameLength; f++) if (b.floatChannelData[0][f] != 0) { if (first < 0) first = f; last = f; }
	printf("P: %s: status %ld, first sound at %d = %g, last at %d = %g (units of 1/4096)\n", w, (long)s, first, first < 0 ? 0 : b.floatChannelData[0][first] * 4096, last, last < 0 ? 0 : b.floatChannelData[0][last] * 4096);
}
#define TRY(w, ...) @try { __VA_ARGS__; } @catch (NSException *x) { printf("P: %s: exception %s: %s\n", w, [[x name] UTF8String], [[x reason] UTF8String]); }
static void later(AVAudioPlayerNode *p, AVAudioPCMBuffer *b, AVAudioPlayerNodeBufferOptions o, const char *w)
{
	[p scheduleBuffer: b atTime: nil options: o completionHandler: ^{ printf("P: handler of %s\n", w); }];
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0); alarm(50);
	NSAutoreleasePool *pool = [NSAutoreleasePool new];
	fmt = [[AVAudioFormat alloc] initWithCommonFormat: AVAudioPCMFormatFloat32 sampleRate: 48000 channels: 2 interleaved: NO];

	AVAudioPlayerNode *a = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ea = engineFor(a); start(ea, "A");
	[ea pause]; later(a, ramp(100, 1), 0, "A"); TRY("A play while paused", [a play]); printf("P: A playing on a paused engine = %d, engine running %d\n", a.playing, ea.running);
	start(ea, "A again"); printf("P: A playing after the start = %d\n", a.playing); render(ea, 200, "A after play on a paused engine"); TRY("A play again", [a play]); render(ea, 200, "A after another play");

	AVAudioPlayerNode *b = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *eb = engineFor(b); start(eb, "B"); later(b, ramp(100, 1), AVAudioPlayerNodeBufferLoops, "B loop"); [b play]; render(eb, 30, "B");
	[b pause]; [eb pause]; [b play]; printf("P: B playing after player pause, engine pause, play = %d\n", b.playing); start(eb, "B again"); render(eb, 30, "B");

	AVAudioPlayerNode *c = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ec = engineFor(c); start(ec, "C"); later(c, ramp(100, 1), AVAudioPlayerNodeBufferLoops, "C loop"); [c play]; render(ec, 30, "C");
	[ec reset]; printf("P: C playing after engine reset = %d\n", c.playing); usleep(300000); render(ec, 30, "C after engine reset");
	[ec stop]; usleep(300000); later(c, ramp(100, 201), 0, "C new"); start(ec, "C again"); printf("P: C playing = %d\n", c.playing); render(ec, 200, "C scheduled while stopped"); render(ec, 200, "C once more");

	AVAudioPlayerNode *d = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ed = engineFor(d); start(ed, "D"); [d play]; later(d, ramp(100, 1), 0, "D");
	for (int k = 0; k < 6; k++) { render(ed, 50, "D scheduled after play"); usleep(50000); }
	later(d, ramp(100, 1), 0, "D second"); usleep(200000); for (int k = 0; k < 3; k++) render(ed, 50, "D second, after a wait");
	printf("P: end\n");
	[pool drain];
	return 0;
}
