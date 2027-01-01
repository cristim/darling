// Does stopping from another thread wait for a running IOProc? Public CoreAudio and AudioToolbox API only; prints numbers.
// usage: halstop list | halstop CASE   one case per process, ended after 5 s: what has not returned by then hangs
//   STOPPER/WORK   the IOProc sleeps 300 ms once and then does WORK; 50 ms into the sleep another thread calls STOPPER
//                  stoppers: stop, destroy (without a stop before), unitstop, dispose (unit still running), none-hal, none-unit
//   two/...        two IOProcs on the device, the first sleeps: stop the other one, or the sleeping one
//   listen/Q-T     a listener block stops the device during the sleep; Q: own queue or null; T: the buffer size is set by the
//                  main thread during the sleep, or by the IOProc itself after it
// Times are in ms after the sleeping call began. call..ret: the stopper; work..wret: the work; leave: that call of the IOProc
// ends; after: calls begun after the stopper returned; later: calls begun after that one left;
// other: calls of the second IOProc after that.
#include <AudioToolbox/AudioToolbox.h>
#include <CoreAudio/CoreAudio.h>
#include <dispatch/dispatch.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static const char *stoppers[] = {"stop", "destroy", "unitstop", "dispose", "none-hal", "none-unit"};
static const char *works[] = {"nothing", "get", "set-buffer", "set-rate", "start", "stop", "destroy", "create", "add-listener", "remove-listener"};
static const char *others[] = {"two/stop-other", "two/stop-sleeping", "two/destroy-other", "listen/own-main", "listen/null-main",
                               "listen/own-proc", "listen/null-proc"};
static char stopper[32], work[32];
static AudioObjectID device;
static AudioDeviceIOProcID procA, procB;
static AudioUnit unit;
static int usesUnit, noSleep;
static UInt32 otherSize;
static Float64 rate, otherRate;
static atomic_int calls, callsB, after, afterB, later, status = -1, workStatus = -1, setStatus = -1;
static _Atomic double enter, leave, callAt, retAt, workAt, workRet, setRet;
static atomic_int inFlight = -1;
static dispatch_semaphore_t entered;

static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e6; }
static AudioObjectPropertyAddress at(AudioObjectPropertySelector s) {
    return (AudioObjectPropertyAddress){s, kAudioObjectPropertyScopeGlobal, 0};
}
static OSStatus listener(AudioObjectID o, UInt32 n, const AudioObjectPropertyAddress *a, void *c) { return 0; }
static OSStatus setBuffer(void) {
    AudioObjectPropertyAddress a = at(kAudioDevicePropertyBufferFrameSize);
    return AudioObjectSetPropertyData(device, &a, 0, NULL, sizeof otherSize, &otherSize);
}
static OSStatus ioproc(AudioObjectID, const AudioTimeStamp *, const AudioBufferList *, const AudioTimeStamp *, AudioBufferList *,
                       const AudioTimeStamp *, void *);

static OSStatus doWork(void) {
    AudioObjectPropertyAddress size = at(kAudioDevicePropertyBufferFrameSize), nominal = at(kAudioDevicePropertyNominalSampleRate);
    UInt32 value, bytes = sizeof value;
    if (!strcmp(work, "get")) return AudioObjectGetPropertyData(device, &size, 0, NULL, &bytes, &value);
    if (!strcmp(work, "set-buffer")) return setBuffer();
    if (!strcmp(work, "set-rate")) return AudioObjectSetPropertyData(device, &nominal, 0, NULL, sizeof otherRate, &otherRate);
    if (!strcmp(work, "start")) return usesUnit ? AudioOutputUnitStart(unit) : AudioDeviceStart(device, procA);
    if (!strcmp(work, "stop")) return usesUnit ? AudioOutputUnitStop(unit) : AudioDeviceStop(device, procA);
    if (!strcmp(work, "destroy")) return usesUnit ? AudioComponentInstanceDispose(unit) : AudioDeviceDestroyIOProcID(device, procA);
    if (!strcmp(work, "create")) { AudioDeviceIOProcID p; return AudioDeviceCreateIOProcID(device, ioproc, (void *)2, &p); }
    if (!strcmp(work, "add-listener")) return AudioObjectAddPropertyListener(device, &nominal, listener, NULL);
    if (!strcmp(work, "remove-listener")) return AudioObjectRemovePropertyListener(device, &size, listener, NULL);
    return 0;
}

