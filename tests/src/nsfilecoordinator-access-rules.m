// SPDX-License-Identifier: GPL-3.0-or-later
// CFLAGS: -framework Foundation
// Which coordinated accesses wait for each other, accesses to several files, and -cancel. Every case runs in a process
// of its own, so that one that waits forever is only that case's failure. macOS 26 passes all of them.
#import <Foundation/Foundation.h>
#include <mach-o/dyld.h>
#include <signal.h>
#include <spawn.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

extern char** environ;
static NSURL* directory;
static NSURL* a;
static NSURL* b;

static void expect(BOOL condition, NSString* what)
{
	if (!condition) {
		printf("  not as on macOS: %s\n", [what UTF8String]);
		exit(1);
	}
}

static NSFileCoordinator* coordinator(void)
{
	return [[[NSFileCoordinator alloc] initWithFilePresenter: nil] autorelease];
}

static BOOL isCancelled(NSError* error)
{
	return [error.domain isEqualToString: NSCocoaErrorDomain] && error.code == NSUserCancelledError;
}

// Returns whether the write had to wait.
static BOOL writeWaits(NSFileCoordinator* writer, NSURL* url)
{
	__block BOOL ran = NO;
	NSError* error = nil;
	NSDate* start = [NSDate date];
	[writer coordinateWritingItemAtURL: url options: 0 error: &error byAccessor: ^(NSURL* newURL) { ran = YES; }];
	expect(ran && error == nil, @"the write happens");
	return -[start timeIntervalSinceNow] > 0.5;
}

static void expectCancelled(NSFileCoordinator* writer, NSURL* url)
{
	__block BOOL ran = NO;
	NSError* error = nil;
	[writer coordinateWritingItemAtURL: url options: 0 error: &error byAccessor: ^(NSURL* newURL) { ran = YES; }];
	expect(!ran && isCancelled(error), @"the access of a cancelled coordinator fails");
}

static void later(double seconds, void (^block)(void))
{
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, seconds * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), block);
}

// Another coordinator writes in the background. Returns once its accessor runs.
static void holdForWriting(NSURL* url, NSFileCoordinatorWritingOptions options, double seconds)
{
	dispatch_semaphore_t held = dispatch_semaphore_create(0);
	dispatch_async(dispatch_get_global_queue(0, 0), ^{
		[coordinator() coordinateWritingItemAtURL: url options: options error: NULL byAccessor: ^(NSURL* newURL) {
			dispatch_semaphore_signal(held);
			usleep(seconds * 1000000);
		}];
	});
	dispatch_semaphore_wait(held, DISPATCH_TIME_FOREVER);
}

@interface RefusingPresenter : NSObject <NSFilePresenter> {
	NSOperationQueue* _queue;
}
@end

@implementation RefusingPresenter
- (NSURL*)presentedItemURL { return b; }
- (NSOperationQueue*)presentedItemOperationQueue
{
	if (_queue == nil) {
		_queue = [[NSOperationQueue alloc] init];
	}
	return _queue;
}
- (void)savePresentedItemChangesWithCompletionHandler: (void (^)(NSError*))completionHandler
{
	completionHandler([NSError errorWithDomain: @"RefusingPresenter" code: 7 userInfo: nil]);
}
@end

static NSError* accessWithIntents(NSFileCoordinator* accessing, NSArray* intents)
{
	__block int runs = 0;
	__block NSError* result = nil;
	NSOperationQueue* queue = [[[NSOperationQueue alloc] init] autorelease];
	dispatch_semaphore_t done = dispatch_semaphore_create(0);
	[accessing coordinateAccessWithIntents: intents queue: queue byAccessor: ^(NSError* error) {
		runs++;
		result = [error retain];
		dispatch_semaphore_signal(done);
	}];
	dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
	usleep(200000);
	expect(runs == 1, @"the accessor runs once");
	return [result autorelease];
}

