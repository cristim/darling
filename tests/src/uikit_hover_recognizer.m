/* Copyright (C) 2026 Lubos Dolezel
 *
 * Tests that UIHoverGestureRecognizer stays isolated from touch gesture
 * prevention and is pruned from the active hover list when removed. */
#import <UIKit/UIKit.h>
#import <objc/message.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define EQUAL(a, b) do { long x_ = (long)(a), y_ = (long)(b); \
	if (x_ != y_) { printf("FAIL line %d: %s is %ld, not %ld\n", __LINE__, #a, x_, y_); failures++; } } while (0)

enum {
	PointerPhaseDown = 0,
	PointerPhaseDragged = 1,
	PointerPhaseUp = 2,
	PointerPhaseMoved = 3,
};

@interface Recorder : NSObject
@property (nonatomic, strong) NSMutableArray<NSNumber *> *hoverStates;
@end

@implementation Recorder
- (instancetype)init
{
	if ((self = [super init]))
		_hoverStates = [NSMutableArray array];
	return self;
}
- (void)hovered:(UIHoverGestureRecognizer *)recognizer
{
	[_hoverStates addObject:@(recognizer.state)];
}
- (void)ignored:(id)sender {}
@end

static void sendPointer(UIWindow *window, NSInteger phase, CGPoint location)
{
	id scene = window.windowScene;
	id host = [scene valueForKey:@"_host"];
	id event = [NSClassFromString(@"UIMHPointerEvent") new];
	[event setValue:@(phase) forKey:@"phase"];
	[event setValue:[NSValue valueWithCGPoint:location] forKey:@"location"];
	[event setValue:@(NSProcessInfo.processInfo.systemUptime) forKey:@"timestamp"];
	[event setValue:@1 forKey:@"clickCount"];
	((void (*)(id, SEL, id, id))objc_msgSend)(scene, sel_registerName("hostWindow:pointerEvent:"), host, event);
}

@interface Delegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation Delegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options
{
	_window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 400, 400)];
	_window.rootViewController = [UIViewController new];
	[_window makeKeyAndVisible];
	[self performSelector:@selector(run) withObject:nil afterDelay:0.3];
	return YES;
}

- (void)run
{
	UIView *root = _window.rootViewController.view;
	UIView *target = [[UIView alloc] initWithFrame:CGRectMake(50, 50, 200, 150)];
	[root addSubview:target];
	[_window layoutIfNeeded];

	Recorder *rec = [Recorder new];
	UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc] initWithTarget:rec action:@selector(ignored:)];
	doubleTap.numberOfTapsRequired = 2;
	UIHoverGestureRecognizer *hover = [[UIHoverGestureRecognizer alloc] initWithTarget:rec action:@selector(hovered:)];
	[target addGestureRecognizer:doubleTap];
	[target addGestureRecognizer:hover];

	/* 1. Hover entering must not fail an active Possible touch recognizer. */
	sendPointer(_window, PointerPhaseDown, CGPointMake(100, 100));
	sendPointer(_window, PointerPhaseMoved, CGPointMake(110, 100));
	EQUAL(hover.state, UIGestureRecognizerStateBegan);
	EQUAL(doubleTap.state, UIGestureRecognizerStatePossible);
	sendPointer(_window, PointerPhaseUp, CGPointMake(100, 100));
	sendPointer(_window, PointerPhaseMoved, CGPointMake(10, 10));
	[target removeGestureRecognizer:doubleTap];

	/* 2. An active recognized touch gesture must not prevent hover from beginning. */
	UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:rec action:@selector(ignored:)];
	[target addGestureRecognizer:pan];
	sendPointer(_window, PointerPhaseDown, CGPointMake(100, 100));
	sendPointer(_window, PointerPhaseDragged, CGPointMake(140, 100));
	EQUAL(pan.state, UIGestureRecognizerStateBegan);
	sendPointer(_window, PointerPhaseMoved, CGPointMake(120, 100));
	EQUAL(hover.state, UIGestureRecognizerStateBegan);
	sendPointer(_window, PointerPhaseUp, CGPointMake(140, 100));
	[target removeGestureRecognizer:pan];

	/* 3. Disabling and re-enabling while hovered cancels cleanly and allows re-entry. */
	[rec.hoverStates removeAllObjects];
	hover.enabled = NO;
	EQUAL(rec.hoverStates.count, 1);
	if (rec.hoverStates.count > 0)
		EQUAL([rec.hoverStates[0] integerValue], UIGestureRecognizerStateCancelled);
	hover.enabled = YES;
	[rec.hoverStates removeAllObjects];
	sendPointer(_window, PointerPhaseMoved, CGPointMake(125, 100));
	EQUAL(hover.state, UIGestureRecognizerStateBegan);
	EQUAL(rec.hoverStates.count, 1);
	if (rec.hoverStates.count > 0)
		EQUAL([rec.hoverStates[0] integerValue], UIGestureRecognizerStateBegan);

	/* 4. Removing a hovered UIHoverGestureRecognizer prunes hovering so no spurious Ended fires later. */
	[rec.hoverStates removeAllObjects];
	[target removeGestureRecognizer:hover];
	EQUAL(rec.hoverStates.count, 1);
	if (rec.hoverStates.count > 0)
		EQUAL([rec.hoverStates[0] integerValue], UIGestureRecognizerStateCancelled);
	[rec.hoverStates removeAllObjects];
	sendPointer(_window, PointerPhaseMoved, CGPointMake(10, 10));
	EQUAL(rec.hoverStates.count, 0);

	if (failures)
		printf("%d FAILED\n", failures);
	else
		printf("ALL PASSED\n");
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
