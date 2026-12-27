#import <AppKit/AppKit.h>
#include <stdio.h>
static void spin(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; NSEvent *e; while ((e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:nil inMode:NSDefaultRunLoopMode dequeue:YES])) [NSApp sendEvent:e]; }
static void state(const char *name, NSWindow *main, NSWindow *w, NSView *field)
{
	id r = w.firstResponder; BOOL editing = [r isKindOfClass:NSText.class] && (id)[r delegate] == (id)field;
	printf("%s: visible %d canKey %d canMain %d key %d mainKey %d mainMain %d fieldEditing %d firstIsWindow %d isPanel %d onlyIfNeeded %d\n", name, w.visible, w.canBecomeKeyWindow, w.canBecomeMainWindow,
		w.keyWindow, main.keyWindow, main.mainWindow, editing, r == w, [w isKindOfClass:NSPanel.class], [w isKindOfClass:NSPanel.class] && ((NSPanel *)w).becomesKeyOnlyIfNeeded);
}
static void click(NSWindow *w, NSView *v)
{
	NSPoint p = [v convertPoint:NSMakePoint(NSMidX(v.bounds), NSMidY(v.bounds)) toView:nil];
	for (int i = 0; i < 2; i++)
		[NSApp postEvent:[NSEvent mouseEventWithType:i ? NSEventTypeLeftMouseUp : NSEventTypeLeftMouseDown location:p modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:w.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1] atStart:NO];
	spin(0.5);
}
int main(void)
{
	@autoreleasepool
	{
		[NSApplication sharedApplication]; NSApp.activationPolicy = NSApplicationActivationPolicyRegular; [NSApp finishLaunching];
		NSWindow *main = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 400, 300, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
		main.releasedWhenClosed = NO; [main makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; spin(1);
		printf("active %d mainKey %d\n", NSApp.active, main.keyWindow);
		for (int behavior = 0; behavior < 3; behavior++) for (int kind = 0; kind < 3; kind++)
		{
			NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)]; NSView *c;
			if (kind == 0) c = [NSTextField labelWithString:@"x"]; else if (kind == 1) c = [NSButton buttonWithTitle:@"x" target:nil action:nil]; else c = [NSTextField textFieldWithString:@""];
			c.frame = NSMakeRect(20, 40, 160, 24); [v addSubview:c];
			NSViewController *vc = [NSViewController new]; vc.view = v;
			NSPopover *p = [NSPopover new]; p.animates = NO; p.behavior = behavior; p.contentViewController = vc;
			[p showRelativeToRect:NSZeroRect ofView:main.contentView preferredEdge:NSRectEdgeMinY];
			printf("behavior %d kind %d\n", behavior, kind);
			state(" at once", main, v.window, c); spin(0.5); state(" later", main, v.window, c); click(v.window, c); state(" clicked", main, v.window, c);
			NSWindow *w = v.window; [p close]; spin(0.5); state(" closed", main, w, c); [main makeKeyWindow]; spin(0.2);
		}
		@try { [NSPopover.new showRelativeToRect:NSZeroRect ofView:main.contentView preferredEdge:NSRectEdgeMinY]; puts("no controller: nothing"); } @catch (NSException *e) { printf("no controller: invalid %d internal %d\n", [e.name isEqual:NSInvalidArgumentException], [e.name isEqual:NSInternalInconsistencyException]); }
		@try { NSPopover *p = NSPopover.new; p.contentViewController = NSViewController.new; p.contentViewController.view = NSView.new; [p showRelativeToRect:NSZeroRect ofView:NSView.new preferredEdge:NSRectEdgeMinY]; puts("no window: nothing"); } @catch (NSException *e) { printf("no window: invalid %d internal %d\n", [e.name isEqual:NSInvalidArgumentException], [e.name isEqual:NSInternalInconsistencyException]); }
		puts("done");
	}
	return 0;
}