static void called(void) {
    int n = ++calls;
    if (retAt != 0) after++;
    if (leave != 0) later++;
    if (n != 5) return;
    enter = now();
    dispatch_semaphore_signal(entered);
    if (!noSleep) usleep(300000);
    if (strcmp(work, "nothing")) { workAt = now(); workStatus = doWork(); workRet = now(); }
    leave = now();
}
static OSStatus ioproc(AudioObjectID d, const AudioTimeStamp *n, const AudioBufferList *i, const AudioTimeStamp *it, AudioBufferList *o,
                       const AudioTimeStamp *ot, void *which) {
    for (UInt32 b = 0; o && b < o->mNumberBuffers; b++) memset(o->mBuffers[b].mData, 0, o->mBuffers[b].mDataByteSize);
    if (which == (void *)1) called();
    else { callsB++; if (retAt != 0) afterB++; }
    return 0;
}
static OSStatus render(void *c, AudioUnitRenderActionFlags *f, const AudioTimeStamp *t, UInt32 bus, UInt32 n, AudioBufferList *o) {
    for (UInt32 b = 0; b < o->mNumberBuffers; b++) memset(o->mBuffers[b].mData, 0, o->mBuffers[b].mDataByteSize);
    called();
    return 0;
}

static void ms(const char *name, double t) { if (t != 0) printf(" %s=%.1f", name, t - enter); else printf(" %s=-", name); }
static void finish(const char *how, int code) {
    static atomic_flag once = ATOMIC_FLAG_INIT;
    if (atomic_flag_test_and_set(&once)) { sleep(9); }
    printf("case=%s/%s end=%s", stopper, work, how);
    ms("call", callAt); ms("ret", retAt); printf(" status=%d running_at_ret=%d", status, inFlight);
    ms("work", workAt); ms("wret", workRet); printf(" wstatus=%d", workStatus); ms("leave", leave);
    if (!strcmp(stopper, "listen")) { ms("set_ret", setRet); printf(" set_status=%d", setStatus); }
    printf(" calls=%d later=%d after=%d other_calls=%d other=%d\n", calls, later, after, callsB, afterB);
    fflush(stdout);
    _exit(code);
}
static void *watch(void *c) { usleep(5000000); finish(enter == 0 ? "never-began" : "HANG", 1); return NULL; }

static void stopping(OSStatus (^body)(void)) {
    callAt = now();
    OSStatus s = body();
    inFlight = leave == 0;
    retAt = now();
    status = s;
}
#define TRY(what) do { OSStatus s_ = (what); if (s_) { printf("case=%s/%s setup failed line %d status %d\n", stopper, work, __LINE__, (int)s_); return 2; } } while (0)

