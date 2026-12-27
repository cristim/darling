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
	setvbuf(stdout, NULL, _IOFBF, 1 << 16); lib = dlopen("/System/Library/PrivateFrameworks/GeoServicesCore.framework/GeoServicesCore", RTLD_NOW);
	printf("lib %d\n", lib != NULL);
	void (^show)(id) = ^(id q) { int rel = 0; if (!q) { printf("nil"); return; } printf("%s", class_getName(object_getClass(q))); if ([q isKindOfClass:objc_getClass("OS_dispatch_queue")]) { qos_class_t c = dispatch_queue_get_qos_class(q, &rel); printf(" label=%s qos=0x%x rel=%d", dispatch_queue_get_label(q), c, rel); } else printf(" %s", [[q description] UTF8String]); };
	alarm(90);
	static dispatch_queue_t q; q = dispatch_queue_create("t", 0); static dispatch_semaphore_t d; d = dispatch_semaphore_create(0); static unsigned got; static int runs; static unsigned long qs[] = { 0, 5, 9, 0x11, 0x15, 0x19, 0x21, 7 };
	static dispatch_block_t b; b = [^{ got = qos_class_self(); runs++; dispatch_semaphore_signal(d); } copy];
	#define WAIT(ms) printf("timeout=%d qos=0x%x runs=%d", dispatch_semaphore_wait(d, dispatch_time(0, ms * 1000000ull)) != 0, got, runs)
	#define OWN(what, expr) R(@what) { id o; @autoreleasepool { o = (expr); [o retain]; printf("inside=%lu ", [o retainCount]); } printf("after=%lu", [o retainCount]); })
	OWN("isolater", F(id, "geo_isolater_create", const char *)("a"));
	OWN("queue", F(id, "geo_dispatch_queue_create", const char *)("a"));
	OWN("queue qos", F(id, "geo_dispatch_queue_create_with_qos", const char *, unsigned long)("a", 0x19));
	OWN("timer", F(id, "geo_dispatch_timer_create_on_queue", id, id, double, double)(q, b, 1, 1));
	OWN("shared queue", F(id, "geo_get_global_queue", unsigned long)(0x19));
	OWN("control: owned object", [[NSObject alloc] init]);
	OWN("control: autoreleased object", [[[NSObject alloc] init] autorelease]);
	OWN("control: dispatch_queue_create", dispatch_queue_create("c", 0));
	puts("all done"); return 0;
}
