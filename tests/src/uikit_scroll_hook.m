/* Copyright (C) 2026 Lubos Dolezel
 *
 * Tests Darling's _darlingScrollByX:y:atPoint: hook in _UIKitDispatchScroll:
 * Mac Catalyst hosting views can consume scroll deltas before enclosing
 * UIScrollViews; iOS programs are never asked. */
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); failures++; } } while (0)
#define EQUAL(a, b) do { double x_ = (a), y_ = (b); \
	if (fabs(x_ - y_) > 0.01) { printf("FAIL line %d: %s is %g, not %g\n", __LINE__, #a, x_, y_); failures++; } } while (0)

static uint32_t pretendedPlatform;
extern uint32_t dyld_get_active_platform(void);
static uint32_t activePlatform(void) { return pretendedPlatform ? pretendedPlatform : dyld_get_active_platform(); }
struct replacement { const void *replacement, *original; };
extern void dyld_dynamic_interpose(const struct mach_header *image, const struct replacement *array, size_t count);

static void answerForUIKit(void)
{
	static const struct replacement platform = { (const void *)activePlatform, (const void *)dyld_get_active_platform };
	Dl_info info;
	if (!dladdr((__bridge const void *)[UIView class], &info)) {
		CHECK(0);
		return;
	}
	dyld_dynamic_interpose(info.dli_fbase, &platform, 1);
}

enum {
	ScrollPhaseNone     = 0,
	ScrollPhaseBegan    = 1 << 0,
	ScrollPhaseChanged  = 1 << 2,
	ScrollPhaseEnded    = 1 << 3,
	ScrollPhaseMayBegin = 1 << 5,
};

@interface FakeScrollEvent : NSObject
@property (nonatomic) CGPoint locationInWindow;
@property (nonatomic) BOOL hasPreciseScrollingDeltas;
@property (nonatomic) CGFloat scrollingDeltaX;
@property (nonatomic) CGFloat scrollingDeltaY;
@property (nonatomic) NSUInteger phase;
@property (nonatomic) NSUInteger momentumPhase;
@property (nonatomic) NSUInteger modifierFlags;
@property (nonatomic) NSTimeInterval timestamp;
@end

@implementation FakeScrollEvent
@end

@interface ScrollHookView : UIView
@property (nonatomic) BOOL consume;
@property (nonatomic) int calls;
@property (nonatomic) CGFloat lastDX;
@property (nonatomic) CGFloat lastDY;
@property (nonatomic) CGPoint lastPoint;
@end

@implementation ScrollHookView
- (void)reset
{
	_calls = 0;
	_lastDX = 0;
	_lastDY = 0;
	_lastPoint = CGPointZero;
}

- (BOOL)_darlingScrollByX:(CGFloat)dx y:(CGFloat)dy atPoint:(CGPoint)point
{
	_calls++;
	_lastDX = dx;
	_lastDY = dy;
	_lastPoint = point;
	return _consume;
}
@end

static id nativeWindow(void)
{
	id app = ((id (*)(id, SEL))objc_msgSend)(NSClassFromString(@"NSApplication"), sel_registerName("sharedApplication"));
	for (id window in [app valueForKey:@"windows"])
		if ([[window valueForKey:@"visible"] boolValue])
			return window;
	return nil;
}

static void sendScroll(CGPoint windowPoint, CGFloat dx, CGFloat dy, NSUInteger phase)
{
	id window = nativeWindow();
	id contentView = [window valueForKey:@"contentView"];
	CGRect frame = [[window valueForKeyPath:@"contentView.frame"] CGRectValue];
	FakeScrollEvent *event = [FakeScrollEvent new];
	event.locationInWindow = CGPointMake(windowPoint.x, CGRectGetMaxY(frame) - windowPoint.y);
	event.hasPreciseScrollingDeltas = YES;
	event.scrollingDeltaX = dx;
	event.scrollingDeltaY = dy;
	event.phase = phase;
	event.momentumPhase = ScrollPhaseNone;
	event.modifierFlags = 0;
	event.timestamp = NSProcessInfo.processInfo.systemUptime;
	((void (*)(id, SEL, id))objc_msgSend)(contentView, sel_registerName("scrollWheel:"), event);
}

@interface Delegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation Delegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options
{
	UIViewController *root = [UIViewController new];
	_window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 400, 400)];
	_window.rootViewController = root;
	[_window makeKeyAndVisible];
	[self performSelector:@selector(run) withObject:nil afterDelay:0.3];
	return YES;
}