static NSDictionary* allCases(void)
{
	return @{
		@"read and write": ^{
			__block int runs = 0;
			NSThread* thread = [NSThread currentThread];
			NSError* error = nil;
			[coordinator() coordinateReadingItemAtURL: b options: 0 writingItemAtURL: a options: 0 error: &error byAccessor: ^(NSURL* readURL, NSURL* writeURL) {
				runs++;
				expect([readURL isEqual: b] && [writeURL isEqual: a], @"the accessor gets the URLs in the order of the call");
				expect([NSThread currentThread] == thread, @"the accessor runs on the calling thread");
			}];
			expect(runs == 1 && error == nil, @"the accessor runs once");
		},
		@"move": ^{
			__block BOOL moved = NO;
			NSURL* target = [directory URLByAppendingPathComponent: @"target"];
			[coordinator() coordinateWritingItemAtURL: a options: NSFileCoordinatorWritingForMoving writingItemAtURL: target options: NSFileCoordinatorWritingForReplacing error: NULL byAccessor: ^(NSURL* from, NSURL* to) {
				moved = [[NSFileManager defaultManager] moveItemAtURL: from toURL: to error: NULL];
			}];
			expect(moved, @"the accessor moves the file");
		},
		@"one file twice": ^{
			__block int runs = 0;
			[coordinator() coordinateReadingItemAtURL: a options: 0 writingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* readURL, NSURL* writeURL) { runs++; }];
			expect(runs == 1, @"reading and writing one file");
			[coordinator() coordinateWritingItemAtURL: a options: 0 writingItemAtURL: directory options: NSFileCoordinatorWritingForMoving error: NULL byAccessor: ^(NSURL* first, NSURL* second) { runs++; }];
			expect(runs == 2, @"writing a file and its directory");
		},
		@"opposite order": ^{
			__block _Atomic int runs = 0;
			dispatch_group_t group = dispatch_group_create();
			for (int order = 0; order < 2; order++) {
				dispatch_group_async(group, dispatch_get_global_queue(0, 0), ^{
					for (int i = 0; i < 30; i++) {
						[coordinator() coordinateWritingItemAtURL: order ? a : b options: 0 writingItemAtURL: order ? b : a options: 0 error: NULL byAccessor: ^(NSURL* first, NSURL* second) { runs++; }];
					}
				});
			}
			dispatch_group_wait(group, DISPATCH_TIME_FOREVER);
			expect(runs == 60, @"two coordinators that name the files in opposite order do not block each other");
		},
		@"nested": ^{
			NSFileCoordinator* outer = coordinator();
			__block int waits = 0;
			[outer coordinateWritingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) {
				waits += writeWaits(outer, a);
				waits += writeWaits(outer, directory);
			}];
			[outer coordinateReadingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) { waits += writeWaits(outer, a); }];
			expect(waits == 0, @"a coordinator does not wait for itself");
		},
		@"purpose identifier": ^{
			NSFileCoordinator* first = coordinator();
			NSFileCoordinator* second = coordinator();
			first.purposeIdentifier = @"org.darlinghq.test";
			second.purposeIdentifier = @"org.darlinghq.test";
			__block BOOL waited = YES;
			[first coordinateWritingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) { waited = writeWaits(second, a); }];
			expect(!waited, @"a coordinator with the same purpose does not wait");
			NSString* raised = nil;
			@try { first.purposeIdentifier = @"org.darlinghq.other"; } @catch (NSException* exception) { raised = exception.name; }
			expect([raised isEqualToString: NSGenericException], @"a second purpose identifier raises");
			raised = nil;
			@try { coordinator().purposeIdentifier = @""; } @catch (NSException* exception) { raised = exception.name; }
			expect([raised isEqualToString: NSInvalidArgumentException], @"an empty purpose identifier raises");
		},
		@"others wait": ^{
			holdForWriting(a, 0, 1);
			expect(writeWaits(coordinator(), a), @"another coordinator waits");
			// a write nested in a read waits for the other reader
			NSFileCoordinator* reader = coordinator();
			dispatch_semaphore_t reading = dispatch_semaphore_create(0);
			dispatch_async(dispatch_get_global_queue(0, 0), ^{
				[coordinator() coordinateReadingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) {
					dispatch_semaphore_signal(reading);
					usleep(1000000);
				}];
			});
			dispatch_semaphore_wait(reading, DISPATCH_TIME_FOREVER);
			__block BOOL waited = NO;
			[reader coordinateReadingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) { waited = writeWaits(reader, a); }];
			expect(waited, @"the nested write waits for the other reader");
		},
		@"directories": ^{
			holdForWriting(directory, NSFileCoordinatorWritingForMerging, 1);
			expect(!writeWaits(coordinator(), a), @"a file does not wait for a write of its directory");
			usleep(1200000);
			holdForWriting(directory, NSFileCoordinatorWritingForMoving, 1);
			expect(writeWaits(coordinator(), a), @"a file waits until its directory is moved");
			holdForWriting(a, 0, 1);
			expect(!writeWaits(coordinator(), directory), @"a directory does not wait for its file");
			__block BOOL waited = NO;
			NSDate* start = [NSDate date];
			[coordinator() coordinateWritingItemAtURL: directory options: NSFileCoordinatorWritingForReplacing error: NULL byAccessor: ^(NSURL* newURL) { waited = -[start timeIntervalSinceNow] > 0.5; }];
			expect(waited, @"replacing a directory waits for its file");
		},
		@"intents": ^{
			NSArray* intents = @[[NSFileAccessIntent writingIntentWithURL: a options: 0], [NSFileAccessIntent writingIntentWithURL: b options: 0]];
			dispatch_semaphore_t held = dispatch_semaphore_create(0);
			[coordinator() coordinateAccessWithIntents: intents queue: [[[NSOperationQueue alloc] init] autorelease] byAccessor: ^(NSError* error) {
				dispatch_semaphore_signal(held);
				usleep(1000000);
			}];
			dispatch_semaphore_wait(held, DISPATCH_TIME_FOREVER);
			expect(writeWaits(coordinator(), a), @"the files are held while the accessor runs");
			expect(accessWithIntents(coordinator(), @[]) == nil, @"no intents, no error");
		},
		@"refused intents": ^{
			[NSFileCoordinator addFilePresenter: [[RefusingPresenter alloc] init]];
			NSArray* intents = @[[NSFileAccessIntent readingIntentWithURL: b options: 0], [NSFileAccessIntent readingIntentWithURL: a options: 0], [NSFileAccessIntent readingIntentWithURL: b options: 0]];
			expect(accessWithIntents(coordinator(), intents) != nil, @"the accessor gets the error");
			expect(!writeWaits(coordinator(), a), @"the other file is not held");
			__block BOOL ran = NO;
			NSError* error = nil;
			[coordinator() coordinateReadingItemAtURL: b options: 0 writingItemAtURL: a options: 0 error: &error byAccessor: ^(NSURL* first, NSURL* second) { ran = YES; }];
			expect(!ran && error != nil, @"the accessor for two files does not run");
		},
		@"batch": ^{
			__block int runs = 0;
			NSFileCoordinator* batch = coordinator();
			[batch prepareForReadingItemsAtURLs: @[] options: 0 writingItemsAtURLs: @[] options: 0 error: NULL byAccessor: ^(void (^done)(void)) { runs++; done(); }];
			[batch prepareForReadingItemsAtURLs: @[a] options: 0 writingItemsAtURLs: @[b] options: 0 error: NULL byAccessor: ^(void (^done)(void)) {
				runs++;
				expect(!writeWaits(batch, b), @"the batch coordinates each access");
				expect(!writeWaits(coordinator(), b), @"the files are not held during the batch");
				done();
			}];
			expect(runs == 2, @"both batches run");
		},
		@"cancel": ^{
			NSFileCoordinator* cancelled = coordinator();
			holdForWriting(b, 0, 2);
			later(0.3, ^{ [cancelled cancel]; });
			NSDate* start = [NSDate date];
			expect(isCancelled(accessWithIntents(cancelled, @[[NSFileAccessIntent writingIntentWithURL: a options: 0], [NSFileAccessIntent writingIntentWithURL: b options: 0]])), @"the accessor gets the error");
			expect(-[start timeIntervalSinceNow] < 1.5, @"cancelling does not wait for the file");
			expect(!writeWaits(coordinator(), a), @"the other file is not held");
			expectCancelled(cancelled, a);
			expect(writeWaits(coordinator(), b), @"the file is still held by the first writer, then free");
			NSFileCoordinator* running = coordinator();
			NSError* error = nil;
			[running coordinateWritingItemAtURL: a options: 0 error: &error byAccessor: ^(NSURL* newURL) { [running cancel]; }];
			expect(error == nil, @"cancelling does not affect the access that runs");
			expectCancelled(running, a);
		},
		@"exception": ^{
			@try {
				[coordinator() coordinateWritingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) { [NSException raise: @"Test" format: @"test"]; }];
			} @catch (NSException* exception) {}
			expect(!writeWaits(coordinator(), a), @"the file is free after an exception");
		},
	};
}