int main(int argc, char **argv) {
    if (argc == 2 && !strcmp(argv[1], "list")) {
        puts("stop/idle\ndestroy/idle\nunitstop/idle\ndispose/idle");
        for (int s = 0; s < 6; s++) for (int w = 0; w < 10; w++) if (s < 4 || w) printf("%s/%s\n", stoppers[s], works[w]);
        for (int i = 0; i < 7; i++) puts(others[i]);
        return 0;
    }
    if (argc != 2 || sscanf(argv[1], "%31[^/]/%31s", stopper, work) != 2) { puts("usage: halstop list | halstop CASE"); return 2; }
    char part[32];
    strcpy(part, work);
    if (!strcmp(work, "idle")) { noSleep = 1; strcpy(work, "nothing"); strcpy(part, "idle"); }
    int two = !strcmp(stopper, "two"), listen = !strcmp(stopper, "listen");
    usesUnit = !strcmp(stopper, "unitstop") || !strcmp(stopper, "dispose") || !strcmp(stopper, "none-unit");
    entered = dispatch_semaphore_create(0);
    AudioObjectPropertyAddress a = at(kAudioHardwarePropertyDefaultOutputDevice);
    UInt32 n = sizeof device, size = 0;
    TRY(AudioObjectGetPropertyData(kAudioObjectSystemObject, &a, 0, NULL, &n, &device));
    if (!device) { puts("no device"); return 2; }
    a = at(kAudioDevicePropertyBufferFrameSize); n = sizeof size;
    TRY(AudioObjectGetPropertyData(device, &a, 0, NULL, &n, &size));
    otherSize = size == 256 ? 1024 : 256;
    if (!strcmp(work, "remove-listener")) TRY(AudioObjectAddPropertyListener(device, &a, listener, NULL));
    a = at(kAudioDevicePropertyNominalSampleRate); n = sizeof rate;
    TRY(AudioObjectGetPropertyData(device, &a, 0, NULL, &n, &rate));
    otherRate = rate;
    AudioValueRange ranges[32]; n = sizeof ranges;
    a = at(kAudioDevicePropertyAvailableNominalSampleRates);
    if (!AudioObjectGetPropertyData(device, &a, 0, NULL, &n, ranges))
        for (UInt32 i = 0; i < n / sizeof *ranges; i++) if (ranges[i].mMinimum != rate) otherRate = ranges[i].mMinimum;
    if (!strcmp(work, "set-rate")) printf("rate %.0f to %.0f\n", rate, otherRate);

    pthread_t watcher;
    pthread_create(&watcher, NULL, watch, NULL);
    if (usesUnit) {
        AudioComponentDescription d = {kAudioUnitType_Output, kAudioUnitSubType_DefaultOutput, kAudioUnitManufacturer_Apple, 0, 0};
        TRY(AudioComponentInstanceNew(AudioComponentFindNext(NULL, &d), &unit));
        AURenderCallbackStruct c = {render, NULL};
        TRY(AudioUnitSetProperty(unit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &c, sizeof c));
        TRY(AudioUnitInitialize(unit));
        TRY(AudioOutputUnitStart(unit));
    } else {
        TRY(AudioDeviceCreateIOProcID(device, ioproc, (void *)1, &procA));
        if (two) { TRY(AudioDeviceCreateIOProcID(device, ioproc, (void *)2, &procB)); TRY(AudioDeviceStart(device, procB)); }
        if (listen) {
            AudioObjectPropertyAddress b = at(kAudioDevicePropertyBufferFrameSize);
            dispatch_queue_t q = strncmp(work, "own", 3) ? NULL : dispatch_queue_create("stop", NULL);
            TRY(AudioObjectAddPropertyListenerBlock(device, &b, q, ^(UInt32 c, const AudioObjectPropertyAddress *p) {
                if (enter != 0 && callAt == 0) stopping(^{ return AudioDeviceStop(device, procA); });
            }));
        }
        TRY(AudioDeviceStart(device, procA));
    }
    int byProc = listen && strstr(work, "-proc") != NULL;
    strcpy(part, work);
    if (byProc) strcpy(work, "set-buffer"); // the IOProc's own work
    dispatch_semaphore_wait(entered, DISPATCH_TIME_FOREVER);
    usleep(50000);
    if (!strcmp(stopper, "stop")) stopping(^{ return AudioDeviceStop(device, procA); });
    else if (!strcmp(stopper, "destroy")) stopping(^{ return AudioDeviceDestroyIOProcID(device, procA); });
    else if (!strcmp(stopper, "unitstop")) stopping(^{ return AudioOutputUnitStop(unit); });
    else if (!strcmp(stopper, "dispose")) stopping(^{ return AudioComponentInstanceDispose(unit); });
    else if (!strcmp(work, "stop-other")) stopping(^{ return AudioDeviceStop(device, procB); });
    else if (!strcmp(work, "destroy-other")) stopping(^{ return AudioDeviceDestroyIOProcID(device, procB); });
    else if (!strcmp(work, "stop-sleeping")) stopping(^{ return AudioDeviceStop(device, procA); });
    else if (listen && !byProc) { setStatus = setBuffer(); setRet = now(); }
    // 800 ms more than the sleep, so that later calls show; the watcher ends what never leaves
    while (leave == 0) usleep(1000);
    usleep(800000);
    if (listen) while (retAt == 0) usleep(1000);
    if (noSleep) strcpy(work, "idle"); else strcpy(work, part);
    finish("ok", 0);
}
