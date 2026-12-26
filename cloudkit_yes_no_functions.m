// CFLAGS: -fobjc-arc -framework Foundation -framework CloudKit
/* Small functions that CloudKit's clients ask, with the answers of macOS 26.7.3. */
#import <CloudKit/CloudKit.h>
#include <spawn.h>
#include <stdio.h>
#include <sys/wait.h>

BOOL CKObjectsAreBothNilOrEqual(id first, id second);
BOOL CKPIDIsStillAlive(pid_t pid);
BOOL CKCurrentQueueIsMainQueue(void);
BOOL CKQoSIsBackground(qos_class_t qosClass);
BOOL CKErrorIsCode(NSError *error, CKErrorCode code);
BOOL CKCanRetryForError(NSError *error);

static int failures;
#define CHECK(...) do { int ok = !!(__VA_ARGS__); printf("%s %s\n", ok ? "PASS" : "FAIL", #__VA_ARGS__); failures += !ok; } while (0)

static NSError *errorWithCode(NSInteger code, NSDictionary *userInfo)
{
	return [NSError errorWithDomain:CKErrorDomain code:code userInfo:userInfo];
}

int main(void)
{
	@autoreleasepool {
		CHECK(CKObjectsAreBothNilOrEqual(nil, nil) && CKObjectsAreBothNilOrEqual(@"text", [NSMutableString stringWithString:@"text"]));
		CHECK(!CKObjectsAreBothNilOrEqual(nil, @"text") && !CKObjectsAreBothNilOrEqual(@"text", nil) && !CKObjectsAreBothNilOrEqual(@"text", @1));

		char *command[] = { "/usr/bin/true", NULL };
		pid_t ended = 0;
		CHECK(posix_spawn(&ended, command[0], NULL, NULL, command, NULL) == 0 && waitpid(ended, NULL, 0) == ended);
		CHECK(CKPIDIsStillAlive(getpid()) && !CKPIDIsStillAlive(ended) && !CKPIDIsStillAlive(0) && !CKPIDIsStillAlive(-1));

		__block BOOL onOther = YES;
		dispatch_sync(dispatch_queue_create("other", NULL), ^{ onOther = CKCurrentQueueIsMainQueue(); });
		CHECK(CKCurrentQueueIsMainQueue() && !onOther);

		CHECK(CKQoSIsBackground(QOS_CLASS_BACKGROUND) && CKQoSIsBackground(QOS_CLASS_UTILITY));
		CHECK(!CKQoSIsBackground(QOS_CLASS_UNSPECIFIED) && !CKQoSIsBackground(QOS_CLASS_DEFAULT) && !CKQoSIsBackground(QOS_CLASS_USER_INITIATED));

		NSError *partial = errorWithCode(CKErrorPartialFailure, @{CKPartialErrorsByItemIDKey: @{@"item": errorWithCode(CKErrorZoneNotFound, nil)}});
		NSError *foreign = [NSError errorWithDomain:NSCocoaErrorDomain code:CKErrorNetworkUnavailable userInfo:nil];
		CHECK(CKErrorIsCode(errorWithCode(CKErrorNetworkUnavailable, nil), CKErrorNetworkUnavailable) && CKErrorIsCode(partial, CKErrorPartialFailure));
		CHECK(!CKErrorIsCode(nil, CKErrorNetworkUnavailable) && !CKErrorIsCode(foreign, CKErrorNetworkUnavailable) && !CKErrorIsCode(partial, CKErrorZoneNotFound));

		NSMutableIndexSet *retried = [NSMutableIndexSet indexSet], *expected = [NSMutableIndexSet indexSet];
		for (NSInteger code = 0; code < 150; code++)
			if (CKCanRetryForError(errorWithCode(code, nil))) [retried addIndex:code];
		for (NSNumber *code in @[@3, @4, @5, @6, @7, @9, @20, @23, @25, @115]) [expected addIndex:[code integerValue]];
		CHECK([retried isEqual:expected]);
		CHECK(!CKCanRetryForError(nil) && !CKCanRetryForError(foreign));
		CHECK(!CKCanRetryForError(errorWithCode(CKErrorInternalError, @{CKErrorRetryAfterKey: @3})));
	}
	printf("%d failures\n", failures);
	return failures != 0;
}
