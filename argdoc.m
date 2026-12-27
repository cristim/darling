// What does AppKit do with a file named in the arguments when the app calls -finishLaunching without a delegate and sets one
// right after (the order SDL uses)? Mode "late": as SDL. Mode "early": delegate first. Mode "none": never a delegate.
// Black-box: only our own callbacks, our app's visible windows and the time of each step are printed.
#import <Cocoa/Cocoa.h>
static NSDate *t0;
static void say(NSString *s) { printf("%6.2f %s\n", -[t0 timeIntervalSinceNow], s.UTF8String); fflush(stdout); }
@interface D : NSObject <NSApplicationDelegate> @property BOOL answer; @end
@implementation D
- (BOOL)application:(NSApplication *)a openFile:(NSString *)f { say([NSString stringWithFormat:@"openFile: %@ -> %d", f.lastPathComponent, self.answer]); return self.answer; }
- (void)applicationWillFinishLaunching:(NSNotification *)n { say(@"willFinishLaunching"); }
- (void)applicationDidFinishLaunching:(NSNotification *)n { say(@"didFinishLaunching"); }
@end
int main(int argc, char **argv) {
	@autoreleasepool {
		t0 = [NSDate date]; NSString *mode = @(getenv("MODE") ?: "late");
		[NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
		D *d = [D new]; d.answer = !getenv("REFUSE");
		// A thread, because an alert may block the main thread
		[NSThread detachNewThreadWithBlock:^{
			for (int i = 0; i < 6; i++) { sleep(2);
				NSArray *w = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID)); int n = 0;
				for (NSDictionary *x in w) if ([x[(id)kCGWindowOwnerPID] intValue] == getpid() && [x[(id)kCGWindowLayer] intValue] < 20) n++;
				say([NSString stringWithFormat:@"own windows on screen: %d", n]); }
			say(@"end"); _exit(0); }];
		if ([mode isEqual:@"early"]) [NSApp setDelegate:d];
		say(@"finishLaunching starts"); [NSApp finishLaunching]; say(@"finishLaunching returned");
		if ([mode isEqual:@"late"]) { [NSApp setDelegate:d]; say(@"delegate set"); }
		say([NSString stringWithFormat:@"delegate is ours: %d", NSApp.delegate == d]);
		for (;;) @autoreleasepool { NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.2] inMode:NSDefaultRunLoopMode dequeue:YES]; if (e) [NSApp sendEvent:e]; }
	}
}
