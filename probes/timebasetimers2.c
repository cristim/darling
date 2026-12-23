// Edge cases of timers that a CMTimebase manages; follow-up of timebasetimers.c. Black-box output only; public API only.
// Build: clang -fblocks -framework CoreMedia -framework CoreFoundation timebasetimers2.c -o timebasetimers2
// Takes about 20 s and ends with END. Times are in ms since the start of a case.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CoreMedia.h>
#include <dispatch/dispatch.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>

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

static void pause_(double s) { usleep((useconds_t) (s * 1e6)); } // the run loop and the main queue do not run

static void cases(int k) {
    with(k, "rate 0 at time 0, fire at 0, then rate 1", 0, ^(Case *c) { fireAt(c, kCMTimeZero); CMTimebaseSetRate(c->timebase, 1); run(0.4); });
    with(k, "rate 0 at time 0, fire at 0, then rate 1 anchored at now", 0, ^(Case *c) {
        fireAt(c, kCMTimeZero);
        CMTimebaseSetRateAndAnchorTime(c->timebase, 1, kCMTimeZero, CMClockGetTime(CMClockGetHostTimeClock()));
        run(0.4);
    });
    with(k, "rate 0 at time 0, fire at -0.1, then rate 1", 0, ^(Case *c) { fireAt(c, seconds(-0.1)); CMTimebaseSetRate(c->timebase, 1); run(0.4); });
    with(k, "rate 1, fire at 0.5, time set to exactly 0.5", 1, ^(Case *c) { fireAt(c, seconds(0.5)); run(0.1); CMTimebaseSetTime(c->timebase, seconds(0.5)); run(0.4); });
    with(k, "due at 0.1 but not handled, then rate 2", 1, ^(Case *c) { fireAt(c, seconds(0.1)); pause_(0.2); CMTimebaseSetRate(c->timebase, 2); run(0.3); });
    with(k, "due at 0.1 but not handled, then rate 0", 1, ^(Case *c) { fireAt(c, seconds(0.1)); pause_(0.2); CMTimebaseSetRate(c->timebase, 0); run(0.3); });
    with(k, "due at 0.1 but not handled, then time 5", 1, ^(Case *c) { fireAt(c, seconds(0.1)); pause_(0.2); CMTimebaseSetTime(c->timebase, seconds(5)); run(0.3); });
    with(k, "due at 0.1 but not handled, then fire time invalid", 1, ^(Case *c) { fireAt(c, seconds(0.1)); pause_(0.2); fireAt(c, kCMTimeInvalid); run(0.3); });
    with(k, "fired at 0.1, then rate -1 at 0.3", 1, ^(Case *c) { fireAt(c, seconds(0.1)); run(0.3); CMTimebaseSetRate(c->timebase, -1); run(0.5); });
    with(k, "fire at 0.3, immediately, fired, then time 0", 1, ^(Case *c) { fireAt(c, seconds(0.3)); fireNow(c); run(0.1); CMTimebaseSetTime(c->timebase, kCMTimeZero); run(0.6); });
    with(k, "fire at 0.3, added again", 1, ^(Case *c) { fireAt(c, seconds(0.3)); add(c); run(0.6); });
    with(k, "cancelled while managed", 1, ^(Case *c) {
        if (c->dispatch) dispatch_source_cancel(c->source); else CFRunLoopTimerInvalidate(c->timer);
        printf("    set=%d", (int) fireAt(c, seconds(0.1)));
        CMTimebaseSetRate(c->timebase, 2);
        printf(" set after a rate change=%d", (int) fireAt(c, seconds(0.1)));
        printf(" remove=%d\n", (int) takeAway(c));
    });
    with(k, "timebase released before the fire time", 0, ^(Case *c) {
        CMTimebaseRef own = NULL, outer = c->timebase;
        CMTimebaseCreateWithMasterClock(NULL, CMClockGetHostTimeClock(), &own);
        CMTimebaseSetRate(own, 1);
        c->timebase = own; add(c); fireAt(c, seconds(0.2)); c->timebase = outer;
        CFRelease(own);
        run(0.5);
    });
}

int main(void) {
    CMTimebaseRef timebase = NULL;
    setvbuf(stdout, NULL, _IOLBF, 0);
    CMTimebaseCreateWithMasterClock(NULL, CMClockGetHostTimeClock(), &timebase);
    // The shortest interval of a run loop timer that is accepted.
    double low = 1, high = 1e6;
    while (high - low > 0.5) {
        double middle = floor((low + high) / 2);
        CFRunLoopTimerRef timer = makeTimer(middle, ^(CFRunLoopTimerRef t) {});
        if (middle == low || CMTimebaseAddTimer(timebase, timer, CFRunLoopGetMain()) != 0) low = middle == low ? high : middle; else high = middle;
        CFRunLoopTimerInvalidate(timer);
        CFRelease(timer);
    }
    printf("shortest accepted interval, whole seconds: %.0f\n", high);
    for (int k = 0; k < 2; k++)
        cases(k);
    printf("END\n");
    return 0;
}
