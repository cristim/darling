// CFLAGS: -framework Foundation -framework AVFAudio
#import <AVFAudio/AVFAudio.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>
#define T "F4"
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

static AVAudioFormat *format(double rate, AVAudioChannelCount channels)
{
    return [[[AVAudioFormat alloc] initWithCommonFormat:AVAudioPCMFormatFloat32 sampleRate:rate channels:channels
        interleaved:NO] autorelease];
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(30);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    STEP("converter object", {
        AVAudioConverter *c = [[[AVAudioConverter alloc] initFromFormat:format(24000, 1) toFormat:format(48000, 1)]
            autorelease];
        printf("F4: AVAudioConverter 24000 to 48000: primeMethod = %ld\n", (long)[c primeMethod]);
        printf("F4: AVAudioConverter 24000 to 48000: primeInfo leading, trailing = %u %u\n",
            (unsigned)[c primeInfo].leadingFrames, (unsigned)[c primeInfo].trailingFrames);
    });
    STEP("engine", {
        AVAudioEngine *engine = [[[AVAudioEngine alloc] init] autorelease];
        AVAudioFormat *mono = format(24000, 1);
        __block long long position = 0;
        __block int calls = 0;
        AVAudioSourceNode *source = [[[AVAudioSourceNode alloc] initWithFormat:mono renderBlock:
            ^OSStatus(BOOL *isSilence, const AudioTimeStamp *timestamp, AVAudioFrameCount frames, AudioBufferList *out) {
                float *samples = out->mBuffers[0].mData;
                for (AVAudioFrameCount f = 0; f < frames; f++)
                    samples[f] = (float)sin(2 * M_PI * 1000.0 * (double)(position + f) / 24000.0);
                position += frames;
                calls++;
                return noErr;
            }] autorelease];
        NSError *error = nil;
        BOOL ok = [engine enableManualRenderingMode:AVAudioEngineManualRenderingModeOffline format:format(48000, 2)
            maximumFrameCount:4096 error:&error];
        printf("F4: enableManualRenderingMode = %d %s\n", ok, Err(error));
        [engine attachNode:source];
        [engine connect:source to:[engine mainMixerNode] format:mono];
        ok = [engine startAndReturnError:&error];
        printf("F4: start = %d\n", ok);
        printf("F4: latency of source, main mixer, output node = %g %g %g\n", [source latency],
            [[engine mainMixerNode] latency], [[engine outputNode] latency]);
        AVAudioPCMBuffer *buffer = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:[engine manualRenderingFormat]
            frameCapacity:96] autorelease];
        AVAudioEngineManualRenderingStatus status = [engine renderOffline:96 toBuffer:buffer error:&error];
        printf("F4: render status, frameLength = %ld %u\n", (long)status, (unsigned)[buffer frameLength]);
        printf("F4: source frames asked, block calls = %lld %d\n", position, calls);
        const float *d = [buffer floatChannelData][0];
        for (AVAudioFrameCount f = 0; f < [buffer frameLength]; f += 8) {
            printf("F4: frames from %u =", (unsigned)f);
            for (AVAudioFrameCount k = f; k < f + 8 && k < [buffer frameLength]; k++)
                printf(" %.4f", d[k]);
            printf("\n");
        }
        [engine stop];
    });
    [pool drain];
    return 0;
}
