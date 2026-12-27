#import <AppKit/AppKit.h>
static NSMutableString *trace; static NSWindow *window; static NSView *view;
@interface V : NSView @end
@implementation V
- (void)mouseDown:(NSEvent *)e { [trace appendString:@"d"]; } - (void)mouseUp:(NSEvent *)e { [trace appendString:@"u"]; } - (void)mouseDragged:(NSEvent *)e { [trace appendString:@"m"]; }
- (void)rightMouseDown:(NSEvent *)e { [trace appendString:@"D"]; } - (void)rightMouseUp:(NSEvent *)e { [trace appendString:@"U"]; }
- (BOOL)acceptsFirstMouse:(NSEvent *)e { return YES; }
@end
@interface T : NSObject @end
@implementation T
- (void)one:(NSGestureRecognizer *)r { NSPoint p = [r locationInView:view]; [trace appendFormat:@"[1 s%ld %g,%g]", (long)r.state, p.x, p.y]; }
- (void)two:(NSGestureRecognizer *)r { [trace appendFormat:@"[2 s%ld]", (long)r.state]; }
@end
static void run(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; NSEvent *e; while ((e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:nil inMode:NSDefaultRunLoopMode dequeue:YES])) [NSApp sendEvent:e]; }
static void ev(NSEventType t, double x, double y, int c) { static int n; [trace appendString:@"."]; [NSApp postEvent:[NSEvent mouseEventWithType:t location:NSMakePoint(x, y) modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber context:nil eventNumber:++n clickCount:c pressure:1] atStart:NO]; run(0.03); }
static void test(const char *name, void (^set)(NSClickGestureRecognizer *a, NSClickGestureRecognizer *b), BOOL both, void (^events)(void)) {
	T *t = [T new]; NSClickGestureRecognizer *a = [[NSClickGestureRecognizer alloc] initWithTarget:t action:@selector(one:)], *b = [[NSClickGestureRecognizer alloc] initWithTarget:t action:@selector(two:)];
	b.numberOfClicksRequired = 2; if (set) set(a, b); trace = [NSMutableString string]; [view addGestureRecognizer:a]; if (both) [view addGestureRecognizer:b];
	events(); [trace appendString:@"|"]; run(1.2); printf("%-22s %s end s%ld s%ld\n", name, trace.UTF8String, (long)a.state, (long)b.state); fflush(stdout); [view removeGestureRecognizer:a]; [view removeGestureRecognizer:b]; }
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
	window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; view = [[V alloc] initWithFrame:NSMakeRect(50, 50, 200, 200)]; [window.contentView addSubview:view]; [window makeKeyAndOrderFront:nil]; run(1);
	NSClickGestureRecognizer *r = [NSClickGestureRecognizer new]; printf("defaults clicks %ld mask %lu delays %d %d %d\n", (long)r.numberOfClicksRequired, (unsigned long)r.buttonMask, r.delaysPrimaryMouseButtonEvents, r.delaysSecondaryMouseButtonEvents, r.delaysOtherMouseButtonEvents);
	NSEventType D = NSEventTypeLeftMouseDown, U = NSEventTypeLeftMouseUp, M = NSEventTypeLeftMouseDragged, RD = NSEventTypeRightMouseDown, RU = NSEventTypeRightMouseUp;
	void (^single)(void) = ^{ ev(D, 100, 110, 1); ev(U, 100, 110, 1); }; void (^twice)(void) = ^{ ev(D, 100, 110, 1); ev(U, 100, 110, 1); ev(D, 100, 110, 2); ev(U, 100, 110, 2); };
	test("single", nil, NO, single); test("double on one", nil, NO, twice); test("required 2, single", ^(id a, id b) { [a setNumberOfClicksRequired:2]; }, NO, single); test("required 2, double", ^(id a, id b) { [a setNumberOfClicksRequired:2]; }, NO, twice);
	test("required 2, slow", ^(id a, id b) { [a setNumberOfClicksRequired:2]; }, NO, ^{ ev(D, 100, 110, 1); ev(U, 100, 110, 1); run(1.5); ev(D, 100, 110, 1); ev(U, 100, 110, 1); });
	test("required 2, three", ^(id a, id b) { [a setNumberOfClicksRequired:2]; }, NO, ^{ twice(); ev(D, 100, 110, 3); ev(U, 100, 110, 3); });
	test("required 2, count 2 at once", ^(id a, id b) { [a setNumberOfClicksRequired:2]; }, NO, ^{ ev(D, 100, 110, 2); ev(U, 100, 110, 2); });
	test("both, single", nil, YES, single); test("both, double", nil, YES, twice);
	for (NSNumber *n in @[@1, @2, @3, @4, @5, @7, @10, @20, @60]) test([NSString stringWithFormat:@"drag %@", n].UTF8String, nil, NO, ^{ ev(D, 100, 110, 1); ev(M, 100 + n.doubleValue, 110, 1); ev(U, 100 + n.doubleValue, 110, 1); });
	test("moved without drag", nil, NO, ^{ ev(D, 100, 110, 1); ev(U, 160, 110, 1); }); test("drag and back", nil, NO, ^{ ev(D, 100, 110, 1); ev(M, 160, 110, 1); ev(M, 100, 110, 1); ev(U, 100, 110, 1); });
	test("drag in the view edge", nil, NO, ^{ ev(D, 51, 110, 1); ev(M, 49, 110, 1); ev(U, 49, 110, 1); });
	test("held 1.5 s", nil, NO, ^{ ev(D, 100, 110, 1); run(1.5); ev(U, 100, 110, 1); }); test("right, mask left", nil, NO, ^{ ev(RD, 100, 110, 1); ev(RU, 100, 110, 1); });
	test("right, mask right", ^(id a, id b) { [a setButtonMask:2]; }, NO, ^{ ev(RD, 100, 110, 1); ev(RU, 100, 110, 1); }); test("left, mask right", ^(id a, id b) { [a setButtonMask:2]; }, NO, single); test("left, mask both", ^(id a, id b) { [a setButtonMask:3]; }, NO, single); test("mask both, both", ^(id a, id b) { [a setButtonMask:3]; }, NO, ^{ ev(D, 100, 110, 1); ev(RD, 100, 110, 1); ev(U, 100, 110, 1); ev(RU, 100, 110, 1); });
	test("disabled", ^(id a, id b) { [a setEnabled:NO]; }, NO, single); test("no delay", ^(id a, id b) { [a setDelaysPrimaryMouseButtonEvents:NO]; }, NO, single); test("no delay, drag", ^(id a, id b) { [a setDelaysPrimaryMouseButtonEvents:NO]; }, NO, ^{ ev(D, 100, 110, 1); ev(M, 160, 110, 1); ev(U, 160, 110, 1); });
} return 0; }
