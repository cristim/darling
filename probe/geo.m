// Calls C functions of GeoServices whose names say what they take. Every case runs in its own process.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>
typedef struct { double a, b; } P2; typedef struct { double a, b, c; } P3; typedef struct { double a, b, c, d; } P4;
static void *lib;
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(lib, name))
static void run(const char *what, void (^block)(void)) {
	fflush(stdout); pid_t p = fork();
	if (!p) { alarm(5); printf("%s = ", what); @autoreleasepool { block(); } puts(""); fflush(stdout); _exit(0); }
	int s = 0; waitpid(p, &s, 0); if (s) printf("%s CRASH %d\n", what, s);
}
static void obj(id o) { printf("%s <%s>", o ? [[o description] UTF8String] : "nil", o ? class_getName(object_getClass(o)) : "-"); }
#define R(...) run([NSString stringWithFormat:__VA_ARGS__].UTF8String, ^
int main(void) {
	setvbuf(stdout, NULL, _IOFBF, 1 << 16); lib = dlopen("/System/Library/PrivateFrameworks/NewsCore.framework/NewsCore", RTLD_NOW);
	printf("lib %d\n", lib != NULL); void (^say)(id) = ^(id o) { printf("%s ", o ? class_getName(object_getClass(o)) : "nil"); if (o) printf("%s", [[[o description] stringByReplacingOccurrencesOfString:NSHomeDirectory() withString:@"~"] UTF8String]); };
	static dispatch_semaphore_t d; d = dispatch_semaphore_create(0); static dispatch_queue_t plain, util; plain = dispatch_queue_create("plain", 0);
	util = dispatch_queue_create("util", dispatch_queue_attr_make_with_qos_class(0, QOS_CLASS_UTILITY, 0));
	#define WAIT printf("timeout=%d", dispatch_semaphore_wait(d, dispatch_time(0, 2000000000)) != 0)
	#define SHOW ^{ printf("0x%x ", qos_class_self()); dispatch_semaphore_signal(d); }
	static long qs[] = { 0, 5, 7, 9, 0x11, 0x15, 0x19, 0x21, -1 }; static long cs[] = { 9, 0x11, 0x15, 0x19, 0x21 };
	for (int i = 0; i < 9; i++) for (int u = 0; u < 2; u++) { long q = qs[i]; R(@"async(%s,%ld)", u ? "util" : "plain", q) { printf("caller 0x%x block ", qos_class_self()); F(void, "FCDispatchAsyncWithQualityOfService", id, long, id)(u ? util : plain, q, SHOW); WAIT; }); }
	for (int i = 0; i < 5; i++) for (int u = 0; u < 2; u++) { long c = cs[i]; R(@"propagation(%s) from 0x%lx", u ? "util" : "plain", c) {
		dispatch_async(dispatch_get_global_queue(c, 0), ^{ printf("caller 0x%x block ", qos_class_self()); F(void, "FCDispatchAsyncWithQoSPropagation", id, id)(u ? util : plain, SHOW); }); WAIT;
		dispatch_async(dispatch_get_global_queue(c, 0), ^{ printf(" dispatch_async: "); dispatch_async(u ? util : plain, SHOW); }); WAIT; }); }
	static const char *os[] = { "FCBaseURLForSharedPrivateData", "FCURLForAccountActionQueue", "FCURLForTodayDropbox", "FCURLForTodayPrivateDataTransactionQueue", "FCURLForAppleInternalLibraryBundlesDirectory", "FCURLForContainerizedUserAccountHomeDirectory", "FCURLForContainerizedUserAccountCachesDirectory", "NewsCoreUserDefaults", "NewsCoreSensitiveUserDefaults" };
	for (int i = 0; i < 9; i++) R(@"owner %s", os[i]) { id (*f)(void) = dlsym(lib, os[i]); BOOL same; id o; @autoreleasepool { o = [f() retain]; same = o == f(); } printf("after pool %lu same=%d", (unsigned long)[o retainCount], same); });
	R(@"past time, empty, x5") { __block int y = 0; for (int i = 0; i < 5; i++) { F(void, "FCDispatchGroupNotifyWithTimeout", id, id, uint64_t, id)(dispatch_group_create(), plain, 1, ^(BOOL t) { y += t; dispatch_semaphore_signal(d); }); dispatch_semaphore_wait(d, dispatch_time(0, 2000000000)); } printf("YES %d of 5", y); });
	R(@"now, empty, x5") { __block int y = 0; for (int i = 0; i < 5; i++) { F(void, "FCDispatchGroupNotifyWithTimeout", id, id, uint64_t, id)(dispatch_group_create(), plain, 0, ^(BOOL t) { y += t; dispatch_semaphore_signal(d); }); dispatch_semaphore_wait(d, dispatch_time(0, 2000000000)); } printf("YES %d of 5", y); });
	R(@"forever, group left") { dispatch_group_t g = dispatch_group_create(); dispatch_group_enter(g); F(void, "FCDispatchGroupNotifyWithTimeout", id, id, uint64_t, id)(g, plain, DISPATCH_TIME_FOREVER, ^(BOOL t) { printf("arg=%d ", t); dispatch_semaphore_signal(d); }); usleep(300000); printf("leave "); dispatch_group_leave(g); WAIT; });
	R(@"FCOperation start") { NSOperation *o = [NSClassFromString(@"FCOperation") new]; o.completionBlock = ^{ printf("completion "); }; [o start]; usleep(500000); printf("finished=%d cancelled=%d executing=%d", o.isFinished, o.isCancelled, o.isExecuting); });
	puts("all done"); return 0;
}
