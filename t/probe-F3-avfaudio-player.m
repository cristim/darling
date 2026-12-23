// CFLAGS: -framework Foundation -framework AVFAudio
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
#include <stdatomic.h>
#include <signal.h>
#include <unistd.h>
#define T "F3"
static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("%s: %s: exception = %s: %s\n", T, q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("%s: %s: exception = %s\n", T, q, Str(x_)); } \
    } while (0)
static const char *Err(NSError *e)
{
    if (e == nil)
        return "nil";
    return [[NSString stringWithFormat:@"%@ %ld", [e domain], (long)[e code]] UTF8String];
}

static atomic_int handled;

static void on_signal(int sig)
{
    static const char alarmed[] = "F3: signal = SIGALRM in the last printed step\n";
    static const char fpe[] = "F3: signal = SIGFPE in the last printed step\n";
    if (sig == SIGALRM)
        write(STDOUT_FILENO, alarmed, sizeof(alarmed) - 1);
    else
        write(STDOUT_FILENO, fpe, sizeof(fpe) - 1);
    _exit(3);
}

static AVAudioFormat *format(AVAudioCommonFormat common, AVAudioChannelCount channels)
{
    return [[[AVAudioFormat alloc] initWithCommonFormat:common sampleRate:48000 channels:channels interleaved:NO]
        autorelease];
}

// Frame f of every float channel holds (f + 1) / 4096.
static AVAudioPCMBuffer *ramp(AVAudioFormat *f, AVAudioFrameCount frames)
{
    AVAudioPCMBuffer *b = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:f frameCapacity:frames ? frames : 1]
        autorelease];
    [b setFrameLength:frames];
    for (AVAudioChannelCount c = 0; [b floatChannelData] != NULL && c < [f channelCount]; c++)
        for (AVAudioFrameCount i = 0; i < frames; i++)
            [b floatChannelData][c][i] = (i + 1) / 4096.0f;
    return b;
}

static void render(const char *q, AVAudioEngine *engine, AVAudioFrameCount frames)
{
    AVAudioPCMBuffer *out = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:[engine manualRenderingFormat]
        frameCapacity:frames] autorelease];
    NSError *error = nil;
    printf("F3: %s: calling renderOffline %u = now\n", q, (unsigned)frames);
    AVAudioEngineManualRenderingStatus status = [engine renderOffline:frames toBuffer:out error:&error];
    const float *d = [out floatChannelData][0];
    AVAudioFrameCount n = [out frameLength], nonzero = 0;
    for (AVAudioFrameCount i = 0; i < n; i++)
        nonzero += d[i] != 0;
    printf("F3: %s: status, error, nonzero frames = %ld %s %u\n", q, (long)status, Err(error), (unsigned)nonzero);
    if (n >= 100)
        printf("F3: %s: samples*4096 at 0,1,49,50,99 = %.1f %.1f %.1f %.1f %.1f\n", q, d[0] * 4096, d[1] * 4096,
            d[49] * 4096, d[50] * 4096, d[99] * 4096);
    usleep(200000);
    printf("F3: %s: completion handlers so far = %d\n", q, atomic_load(&handled));
}

static void scenario(const char *q, AVAudioCommonFormat common, AVAudioChannelCount channels,
    AVAudioFrameCount frames, AVAudioPlayerNodeBufferOptions options, BOOL followed)
{
    atomic_store(&handled, 0);
    alarm(8);
    STEP(q, {
        AVAudioEngine *engine = [[[AVAudioEngine alloc] init] autorelease];
        AVAudioPlayerNode *player = [[[AVAudioPlayerNode alloc] init] autorelease];
        AVAudioFormat *stereo = format(AVAudioPCMFormatFloat32, 2);
        NSError *error = nil;
        [engine enableManualRenderingMode:AVAudioEngineManualRenderingModeOffline format:stereo
            maximumFrameCount:4096 error:&error];
        [engine attachNode:player];
        [engine connect:player to:[engine mainMixerNode] format:stereo];
        BOOL ok = [engine startAndReturnError:&error];
        printf("F3: %s: start = %d\n", q, ok);
        AVAudioPCMBuffer *buffer = ramp(format(common, channels), frames);
        printf("F3: %s: calling scheduleBuffer, %u frames = now\n", q, (unsigned)frames);
        [player scheduleBuffer:buffer atTime:nil options:options completionHandler:^{
            atomic_fetch_add(&handled, 1);
        }];
        if (followed) {
            printf("F3: %s: calling scheduleBuffer of a second, 100 frames = now\n", q);
            [player scheduleBuffer:ramp(stereo, 100) completionHandler:^{ atomic_fetch_add(&handled, 1); }];
        }
        printf("F3: %s: calling play = now\n", q);
        [player play];
        render(q, engine, 150);
        printf("F3: %s: calling stop = now\n", q);
        [player stop];
        [engine stop];
        usleep(200000);
        printf("F3: %s: completion handlers after stop = %d\n", q, atomic_load(&handled));
    });
    alarm(0);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, on_signal);
    signal(SIGFPE, on_signal);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    scenario("plain", AVAudioPCMFormatFloat32, 2, 100, 0, NO);
    scenario("loop", AVAudioPCMFormatFloat32, 2, 100, AVAudioPlayerNodeBufferLoops, NO);
    scenario("mono buffer", AVAudioPCMFormatFloat32, 1, 100, 0, NO);
    scenario("int16 buffer", AVAudioPCMFormatInt16, 2, 100, 0, NO);
    scenario("zero frames", AVAudioPCMFormatFloat32, 2, 0, 0, YES);
    scenario("zero frames with loop", AVAudioPCMFormatFloat32, 2, 0, AVAudioPlayerNodeBufferLoops, YES);
    [pool drain];
    return 0;
}
