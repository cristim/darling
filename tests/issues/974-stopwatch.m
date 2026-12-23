// CFLAGS: -framework Cocoa
// darlinghq/darling#974: the Start button of a stopwatch does not always start its timer.
#import <Cocoa/Cocoa.h>
#include <stdio.h>

@interface Watch : NSObject {
@public
	NSButton *button;
	NSTimer *timer;
	int counter;
}
@end

@implementation Watch
- (void)onButtonClick:(id)sender {
	if ([[button title] isEqual:@"Start"]) {
		timer = [NSTimer timerWithTimeInterval:0.02 target:self selector:@selector(onTimerTick:) userInfo:self repeats:YES];
		[[NSRunLoop mainRunLoop] addTimer:timer forMode:NSDefaultRunLoopMode];
		[button setTitle:@"Stop"];
	} else {
		[timer invalidate];
		[button setTitle:@"Start"];
	}
}
- (void)onTimerTick:(NSTimer *)sender {
	counter++;
}
@end

static void spin(double seconds) {
	NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
	while ([end timeIntervalSinceNow] > 0) {
		NSAutoreleasePool *pool = [NSAutoreleasePool new];
		NSEvent *event = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.02]
		                                       inMode:NSDefaultRunLoopMode dequeue:YES];
		if (event)
			[NSApp sendEvent:event];
		[pool drain];
	}
}

static void click(NSWindow *window) {
	NSEvent *events[2];
	for (int i = 0; i < 2; i++)
		events[i] = [NSEvent mouseEventWithType:i ? NSEventTypeLeftMouseUp : NSEventTypeLeftMouseDown location:NSMakePoint(50, 25)
		                          modifierFlags:0 timestamp:[[NSProcessInfo processInfo] systemUptime]
		                           windowNumber:[window windowNumber] context:nil eventNumber:i clickCount:1 pressure:1];
	[NSApp postEvent:events[0] atStart:NO];
	[NSApp postEvent:events[1] atStart:NO];
}

int main(void) {
	NSAutoreleasePool *pool = [NSAutoreleasePool new];
	[NSApplication sharedApplication];
	Watch *watch = [Watch new];
	NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 230, 130) styleMask:NSWindowStyleMaskTitled
	                                                 backing:NSBackingStoreBuffered defer:NO];
	watch->button = [[NSButton alloc] initWithFrame:NSMakeRect(10, 10, 90, 32)];
	[watch->button setTarget:watch];
	[watch->button setAction:@selector(onButtonClick:)];
	[watch->button setBezelStyle:NSBezelStyleRounded];
	[watch->button setTitle:@"Start"];
	[[window contentView] addSubview:watch->button];
	[window makeKeyAndOrderFront:nil];
	spin(1);

	int missedClicks = 0, notStarted = 0, notStopped = 0;
	for (int i = 0; i < 40; i++) {
		int before = watch->counter;
		click(window);
		spin(0.3);
		if (![[watch->button title] isEqual:@"Stop"]) {
			missedClicks++;
			continue;
		}
		if (watch->counter == before)
			notStarted++;
		click(window);
		spin(0.1);
		int stopped = watch->counter;
		spin(0.1);
		if (watch->counter != stopped || ![[watch->button title] isEqual:@"Start"])
			notStopped++;
	}
	printf("RESULT 974: %d of 40 clicks missed, %d starts without ticks, %d stops that did not stop\n", missedClicks, notStarted, notStopped);
	[pool drain];
	return missedClicks || notStarted || notStopped;
}
