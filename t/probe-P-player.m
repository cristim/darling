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

	AVAudioPlayerNode *a = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ea = engineFor(a);
	TRY("A play first", later(a, ramp(100, 1), 0, "A"); [a play]);
	printf("P: A playing before the engine runs = %d\n", a.playing);
	start(ea, "A"); printf("P: A playing after the start = %d\n", a.playing);
	render(ea, 200, "A after the start");
	TRY("A play again", [a play]); printf("P: A playing after a second play = %d\n", a.playing);
	render(ea, 200, "A after a second play"); render(ea, 200, "A once more"); usleep(300000);
	printf("P: A playing with an empty queue = %d\n", a.playing);

	AVAudioPlayerNode *b = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *eb = engineFor(b); start(eb, "B");
	later(b, ramp(100, 1), AVAudioPlayerNodeBufferLoops, "B loop"); [b play]; render(eb, 130, "B loop");
	[eb pause]; printf("P: B playing after engine pause = %d\n", b.playing); start(eb, "B after pause"); render(eb, 50, "B after engine pause and start");
	[eb stop]; printf("P: B playing after engine stop = %d\n", b.playing); usleep(300000); start(eb, "B after stop"); printf("P: B playing after engine restart = %d\n", b.playing);
	render(eb, 50, "B after engine stop and start"); TRY("B play again", [b play]); render(eb, 50, "B after another play");
	[b stop]; TRY("B stop and play", [b play]); render(eb, 50, "B after player stop and play"); usleep(300000);

	for (int k = 0; k < 3; k++) {
		AVAudioPlayerNode *c = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ec = engineFor(c); start(ec, "C");
		later(c, ramp(100, 1), AVAudioPlayerNodeBufferLoops, "C loop"); later(c, ramp(10, 200), 0, "C second"); later(c, ramp(10, 300), 0, "C third");
		[c play]; render(ec, 250, "C"); [c stop]; printf("P: C stopped\n"); usleep(300000);
	}

	AVAudioPlayerNode *d = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ed = engineFor(d); start(ed, "D"); [d play];
	[d scheduleBuffer: ramp(10, 1) completionHandler: ^{ printf("P: D handler stops both\n"); [d stop]; [ed stop]; printf("P: D stopped\n"); }];
	render(ed, 20, "D"); usleep(500000); printf("P: D playing %d, running %d\n", d.playing, ed.running);

	AVAudioPlayerNode *z = [[AVAudioPlayerNode alloc] init]; AVAudioEngine *ez = engineFor(z); start(ez, "Z"); [z play];
	TRY("Z empty", later(z, ramp(0, 0), 0, "Z empty")); later(z, ramp(100, 1), 0, "Z next"); render(ez, 150, "Z after an empty buffer"); usleep(300000);
	printf("P: Z empty loop, before scheduling\n");
	TRY("Z empty loop", later(z, ramp(0, 0), AVAudioPlayerNodeBufferLoops, "Z empty loop")); printf("P: Z empty loop, scheduled\n");
	render(ez, 150, "Z after an empty loop"); usleep(300000); render(ez, 150, "Z after an empty loop, again"); printf("P: end\n");
	[pool drain];
	return 0;
}