- (void)run
{
	UIScrollView *outer = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 400, 400)];
	outer.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
	outer.contentSize = CGSizeMake(400, 2000);
	ScrollHookView *hook = [[ScrollHookView alloc] initWithFrame:CGRectMake(50, 80, 200, 160)];
	UIView *child = [[UIView alloc] initWithFrame:CGRectMake(20, 30, 100, 80)];
	[hook addSubview:child];
	[outer addSubview:hook];
	[_window.rootViewController.view addSubview:outer];
	[_window layoutIfNeeded];

	CGPoint insideHookLocal = CGPointMake(50, 60);
	CGPoint insideHookWin = [_window convertPoint:insideHookLocal fromView:hook];
	CGPoint outsideHookWin = CGPointMake(320, 300);
	CHECK(nativeWindow() != nil);

	/* (a) Catalyst hook consumes scroll over a child subview inside an outer UIScrollView. */
	hook.consume = YES;
	[hook reset];
	sendScroll(insideHookWin, 5, -20, ScrollPhaseNone);
	EQUAL(hook.calls, 1);
	EQUAL(hook.lastDX, 5);
	EQUAL(hook.lastDY, -20);
	EQUAL(hook.lastPoint.x, insideHookLocal.x);
	EQUAL(hook.lastPoint.y, insideHookLocal.y);
	EQUAL(outer.contentOffset.x, 0);
	EQUAL(outer.contentOffset.y, 0);

	/* (b) Returning NO falls through to the enclosing UIScrollView. */
	hook.consume = NO;
	[hook reset];
	sendScroll(insideHookWin, 0, -25, ScrollPhaseNone);
	EQUAL(hook.calls, 1);
	EQUAL(hook.lastDY, -25);
	EQUAL(outer.contentOffset.y, 25);

	/* (c) Zero-delta and non-finite events do not call the hook, and zero-delta Began/MayBegin
	 * over the hook does not lock gestureTarget onto the outer UIScrollView. */
	outer.contentOffset = CGPointZero;
	hook.consume = YES;
	[hook reset];
	sendScroll(insideHookWin, 0, 0, ScrollPhaseMayBegin);
	sendScroll(insideHookWin, 0, 0, ScrollPhaseEnded);
	sendScroll(insideHookWin, NAN, 0, ScrollPhaseNone);
	EQUAL(hook.calls, 0);
	EQUAL(outer.contentOffset.y, 0);
	sendScroll(insideHookWin, 0, 0, ScrollPhaseBegan);
	EQUAL(hook.calls, 0);
	EQUAL(outer.contentOffset.y, 0);
	sendScroll(insideHookWin, 0, -20, ScrollPhaseChanged);
	EQUAL(hook.calls, 1);
	EQUAL(hook.lastDY, -20);
	EQUAL(outer.contentOffset.y, 0);
	sendScroll(insideHookWin, 0, 0, ScrollPhaseEnded);

	/* (d) After a Began gesture on outer UIScrollView, a new Began + Changed gesture over the hook
	 * clears gestureTarget and pins the gesture to the hook even after returning NO or drifting out. */
	outer.contentOffset = CGPointZero;
	hook.consume = YES;
	[hook reset];
	sendScroll(outsideHookWin, 0, -15, ScrollPhaseBegan);
	EQUAL(hook.calls, 0);
	EQUAL(outer.contentOffset.y, 15);
	CGFloat afterOuterBegan = outer.contentOffset.y;
	sendScroll(insideHookWin, 0, -10, ScrollPhaseBegan);
	hook.consume = NO;
	sendScroll(insideHookWin, 0, -30, ScrollPhaseChanged);
	sendScroll(outsideHookWin, 0, -5, ScrollPhaseChanged);
	EQUAL(hook.calls, 3);
	EQUAL(hook.lastDY, -5);
	EQUAL(outer.contentOffset.y, afterOuterBegan);
	sendScroll(insideHookWin, 0, 0, ScrollPhaseEnded);

	/* (e) On iOS platform the hook is never asked; outer UIScrollView scrolls instead. */
	outer.contentOffset = CGPointZero;
	hook.consume = YES;
	[hook reset];
	answerForUIKit();
	pretendedPlatform = PLATFORM_IOS;
	sendScroll(insideHookWin, 0, -40, ScrollPhaseNone);
	pretendedPlatform = 0;
	EQUAL(hook.calls, 0);
	EQUAL(outer.contentOffset.y, 40);

	printf(failures ? "%d FAILED\n" : "ALL PASSED\n", failures);
	fflush(stdout);
	_exit(failures != 0);
}

@end

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IOLBF, 0);
	@autoreleasepool {
		return UIApplicationMain(argc, argv, nil, @"Delegate");
	}
}
