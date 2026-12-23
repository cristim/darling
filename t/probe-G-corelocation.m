#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>
#define T "G"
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

static int calls;

static CLGeocodeCompletionHandler handler(const char *q, CLGeocoder *g)
{
    return [[^(NSArray *placemarks, NSError *error) {
        calls++;
        printf("G: %s: handler on main thread, isGeocoding in handler = %d %d\n", q, [NSThread isMainThread],
            [g isGeocoding]);
        printf("G: %s: handler error, placemarks = %s %ld\n", q, Err(error),
            placemarks ? (long)[placemarks count] : -1L);
    } copy] autorelease];
}

static void waitFor(const char *q, int wanted)
{
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:8];
    while (calls < wanted && [limit timeIntervalSinceNow] > 0)
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.3, false);
    printf("G: %s: handler calls after wait = %d\n", q, calls);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(40);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    CLLocation *location = [[[CLLocation alloc] initWithLatitude:48.8584 longitude:2.2945] autorelease];
    STEP("one", {
        CLGeocoder *g = [[[CLGeocoder alloc] init] autorelease];
        calls = 0;
        printf("G: one: isGeocoding before = %d\n", [g isGeocoding]);
        [g geocodeAddressString:@"Paris, France" completionHandler:handler("one", g)];
        printf("G: one: isGeocoding right after request, calls = %d %d\n", [g isGeocoding], calls);
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0, true);
        printf("G: one: isGeocoding after one run loop turn, calls = %d %d\n", [g isGeocoding], calls);
        waitFor("one", 1);
        printf("G: one: isGeocoding after wait = %d\n", [g isGeocoding]);
    });
    STEP("two", {
        CLGeocoder *g = [[[CLGeocoder alloc] init] autorelease];
        calls = 0;
        [g geocodeAddressString:@"London, England" completionHandler:handler("two, first request", g)];
        printf("G: two: isGeocoding after first = %d\n", [g isGeocoding]);
        [g reverseGeocodeLocation:location completionHandler:handler("two, second request", g)];
        printf("G: two: isGeocoding after second, calls = %d %d\n", [g isGeocoding], calls);
        waitFor("two", 2);
    });
    STEP("cancel", {
        CLGeocoder *g = [[[CLGeocoder alloc] init] autorelease];
        calls = 0;
        [g geocodeAddressString:@"Berlin, Germany" completionHandler:handler("cancel, first request", g)];
        [g reverseGeocodeLocation:location completionHandler:handler("cancel, second request", g)];
        printf("G: cancel: calling cancelGeocode with calls so far = %d\n", calls);
        [g cancelGeocode];
        printf("G: cancel: right after cancelGeocode isGeocoding, calls = %d %d\n", [g isGeocoding], calls);
        waitFor("cancel", 2);
    });
    [pool drain];
    return 0;
}
