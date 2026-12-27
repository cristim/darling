// Whether cancelling a repeating timer on the main queue lets go of what its handler retained. Prints own words only.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <stdlib.h>
@interface Held : NSObject { @public const char *name; } @end
@implementation Held - (void) dealloc { printf("%s freed\n", name); fflush(stdout); [super dealloc]; } @end
static void one(const char *name, BOOL fires, BOOL repeats) {
  Held *h = [[Held alloc] init]; h->name = name; __block int count = 0;
  dispatch_source_t t = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
  dispatch_source_set_timer(t, dispatch_time(DISPATCH_TIME_NOW, fires ? NSEC_PER_SEC / 5 : 300 * NSEC_PER_SEC), repeats ? 300 * NSEC_PER_SEC : DISPATCH_TIME_FOREVER, NSEC_PER_MSEC);
  dispatch_source_set_event_handler(t, ^{ count++; printf("%s fired\n", h->name); fflush(stdout); });
  dispatch_resume(t); [h release];
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ printf("%s cancelled after %d\n", name, count); fflush(stdout); dispatch_source_cancel(t); }); }
int main(void) { @autoreleasepool { one("idle", NO, YES); one("repeating", YES, YES); one("once", YES, NO);
  dispatch_source_t tick = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
  dispatch_source_set_timer(tick, dispatch_time(DISPATCH_TIME_NOW, 0), 50 * NSEC_PER_MSEC, NSEC_PER_MSEC); dispatch_source_set_event_handler(tick, ^{}); dispatch_resume(tick);
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ puts("END"); exit(0); }); } dispatch_main(); }
