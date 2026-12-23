// CFLAGS: -framework Foundation -framework AVFAudio
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
#include <string.h>
#include <stdatomic.h>
#include <pthread.h>
#include <signal.h>
#include <unistd.h>
#define T "F1"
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

static atomic_int renders, stopped, release_, returned;
static pthread_t firstThread;
static atomic_int sameThreadAfter;

static void on_alarm(int sig)
{
    static const char msg[] = "F1: alarm = fired, the last printed call did not return\n";
    write(STDOUT_FILENO, msg, sizeof(msg) - 1);
    _exit(3);
}

// The first render call stops the engine. With `hold`, that call then stays in the block until the main thread lets
// it go, at most 6 s.
static void scenario(const char *q, BOOL hold)
{
    atomic_store(&renders, 0);
    atomic_store(&stopped, 0);
    atomic_store(&release_, 0);
    atomic_store(&returned, 0);
    atomic_store(&sameThreadAfter, 0);
    alarm(17);
    STEP(q, {
        __block AVAudioEngine *engine = [[AVAudioEngine alloc] init];
        AVAudioSourceNode *source = [[AVAudioSourceNode alloc] initWithRenderBlock:
            ^OSStatus(BOOL *isSilence, const AudioTimeStamp *timestamp, AVAudioFrameCount frames, AudioBufferList *out) {
                for (UInt32 i = 0; i < out->mNumberBuffers; i++)
                    memset(out->mBuffers[i].mData, 0, out->mBuffers[i].mDataByteSize);
                *isSilence = YES;
                if (atomic_fetch_add(&renders, 1) == 0) {
                    firstThread = pthread_self();
                    printf("F1: %s: in render block, calling stop = now\n", q);
                    @try {
                        [engine stop];
                        printf("F1: %s: stop returned inside block, isRunning = %d\n", q, [engine isRunning]);
                    } @catch (NSException *e) {
                        printf("F1: %s: stop inside block: exception = %s: %s\n", q, Str([e name]), Str([e reason]));
                    }
                    atomic_store(&stopped, 1);
                    for (int i = 0; hold && i < 600 && !atomic_load(&release_); i++)
                        usleep(10000);
                    atomic_store(&returned, 1);
                } else if (pthread_equal(pthread_self(), firstThread)) {
                    atomic_fetch_add(&sameThreadAfter, 1);
                }
                return noErr;
            }];
        [engine attachNode:source];
        [engine connect:source to:[engine mainMixerNode] format:nil];
        NSError *error = nil;
        printf("F1: %s: calling start = now\n", q);
        BOOL ok = [engine startAndReturnError:&error];
        printf("F1: %s: start = %d %s\n", q, ok, error ? Str([error localizedDescription]) : "no error");
        if (ok) {
            for (int i = 0; i < 400 && !atomic_load(&stopped); i++)
                usleep(10000);
            printf("F1: %s: stop seen by main thread, renders = %d %d\n", q, atomic_load(&stopped),
                atomic_load(&renders));
            if (!hold)
                usleep(300000);
            printf("F1: %s: isRunning, renders before restart = %d %d\n", q, [engine isRunning],
                atomic_load(&renders));
            error = nil;
            printf("F1: %s: calling restart = now\n", q);
            ok = [engine startAndReturnError:&error];
            printf("F1: %s: restart = %d %s\n", q, ok, error ? Str([error localizedDescription]) : "no error");
            usleep(500000);
            printf("F1: %s: renders 0.5 s after restart, block returned = %d %d\n", q, atomic_load(&renders),
                atomic_load(&returned));
            atomic_store(&release_, 1);
            usleep(500000);
            printf("F1: %s: renders 0.5 s after release, block returned = %d %d\n", q, atomic_load(&renders),
                atomic_load(&returned));
            printf("F1: %s: later calls on the first render thread = %d\n", q, atomic_load(&sameThreadAfter));
            printf("F1: %s: calling final stop = now\n", q);
            [engine stop];
            printf("F1: %s: final stop = returned\n", q);
        }
        atomic_store(&release_, 1);
    });
    alarm(0);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGALRM, on_alarm);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    scenario("block returns at once", NO);
    scenario("block held during restart", YES);
    [pool drain];
    return 0;
}
