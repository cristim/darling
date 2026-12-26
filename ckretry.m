#import <CloudKit/CloudKit.h>
#include <dlfcn.h>
#include <spawn.h>
#include <signal.h>
#include <sys/wait.h>
static NSError *e(NSInteger code, NSDictionary *i) { return [NSError errorWithDomain:CKErrorDomain code:code userInfo:i]; }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	unsigned long (*alive)(int) = dlsym(RTLD_DEFAULT, "CKPIDIsStillAlive"); pid_t p; char *n[] = { "/usr/bin/true", NULL }; posix_spawn(&p, n[0], NULL, NULL, n, NULL); siginfo_t s; waitid(P_PID, p, &s, WEXITED | WNOWAIT); printf("P ended but not reaped %#lx\n", alive(p)); waitpid(p, NULL, 0);
	unsigned long (*mq)(void) = dlsym(RTLD_DEFAULT, "CKCurrentQueueIsMainQueue"); dispatch_queue_t t = dispatch_queue_create("targets main", NULL); dispatch_set_target_queue(t, dispatch_get_main_queue()); dispatch_async(t, ^{ printf("P queue that targets main %#lx\n", mq()); dispatch_queue_t l = dispatch_queue_create("com.apple.main-thread", NULL); dispatch_sync(l, ^{ printf("P queue labelled like main %#lx\n", mq()); }); CFRunLoopStop(CFRunLoopGetMain()); }); CFRunLoopRun();
	void *f = dlsym(RTLD_DEFAULT, "CKRetryAfterSecondsForError"); printf("P CKRetryAfterSecondsForError %s\n", f ? "found" : "missing"); if (!f) return 0;
	double (*d)(id) = f; long (*l)(id) = f;
	/* a call that leaves a known value in the floating point register, so that an integer function shows */
	__block volatile double seven = 7.25; double (*mark)(double) = dlsym(RTLD_DEFAULT, "fabs");
	struct { const char *n; NSError *o; } v[] = { { "nil", nil }, { "3", e(3, nil) }, { "4", e(4, nil) }, { "5", e(5, nil) }, { "6", e(6, nil) }, { "7", e(7, nil) }, { "9", e(9, nil) }, { "20", e(20, nil) }, { "23", e(23, nil) }, { "25", e(25, nil) }, { "115", e(115, nil) }, { "1", e(1, nil) }, { "11", e(11, nil) },
		{ "6 after 3", e(6, @{ CKErrorRetryAfterKey : @3 }) }, { "6 after 2.5", e(6, @{ CKErrorRetryAfterKey : @2.5 }) }, { "6 after 0", e(6, @{ CKErrorRetryAfterKey : @0 }) }, { "6 after -5", e(6, @{ CKErrorRetryAfterKey : @(-5) }) }, { "6 after text", e(6, @{ CKErrorRetryAfterKey : @"4" }) }, { "1 after 3", e(1, @{ CKErrorRetryAfterKey : @3 }) }, { "6 after 100000", e(6, @{ CKErrorRetryAfterKey : @100000 }) },
		{ "partial with 6 after 9", e(2, @{ CKPartialErrorsByItemIDKey : @{ @"a" : e(6, @{ CKErrorRetryAfterKey : @9 }) } }) }, { "Cocoa after 3", [NSError errorWithDomain:NSCocoaErrorDomain code:6 userInfo:@{ CKErrorRetryAfterKey : @3 }] } };
	for (size_t i = 0; i < sizeof v / sizeof *v; i++) { @try { (void)mark(seven); double r = d(v[i].o); long q = l(v[i].o); double again = d(v[i].o); printf("P retry %s: double %g again %g, register %#lx\n", v[i].n, r, again, q); } @catch (NSException *x) { printf("P retry %s raises %s\n", v[i].n, [[x name] UTF8String]); } }
	} return 0; }
