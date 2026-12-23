// How do timers that a CMTimebase manages behave? Black-box output only; public API only.
// Build: clang -fblocks -framework CoreMedia -framework CoreFoundation timebasetimers.c -o timebasetimers
// Takes about 40 s and ends with END. Times are in ms since the start of a case.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CoreMedia.h>
#include <dispatch/dispatch.h>
#include <math.h>
#include <stdio.h>

typedef struct {
    int dispatch;            // 0: run loop timer, 1: dispatch source
    CFRunLoopTimerRef timer;
    dispatch_source_t source;
    CMTimebaseRef timebase, parent;
    CFAbsoluteTime start;
    int fired;
} Case;

static const char *kind(Case *c) { return c->dispatch ? "source" : "timer "; }
static CMTime seconds(double s) { return CMTimeMakeWithSeconds(s, 1000); }

static void report(Case *c) {
    c->fired++;
    printf("    fired at %.0f ms, timebase %.2f s\n", (CFAbsoluteTimeGetCurrent() - c->start) * 1000,
           CMTimeGetSeconds(CMTimebaseGetTime(c->timebase)));
}

static CFRunLoopTimerRef makeTimer(double interval, void (^block)(CFRunLoopTimerRef)) {
    return CFRunLoopTimerCreateWithHandler(NULL, kCMTimebaseFarFutureCFAbsoluteTime, interval, 0, 0, block);
}

static dispatch_source_t makeSource(void (^block)(void)) {
    dispatch_source_t source = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_event_handler(source, block);
    dispatch_resume(source);
    return source;
}

static OSStatus add(Case *c) {
    return c->dispatch ? CMTimebaseAddTimerDispatchSource(c->timebase, c->source)
                       : CMTimebaseAddTimer(c->timebase, c->timer, CFRunLoopGetMain());
}
static OSStatus takeAway(Case *c) {
    return c->dispatch ? CMTimebaseRemoveTimerDispatchSource(c->timebase, c->source) : CMTimebaseRemoveTimer(c->timebase, c->timer);
}
static OSStatus fireAt(Case *c, CMTime time) {
    return c->dispatch ? CMTimebaseSetTimerDispatchSourceNextFireTime(c->timebase, c->source, time, 0)
                       : CMTimebaseSetTimerNextFireTime(c->timebase, c->timer, time, 0);
}
static OSStatus fireNow(Case *c) {
    return c->dispatch ? CMTimebaseSetTimerDispatchSourceToFireImmediately(c->timebase, c->source)
                       : CMTimebaseSetTimerToFireImmediately(c->timebase, c->timer);
}

static void run(double s) { CFRunLoopRunInMode(kCFRunLoopDefaultMode, s, false); }

static void nextDate(Case *c, const char *when) {
    if (c->dispatch)
        return;
    double left = CFRunLoopTimerGetNextFireDate(c->timer) - CFAbsoluteTimeGetCurrent();
    if (left > 1e7)
        printf("    next fire date %s: far away, %s kCMTimebaseFarFutureCFAbsoluteTime\n", when,
               CFRunLoopTimerGetNextFireDate(c->timer) == kCMTimebaseFarFutureCFAbsoluteTime ? "equals" : "not");
    else
        printf("    next fire date %s: in %.0f ms\n", when, left * 1000);
}

// A timebase with the given rate at time zero, and an added timer.
static void with(int dispatch, const char *name, double rate, void (^body)(Case *c)) {
    Case c = { .dispatch = dispatch }, *p = &c;
    CMTimebaseCreateWithMasterClock(NULL, CMClockGetHostTimeClock(), &c.timebase);
    if (dispatch)
        c.source = makeSource(^{ report(p); });
    else {
        c.timer = makeTimer(kCMTimebaseVeryLongCFTimeInterval, ^(CFRunLoopTimerRef t) { report(p); });
        CFRunLoopAddTimer(CFRunLoopGetMain(), c.timer, kCFRunLoopCommonModes);
    }
    CMTimebaseSetRate(c.timebase, rate);
    printf("%s %s: add=%d\n", kind(&c), name, (int) add(&c));
    c.start = CFAbsoluteTimeGetCurrent();
    body(&c);
    printf("    fired %d time(s)\n", c.fired);
    takeAway(&c);
    if (dispatch) {
        dispatch_source_cancel(c.source);
    } else {
        CFRunLoopTimerInvalidate(c.timer);
        CFRelease(c.timer);
    }
    run(0.02);
    CFRelease(c.timebase);
    fflush(stdout);
}

