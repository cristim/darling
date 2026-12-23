// CFLAGS: -framework Foundation -framework AVFAudio
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
#include <signal.h>
#include <unistd.h>
#define T "F2"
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

static void on_alarm(int sig)
{
    static const char msg[] = "F2: alarm = fired, the last printed call did not return\n";
    write(STDOUT_FILENO, msg, sizeof(msg) - 1);
    _exit(3);
}

static int stopFromBlock;
static AVAudioEngine *engine;

static void render(const char *q, AVAudioFrameCount frames, AVAudioPCMBuffer *buffer)
{
    STEP(q, {
        NSError *error = nil;
        printf("F2: %s: calling renderOffline %u = now\n", q, (unsigned)frames);
        AVAudioEngineManualRenderingStatus status = [engine renderOffline:frames toBuffer:buffer error:&error];
        printf("F2: %s: status, error, frameLength = %ld %s %u\n", q, (long)status, Err(error),
            (unsigned)[buffer frameLength]);
        printf("F2: %s: isRunning, sample time = %d %lld\n", q, [engine isRunning],
            (long long)[engine manualRenderingSampleTime]);
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, on_alarm);
    alarm(30);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    STEP("setup", {
        engine = [[AVAudioEngine alloc] init];
        AVAudioFormat *format = [[[AVAudioFormat alloc] initWithCommonFormat:AVAudioPCMFormatFloat32 sampleRate:48000
            channels:2 interleaved:NO] autorelease];
        AVAudioPCMBuffer *buffer = [[[AVAudioPCMBuffer alloc] initWithPCMFormat:format frameCapacity:4097]
            autorelease];
        NSError *error = nil;
        printf("F2: calling enableManualRenderingMode = now\n");
        BOOL ok = [engine enableManualRenderingMode:AVAudioEngineManualRenderingModeOffline format:format
            maximumFrameCount:4096 error:&error];
        printf("F2: enableManualRenderingMode = %d %s\n", ok, Err(error));
        AVAudioSourceNode *source = [[AVAudioSourceNode alloc] initWithRenderBlock:
            ^OSStatus(BOOL *isSilence, const AudioTimeStamp *timestamp, AVAudioFrameCount frames, AudioBufferList *out) {
                for (UInt32 b = 0; b < out->mNumberBuffers; b++) {
                    float *samples = out->mBuffers[b].mData;
                    for (AVAudioFrameCount f = 0; f < frames; f++)
                        samples[f] = 0.25f;
                }
                if (stopFromBlock) {
                    stopFromBlock = 0;
                    printf("F2: in source block, calling stop = now\n");
                    @try {
                        [engine stop];
                        printf("F2: stop returned inside block, isRunning = %d\n", [engine isRunning]);
                    } @catch (NSException *e) {
                        printf("F2: stop inside block: exception = %s: %s\n", Str([e name]), Str([e reason]));
                    }
                }
                return noErr;
            }];
        printf("F2: calling attach and connect = now\n");
        [engine attachNode:source];
        [engine connect:source to:[engine mainMixerNode] format:nil];
        render("before start", 16, buffer);
        printf("F2: calling start = now\n");
        ok = [engine startAndReturnError:&error];
        printf("F2: start = %d %s\n", ok, ok ? "no error" : Err(error));
        render("first", 64, buffer);
        render("over the maximum", 4097, buffer);
        STEP("enable while running", {
            NSError *again = nil;
            printf("F2: calling enableManualRenderingMode while running = now\n");
            BOOL second = [engine enableManualRenderingMode:AVAudioEngineManualRenderingModeOffline format:format
                maximumFrameCount:4096 error:&again];
            printf("F2: enable while running = %d %s\n", second, Err(again));
        });
        STEP("reset", {
            printf("F2: calling reset = now\n");
            [engine reset];
            printf("F2: after reset isRunning, sample time = %d %lld\n", [engine isRunning],
                (long long)[engine manualRenderingSampleTime]);
        });
        stopFromBlock = 1;
        render("source block calls stop", 64, buffer);
        render("after that", 16, buffer);
        STEP("disable", {
            printf("F2: calling disableManualRenderingMode = now\n");
            [engine disableManualRenderingMode];
            printf("F2: isInManualRenderingMode = %d\n", [engine isInManualRenderingMode]);
        });
        render("after disable", 16, buffer);
    });
    [pool drain];
    return 0;
}
