// When do controls send their action during a click and a drag? Public API only.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
@interface T : NSObject @end
static NSMutableString *trace; static NSWindow *w;
@implementation T
- (void)act:(NSControl *)s { NSEvent *e = NSApp.currentEvent; [trace appendFormat: @" [%s %.2f]", e.type == NSEventTypeLeftMouseDown ? "down" : e.type == NSEventTypeLeftMouseDragged ? "drag" : e.type == NSEventTypeLeftMouseUp ? "up" : "other", s.doubleValue]; }
@end
static NSEvent *ev(NSEventType t, NSPoint p) { static int n; return [NSEvent mouseEventWithType: t location: p modifierFlags: 0 timestamp: NSProcessInfo.processInfo.systemUptime windowNumber: w.windowNumber context: nil eventNumber: ++n clickCount: 1 pressure: t == NSEventTypeLeftMouseUp ? 0 : 1]; }
static void run(NSControl *c, const char *what, int from, const int *to, int n, int up) {
	NSPoint (^at)(int) = ^(int pc) { return [c convertPoint: NSMakePoint(NSWidth(c.bounds) * pc / 100, NSMidY(c.bounds)) toView: nil]; };
	c.doubleValue = 0; [trace setString: @""];
	for (int i = 0; i < n; i++) [NSApp postEvent: ev(NSEventTypeLeftMouseDragged, at(to[i])) atStart: NO];
	[NSApp postEvent: ev(NSEventTypeLeftMouseUp, at(up)) atStart: NO]; [NSApp postEvent: ev(NSEventTypeLeftMouseDown, at(from)) atStart: YES];
	NSDate *end = [NSDate dateWithTimeIntervalSinceNow: 0.4]; NSEvent *e; while ((e = [NSApp nextEventMatchingMask: NSEventMaskAny untilDate: end inMode: NSDefaultRunLoopMode dequeue: YES])) [NSApp sendEvent: e];
	printf("%s, continuous %d:%s | final %.2f\n", what, c.continuous, trace.UTF8String, c.doubleValue);
}
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp finishLaunching]; trace = [NSMutableString new]; T *t = [T new];
	w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 200) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO]; [w makeKeyAndOrderFront: nil];
	NSSlider *s = [NSSlider sliderWithValue: 0 minValue: 0 maxValue: 1 target: t action: @selector(act:)]; s.frame = NSMakeRect(20, 20, 200, 30); [w.contentView addSubview: s];
	NSSlider *ticks = [NSSlider sliderWithValue: 0 minValue: 0 maxValue: 1 target: t action: @selector(act:)]; ticks.frame = NSMakeRect(20, 70, 200, 30); ticks.numberOfTickMarks = 5; ticks.allowsTickMarkValuesOnly = YES; [w.contentView addSubview: ticks];
	NSButton *b = [NSButton buttonWithTitle: @"B" target: t action: @selector(act:)]; b.frame = NSMakeRect(20, 120, 200, 30); [w.contentView addSubview: b];
	NSControl *made = [[NSSlider alloc] initWithFrame: NSMakeRect(0, 0, 100, 20)]; printf("defaults: factory slider %d, init slider %d, button %d\n", s.continuous, made.continuous, b.continuous);
	[[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.5]];
	const int far[] = {60, 70, 80}, same[] = {50, 50}, out[] = {80, 150};
	for (int cont = 1; cont >= 0; cont--) for (NSSlider *x in @[s, ticks]) { const char *n = x == s ? "slider" : "tick slider"; char k[99]; x.continuous = cont;
		snprintf(k, 99, "%s click", n); run(x, k, 50, NULL, 0, 50); snprintf(k, 99, "%s drag 60 70 80 up 80", n); run(x, k, 50, far, 3, 80); snprintf(k, 99, "%s drag 60 70 80 up 90", n); run(x, k, 50, far, 3, 90); snprintf(k, 99, "%s drag without moving", n); run(x, k, 50, same, 2, 50); snprintf(k, 99, "%s drag past the end", n); run(x, k, 50, out, 2, 150); }
	run(b, "button click", 50, NULL, 0, 50); run(b, "button up outside", 50, out, 2, 150);
	printf("DONE\n"); return 0; } }