static void cases(int k) {
    with(k, "rate 1, at 0.3", 1, ^(Case *c) {
        nextDate(c, "after add");
        printf("    set=%d\n", (int) fireAt(c, seconds(0.3)));
        nextDate(c, "after set");
        run(0.6);
        nextDate(c, "after firing");
    });
    with(k, "rate 2, at 0.6", 2, ^(Case *c) { fireAt(c, seconds(0.6)); run(0.6); });
    with(k, "rate 0, at 0.3; rate 1 after 0.3 s", 0, ^(Case *c) {
        printf("    set=%d\n", (int) fireAt(c, seconds(0.3)));
        nextDate(c, "at rate 0");
        run(0.3);
        CMTimebaseSetRate(c->timebase, 1);
        run(0.6);
    });
    with(k, "rate 1, at 0.6; rate 2 after 0.2 s", 1, ^(Case *c) {
        fireAt(c, seconds(0.6)); run(0.2); CMTimebaseSetRate(c->timebase, 2); run(0.6);
    });
    with(k, "rate 1, at 0.3; rate 0 after 0.1 s", 1, ^(Case *c) {
        fireAt(c, seconds(0.3)); run(0.1); CMTimebaseSetRate(c->timebase, 0); run(0.5);
    });
    with(k, "rate 1, at 0.5; time 1 after 0.1 s", 1, ^(Case *c) {
        fireAt(c, seconds(0.5)); run(0.1); CMTimebaseSetTime(c->timebase, seconds(1)); nextDate(c, "after the jump"); run(0.7);
    });
    with(k, "rate 1, at 0.3; time 0 after 0.1 s", 1, ^(Case *c) {
        fireAt(c, seconds(0.3)); run(0.1); CMTimebaseSetTime(c->timebase, kCMTimeZero); run(0.6);
    });
    with(k, "rate 1, at 0.2; time 0 after it fired", 1, ^(Case *c) {
        fireAt(c, seconds(0.2)); run(0.4); CMTimebaseSetTime(c->timebase, kCMTimeZero); nextDate(c, "after the jump"); run(0.5);
    });
    with(k, "rate 1, at 0.2; rate 2 after it fired", 1, ^(Case *c) {
        fireAt(c, seconds(0.2)); run(0.4); CMTimebaseSetRate(c->timebase, 2); nextDate(c, "after the change"); run(0.3);
    });
    with(k, "rate 1, at -1 (past)", 1, ^(Case *c) { printf("    set=%d\n", (int) fireAt(c, seconds(-1))); nextDate(c, "after set"); run(0.3); });
    with(k, "rate 0, at 0 (now)", 0, ^(Case *c) { printf("    set=%d\n", (int) fireAt(c, kCMTimeZero)); run(0.3); });
    with(k, "rate 0, at -1 (past)", 0, ^(Case *c) { printf("    set=%d\n", (int) fireAt(c, seconds(-1))); run(0.3); });
    with(k, "rate -1 from 1, at 0.7", 0, ^(Case *c) {
        CMTimebaseSetTime(c->timebase, seconds(1)); CMTimebaseSetRate(c->timebase, -1);
        printf("    set=%d\n", (int) fireAt(c, seconds(0.7))); run(0.6);
    });
    with(k, "rate -1 from 1, at 1.5 (past)", 0, ^(Case *c) {
        CMTimebaseSetTime(c->timebase, seconds(1)); CMTimebaseSetRate(c->timebase, -1); fireAt(c, seconds(1.5)); run(0.3);
    });
    with(k, "immediately, rate 0", 0, ^(Case *c) { printf("    set=%d\n", (int) fireNow(c)); run(0.3); });
    with(k, "at 0.4, then immediately, rate 1", 1, ^(Case *c) { fireAt(c, seconds(0.4)); fireNow(c); run(0.7); });
    with(k, "immediately, then rate 1 before the run loop runs", 0, ^(Case *c) { fireNow(c); CMTimebaseSetRate(c->timebase, 1); run(0.3); });
    with(k, "at 0.2, then at 0.4", 1, ^(Case *c) { fireAt(c, seconds(0.2)); fireAt(c, seconds(0.4)); run(0.7); });
    with(k, "at 0.2, then invalid", 1, ^(Case *c) { fireAt(c, seconds(0.2)); printf("    set=%d\n", (int) fireAt(c, kCMTimeInvalid)); run(0.4); });
    with(k, "at 0.2, then +infinity", 1, ^(Case *c) { fireAt(c, seconds(0.2)); printf("    set=%d\n", (int) fireAt(c, kCMTimePositiveInfinity)); run(0.4); });
    with(k, "at -infinity", 1, ^(Case *c) { printf("    set=%d\n", (int) fireAt(c, kCMTimeNegativeInfinity)); run(0.2); });
    with(k, "at 0.2, removed before", 1, ^(Case *c) {
        fireAt(c, seconds(0.2)); printf("    remove=%d\n", (int) takeAway(c)); nextDate(c, "after remove"); run(0.4);
        printf("    remove again=%d, set after remove=%d, now after remove=%d\n", (int) takeAway(c), (int) fireAt(c, seconds(5)), (int) fireNow(c));
        run(0.1);
    });
    with(k, "added twice", 1, ^(Case *c) {
        printf("    second add=%d\n", (int) add(c)); fireAt(c, seconds(0.1)); run(0.3);
        printf("    remove=%d, again=%d\n", (int) takeAway(c), (int) takeAway(c));
    });
    with(k, "flags 1 and 0xffffffff", 1, ^(Case *c) {
        for (int i = 0; i < 2; i++) {
            uint32_t flags = i ? 0xffffffffu : 1;
            printf("    set=%d\n", (int) (c->dispatch ? CMTimebaseSetTimerDispatchSourceNextFireTime(c->timebase, c->source, seconds(0.1), flags)
                                                      : CMTimebaseSetTimerNextFireTime(c->timebase, c->timer, seconds(0.1), flags)));
        }
        run(0.2);
    });
    with(k, "timer of a child; the parent starts after 0.2 s", 0, ^(Case *c) {
        CMTimebaseRef child = NULL, parent = c->timebase;
        takeAway(c);
        CMTimebaseCreateWithMasterTimebase(NULL, parent, &child);
        CMTimebaseSetRate(child, 1);
        c->timebase = child;
        printf("    add=%d", (int) add(c));
        printf(" set=%d\n", (int) fireAt(c, seconds(0.3)));
        run(0.2);
        CMTimebaseSetRate(parent, 1);
        run(0.6);
        CMTimebaseSetTime(parent, kCMTimeZero);
        fireAt(c, seconds(0.3));
        CMTimebaseSetRate(parent, 2);
        c->start = CFAbsoluteTimeGetCurrent();
        run(0.4);
        takeAway(c);
        CFRelease(child);
        c->timebase = parent;
    });
}

