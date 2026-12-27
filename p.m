#import <AppKit/AppKit.h>
#include <stdio.h>
@interface Plain : NSView { @public int down, up; } @end
@implementation Plain
- (void)mouseDown:(NSEvent *)e { down++; }
- (void)mouseUp:(NSEvent *)e { up++; }
@end
@interface Src : NSObject <NSTableViewDataSource, NSPopoverDelegate> { @public int should, will; BOOL focusSecond; NSView *second; } @end
@implementation Src
- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { return 3; }
- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)c row:(NSInteger)r { return @"x"; }
- (BOOL)popoverShouldClose:(NSPopover *)p { should++; return YES; }
- (void)popoverWillClose:(NSNotification *)n { will++; }
- (void)popoverWillShow:(NSNotification *)n { if (focusSecond) [second.window makeFirstResponder:second]; }
@end
static void pump(double s) { NSDate *end = [NSDate dateWithTimeIntervalSinceNow:s]; do { NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.05] inMode:NSDefaultRunLoopMode dequeue:YES]; if (e) [NSApp sendEvent:e]; } while (end.timeIntervalSinceNow > 0); }
static void click(NSView *v) { NSWindow *w = v.window; NSPoint p = [v convertPoint:NSMakePoint(NSMidX(v.bounds), NSMidY(v.bounds)) toView:nil]; for (int i = 0; i < 2; i++) [NSApp postEvent:[NSEvent mouseEventWithType:i ? NSEventTypeLeftMouseUp : NSEventTypeLeftMouseDown location:p modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:w.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1] atStart:NO]; pump(0.4); }
static void type(NSWindow *w) { for (int i = 0; i < 2; i++) [NSApp postEvent:[NSEvent keyEventWithType:i ? NSEventTypeKeyUp : NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:w.windowNumber context:nil characters:@"a" charactersIgnoringModifiers:@"a" isARepeat:NO keyCode:0] atStart:NO]; pump(0.3); }
static NSPopover *show(NSView *content, NSView *at, Src *src, NSPopoverBehavior b) { NSPopover *p = [NSPopover new]; p.animates = NO; p.behavior = b; p.delegate = src; p.contentViewController = [NSViewController new]; p.contentViewController.view = content; [p showRelativeToRect:NSZeroRect ofView:at preferredEdge:NSRectEdgeMinY]; return p; }
int main(void)
{
	@autoreleasepool
	{
		[NSApplication sharedApplication]; NSApp.activationPolicy = NSApplicationActivationPolicyRegular; [NSApp finishLaunching];
		NSWindow *main = [[NSWindow alloc] initWithContentRect:NSMakeRect(300, 400, 400, 200) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO]; main.releasedWhenClosed = NO;
		Plain *plain = [[Plain alloc] initWithFrame:NSMakeRect(10, 10, 50, 50)]; [main.contentView addSubview:plain];
		NSTextField *outer = [[NSTextField alloc] initWithFrame:NSMakeRect(100, 100, 200, 24)]; [main.contentView addSubview:outer];
		[main makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; pump(1);
		Src *src = [Src new]; NSPopover *p; NSView *box;
		NSTextField *(^field)(CGFloat) = ^(CGFloat y) { return [[NSTextField alloc] initWithFrame:NSMakeRect(5, y, 100, 24)]; };
		// 1 the parent goes away
		for (int kind = 0; kind < 6; kind++) {
			box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; [box addSubview:field(5)]; src->should = src->will = 0; [main makeKeyAndOrderFront:nil]; pump(0.3);
			p = show(box, main.contentView, src, kind / 2 % 3 == 0 ? 0 : kind / 2 % 3); pump(0.3); if (kind % 2) [main orderOut:nil]; else [main close]; pump(0.3);
			printf("parent behavior %d %s: shown %d visible %d should %d will %d\n", kind / 2, kind % 2 ? "orderOut" : "close", p.shown, box.window.visible, src->should, src->will); [p close]; pump(0.2); }
		[main makeKeyAndOrderFront:nil]; pump(0.3);
		// 2 shown again while shown
		box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; NSTextField *a = field(45), *b = field(5); [box addSubview:a]; [box addSubview:b]; p = show(box, main.contentView, src, 0); pump(0.2);
		[box.window makeFirstResponder:b]; src->will = 0; [p showRelativeToRect:NSMakeRect(0, 0, 20, 20) ofView:main.contentView preferredEdge:NSRectEdgeMinY]; pump(0.2); printf("again: first %d second %d will %d\n", a.currentEditor != nil, b.currentEditor != nil, src->will); [p close]; pump(0.2);
		// 3 fields linked by hand
		box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; a = field(45); b = field(5); [box addSubview:a]; [box addSubview:b]; a.nextKeyView = b; b.nextKeyView = a; p = show(box, main.contentView, src, 0); pump(0.2);
		printf("linked: first %d second %d\n", a.currentEditor != nil, b.currentEditor != nil); [p close]; pump(0.2);
		puts("done");
	}
	return 0;
}