// The only client ends inside its accessor: the next one gets the file.
static void endInAccessor(void)
{
	[coordinator() coordinateWritingItemAtURL: a options: 0 error: NULL byAccessor: ^(NSURL* newURL) { _exit(0); }];
}

static int run(const char* program, NSString* name, NSString* path)
{
	char* arguments[] = { (char*)program, (char*)[name UTF8String], (char*)[path UTF8String], NULL };
	pid_t pid;
	int status = -1;
	if (posix_spawn(&pid, program, NULL, NULL, arguments, environ) != 0) {
		return -1;
	}
	waitpid(pid, &status, 0);
	return status;
}

int main(int argc, char** argv)
{
	@autoreleasepool {
		if (argc == 3) {
			alarm(12);
			directory = [[NSURL fileURLWithPath: @(argv[2]) isDirectory: YES] retain];
			a = [[directory URLByAppendingPathComponent: @"a"] retain];
			b = [[directory URLByAppendingPathComponent: @"b"] retain];
			[@"text" writeToURL: a atomically: NO encoding: NSUTF8StringEncoding error: NULL];
			[@"text" writeToURL: b atomically: NO encoding: NSUTF8StringEncoding error: NULL];
			NSString* name = @(argv[1]);
			if ([name isEqualToString: @"end"]) {
				endInAccessor();
			} else if ([name isEqualToString: @"after the end"]) {
				writeWaits(coordinator(), a);
			} else {
				((void (^)(void))allCases()[name])();
			}
			return 0;
		}

		char program[4096];
		uint32_t size = sizeof(program);
		_NSGetExecutablePath(program, &size);
		NSString* temporary = [NSTemporaryDirectory() stringByResolvingSymlinksInPath];
		int failures = 0;
		NSArray* names = [[[allCases() allKeys] sortedArrayUsingSelector: @selector(compare:)] arrayByAddingObject: @"after the end"];
		for (NSString* name in names) {
			NSString* path = [temporary stringByAppendingPathComponent: [[NSProcessInfo processInfo] globallyUniqueString]];
			[[NSFileManager defaultManager] createDirectoryAtPath: path withIntermediateDirectories: YES attributes: nil error: NULL];
			if ([name isEqualToString: @"after the end"]) {
				run(program, @"end", path);
			}
			int status = run(program, name, path);
			printf("%s: %s%s\n", status == 0 ? "PASS" : "FAIL", [name UTF8String], WIFSIGNALED(status) && WTERMSIG(status) == SIGALRM ? " (waits forever)" : "");
			fflush(stdout);
			failures += status != 0;
			[[NSFileManager defaultManager] removeItemAtPath: path error: NULL];
		}
		printf("%d failures\n", failures);
		return failures != 0;
	}
}
