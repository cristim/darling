// NAScheduler of NetAppsUtilities: where and when its three schedulers run a block.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <unistd.h>

#ifndef LIBRARY
#define LIBRARY "/System/Library/PrivateFrameworks/NetAppsUtilities.framework/NetAppsUtilities"
#endif

@interface NSObject (Scheduler)
+ (id)globalAsyncScheduler;
+ (id)mainThreadScheduler;
+ (id)immediateScheduler;
- (void)performBlock:(void (^)(void))block;
- (id)afterDelay:(NSTimeInterval)delay performBlock:(void (^)(void))block;
- (void)cancel;
@end

static int failed;
#define CHECK(x) do { if (!(x)) { failed = 1; printf("FAILED line %d: %s\n", __LINE__, #x); } } while (0)

static BOOL waitFor(BOOL *flag, NSTimeInterval seconds)
{
	NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds];
	while (!*(volatile BOOL *)flag && [end timeIntervalSinceNow] > 0)
		[[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.02]];
	return *flag;
}

static void test(id scheduler, BOOL onMain, BOOL immediate)
{
	__block BOOL ran = NO, main = NO;
	void (^block)(void) = ^{ main = [NSThread isMainThread]; ran = YES; };

	if (immediate || onMain) {
		[scheduler performBlock:block];
		CHECK(ran);
	} else {
		// The block cannot end before the method returns, because it waits for that.
		dispatch_semaphore_t returned = dispatch_semaphore_create(0);
		[scheduler performBlock:^{
			CHECK(dispatch_semaphore_wait(returned, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0);
			block();
		}];
		dispatch_semaphore_signal(returned);
		CHECK(waitFor(&ran, 10));
	}
	CHECK(main == onMain);

	ran = NO;
	NSDate *start = [NSDate date];
	__block NSTimeInterval waited = 0;
	id scheduled = [scheduler afterDelay:0.2 performBlock:^{ waited = -[start timeIntervalSinceNow]; block(); }];
	CHECK([scheduled respondsToSelector:@selector(cancel)]);
	if (!immediate) CHECK(!ran);
	CHECK(waitFor(&ran, 10));
	CHECK(waited >= 0.19);
	CHECK(main == onMain);

	ran = NO;
	[[scheduler afterDelay:0.2 performBlock:block] cancel];
	CHECK(waitFor(&ran, 0.7) == immediate);
}

int main(void)
{
	@autoreleasepool {
		setvbuf(stdout, NULL, _IOLBF, 0);
		alarm(50);
		CHECK(dlopen(LIBRARY, RTLD_NOW));
		Class class = NSClassFromString(@"NAScheduler");
		CHECK([class respondsToSelector:@selector(globalAsyncScheduler)]);
		if (failed) return 1;
		CHECK([class globalAsyncScheduler] == [class globalAsyncScheduler]);
		CHECK([class mainThreadScheduler] == [class mainThreadScheduler]);
		CHECK([class immediateScheduler] == [class immediateScheduler]);
		test([class globalAsyncScheduler], NO, NO);
		test([class mainThreadScheduler], YES, NO);
		test([class immediateScheduler], YES, YES);
		puts(failed ? "FAIL" : "PASS");
	}
	return failed;
}
