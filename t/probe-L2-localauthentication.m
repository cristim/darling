// CFLAGS: -framework Foundation -framework LocalAuthentication
// Which comes first on an invalidated LAContext: the unknown policy, the empty reason or the invalidation?
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LocalAuthentication.h>
#include <stdio.h>

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	LAContext *c = [[LAContext alloc] init]; [c setInteractionNotAllowed: YES]; [c invalidate];
	for (long p = 0; p <= 5; p++) {
		NSError *e = nil;
		@try { BOOL ok = [c canEvaluatePolicy: (LAPolicy)p error: &e]; printf("L2: invalidated, canEvaluatePolicy %ld = %d, error %ld\n", p, ok, (long)[e code]); }
		@catch (NSException *x) { printf("L2: invalidated, canEvaluatePolicy %ld = exception %s\n", p, [[x name] UTF8String]); }
		for (int k = 0; k < 2; k++) {
			dispatch_semaphore_t done = dispatch_semaphore_create(0);
			@try {
				[c evaluatePolicy: (LAPolicy)p localizedReason: k ? @"" : @"test" reply: ^(BOOL ok, NSError *r) { printf("L2: invalidated, evaluatePolicy %ld, %s reason = reply %d, error %ld\n", p, k ? "empty" : "good", ok, (long)[r code]); dispatch_semaphore_signal(done); }];
				if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC))) printf("L2: no reply for %ld\n", p);
			} @catch (NSException *x) { printf("L2: invalidated, evaluatePolicy %ld, %s reason = exception %s\n", p, k ? "empty" : "good", [[x name] UTF8String]); }
		}
	}
	[pool drain]; return 0;
}
