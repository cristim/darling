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
		Src *src = [Src new];
		// 1 table only, the parent's field in editing
		[main makeFirstResponder:outer]; NSTableView *table = [[NSTableView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; [table addTableColumn:[[NSTableColumn alloc] initWithIdentifier:@"c"]]; table.dataSource = src;
		NSView *box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; [box addSubview:table]; NSPopover *p = show(box, main.contentView, src, 0); pump(0.4);
		printf("table: outerEditing %d appKeyIsMain %d appKeyIsPopover %d tableIsFirst %d\n", outer.currentEditor != nil, NSApp.keyWindow == main, NSApp.keyWindow == box.window, box.window.firstResponder == table);
		type(NSApp.keyWindow); printf("table: typed in outer %d\n", outer.stringValue.length == 1); [p close]; pump(0.3);
		// 2 plain view in a popover
		for (int kind = 0; kind < 2; kind++) { Plain *in = [[Plain alloc] initWithFrame:NSMakeRect(10, 40, 40, 30)]; box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; [box addSubview:in]; if (kind) [box addSubview:[[NSTextField alloc] initWithFrame:NSMakeRect(10, 5, 100, 24)]];
			p = show(box, main.contentView, src, NSPopoverBehaviorTransient); pump(0.4); click(in); printf("plain in popover %d: down %d up %d shown %d\n", kind, in->down, in->up, p.shown);
			// 3 click in the parent with the popover open
			plain->down = plain->up = 0; click(plain); printf("plain in parent %d: down %d up %d shown %d appKeyIsMain %d\n", kind, plain->down, plain->up, p.shown, NSApp.keyWindow == main); [p close]; pump(0.3); }
		// 4 focus set in popoverWillShow
		box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; NSTextField *a = [[NSTextField alloc] initWithFrame:NSMakeRect(5, 45, 100, 24)], *b = [[NSTextField alloc] initWithFrame:NSMakeRect(5, 5, 100, 24)]; [box addSubview:a]; [box addSubview:b]; src->focusSecond = YES; src->second = b;
		p = show(box, main.contentView, src, 0); printf("focus: first %d second %d\n", a.currentEditor != nil, b.currentEditor != nil); src->focusSecond = NO;
		// 5 performClose: to the popover window
		src->should = src->will = 0; NSWindow *w = box.window; [w performClose:nil]; pump(0.3); printf("performClose: should %d will %d shown %d mainVisible %d\n", src->should, src->will, p.shown, main.visible); [p close]; pump(0.3); [main makeKeyAndOrderFront:nil]; pump(0.3);
		// 6 parent is a panel, and nested popovers
		NSPanel *panel = [[NSPanel alloc] initWithContentRect:NSMakeRect(700, 300, 200, 150) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [panel makeKeyAndOrderFront:nil]; pump(0.3);
		box = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; [box addSubview:[[NSTextField alloc] initWithFrame:NSMakeRect(10, 5, 100, 24)]]; p = show(box, panel.contentView, src, 0); pump(0.3); [p close]; pump(0.3); printf("panel: key back %d\n", NSApp.keyWindow == panel);
		p = show(box, main.contentView, src, 0); pump(0.3); NSView *box2 = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 150, 80)]; [box2 addSubview:[[NSTextField alloc] initWithFrame:NSMakeRect(10, 5, 100, 24)]]; NSPopover *q = show(box2, box, src, 0); pump(0.3); [q close]; pump(0.3);
		printf("nested: outer shown %d key back to outer %d main %d\n", p.shown, NSApp.keyWindow == box.window, NSApp.keyWindow == main);
		puts("done");
	}
	return 0;
}