int main(void) {
    CMTimebaseRef timebase = NULL;
    setvbuf(stdout, NULL, _IOLBF, 0);
    printf("very long interval %.0f, far future %.0f, now %.0f\n", kCMTimebaseVeryLongCFTimeInterval,
           kCMTimebaseFarFutureCFAbsoluteTime, CFAbsoluteTimeGetCurrent());
    CMTimebaseCreateWithMasterClock(NULL, CMClockGetHostTimeClock(), &timebase);

    static const double intervals[] = { 0, 1, 1e6, 1e8, 1e9, 3e9, 5e9, 8e9 };
    for (unsigned i = 0; i < sizeof(intervals) / sizeof(*intervals); i++) {
        CFRunLoopTimerRef timer = makeTimer(intervals[i], ^(CFRunLoopTimerRef t) {});
        CFRunLoopAddTimer(CFRunLoopGetMain(), timer, kCFRunLoopCommonModes);
        printf("add timer with interval %.0f: %d\n", intervals[i], (int) CMTimebaseAddTimer(timebase, timer, CFRunLoopGetMain()));
        CFRunLoopTimerInvalidate(timer);
        CFRelease(timer);
    }
    CFRunLoopTimerRef timer = makeTimer(kCMTimebaseVeryLongCFTimeInterval, ^(CFRunLoopTimerRef t) {});
    dispatch_source_t source = makeSource(^{});
    long before = CFGetRetainCount(timer);
    printf("not added: set=%d now=%d remove=%d; source set=%d now=%d remove=%d\n",
           (int) CMTimebaseSetTimerNextFireTime(timebase, timer, kCMTimeZero, 0), (int) CMTimebaseSetTimerToFireImmediately(timebase, timer),
           (int) CMTimebaseRemoveTimer(timebase, timer), (int) CMTimebaseSetTimerDispatchSourceNextFireTime(timebase, source, kCMTimeZero, 0),
           (int) CMTimebaseSetTimerDispatchSourceToFireImmediately(timebase, source), (int) CMTimebaseRemoveTimerDispatchSource(timebase, source));
    printf("timer that is in no run loop: add=%d", (int) CMTimebaseAddTimer(timebase, timer, CFRunLoopGetMain()));
    printf(", retains it: %s, now in the run loop: %d\n", CFGetRetainCount(timer) > before ? "yes" : "no",
           CFRunLoopContainsTimer(CFRunLoopGetMain(), timer, kCFRunLoopDefaultMode));
    printf("remove=%d, released: %s\n", (int) CMTimebaseRemoveTimer(timebase, timer), CFGetRetainCount(timer) == before ? "yes" : "no");
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
    printf("NULL timebase: add=%d set=%d now=%d remove=%d; source add=%d set=%d now=%d remove=%d\n",
           (int) CMTimebaseAddTimer(NULL, timer, CFRunLoopGetMain()), (int) CMTimebaseSetTimerNextFireTime(NULL, timer, kCMTimeZero, 0),
           (int) CMTimebaseSetTimerToFireImmediately(NULL, timer), (int) CMTimebaseRemoveTimer(NULL, timer),
           (int) CMTimebaseAddTimerDispatchSource(NULL, source), (int) CMTimebaseSetTimerDispatchSourceNextFireTime(NULL, source, kCMTimeZero, 0),
           (int) CMTimebaseSetTimerDispatchSourceToFireImmediately(NULL, source), (int) CMTimebaseRemoveTimerDispatchSource(NULL, source));
#pragma clang diagnostic pop
    for (int k = 0; k < 2; k++)
        cases(k);

    // A timebase that goes away while it has a timer.
    CMTimebaseAddTimer(timebase, timer, CFRunLoopGetMain());
    CFRunLoopAddTimer(CFRunLoopGetMain(), timer, kCFRunLoopCommonModes);
    CMTimebaseSetRate(timebase, 1);
    CMTimebaseSetTimerNextFireTime(timebase, timer, CMTimeAdd(CMTimebaseGetTime(timebase), seconds(0.2)), 0);
    CFRelease(timebase);
    run(0.05);
    printf("timebase released: timer valid=%d, next fire date in %.0f s\n", CFRunLoopTimerIsValid(timer),
           CFRunLoopTimerGetNextFireDate(timer) - CFAbsoluteTimeGetCurrent());
    fflush(stdout);
    // NULL timers last: these may crash.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
    CMTimebaseCreateWithMasterClock(NULL, CMClockGetHostTimeClock(), &timebase);
    printf("NULL run loop: add=%d\n", (int) CMTimebaseAddTimer(timebase, timer, NULL));
    printf("NULL timer: add=%d\n", (int) CMTimebaseAddTimer(timebase, NULL, CFRunLoopGetMain()));
    printf("NULL timer: set=%d\n", (int) CMTimebaseSetTimerNextFireTime(timebase, NULL, kCMTimeZero, 0));
    printf("NULL timer: remove=%d\n", (int) CMTimebaseRemoveTimer(timebase, NULL));
    printf("NULL source: add=%d\n", (int) CMTimebaseAddTimerDispatchSource(timebase, NULL));
    printf("NULL source: set=%d\n", (int) CMTimebaseSetTimerDispatchSourceNextFireTime(timebase, NULL, kCMTimeZero, 0));
    printf("NULL source: remove=%d\n", (int) CMTimebaseRemoveTimerDispatchSource(timebase, NULL));
#pragma clang diagnostic pop
    printf("END\n");
    return 0;
}
