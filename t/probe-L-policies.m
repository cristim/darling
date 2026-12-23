// CFLAGS: -framework Foundation -framework LocalAuthentication
// Which policies does LAContext know, and what do both evaluate methods do with the others? No dialog: interaction is not allowed.
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LocalAuthentication.h>
#include <stdio.h>

static const char *describe(NSError *e)
{
	return e == nil ? "nil" : [[NSString stringWithFormat:@"%@ %ld", [e domain], (long)[e code]] UTF8String];
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
	static const long policies[] = {-1, 0, 1, 2, 3, 4, 5, 6, 7, 100, 1000};
	for (size_t i = 0; i < sizeof policies / sizeof *policies; i++) {
		long p = policies[i];
		LAContext *context = [[[LAContext alloc] init] autorelease];
		[context setInteractionNotAllowed:YES];
		NSError *error = nil;
		@try {
			BOOL ok = [context canEvaluatePolicy:(LAPolicy)p error:&error];
			printf("L: canEvaluatePolicy %ld = %d, error %s\n", p, ok, describe(error));
		} @catch (NSException *x) {
			printf("L: canEvaluatePolicy %ld = exception %s: %s\n", p, [[x name] UTF8String], [[x reason] UTF8String]);
		}
		LAContext *second = [[[LAContext alloc] init] autorelease];
		[second setInteractionNotAllowed:YES];
		dispatch_semaphore_t done = dispatch_semaphore_create(0);
		@try {
			[second evaluatePolicy:(LAPolicy)p localizedReason:@"test" reply:^(BOOL ok, NSError *e) {
				printf("L: evaluatePolicy %ld = reply %d, error %s\n", p, ok, describe(e));
				dispatch_semaphore_signal(done);
			}];
			if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC)) != 0)
				printf("L: evaluatePolicy %ld = no reply in 3 s\n", p);
		} @catch (NSException *x) {
			printf("L: evaluatePolicy %ld = exception %s: %s\n", p, [[x name] UTF8String], [[x reason] UTF8String]);
		}
	}
	[pool drain];
	return 0;
}
