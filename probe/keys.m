#import <AppKit/AppKit.h>
static int fired; static NSWindow *w; static NSView *v;
@interface T : NSObject @end
@implementation T - (void)hit:(id)s { fired++; } @end
@interface V : NSView @end
@implementation V - (void)rightMouseDown:(NSEvent *)e {} - (void)rightMouseUp:(NSEvent *)e {} - (void)otherMouseDown:(NSEvent *)e {} - (void)otherMouseUp:(NSEvent *)e {} - (BOOL)acceptsFirstMouse:(NSEvent *)e { return YES; } @end
static void run(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; NSEvent *e; while ((e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:nil inMode:NSDefaultRunLoopMode dequeue:YES])) [NSApp sendEvent:e]; }
static void ev(NSEventType t, int button) { NSEvent *e = [NSEvent mouseEventWithType:t location:NSMakePoint(100, 110) modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:w.windowNumber context:nil eventNumber:9 clickCount:1 pressure:1];
	if (button) { CGEventRef c = CGEventCreateCopy(e.CGEvent); CGEventSetIntegerValueField(c, kCGMouseEventButtonNumber, button); e = [NSEvent eventWithCGEvent:c]; }
	printf("  button %ld in window %d\n", (long)e.buttonNumber, e.window == w || e.windowNumber == w.windowNumber); [NSApp postEvent:e atStart:NO]; run(0.03); }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool { @try {
	NSClickGestureRecognizer *r = [NSClickGestureRecognizer new]; r.numberOfClicksRequired = 2; r.buttonMask = 2;
	NSKeyedArchiver *a = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO]; [r encodeWithCoder:a]; [a finishEncoding];
	NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData:a.encodedData error:nil]; u.requiresSecureCoding = NO;
	for (NSString *k in @[@"NSClickGestureRecognizer.numberOfClicksRequired", @"NSClickGestureRecognizer.buttonMask", @"numberOfClicksRequired", @"buttonMask", @"NSNumberOfClicksRequired", @"NSButtonMask"]) printf("key %s: %s\n", k.UTF8String, [u containsValueForKey:k] ? "equal" : "not equal");
	NSClickGestureRecognizer *b = [[NSClickGestureRecognizer alloc] initWithCoder:u]; printf("back: %ld %lu\n", (long)b.numberOfClicksRequired, (unsigned long)b.buttonMask);
	NSKeyedArchiver *a2 = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO]; [[NSClickGestureRecognizer new] encodeWithCoder:a2]; [a2 finishEncoding]; NSKeyedUnarchiver *u2 = [[NSKeyedUnarchiver alloc] initForReadingFromData:a2.encodedData error:nil]; u2.requiresSecureCoding = NO; printf("defaults archived: %d %d\n", [u2 containsValueForKey:@"NSClickGestureRecognizer.numberOfClicksRequired"], [u2 containsValueForKey:@"NSClickGestureRecognizer.buttonMask"]);
	[NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; [NSApp finishLaunching];
	w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; v = [[V alloc] initWithFrame:NSMakeRect(50, 50, 200, 200)]; [w.contentView addSubview:v]; [w makeKeyAndOrderFront:nil]; run(1);
	T *t = [T new]; int cases[][4] = {{2, NSEventTypeRightMouseDown, NSEventTypeRightMouseUp, 1}, {2, NSEventTypeRightMouseDown, NSEventTypeRightMouseUp, 0}, {4, NSEventTypeOtherMouseDown, NSEventTypeOtherMouseUp, 2}};
	for (int i = 0; i < 3; i++) for (int delays = 0; delays < 2; delays++) { NSClickGestureRecognizer *c = [[NSClickGestureRecognizer alloc] initWithTarget:t action:@selector(hit:)]; c.buttonMask = cases[i][0]; if (delays) { c.delaysSecondaryMouseButtonEvents = c.delaysOtherMouseButtonEvents = YES; } [v addGestureRecognizer:c]; fired = 0; ev(cases[i][1], cases[i][3]); ev(cases[i][2], cases[i][3]); run(0.7); printf("mask %d, button %d, delays %d: %d\n", cases[i][0], cases[i][3], delays, fired); [v removeGestureRecognizer:c]; }
	} @catch (NSException *e) { printf("an exception\n"); } } return 0; }
