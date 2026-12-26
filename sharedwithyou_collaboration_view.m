// CFLAGS: -fobjc-arc -framework Foundation -framework AppKit -framework SharedWithYou -lobjc
/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

/* SWCollaborationView as documented: the attributes, the popover's delegate calls and its dismissal. The popover is
   opened through menuFormRepresentation, which is documented to display it. */

#import <AppKit/AppKit.h>
#import <SharedWithYou/SharedWithYou.h>
#include <stdio.h>

static int failures;

static void expect(BOOL ok, const char *what)
{
	printf("%s: %s\n", ok ? "ok" : "FAIL", what);
	failures += !ok;
}

@interface Recorder : NSObject <SWCollaborationViewDelegate>
@property (nonatomic) BOOL allows;
@property (nonatomic) NSMutableArray<NSString *> *calls;
@end

@implementation Recorder
- (BOOL)collaborationViewShouldPresentPopover: (SWCollaborationView *)view { [_calls addObject: @"should"]; return _allows; }
- (void)collaborationViewWillPresentPopover: (SWCollaborationView *)view { [_calls addObject: @"will"]; }
- (void)collaborationViewDidDismissPopover: (SWCollaborationView *)view { [_calls addObject: @"did"]; }
@end

static BOOL wait_for(BOOL (^condition)(void))
{
	NSDate *limit = [NSDate dateWithTimeIntervalSinceNow: 5];
	while (!condition() && limit.timeIntervalSinceNow > 0)
		[NSRunLoop.mainRunLoop runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.05]];
	return condition();
}

static void open_popover(SWCollaborationView *view)
{
	NSMenuItem *item = view.menuFormRepresentation;
	[NSApp sendAction: item.action to: item.target from: item];
}

int main(void)
{
	@autoreleasepool {
		[NSApplication sharedApplication];
		[NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
		[NSApp finishLaunching];

		SWCollaborationView *view = [[SWCollaborationView alloc] initWithItemProvider: [NSItemProvider new]];
		Recorder *recorder = [Recorder new];
		NSImage *image = [[NSImage alloc] initWithSize: NSMakeSize(16, 16)];
		NSView *content = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 20)];

		view.headerTitle = @"Title";
		view.headerSubtitle = @"Subtitle";
		view.manageButtonTitle = @"Manage";
		view.headerImage = image;
		view.activeParticipantCount = 3;
		expect([view.headerTitle isEqual: @"Title"], "headerTitle");
		expect([view.headerSubtitle isEqual: @"Subtitle"], "headerSubtitle");
		expect([view.manageButtonTitle isEqual: @"Manage"], "manageButtonTitle");
		expect(view.headerImage != nil, "headerImage");
		expect(view.activeParticipantCount == 3, "activeParticipantCount");

		__block BOOL dismissed = NO;
		[view dismissPopover: ^{ dismissed = YES; }];
		expect(wait_for(^{ return dismissed; }), "dismissPopover: without a popover calls the handler");

		NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(200, 200, 300, 200) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
		window.releasedWhenClosed = NO;
		view.frame = NSMakeRect(100, 80, 60, 30);
		[window.contentView addSubview: view];
		[window makeKeyAndOrderFront: nil];
		[view setContentView: content];
		[view setShowManageButton: YES];
		recorder.calls = [NSMutableArray new];
		view.delegate = recorder;

		open_popover(view);
		wait_for(^{ return (BOOL)(recorder.calls.count > 0); });
		wait_for(^{ return (BOOL)(content.window != nil); });
		expect([recorder.calls isEqual: @[@"should"]], "a refused popover asks once and sends nothing else");
		expect(content.window == nil, "a refused popover is not shown");

		recorder.allows = YES;
		[recorder.calls removeAllObjects];
		open_popover(view);
		expect(wait_for(^{ return (BOOL)(content.window != nil); }), "the content view is shown");
		expect([recorder.calls isEqual: (@[@"should", @"will"])], "should, then will");

		dismissed = NO;
		[view dismissPopover: ^{ dismissed = YES; }];
		expect(wait_for(^{ return dismissed; }), "dismissPopover: calls the handler");
		expect(wait_for(^{ return (BOOL)(recorder.calls.count == 3); }) && [recorder.calls.lastObject isEqual: @"did"], "did follows the dismissal");
		printf("calls: %s\n", [[recorder.calls componentsJoinedByString: @" "] UTF8String]);
	}
	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
