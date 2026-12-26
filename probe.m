// What does NSControl.ignoresMultiClick do? Public API only.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
@interface Parent : NSView @end
static int parentDowns, actions;
@implementation Parent
- (BOOL)isFlipped { return YES; }
- (void)mouseDown:(NSEvent *)e { parentDowns++; }
@end
@interface T : NSObject @end
@implementation T
- (void)act:(id)s { actions++; }
@end
static NSWindow *w;
static NSEvent *ev(NSEventType t, NSPoint p, NSInteger n) { static int num; return [NSEvent mouseEventWithType: t location: p modifierFlags: 0 timestamp: NSProcessInfo.processInfo.systemUptime windowNumber: w.windowNumber context: nil eventNumber: ++num clickCount: n pressure: t == NSEventTypeLeftMouseDown ? 1 : 0]; }
static void clicks(NSControl *c, const char *name, NSInteger last) {
	NSPoint p = [c convertPoint: NSMakePoint(NSMidX(c.bounds), NSMidY(c.bounds)) toView: nil];
	printf("%s ignores=%d enabled=%d:", name, c.ignoresMultiClick, c.enabled);
	for (NSInteger n = 1; n <= last; n++) {
		actions = parentDowns = 0; id before = c.objectValue;
		[NSApp postEvent: ev(NSEventTypeLeftMouseUp, p, n) atStart: NO];
		CFTimeInterval t = CACurrentMediaTime(); [w sendEvent: ev(NSEventTypeLeftMouseDown, p, n)]; int ms = (CACurrentMediaTime() - t) * 1000;
		NSEvent *left = [NSApp nextEventMatchingMask: NSEventMaskLeftMouseUp untilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05] inMode: NSEventTrackingRunLoopMode dequeue: YES];
		printf(" | count %ld: actions %d, parent mouseDown %d, up left in queue %d, value %s, %s", (long)n, actions, parentDowns, left != nil, [before isEqual: c.objectValue] ? "same" : "changed", ms > 500 ? "slow" : "quick");
	}
	printf("\n");
}
static NSSet *keys(id o) { NSKeyedArchiver *a = [[NSKeyedArchiver alloc] initRequiringSecureCoding: NO]; a.outputFormat = NSPropertyListXMLFormat_v1_0; [a encodeObject: o forKey: @"root"]; [a finishEncoding]; NSDictionary *d = [NSPropertyListSerialization propertyListWithData: a.encodedData options: 0 format: NULL error: NULL]; NSMutableSet *s = [NSMutableSet set]; for (id x in d[@"$objects"]) if ([x isKindOfClass: NSDictionary.class] && x[@"NSCell"]) for (id k in x) if ([x[k] isKindOfClass: NSNumber.class]) [s addObject: [NSString stringWithFormat: @"%@=%@", k, x[k]]]; return s; }
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0); [NSApplication sharedApplication]; [NSApp finishLaunching];
	w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 300, 200) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO]; Parent *v = [[Parent alloc] initWithFrame: NSMakeRect(0, 0, 300, 200)]; w.contentView = v; [w makeKeyAndOrderFront: nil]; T *t = [T new];
	NSButton *b = [NSButton buttonWithTitle: @"B" target: t action: @selector(act:)], *k = [NSButton checkboxWithTitle: @"K" target: t action: @selector(act:)]; NSSlider *s = [NSSlider sliderWithValue: 0 minValue: 0 maxValue: 1 target: t action: @selector(act:)]; NSSegmentedControl *g = [NSSegmentedControl segmentedControlWithLabels: @[@"aaa", @"bbb", @"ccc"] trackingMode: NSSegmentSwitchTrackingSelectOne target: t action: @selector(act:)];
	NSArray *cs = @[b, k, s, g]; const char *names[] = {"push", "check", "slider", "segmented"}; for (int i = 0; i < 4; i++) { NSControl *c = cs[i]; c.frame = NSMakeRect(20, 10 + 45 * i, 200, 30); [v addSubview: c]; }
	[[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.5]];
	NSMutableSet *off = [keys(b) mutableCopy];
	for (int ig = 0; ig < 2; ig++) for (int i = 0; i < 4; i++) { ((NSControl *)cs[i]).ignoresMultiClick = ig; clicks(cs[i], names[i], 3); }
	b.enabled = NO; clicks(b, "push", 2); b.ignoresMultiClick = NO; clicks(b, "push", 2); b.enabled = YES; b.ignoresMultiClick = YES;
	NSMutableSet *on = [keys(b) mutableCopy]; NSSet *o2 = [off copy]; [off minusSet: on]; [on minusSet: o2]; printf("archive off-only %s on-only %s\n", off.allObjects.description.UTF8String, on.allObjects.description.UTF8String);
	NSData *d = [NSKeyedArchiver archivedDataWithRootObject: b requiringSecureCoding: NO error: NULL]; NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: NULL]; u.requiresSecureCoding = NO; NSButton *r = [u decodeObjectForKey: NSKeyedArchiveRootObjectKey]; printf("round trip %d\n", r.ignoresMultiClick);
	b.cell = [[NSButtonCell alloc] initTextCell: @"N"]; printf("after a new cell %d\n", b.ignoresMultiClick);
	[b performClick: nil]; NSControl *plain = [[NSControl alloc] initWithFrame: NSMakeRect(0, 0, 9, 9)]; printf("plain default %d\n", plain.ignoresMultiClick); plain.ignoresMultiClick = YES; printf("plain set %d\n", plain.ignoresMultiClick);
	printf("DONE\n"); return 0; } }
